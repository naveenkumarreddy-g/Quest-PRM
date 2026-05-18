@isTest
public class SubscriptionHandlerTest {
    public static testMethod void test1()
    {
        List<Trigger_Switch__c> triggerSwitch = new List<Trigger_Switch__c>{  
            new Trigger_Switch__c (Name = 'Asset', Trigger_Function__c = false),
			new Trigger_Switch__c (Name = 'Contract', Trigger_Function__c = false),
			new Trigger_Switch__c (Name = 'Subscription', Trigger_Function__c = true),
            new Trigger_Switch__c (Name = 'OpportunityHandler ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'OpportunityHandlerLineItem', Trigger_Function__c=false),
            new Trigger_Switch__c (Name = 'TaskBeforeSwitch ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'TaskAfterSwitch ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Activity_Territory_Assignment ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Product Sales Credit', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'LeadTrigger', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'OpptyPartner', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Contact_Role_Validation', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'QuoteLineTrigger', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'CPQQuoteTrigger', Trigger_Function__c = false)
		};
        insert triggerSwitch;

         // Create new account
        List<Account> accounts = new List<Account>();
        Account acc1 = SBTestDataFactory.createAccount('Test Account 1', 'Commercial', '123 West St', 'Milpitas', null, 'US', 'CA', '95035');
        insert acc1;                                               

        // Create products
        List<Product2> products = new List<Product2>();

        // Create primary product
        Product2 primaryProduct1 = SBTestDataFactory.createProduct('Primary Product 1',null,'TEST-SKU-1', 100,'Fixed Price',12,'Renewable','TOAD FOR ORACLE', 'TOAD FOR ORACLE',null,'A',null);
         insert primaryProduct1;  
                                                                   
                                                               
                                                       
        //Create Contract
        Contract contract = SBTestDataFactory.createContract(null,acc1.Id,null,'Draft',12,System.today(), System.today().addMonths(12),null,Test.getStandardPricebookId());
        insert contract;
        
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
        Status_Siebel__c='draft');
        insert newQuote;
            
        SBQQ__QuoteLine__c newQuoteLine = new SBQQ__QuoteLine__c (
            Quote_Line_Type__c = 'SAAS Software',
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
            SBQQ__EndDate__c=System.today()+30        
        );
        insert newQuoteLine;
        
        Asset asse = new Asset(
            Name = 'Test Asset',
            Status = 'Installed',
            AccountId = acc1.Id,
            InstallDate = System.Today(),
            Product2Id = primaryProduct1.Id,
            UsageEndDate = System.Today()
        );
        insert asse;
        
        Entitlement ent2 = new Entitlement(Name='Testing', AccountId=acc1.Id, Quote_Line__c = newQuoteLine.Id,AssetId = asse.Id,
        StartDate=Date.valueof(System.now().addDays(-2)), EndDate=Date.valueof(System.now().addYears(2)));
        insert ent2;
        
        Entitlement ent = new Entitlement(Name='Testing', AccountId=acc1.Id, Quote_Line__c = newQuoteLine.Id, Related_Entitlement__c = ent2.Id,AssetId = asse.Id,
        StartDate=Date.valueof(System.now().addDays(-2)), EndDate=Date.valueof(System.now().addYears(2)));
        insert ent;

        //Create subscriptions
        List<SBQQ__Subscription__c> subscriptions = new List<SBQQ__Subscription__c>();
        SBQQ__Subscription__c primarySubscription1 = SBTestDataFactory.createSubscription(acc1.Id,null,100,primaryProduct1.Id, contract.Id,System.today(),System.today().addMonths(12),null);
        insert primarySubscription1;
        primarySubscription1.SBQQ__QuoteLine__c = newQuoteLine.Id;
        primarySubscription1.Entitlement_ID__c = ent.Id;
        subscriptions.add(primarySubscription1);
        
        primarySubscription1.SBQQ__RenewalQuantity__c = 1;
        update primarySubscription1;

        SubscriptionHandler.linkSubscriptionOnEntitlement(subscriptions);
        SubscriptionHandler.linkEntitlement(subscriptions);
        Map<Id, SBQQ__Subscription__c> oldMap = new Map<Id, SBQQ__Subscription__c>{};

        SubscriptionHandler.applyContractTags(subscriptions);

        SubscriptionHandler.getIt(); /* :) */
    }
}