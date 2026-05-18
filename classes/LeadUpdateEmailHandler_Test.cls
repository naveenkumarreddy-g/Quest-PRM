@isTest(seealldata=false)
public class LeadUpdateEmailHandler_Test {

    	@testsetup
	private static void setup()
	{
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('LeadTrigger', false));
        upsert switches;

        country__c usa = new country__c(name='United States', active__c = true);
        insert usa;			
        state__c ok = new State__c(Name = 'Oklahoma', Val__c = 'OK', country__c = usa.id);
        insert ok;
        
        Lead lead = new Lead();
        lead.FirstName = 'Testing';
        lead.LastName = 'Update';
        lead.company = 'LeadUpdateEmailHandler';
        lead.Country__c= usa.id;
        lead.State__c= ok.id;
        lead.Zip_Postal_Code__c = '75878';
        insert lead;        
    }
        
    public static testmethod void test1() 
    {
		Lead l = [select id, MDM_Service_Status__c from lead where company = 'LeadUpdateEmailHandler'];
        
        Messaging.InboundEmail email = new Messaging.InboundEmail() ;
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
            
        email.subject = l.id;
        email.plainTextBody = 'This is a test lead update.';
        
        test.startTest();
        
        LeadUpdateEmailHandler lh = new LeadUpdateEmailHandler();
        Messaging.InboundEmailresult ret = lh.handleInboundEmail(email, env);
        
        test.stopTest();
        
        l = [select id, MDM_Service_Status__c from lead where id = :l.id];
        system.assert(l.MDM_Service_Status__c != null, 'Status should have a value');
        system.assert(ret.message.startswith('You have successfully'), 'Should be a success message');
    }
    
    public static testmethod void test2() 
    {
        Messaging.InboundEmail email = new Messaging.InboundEmail() ;
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
            
        email.subject = 'blah blah blah';
        email.plainTextBody = 'This is a test lead update.';
        
        test.startTest();
        
        LeadUpdateEmailHandler lh = new LeadUpdateEmailHandler();
        Messaging.InboundEmailresult ret = lh.handleInboundEmail(email, env);
        
        test.stopTest();
        
        system.assert(ret.message.startswith('No Lead ID'), 'Should be a failure message');
    }
    
    public static testmethod void test3() 
    {
        Messaging.InboundEmail email = new Messaging.InboundEmail() ;
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
            
        email.subject = '00QLinnaeWright';
        email.plainTextBody = 'This is a test lead update.';
        
        test.startTest();
        
        LeadUpdateEmailHandler lh = new LeadUpdateEmailHandler();
        Messaging.InboundEmailresult ret = lh.handleInboundEmail(email, env);
        
        test.stopTest();
        
        system.assert(ret.message.startswith('Unexpected error'), 'Should be a failure message');
        
        errorlog__c err = [select id from errorlog__c where Source_Record_Id__c = :email.subject limit 1];
        system.assert(err != null, 'Should have an error log message');
    }    
}