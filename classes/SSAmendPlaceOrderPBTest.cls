@isTest
public class SSAmendPlaceOrderPBTest {
    
    @testSetup 
    public static void setup() {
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
                    new Trigger_Switch__c (Name = 'QuoteLineTrigger', Trigger_Function__c = false),
                    new Trigger_Switch__c (Name = 'Asset', Trigger_Function__c = true)
                    };
                        insert triggerSwitch;
                        
        	Account acc = new Account(Name = 'Test', City__c = 'Aliso Viejo', Phone = '235-345-4564', Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-AX4BC4');
            insert acc;
            
            Contact con = new Contact();
            con.FirstName = 'test';
            con.LastName = 'test';
            con.AccountId = acc.Id;
            insert con;
            
            Opportunity oppSelected = new Opportunity(Name = 'Test', StageName = '01 - Prospecting', CloseDate = System.today(), ForecastCategoryName = 'Pipeline', AccountId = acc.id, Competitor_Status__c='No Competition');
            OpportunityTriggerHandler.skipTriggerProcessing = true;
            insert oppSelected;
            
            SBQQ__Quote__c q = SBSSTestUtils.createQuote(acc.Id, oppSelected.Id, con.Id);
            q.SS_API_Activity_Id__c = '123456';
        	update q;
        
            SS_API_Activity__c job = new SS_API_Activity__c(
                Job_Type__c = SSAPIActivityHelper.JOB_TYPE_CART_CHECKOUT,
                Request_Payload__c = '{}',
                Request_URL__c = '',
                Response_Payload__c = '{}',
                Status__c = SSAPIActivityHelper.JOB_STATUS_CREATED,
                X_Ref_Id__c = '',
                Activity_Id__c = '123456',
                Max_number_of_retries__c = 20,
                Number_of_retries__c = 1
            );
            insert job;
    }
    
    @isTest
    public static void methodTest(){
        Test.startTest();
        SBQQ__Quote__c qt = [SELECT Id FROM SBQQ__Quote__c LIMIT 1];
        SSAmendPlaceOrderPB.method(new List<String>{qt.Id});
        Test.stopTest();
    }
    
    @isTest
    public static void methodTest2(){
        Test.startTest();
        SBQQ__Quote__c qt = [SELECT Id FROM SBQQ__Quote__c LIMIT 1];
        SS_API_Activity__c act = [SELECT Id, Job_Type__c FROM SS_API_Activity__c LIMIT 1];
        act.Job_Type__c = SSAPIActivityHelper.JOB_TYPE_RENEW;
        update act;
        SSAmendPlaceOrderPB.method(new List<String>{qt.Id});
        Test.stopTest();
    }
    
    
    @isTest
    public static void methodTest3(){
        Test.startTest();
        SBQQ__Quote__c qt = [SELECT Id FROM SBQQ__Quote__c LIMIT 1];
        SS_API_Activity__c act = [SELECT Id, Job_Type__c FROM SS_API_Activity__c LIMIT 1];
        act.Job_Type__c = '';
        update act;
        SSAmendPlaceOrderPB.method(new List<String>{qt.Id});
        Test.stopTest();
    }
    
}