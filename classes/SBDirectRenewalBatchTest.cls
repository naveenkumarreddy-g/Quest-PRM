@isTest
private with sharing class SBDirectRenewalBatchTest {
    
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
                new Trigger_Switch__c (Name = 'Contract ', Trigger_Function__c = false)
                };
                    insert triggerSwitch;
        Account acct = SBTestDataFactory.createAccount('Test Account 1', 'Commercial', '123 West St', 'Milpitas', null,'US', 'CA', '95035');
        insert acct;
        Opportunity opp = new Opportunity(Name = 'Test Opp',StageName = '01 - Prospecting',CloseDate = date.today(),ForecastCategoryName = 'Pipeline',AccountId = acct.Id,Competitor_Status__c='No Competition');
        OpportunityTriggerHandler.skipTriggerProcessing = true;
        insert opp;
        Contact cnt = SBTestDataFactory.createContact(acct.Id);
        
        SBQQ__Quote__c quote = SBTestDataFactory.createQuote(acct.Id, opp.Id, cnt.Id); 
        SBQQ__QuoteLine__c quoteLine = SBTestDataFactory.createQuoteLine(quote); 
        Contract con = SBTestDataFactory.createContract(opp.Id,acct.Id,quote.Id,'Draft',12,System.TODAY(),System.TODAY().AddDAYS(180),null,Test.getStandardPricebookId());
        insert con;
    }
    
    @isTest static void SBDirectRenewalBatch(){
        Test.startTest();
        ID jobID = System.enqueueJob(new SBDirectRenewalBatch());
        System.debug('jobID'+jobID);
        Test.stopTest();
    }
    
    @isTest static void cloneQuote(){
        Test.startTest();
        SBDirectRenewalBatch dirctRenewal = new SBDirectRenewalBatch();
        Set<Id> oppIds = new Set<Id>();
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        oppIds.ADD(opp.Id);
        
        SBDirectRenewalBatch.deleteOpportunityPartners(oppIds); 
       
        String quoteQuery = QueryUtility.getObjectFieldsQuery('SBQQ__Quote__c') + ',SBQQ__Opportunity2__r.Name FROM SBQQ__Quote__c';
        List<SBQQ__Quote__c> quoteLst = (List<SBQQ__Quote__c>) Database.query(quoteQuery);
        SBDirectRenewalBatch.setCloneQuoteValues(quoteLst[0]);
        SBDirectRenewalBatch.cloneQuote(quoteLst);
        Test.stopTest();
    }
    
     @isTest static void cloneQuoteElse(){
        Test.startTest();
        SBDirectRenewalBatch dirctRenewal = new SBDirectRenewalBatch();
        Set<Id> oppIds = new Set<Id>();
        Opportunity opp = [SELECT Id FROM Opportunity LIMIT 1];
        oppIds.ADD(opp.Id);
        Opportunity_Forecast_Group__c opportunity_forecast_groupObj = new Opportunity_Forecast_Group__c(
            CurrencyIsoCode = 'EUR',sales_rep__c = UserInfo.getuserid(),
            Amount__c = 611.52,
            Business_Unit__c = 'Information Management',
            Product_Category__c = 'Renewal Maint.',
            Product_Family__c = 'Toad Oracle',
            Sales_Credit_Team__c = 'Core',Opportunity__c= opp.id,
            Solution_Area__c = 'Database Management',
            Amount_USD_at_Oppty_Close__c = 739.41,
            Comments__c = ',');
        insert opportunity_forecast_groupObj;
        SBDirectRenewalBatch.deleteOpportunityPartners(oppIds); 
       
        String quoteQuery = QueryUtility.getObjectFieldsQuery('SBQQ__Quote__c') + ',SBQQ__Opportunity2__r.Name FROM SBQQ__Quote__c';
        List<SBQQ__Quote__c> quoteLst = (List<SBQQ__Quote__c>) Database.query(quoteQuery);
        SBDirectRenewalBatch.setCloneQuoteValues(quoteLst[0]);
        SBDirectRenewalBatch.cloneQuote(quoteLst);
        SBDirectRenewalBatch.setEmailOnException('Test','Test');
        Test.stopTest();
    }
    
    @isTest static void insertQuoteLines(){
        Test.startTest(); 
        SBQQ__Quote__c  qt=[SELECT Id FROM SBQQ__Quote__c LIMIT 1];
        List<Id>quoteIds = new List<Id>();
        quoteIds.add(qt.Id);         
        SBDirectRenewalBatch.insertQuoteLines(quoteIds);
        Map<Id, Id> oldQuoteToNewQuoteMap = new Map<Id, Id>();
        oldQuoteToNewQuoteMap.put(qt.Id,qt.Id);
        SBDirectRenewalBatch.insertUpdateQuoteLines(oldQuoteToNewQuoteMap); 
        Test.stopTest();
    }
    
}