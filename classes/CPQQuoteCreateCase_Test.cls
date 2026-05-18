@isTest
public class CPQQuoteCreateCase_Test {
		
	@testSetup static void setup() {
     	
		List<Trigger_Switch__c> triggerSwitch = new List<Trigger_Switch__c>{
			new Trigger_Switch__c(Name='OpportunityHandlerLineItem', Trigger_Function__c=false),
			new Trigger_Switch__c (Name = 'OpportunityHandler ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'TaskBeforeSwitch ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'TaskAfterSwitch ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Activity_Territory_Assignment ', Trigger_Function__c = false),
            new Trigger_Switch__c(Name = 'Product Sales Credit', Trigger_Function__c = false),
            new Trigger_Switch__c(Name = 'LeadTrigger', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'OpptyPartner ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Contact_Role_Validation ', Trigger_Function__c = false)
		};
        insert triggerSwitch;

        Country__c country = new Country__c(Name = 'United States', Active__c = true);
		insert country;

        State__c state = new State__c(Name = 'California', Val__c = 'CA', Country__c = country.id);
        insert state;

        Pricebook2 pricebook = new Pricebook2(Name = 'Pricebook', isActive = true);
		insert pricebook;

        Account acc = new Account(Name = 'Test', City__c = 'Aliso Viejo', Phone = '235-345-4564', Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-AX4BC4', Country__c = country.Id);
        insert acc;

        Contact con = new Contact();
        con.FirstName = 'test';
        con.LastName = 'test';
        con.AccountId = acc.Id;
        insert con;

        
		Opportunity opp = new Opportunity(Name = 'Test', StageName = '01 - Prospecting', CloseDate = System.today(), ForecastCategoryName = 'Pipeline', AccountId = acc.id);
		OpportunityTriggerHandler.skipTriggerProcessing = false;

		insert opp;

		SBQQ__Quote__c q = new SBQQ__Quote__c (
            Quote_Name__c = 'TestQuote123Test',
            Siebel_Row_Id__c='QuoteCase',
            Quote_Number__c = 'TestQuote123Test',
            Revision__c= 1, 
            SBQQ__Primary__c = true,
            SBQQ__Account__c = acc.Id,
            SBQQ__Opportunity2__c= opp.Id,
            Bill_To_Account__c=acc.id,
            Ship_To_Account__c=acc.id,
            Active__c=true,
            Status_Siebel__c='draft',
            ApprovalStatus__c='Approved',
            Estimated_Tax__c=null,
            Oracle_VAT_Status__c='',
            Ship_To_Tax_Area_Id__c='',
            Bill_To_Oracle_Customer__c='',
            VAT_Registration_Number__c='',
            Doc_Cloud_Upload_Status__c=false,
            SBQQ__StartDate__c=Date.today(),
            SBQQ__PrimaryContact__c = con.id,
            SBQQ__Status__c = 'Draft',
            Bill_To_Contact__c = con.id,
            Ship_To_Contact__c = con.id,
            End_User_Account__c = acc.id,
            End_User_Contact__c = con.id
        );
        insert q;
    }


    static testMethod void testQuoteCreateCase() {

    	// load quote id
    	SBQQ__Quote__c q = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c='QuoteCase' LIMIT 1];
    	System.assertNotEquals(NULL, q.Id, 'Quote could not be found');

    	Test.startTest();
    	Test.setCurrentPageReference(new PageReference('Page.CPQQuoteCreateCase'));
    	ApexPages.StandardController sc = new ApexPages.StandardController(q);
    	CPQQuoteCreateCaseController controller = new CPQQuoteCreateCaseController(sc);

    	System.assert(controller.caseOptions.size() > 0);
    	System.assertEquals(true, controller.show);
    	
		controller.go();    	

    	Test.stopTest();
    }


    static testMethod void testQuoteCreateCaseNotQuoteOwner() {

    	Profile pf = [Select id from Profile where  name = 'Quest Sales Rep' LIMIT 1];
        
        user u = new User();
        u.firstName = 'Super';
        u.LastName = 'Mario';
        u.Alias = 'smari';
        u.Email = 'super.mario@quest.com';
        u.UserName='super.mario@quest.com' ;
        u.ProfileId = pf.id;
        u.CommunityNickname = u.firstname+'_'+u.lastName;
        u.EmailEncodingKey ='ISO-8859-1';
        u.LanguageLocaleKey = 'en_US';
        u.TimeZoneSidKey = 'America/New_York';
        u.LocaleSidKey = 'en_US';
        u.Siebel_UserName__c = 'tester';
        
        



    	// load quote id
    	SBQQ__Quote__c q = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c='QuoteCase' LIMIT 1];
    	System.assertNotEquals(NULL, q.Id, 'Quote could not be found');

    	Test.startTest();

    	System.runAs(u) {
	    	Test.setCurrentPageReference(new PageReference('Page.CPQQuoteCreateCase'));
	    	ApexPages.StandardController sc = new ApexPages.StandardController(q);
	    	CPQQuoteCreateCaseController controller = new CPQQuoteCreateCaseController(sc);

	    	System.assertEquals(false, controller.show);
    	}

    	Test.stopTest();
    }


    static testMethod void selectOptions() {

        SBQQ__Quote__c q = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c='QuoteCase' LIMIT 1];
        System.assertNotEquals(NULL, q.Id, 'Quote could not be found');

        Test.startTest();

        Test.setCurrentPageReference(new PageReference('Page.CPQQuoteCreateCase'));
        ApexPages.StandardController sc = new ApexPages.StandardController(q);
        CPQQuoteCreateCaseController controller = new CPQQuoteCreateCaseController(sc);

        controller.caseOptions = new List<SelectOption>{new SelectOption('111', 'Test')};
        List<SelectOption> options = controller.caseOptions;
        System.assertEquals('111', options[0].getValue());
        System.assertEquals('Test', options[0].getLabel());

        Test.stopTest();
    }

}