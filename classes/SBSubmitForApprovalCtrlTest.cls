/**
* Created by hmudunuri on 8/12/20.
*/
@isTest
private class SBSubmitForApprovalCtrlTest {
    @testSetup
    static void setup(){
        List<Trigger_Switch__c> triggerSwitch = new List<Trigger_Switch__c>{
            new Trigger_Switch__c(Name='OpportunityHandlerLineItem', Trigger_Function__c=false),
                new Trigger_Switch__c (Name = 'OpportunityHandler ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'TaskBeforeSwitch ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'TaskAfterSwitch ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Activity_Territory_Assignment ', Trigger_Function__c = false),
                new Trigger_Switch__c(Name = 'Product Sales Credit', Trigger_Function__c = false),
                new Trigger_Switch__c(Name = 'LeadTrigger', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'OpptyPartner ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Oppty Forecast Product ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Contact_Role_Validation ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'QuoteLineTrigger ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Contract ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Asset', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Subscription', Trigger_Function__c = false)
                };
                    insert triggerSwitch;
    List<Account> accounts = new List<Account>();
        Account acc1 = SBTestDataFactory.createAccount('Test Account 1', 'Commercial', '123 West St', 'Milpitas', null,
                                                       'US', 'CA', '95035');
        insert acc1;                                               
                                                        // Create products
        List<Product2> products = new List<Product2>();
        // Create primary product
        Product2 primaryProduct1 = SBTestDataFactory.createProduct('Primary Product 1',null,'TEST-SKU-1',
                                                                   100,'Fixed Price',12,'Renewable','TOAD FOR ORACLE',
                                                                   'TOAD FOR ORACLE',null,'A',null);
         insert primaryProduct1;  
                                                                   
                                                               
                                                       
        //Create Contract
        Contract contract = SBTestDataFactory.createContract(null,acc1.Id,null,'Draft',12,System.today(),
                                                             System.today().addMonths(12),null,Test.getStandardPricebookId());
        insert contract;
        
        //contract.SBQQ__RenewalOpportunity__c = renewalOpp.Id;
        //update contract;
         SBQQ__Quote__c newQuote = new SBQQ__Quote__c (
            //SBQQ__Opportunity2__c = opp.id,
            SBQQ__Account__c = acc1.Id,
            SBQQ__PaymentTerms__c = 'Net 30',
            SBQQ__Primary__c = True,
            SBQQ__Status__c = 'Draft',
            SBQQ__StartDate__c = System.today(),
            SBQQ__SubscriptionTerm__c = 12,
            SBQQ__EndDate__c = date.today().addDays(180),
            CurrencyIsoCode = 'USD',
            Document_Type__c='Standard',
            Status_Siebel__c='draft',
         	SBQQ__Type__c = 'Renewal');
            insert newQuote;
        SBQQ__QuoteLine__c newQuoteLine = new SBQQ__QuoteLine__c (
            SBQQ__Quote__c = newQuote.Id,
            SBQQ__Product__c = primaryProduct1.Id,
            SBQQ__Quantity__c =  1,
            SBQQ__OriginalPrice__c = 1000 ,
            SBQQ__StartDate__c = System.today(),
            SBQQ__SubscriptionTerm__c = 12,
            SBQQ__ChargeType__c = 'Recurring',
            SBQQ__BillingType__c = 'Advance',
            SBQQ__BillingFrequency__c = 'Monthly',
            SBQQ__ListPrice__c =1000,
            SBQQ__Discount__c =10.0,
            //SBQQ__PricebookEntryId__c = pEntry.Id,
            SBQQ__EndDate__c=System.today()+30        
        );
        insert newQuoteLine;
        
        Asset ass = new Asset(
           Name = 'Test Asset',
           Status = 'Installed',
           AccountId = acc1.Id,
           InstallDate = System.Today(),
           Product2Id = primaryProduct1.Id,
           UsageEndDate = System.Today(),
            SBQQ__QuoteLine__c=newQuoteLine.id
           );
           insert ass;
        
        Entitlement ent2 = new Entitlement(Name='Testing', AccountId=acc1.Id, Quote_Line__c = newQuoteLine.Id,AssetId = ass.Id,
        StartDate=Date.valueof(System.now().addDays(-2)), EndDate=Date.valueof(System.now().addYears(2)));
        insert ent2;
        
        Entitlement ent = new Entitlement(Name='Testing', AccountId=acc1.Id, Quote_Line__c = newQuoteLine.Id,Related_Entitlement__c = ent2.Id,AssetId = ass.Id,
        StartDate=Date.valueof(System.now().addDays(-2)), EndDate=Date.valueof(System.now().addYears(2)));
        insert ent;
        
        //Create subscriptions
        List<SBQQ__Subscription__c> subscriptions = new List<SBQQ__Subscription__c>();
        SBQQ__Subscription__c primarySubscription1 = SBTestDataFactory.createSubscription(acc1.Id,null,100,primaryProduct1.Id,
                                                                                          contract.Id,System.today(),System.today().addMonths(12),null);
        
        primarySubscription1.SBQQ__QuoteLine__c = newQuoteLine.Id;
        primarySubscription1.Entitlement_ID__c = ent.Id;
        insert primarySubscription1;
    }
    
    @isTest
    private static void testgetLostRevenueDetails() {
        
        Test.startTest();
        Contract con = [SELECT Id,AccountId FROM Contract LIMIT 1];
        String quoteId = SBRenewalController.createRenewalQuote(con.Id);
        Product2 primaryProduct1 = [SELECT Id,StockKeepingUnit FROM Product2  LIMIT 1];
        Asset asse =[SELECT id FROM Asset LIMIT 1];
        SBQQ__Subscription__c subsc = [SELECT id FROM SBQQ__Subscription__c LIMIT 1];
        
        /*SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.sbqq__quote__c = quoteId;
        ql.SBQQ__Product__c = primaryProduct1.id;
        ql.SBQQ__Quantity__c = 1;
        insert ql;*/
        SBQQ__QuoteLine__c ql = [SELECT id,SBQQ__Quote__c from SBQQ__QuoteLine__c LIMIT 1];
        list<SBQuoteRevenueModel> asbquoteList = new list<SBQuoteRevenueModel>();
        SBQuoteRevenueModel asbquote = new SBQuoteRevenueModel();
        asbquote.renewedSubscriptionId =subsc.id;
        asbquote.renewedAssetId =asse.id;
        asbquote.renewedSku =primaryProduct1.StockKeepingUnit;
        asbquote.originalQuantity =2;
        asbquote.assetListPrice =5000;
        asbquoteList.add(asbquote);
        SBQQ__Quote__c quote =[SELECT id,Original_Subscriptions__c from SBQQ__Quote__c WHERE id=:ql.SBQQ__Quote__c limit 1];
        quote.Original_Subscriptions__c = JSON.serialize(asbquoteList);
        update quote;
        SBSubmitForApprovalCtrl.getLostRevenueDetails(quote.id);
        Test.stopTest();
    }
    
    @isTest
    private static void testValidateQuoteLines() {
        
        Test.startTest();
        Contract con = [SELECT Id,AccountId FROM Contract LIMIT 1];
        String quoteId = SBRenewalController.createRenewalQuote(con.Id);
        Product2 primaryProduct1 = [SELECT Id FROM Product2  LIMIT 1];
        
        
        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.sbqq__quote__c = quoteId;
        ql.SBQQ__Product__c = primaryProduct1.id;
        ql.SBQQ__Quantity__c = 1;
        insert ql;
        SBSubmitForApprovalCtrl.validateQuoteLines(quoteId);
        Test.stopTest();
    }
}