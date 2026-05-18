// ************** DO NOT USE THIS CLASS - TEST CLASS FOR OPPORTUNITYTRIGGERHANDLER IS TESTOPPORTUNITY **************
@isTest
public class TestOpportunityTriggerHandler {    
    static testMethod void testInsert() {
        
        User u = TestGenerateData.createUser();
		
        
			Get_Profile_ID__c CreateProfile = new Get_Profile_ID__c(
            Name = u.ProfileId,
            Profile_ID__c = 'System Administrator'
        );
        
        insert CreateProfile;
        system.runas(u){
          
        Test.startTest();
        
        createSettings();
        
        Account a = createAccount();
        Opportunity o = createOpportunity(a.id);
        delete o;
        undelete o;
        
        Test.stopTest();  
        }
        
    }
    
    static testMethod void testUpdate() {
        
        Test.startTest();
        
        createSettings();
        
        Account a = createAccount();
        Contact c = createContact(a.id);
        
        Opportunity o = createOpportunity(a.id);
        
        OpportunityContactRole ocr = new OpportunityContactRole();
        ocr.opportunityId = o.id;
        ocr.contactId = c.id;
        insert ocr;
        
        update o;
        
        Test.stopTest();
    }
    
    static testMethod void testUndelete() {
        
        User u = TestGenerateData.createUser();
		
        
			Get_Profile_ID__c CreateProfile = new Get_Profile_ID__c(
            Name = u.ProfileId,
            Profile_ID__c = 'System Administrator'
        );
        
        insert CreateProfile;
        system.runas(u){
          
        Test.startTest();
        
        createSettings();
        
        Account a = createAccount();
        Opportunity o = createOpportunity(a.id);
        
        delete o;
        undelete o;
        
        Test.stopTest();  
        }
        
    }
    
    private static Account createAccount() {    
        Account a = new Account();
        a.name = 'test';
        insert a;
        return a;
    }
    
    private static Contact createContact(Id accountId) {    
        Contact c = new Contact();
        c.firstName = 'test';
        c.lastName = 'test';
        c.accountId = accountId;
        insert c;
        return c;
    }
    
    private static Opportunity createOpportunity(Id accountId) {    
        Opportunity o = new Opportunity();
        o.name = 'test';
        o.stageName = '07 - Won & Submitted';
        o.accountId = accountId;
        o.closeDate = system.today().addDays(14);
        o.amount = 1000; 
        insert o;
        return o;
    }
    
    private static void createSettings() {  
        createTriggerSetting('Opportunity_Territory_Assignment');
        createTriggerSetting('Dell_Opportunity_Integration');
        createTriggerSetting('DellIntegrationObjectPopulation');
        createTriggerSetting('Contact_Role_Validation');
        createTriggerSetting('Partner_Role_Validation');
        createTriggerSetting('OpportunityHandler');
        createTriggerSetting('OpportunityHandlerLineItem');
    }
    
    private static void createTriggerSetting(String settingName) {      
        Trigger_Switch__c ts = new Trigger_Switch__c(name=settingName);
        ts.Trigger_Function__c = true;
        insert ts; 
    }
}