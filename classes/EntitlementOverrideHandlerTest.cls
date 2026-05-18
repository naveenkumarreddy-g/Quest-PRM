@isTest
public with sharing class EntitlementOverrideHandlerTest {

	@TestSetup
	static void setupData(){

		List<Support_Product__c> supportProducts = SCP_TestDataFactory.createSupportProducts();

		Country__c c1 = new Country__c(Name='United States',Active__c=true);
        insert c1;
        
        Account a =new Account(Name='QUEST SOFTWARE INC',City__c='Plano',Phone='235-345-4564',Zip_Postal_Code__c='75043',Siebel_Row_Id__c='1-AX4BC4',Country__c=c1.id);
        a.Site = 'ALISO VIEJO';
		insert a;

		SCP_TestDataFactory.getContacts(a.Id, 'Test', 'Contact', 'caseHandlerTest.requestor@email.trash', '800111222', 1, true);
		

		Entitlement ent = new Entitlement();
		ent.Name = 'SE-TEST-ENT';
		ent.recordTypeId = EntitlementCheckService.getRecordTypeId();
		ent.AccountId = a.Id;
		ent.Support_Level2__c = 'Standard';
		ent.Is_Internal__c = true;
		ent.StartDate = Date.today();
		ent.EndDate = Date.today().addDays(365 * 1000);
		//ent.BusinessHoursId = EntitlementService.getBusinessHoursByName(SE_INTERNAL_NAME);
		//ent.SlaProcessId = EntitlementService.getSLAProcessId();
		insert ent;

	}


	@isTest
	public static void ApplyOverride_Test() {

		Entitlement ent = [SELECT Id FROM Entitlement WHERE Name='SE-TEST-ENT' LIMIT 1];

		test.startTest();

		// Create override
		Entitlement_Override__c oe = new Entitlement_Override__c();
		oe.Support_Level__c = 'Business Critical';
		oe.Entitlement__c = ent.Id;
		oe.Status__c = 'Applied';

		insert oe;


		Entitlement_Override__c oeu = [SELECT Id, Status__c FROM Entitlement_Override__c WHERE Id = :oe.Id LIMIT 1];
		oeu.Status__c = 'Expired';

		update oeu;

		test.stopTest();

	}
}