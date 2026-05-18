@isTest
public class RecordJobHandlerTest {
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
                new Trigger_Switch__c (Name = 'QuoteLineTrigger ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Subscription ', Trigger_Function__c = true)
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

        Contract con = [SELECT Id FROM Contract LIMIT 1];  

        SBQQ__RecordJob__c rj = new SBQQ__RecordJob__c();    
        rj.SBQQ__IsRead__c = false;
        rj.SBQQ__JobDetails__c = '';	
        rj.SBQQ__JobId__c = '';
        rj.SBQQ__JobStatus__c = 'Pending';
        rj.SBQQ__RecordId__c = con.Id + '::RenewContract';
        rj.SBQQ__RedirectUrl__c = '';
        rj.SBQQ__Stacktrace__c = '';
        insert rj; 

        Test.startTest();
        
        SBQQ__RecordJob__c rj2 = new SBQQ__RecordJob__c();    
        rj2.Id = rj.Id;
        rj2.SBQQ__JobStatus__c = 'Completed';
        update rj2;
        
        Test.stopTest();
    }
}