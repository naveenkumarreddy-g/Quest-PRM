@isTest
private class TestOpportunityPartnerTrg {

    static testMethod void TestOpportunitPartnerTrgMethod () {
        
        Trigger_Switch__c skipTriggerProcessing = new Trigger_Switch__c(
            Name = 'OpptyPartner',
            Trigger_Function__c = true // Set the custom setting to true for the test
        );
        insert skipTriggerProcessing;
        
    	Account acc = TestGenerateData.createAccount();
    	//Account part1 = TestGenerateData.createPartnerAccount();
    	//Account part2 = TestGenerateData.createPartnerAccount();
    	//Account part3 = TestGenerateData.createPartnerAccount();
    	
		RecordType rTypePartner = [Select id, Name from RecordType Where Name='Partner Account Record Type'];
        List<Country__c> testCountryList = TestGenerateData.createCountries();
		List<State__c> testStateList = TestGenerateData.createStates(testCountryList[0]);
		Account part1 = new Account();
        part1.Name = 'Test Account';
        part1.Phone = '5555555555';
        part1.CurrencyIsoCode = 'USD';
        part1.Street__c = '6000 Broken Sound';
        part1.State__c = testStateList[0].Id;
        part1.City__c = 'Your Mother';
        part1.Country__c = testCountryList[0].Id;
        part1.Zip_Postal_Code__c = '33487';
        part1.RecordTypeId = rTypePartner.Id;

        insert part1;
    	Opportunity opp = TestGenerateData.createOpportunity(acc.Id);
    	
    	List<Opportunity_Partners__c> oppPartners = new List<Opportunity_Partners__c>();

    	
    	//	Non-Primary, Distributor, Insert
    	Opportunity_Partners__c oppPartner1 = new Opportunity_Partners__c();
    	oppPartner1.Opportunity__c = opp.Id;
    	oppPartner1.Partners__c = part1.Id;
    	oppPartner1.Partner_Role__c = 'Distributor';
    	oppPartner1.Primary__c = false;
    	oppPartners.add(oppPartner1);

    	//	Primary, Distributor, Insert
    /*	Opportunity_Partners__c oppPartner2 = new Opportunity_Partners__c();
    	oppPartner2.Opportunity__c = opp.Id;
    	oppPartner2.Partners__c = part2.Id;
    	oppPartner2.Partner_Role__c = 'Distributor';
    	oppPartner2.Primary__c = true;
    	oppPartners.add(oppPartner2); */
	
    	Database.insert(oppPartners);
  }
    


}