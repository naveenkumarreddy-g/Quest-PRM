@isTest
public with sharing class TestAccountLookupController {

	static testMethod void testAccountLookupController() {
		
		Test.startTest();
				
		ApexPages.currentPage().getParameters().put('test','test');
		
		Account a = TestGenerateData.createAccount();
		a.partner__c = true;
		a.Sales_Channel__c = 'test';
		update a;
		
		AccountLookUpController alc = new AccountLookUpController();
		alc.chooseAccount();
		
		Test.stopTest();
	}
}