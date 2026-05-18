@isTest
private with sharing class SBRenewalControllerTest {
    
    ///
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
                new Trigger_Switch__c (Name = 'Contract ', Trigger_Function__c = true),
                new Trigger_Switch__c (Name = 'QuoteLineTrigger ', Trigger_Function__c = false)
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
    
    @isTest static void createRenewalQuote(){
        Test.startTest();
        Contract con = [SELECT Id FROM Contract LIMIT 1];  
        SBRenewalController.createRenewalQuote(con.Id);
        try{
            SBRenewalController.createRenewalQuote('');   
        }catch(exception ex){}
        Test.stopTest();
    }
    
    @isTest static void addBackMaintainanceLines(){
        SBQQ__Quote__c quote = [SELECT Id,SBQQ__Status__c FROM SBQQ__Quote__c LIMIT 1];
        System.Debug('testQuote'+quote.Id);
        Test.startTest();
        SBRenewalController.addBackwardMaintenanceLines(quote.Id);
        try{
            SBRenewalController.addBackwardMaintenanceLines('');   
        }catch(exception ex){}
        Test.stopTest();
    }
    
    @isTest static void updateQuoteFieldsTest(){
        SBQQ__Quote__c quote = [SELECT Id,SBQQ__Status__c FROM SBQQ__Quote__c LIMIT 1];
        System.Debug('testQuote'+quote.Id);
        Test.startTest();
        try{
            SBRenewalController.updateQuoteFields(quote.Id);     
        }catch(exception ex){}
        Test.stopTest();
    }

    @isTest static void updatePrimaryFlags(){
        SBQQ__Quote__c quote = [SELECT Id,SBQQ__Status__c FROM SBQQ__Quote__c LIMIT 1];
        System.Debug('testQuote'+quote.Id);
        Test.startTest();
        try{
            SBRenewalController.UpdatePrimaryFlags(quote.Id);     
        }catch(exception ex){}
        Test.stopTest();
    }

        
}