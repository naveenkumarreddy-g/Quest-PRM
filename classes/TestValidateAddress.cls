/*********************************************************************************
Name : TestValidateAddress
Created Date : 22nd March 2011
Usages : Class to cover test coverage for global class ValidateAddress.
*********************************************************************************/

@isTest
private class TestValidateAddress {
	
	private static testMethod void testValidateAddress1(){
		
        testGenerateData.createTriggerSwitch('LeadTrigger');
		Country__c testCountry = new Country__c();
        testCountry.name = 'United States';
        testCountry.Active__c = true;
        insert testCountry;
        
        CountryNames__c CN = new CountryNames__c();
        CN.CountryNames__c = 'United States;';
        CN.Name = 'Test';
        CN.ErrorMessage__c = 'Zip/postal code must be NULL';
        insert CN;
        
		Product_Group__c pr = TestGenerateData.createProductGroup('PG 1');
        Product_Interest__c pi = TestGenerateData.createProductInterest('PI 1');
		//Lead testLead = TestGenerateData.createLeadUnassigned(pr.id, pi.id,'Partner','NA');
		Lead testLead = TestGenerateData.createLeadUnassigned(pr.Id,pi.Id,'Commercial','test',testCountry.Id,null,'123','123');
        System.debug(testLead);
		Test.startTest();
	        system.assert(ValidateAddress.validateAddressForLead(testLead.Id,'Quest Sales Rep').contains('Zip/postal code must be NULL'));
	        
	    Test.stopTest();
		
	}
	
	private static testMethod void testValidateAddress2(){
		
        testGenerateData.createTriggerSwitch('LeadTrigger');
		Country__c testCountry = new Country__c();
        testCountry.name = 'United Kingdom';
        testCountry.Active__c = true;
        insert testCountry;
        
        CountryNames__c CN = new CountryNames__c();
        CN.CountryNames__c = 'United Kingdom;';
        CN.Name = 'Test';
        CN.ErrorMessage__c = 'Zip/postal code for United Kingdom must be either in A9 9AA or A99 9AA or A9A 9AA or AA9 9AA or AA99 9AA or AA9A 9AA format.';
        insert CN;
		//Country__c testCountry = testGenerateData.createCountryNonNullBothRegex();
		Product_Group__c pr = TestGenerateData.createProductGroup('PG 1');
        Product_Interest__c pi = TestGenerateData.createProductInterest('PI 1');
		Lead testLead = TestGenerateData.createLeadUnassigned(pr.Id,pi.Id,'Commercial','test',testCountry.Id,null,'123','123');
		Test.startTest();
			System.debug('12345::::'+ValidateAddress.validateAddressForLead(testLead.Id,'Quest Sales Rep'));
	        system.assert(ValidateAddress.validateAddressForLead(testLead.Id,'Quest Sales Rep').contains('Zip/postal code for United Kingdom must be either in A9 9AA or A99 9AA or A9A 9AA or AA9 9AA or AA99 9AA or AA9A 9AA format.'));
	    Test.stopTest();
		
	}
	
	private static testMethod void testValidateAddress3(){
		
        testGenerateData.createTriggerSwitch('LeadTrigger');
		Country__c testCountry = new Country__c();
        testCountry.name = 'Sweden';
        testCountry.Active__c = true;
        insert testCountry;
        
        CountryNames__c CN = new CountryNames__c();
        CN.CountryNames__c = 'Sweden;';
        CN.Name = 'Test';
        CN.ErrorMessage__c = 'Zip/postal code for Sweden must be in 999 99 format.';
        insert CN;
//		Country__c testCountry = testGenerateData.createCountryNonNullSingleRegex();
		List<State__c> testStates = testGenerateData.createStates(testCountry);
		Product_Group__c pr = TestGenerateData.createProductGroup('PG 1');
        Product_Interest__c pi = TestGenerateData.createProductInterest('PI 1');
		Lead testLead = TestGenerateData.createLeadUnassigned(pr.Id,pi.Id,'Commercial','test',testCountry.Id,testStates[0].Id,'123','123');
		Test.startTest();
			System.debug('12345::::'+ValidateAddress.validateAddressForLead(testLead.Id,'Quest Sales Rep'));
			system.assert(ValidateAddress.validateAddressForLead(testLead.Id,'Quest Sales Rep').contains('Zip/postal code for Sweden must be in 999 99 format.'));
	    Test.stopTest();
		
	}
	
