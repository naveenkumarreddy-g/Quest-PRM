@isTest
private with sharing class SBQuoteHelperTest {
    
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
                new Trigger_Switch__c (Name = 'Contract', Trigger_Function__c = true),
                new Trigger_Switch__c (Name = 'Subscription', Trigger_Function__c = true)
                };
                    insert triggerSwitch;
        Account acct = SBTestDataFactory.createAccount('Test Account 1', 'Commercial', '123 West St', 'Milpitas', null,'US', 'CA', '95035');
        
        insert acct;
        Account acct2 = SBTestDataFactory.createAccount('Test Account 2', 'Commercial', '123 West St', 'Milpitas', null,'US', 'CA', '95035');
        
        insert acct2;
        System.debug('opp:acct >>'+ acct.Id);
        Opportunity opp = new Opportunity(Name = 'Test Opp',StageName = '01 - Prospecting',CloseDate = date.today(),ForecastCategoryName = 'Pipeline',AccountId = acct.Id,Competitor_Status__c='No Competition');
        OpportunityTriggerHandler.skipTriggerProcessing = true;
        insert opp;
        System.debug('opp:OpportunityTriggerHandler >>'+ opp);
        Contact cnt = SBTestDataFactory.createContact(acct.Id);
        SBQQ__Quote__c quote = SBTestDataFactory.createQuote(acct.Id, opp.Id, cnt.Id); 
        SBQQ__QuoteLine__c quoteLine = SBTestDataFactory.createQuoteLine(quote); 
        System.debug('quote >>'+ quote);
        Contract con = SBTestDataFactory.createContract(opp.Id,acct.Id,quote.Id,'Draft',12,System.TODAY(),System.TODAY().AddDAYS(180),null,Test.getStandardPricebookId());
        insert con;
        System.debug('con >>'+ con);
        
    }
    
    
    @isTest static void addBackwardMaintenanceLines(){
        SBQQ__Quote__c quote = [SELECT Id,SBQQ__Status__c,SBQQ__Account__c FROM SBQQ__Quote__c LIMIT 1];
        Test.startTest();
        List<SBQQ__QuoteLine__c> quoteLnLst = [SELECT Id,SBQQ__Product__c,SBQQ__Quote__r.SBQQ__StartDate__c,SBQQ__BillingFrequency__c,SBQQ__ChargeType__c,SBQQ__BillingType__c,SBQQ__StartDate__c,Quote_Line_Type__c,SBQQ__Quote__r.SBQQ__Type__c,Product_Type2__c,
                                               SBQQ__Quote__r.SBQQ__PriceBook__c,SBQQ__ProductOption__c,SBQQ__EndDate__c,SBQQ__ProductOption__r.SBQQ__ConfiguredSKU__c,SBQQ__RequiredBy__c,SBQQ__RequiredBy__r.SBQQ__Product__c,
                                               SBQQ__RenewedSubscription__r.SBQQ__EndDate__c,SBQQ__Quantity__c,SBQQ__OptionLevel__c, SBQQ__RenewedSubscription__r.SBQQ__Contract__r.EndDate,
                                               SBQQ__RenewedSubscription__r.SBQQ__Contract__c,SBQQ__RenewedSubscription__c,SBQQ__RenewedSubscription__r.SBQQ__RenewalPrice__c,
                                               SBQQ__RenewedSubscription__r.SBQQ__NetPrice__c FROM SBQQ__QuoteLine__c];     
        PricebookEntry pbEntry = [SELECT Id,Product2Id,pricebook2Id,product2.ProductCode,productCode,unitPrice,Product2.SBQQ__SubscriptionPricing__c,Product2.Description,
                                  Product2.SBQQ__ChargeType__c, Product2.SBQQ__BillingType__c, Product2.SBQQ__BillingFrequency__c,Product2.SBQQ__SubscriptionType__c,Product2.Product_Type2__c,CurrencyIsoCode FROM PriceBookEntry WHERE 
                                  product2Id =:quoteLnLst[0].SBQQ__Product__c LIMIT 1]; 

        Contract con = [SELECT Id FROM Contract LIMIT 1];          
        SBQQ__Subscription__c sub = SBTestDataFactory.createSubscription(quote.SBQQ__Account__c,quoteLnLst[0].Id,1.00,quoteLnLst[0].SBQQ__Product__c,con.Id,SYSTEM.TODAY(),
                                                 SYSTEM.TODAY().ADDDAYS(180),null);
        sub.SBQQ__RequiredByProduct__c = quoteLnLst[0].SBQQ__Product__c;
        sub.SBQQ__RenewalQuantity__c = 1.00;
        sub.SBQQ__RenewalPrice__c = 20.00;
        insert sub;
        
        Set<String> parentSKUSet = new Set<String>();
        Set<String> parentIdSet = new Set<String>();
        parentSKUSet.add(pbEntry.product2Id);
        parentIdSet.add(pbEntry.product2Id);
        SBQQ__ProductFeature__c ft = new SBQQ__ProductFeature__c(
        	Name='Back Maintenance',
            SBQQ__Number__c=1,
            SBQQ__ConfiguredSKU__c=pbEntry.product2Id
        );
        insert ft;
        SBQQ__ProductOption__c po = new SBQQ__ProductOption__c(
        	SBQQ__OptionalSKU__c = pbEntry.product2Id,
            SBQQ__ConfiguredSKU__c = pbEntry.product2Id,
            SBQQ__Feature__c = ft.Id,
            SBQQ__Number__c = 1
        );
        insert po;
       // SBQuoteHelper.getRenewalPrice(con.Id,parentIdSet);
        SBQuoteHelper.getBackwardMaintainanceProducts(parentSKUSet,pbEntry.pricebook2Id);
        SBQuoteHelper.getGenericSKUQuoteLine(quote.Id, pbEntry.product2Id, pbEntry.Id,quoteLnLst[0]);
        SBQuoteHelper.getAllProductOptions(new Set<String>{pbEntry.product2Id});
        Test.stopTest();
    }
    
    
    @isTest static void insertBMQuoteLines(){
        Map<String,SBQQ__QuoteLine__c> quoteLineMap = new Map<String,SBQQ__QuoteLine__c>();
        Map<String,List<SBQQ__ProductOption__c>> productOptionMap = new Map<String,List<SBQQ__ProductOption__c>>();
        Map<String,Decimal> renewalPriceMap = new Map<String,Decimal>();
        SBQQ__Quote__c quote = [SELECT Id,SBQQ__Status__c,SBQQ__Opportunity2__c,Quote_Source__c,Document_Type__c,End_User_Location__c,
                                End_User_Account__c, Bill_To_Account__c,Ship_To_Account__c,Bill_To_Location__c,ship_to_location__c,end_user_contact__c,
                                bill_to_contact__c,Ship_To_Contact__c,SBQQ__Distributor__c,SBQQ__Partner__c,SBPrimary__c,SBQQ__Primary__c,
                                BillToLegalEntity__c,Bill_To_Account__r.User_Organization__c,Buying_Party_Account__c
                                FROM SBQQ__Quote__c LIMIT 1];
        Test.startTest();
        List<SBQQ__QuoteLine__c> quoteLnLst = [SELECT Id, SBQQ__Product__r.ProductCode,SBQQ__Product__c,SBQQ__Quote__r.SBQQ__StartDate__c,SBQQ__BillingFrequency__c,SBQQ__ChargeType__c,SBQQ__BillingType__c,SBQQ__StartDate__c,Quote_Line_Type__c,SBQQ__Quote__r.SBQQ__Type__c,Product_Type2__c,
                                               SBQQ__Quote__r.SBQQ__PriceBook__c,SBQQ__ProductOption__c,SBQQ__EndDate__c,SBQQ__ProductOption__r.SBQQ__ConfiguredSKU__c,SBQQ__RequiredBy__c,SBQQ__RequiredBy__r.SBQQ__Product__c,
                                               SBQQ__RenewedSubscription__r.SBQQ__EndDate__c,SBQQ__Quantity__c,SBQQ__OptionLevel__c, SBQQ__RenewedSubscription__r.SBQQ__Contract__r.EndDate,
                                               SBQQ__RenewedSubscription__r.SBQQ__Contract__c,SBQQ__RenewedSubscription__c,SBQQ__RenewedSubscription__r.SBQQ__RenewalPrice__c,
                                               SBQQ__RenewedSubscription__r.SBQQ__NetPrice__c FROM SBQQ__QuoteLine__c];     
        PricebookEntry pbEntry = [SELECT Id,Product2Id,pricebook2Id,product2.ProductCode,productCode,unitPrice,Product2.SBQQ__SubscriptionPricing__c,Product2.Description,
                                  Product2.SBQQ__ChargeType__c, Product2.SBQQ__BillingType__c, Product2.SBQQ__BillingFrequency__c,Product2.SBQQ__SubscriptionType__c,Product2.Product_Type2__c,CurrencyIsoCode
                                  FROM PriceBookEntry WHERE 
                                  product2Id =:quoteLnLst[0].SBQQ__Product__c LIMIT 1];   
        SBQQ__ProductOption__c prodOption =  SBTestDataFactory.createProductOption(pbEntry.product2Id);       
        quoteLineMap.put(pbEntry.product2Id,quoteLnLst[0]);
        renewalPriceMap.put(pbEntry.product2Id,100.00);
        SBQQ__ProductOption__C pOption = [SELECT Id,SBQQ__OptionalSKU__c,SBQQ__OptionalSKU__r.ProductCode,SBQQ__Type__c,SBQQ__ConfiguredSKU__c FROM SBQQ__ProductOption__c 
                                          WHERE Id=:prodOption.Id LIMIT 1];
        productOptionMap.put(pbEntry.product2.ProductCode,new List<SBQQ__ProductOption__C>{pOption});
        SBQuoteHelper.insertBMQuoteLines(quote.Id, pbEntry.priceBook2Id,pbEntry.CurrencyIsoCode, quoteLnLst, productOptionMap,quoteLnLst);
        SBQuoteHelper.getQuoteLine(quote.Id,pbEntry, pOption, quoteLnLst[0].SBQQ__Quantity__c, quoteLnLst[0].Id, 1, System.today()-1); 
        Test.stopTest();
    }
    
    @isTest static void createRenewalBackMaintainanceQL() {
        Test.startTest();
        SBQQ__Quote__c quote = [SELECT Id,SBQQ__Status__c,SBQQ__Account__c FROM SBQQ__Quote__c LIMIT 1];
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        Contract con = [SELECT Id FROM Contract LIMIT 1];  
        SBQuoteHelper.createRenewalBackMaintainanceQL(con.Id);
        Test.stopTest();
    }
    
    @isTest 
    static void testGetQuoteFieldValues() {
        Test.startTest();
        SBQQ__Quote__c quote = [SELECT Id,SBQQ__Status__c,SBQQ__Account__c,SBQQ__Opportunity2__c,SBQQ__Opportunity2__r.accountid,
                                SBQQ__Opportunity2__r.Bill_To_Account__c, SBQQ__Opportunity2__r.Ship_To_Account__c, SBQQ__Opportunity2__r.Account_Location__c,
                                SBQQ__Opportunity2__r.Bill_To_Location__c, SBQQ__Opportunity2__r.ship_to_location__c, SBQQ__Opportunity2__r.end_user_contact__c,
                                SBQQ__Opportunity2__r.bill_to_contact__c, Bill_To_Account__r.User_Organization__c,
                                SBQQ__Opportunity2__r.Ship_To_Contact__c, SBQQ__Opportunity2__r.Distributor__c FROM SBQQ__Quote__c LIMIT 1];
        SBQuoteHelper.getQuoteFieldValues(quote);
        Test.stopTest();
    }    
    @isTest static void addGenericSKU(){
        SBQQ__Quote__c quote = [SELECT Id,SBQQ__Status__c FROM SBQQ__Quote__c LIMIT 1];
        Test.startTest();
        List<SBQQ__QuoteLine__c> qls = [SELECT Id FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c =: quote.Id];
        for(SBQQ__QuoteLine__c ql: qls){
            ql.SBQQ__SubscriptionPricing__c = '';
        }
        update qls;
        Map<Id,SBQQ__Quote__c> oldQuoteMap = new Map<Id,SBQQ__Quote__c>();
        SBQQ__Quote__c oldQuote = new SBQQ__Quote__c(Id=quote.Id, SBQQ__Status__c='Draft');
        oldQuoteMap.put(oldQuote.Id,oldQuote);
        SBQuoteHelper.addGenericSKU(new List<SBQQ__Quote__c>{quote}, oldQuoteMap);
        SBQuoteHelper.addBackwardMaintenanceLines(quote.Id);
        Test.stopTest();
    }
    
    
}