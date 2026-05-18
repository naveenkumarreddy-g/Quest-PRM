@isTest(seeAllData=false)
public class LeadHelperTest {
     @testSetup
    public static void setup(){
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
			new Trigger_Switch__c (Name='QuoteLineTrigger',Trigger_Function__c  =false),
				new Trigger_Switch__c (Name = 'Contract', Trigger_Function__c = false),
				new Trigger_Switch__c(Name='Subscription', Trigger_Function__c=false)
		};
		insert triggerSwitch;
        Country__c ctry = new Country__c(
        	name = 'India',
            ISO3__c = 'IND',
            ISO2__c = 'IN',
            Active__c = true
        );
        insert ctry;
        State__c state = new State__c(
        	name = 'Telangana',
            VAL__c = 'TS',
            Country__c = ctry.Id
        );
        insert state;
        Country__c ctry2 = new Country__c(
        	name = 'Unites States',
            ISO3__c = 'USA',
            ISO2__c = 'US',
            Active__c = true
        );
        insert ctry2;
        State__c state2 = new State__c(
        	name = 'Georgia',
            VAL__c = 'GA',
            Country__c = ctry2.Id
        );
        insert state2;
        
        Account Act= new Account();
        Account ac= TestGenerateData.createAccount();
        ac.MDM_ID__c= 'MDM-Test2';
        update ac;
        Contact con = new Contact();
        con.FirstName = 'test';
        con.LastName = 'test';
        con.AccountId = ac.Id;
        con.Email = 'test@gmail.com';
        insert con;

        List<Lead> leadListToInsert = new List<Lead>();
        Lead objLead = TestGenerateData.createLead('objLead', 'new', 
                                                   'QUEST_LeadTriggerTest@test.com.invalid');
      	
        User u = [select Id, Name from User where Id =: UserInfo.getUserId()];
        Lead objLead2 = TestGenerateData.createLead('objLead2', 'new2', 
                                                   'QUEST_LeadTriggerTest@test.com.invalid2');
        objLead.Zip_Postal_Code__c = '30338';
        objLead.State = 'GA';
        objLead.Country = 'USA';
        objLead.Street__c = '100 Ashford Gables';
        objLead.City__c = 'Dunwoody';
       // objLead.MDM_Account_Id__c= 'MDM-Test2';
        objLead.OwnerId =u.id;
        objLead.Phone ='+11234567890';
        objLead.MDM_Account_Id__c='MDM-Test2';
        leadListToInsert.add(objLead2);
        
        Insert leadListToInsert;
        
    }
    
	@isTest
    public static void testLead(){
        lead l = [SELECT Id,MDM_Account_Id__c FROM Lead limit 1];
		contact c = [select id  from contact limit 1];
        account a = [select id from account limit 1];
        
        test.startTest();
        Account Act= LeadHelper.getAccountByMDMId(l.MDM_Account_Id__c);
        
        LeadHelper.leadConvertResonse resp = LeadHelper.convertLead(l.id, a.id, c.id ,'' , true);
        test.stopTest();
        
    }
    
    @isTest
    public static void testLead_fail() {
        Group g = [select id from group where name = 'Unassigned Queue' limit 1];
        
        lead l = [SELECT Id,MDM_Account_Id__c FROM Lead limit 1];
        l.ownerid = g.id;
        update l;
        
		contact c = [select id  from contact limit 1];
        account a = [select id from account limit 1];
        
        test.startTest();
        Account Act= LeadHelper.getAccountByMDMId(l.MDM_Account_Id__c);
        
        LeadHelper.leadConvertResonse resp = LeadHelper.convertLead(l.id, a.id, c.id ,'' , true);
        test.stopTest();
        
    }
}