	private static testMethod void testValidateAddress4(){
		
        testGenerateData.createTriggerSwitch('LeadTrigger');
		Country__c testCountry = testGenerateData.createCountryNonNullBothRegex();
		Product_Group__c pr = TestGenerateData.createProductGroup('PG 1');
        Product_Interest__c pi = TestGenerateData.createProductInterest('PI 1');
		Lead testLead = TestGenerateData.createLeadUnassigned(pr.Id,pi.Id,'Commercial','test',testCountry.Id,null,null,'123');
		Test.startTest();
			System.debug('12345::::'+ValidateAddress.validateAddressForLead(testLead.Id,'Quest Sales Rep'));
			//system.assert(ValidateAddress.validateAddressForLead(testLead.Id,'Quest Sales Rep').contains('Zip/postal code for United Kingdom must be either in A9 9AA or A99 9AA or A9A 9AA or AA9 9AA or AA99 9AA or AA9A 9AA format.'));
	    Test.stopTest();
		
	}
	
	private static testMethod void testValidateAddress5(){
		
        testGenerateData.createTriggerSwitch('LeadTrigger');
		Country__c testCountry = testGenerateData.createCountryNull();
		Product_Group__c pr = TestGenerateData.createProductGroup('PG 1');
        Product_Interest__c pi = TestGenerateData.createProductInterest('PI 1');
		Lead testLead = TestGenerateData.createLeadUnassigned(pr.Id,pi.Id,'Commercial','test',testCountry.Id,null,null,'123');
		Test.startTest();
		System.debug('12345::::'+ValidateAddress.validateAddressForLead(testLead.Id,'Quest Sales Rep'));
		//system.assert(ValidateAddress.validateAddressForLead(testLead.Id,'Quest Sales Rep').contains('SUCCESS'));
	        ValidateAddress.validateAddressForLead(testLead.Id,'Quest Sales Rep');
	    Test.stopTest();
		
	}
	
	private static testMethod void testValidateAddress6(){
		Id LeadId = '000000000000000AAA';

		Test.startTest();
		System.debug('12345::::'+ValidateAddress.validateAddressForLead(LeadId,'Quest Sales Rep'));
	        ValidateAddress.validateAddressForLead(LeadId,'Quest Sales Rep');
	    Test.stopTest();
		
	}
private static testMethod void testValidateAddressG1(){
		
        testGenerateData.createTriggerSwitch('LeadTrigger');
		Country__c testCountry = testGenerateData.createCountryNull();
		Product_Group__c pr = TestGenerateData.createProductGroup('PG 1');
        Product_Interest__c pi = TestGenerateData.createProductInterest('PI 1');
		Lead testLead = TestGenerateData.createLeadUnassigned(pr.Id,pi.Id,'Commercial','test',testCountry.Id,null,null,'123');
		Test.startTest();
    	ValidateAddress.ValidateAddressForLeadRequest tst = new ValidateAddress.ValidateAddressForLeadRequest();
    	tst.leadId=testLead.Id;
    	tst.profileName='Quest Sales Rep';
    	List<ValidateAddress.ValidateAddressForLeadRequest> tstList = new list<ValidateAddress.ValidateAddressForLeadRequest>();
    	tstList.add(tst);
    	List<ValidateAddress.ValidateAddressForLeadResponse> resp = new list<ValidateAddress.ValidateAddressForLeadResponse>();
    	resp = ValidateAddress.validateAddressForLead(tstList);
		System.debug('12345::::'+ValidateAddress.validateAddressForLead(testLead.Id,'Quest Sales Rep'));
		//system.assert(ValidateAddress.validateAddressForLead(testLead.Id,'Quest Sales Rep').contains('SUCCESS'));
	    //    ValidateAddress.validateAddressForLead(testLead.Id,'Quest Sales Rep');
	    Test.stopTest();
	}	
}