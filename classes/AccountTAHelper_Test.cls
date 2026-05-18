@istest(SeeAllData=false)
Public class AccountTAHelper_Test {

	@testSetup
	static void setupData() {
		TestGenerateData.createTriggerSwitch('Account Hierarchy - Account', true);
		TestGenerateData.createTriggerSwitch('Account_Territory_Assignment', true);
		
		Country__c usa = new Country__C(name = 'United States', active__c = true);
		insert usa;
		State__c ok = new State__C(name = 'Oklahoma', country__c = usa.id);
		insert ok;
		
		Account a = new account();
		a.name = 'My Test Account';
		a.type = 'Commercial';
		a.billingcountry = usa.name;
		a.billingstate = ok.name;
		a.BillingPostalCode = '73064';
		a.BillingCity = 'Mustang';
		a.billingstreet = '123 main street';
		insert a;
			
		Contact c = TestGenerateData.createContact(a.id, 'My', 'Contact', 'mycontact@blahblahblah.com');
		
		//AccountTAHelper.createPrimaryLocation(new List<Id>{ a.id}, true);
	}
	
	static testMethod void testTerritoryAssignment() {
        
		List<account> toIns = new list<account>();
		for (integer i = 0; i<5; i++) {
			toIns.add(new account(name = 'account #' + i, billingState = 'Oklahoma', billingcountry = 'United States'));
		}
		insert toins;
        
        test.starttest();
        
		for (account a : toins) {
			a.BillingPostalCode = '73034';
		}
		update toIns;
        
        test.stoptest();
	}

	static testMethod void testAccountAddress() {
		
	 Account  newAccount = new Account();
	 newAccount.Name = 'Test Account'; 
	 insert newAccount;

	 System.assertEquals(newAccount.IsOpenAddressPopup__c,false);
	
	 Test.setCurrentPageReference(new PageReference('Page.AccountAddressEdit'));
	 ApexPages.currentpage().getParameters().put('id',newAccount.id);
	
	 ApexPages.StandardController sc = new ApexPages.StandardController(newAccount); 
	 AccountAddressEditController extensionController = new AccountAddressEditController(sc);        
	
	 Country__c country = new Country__c();
	 country.Country_Code__c = '101';
	 country.Name = 'UK';
	 insert country;
	 
	 State__c state = new State__c();
	 state.Country__c = country.Id;
	 state.Name = 'London';
	 state.VAL__c = 'London';
	 
	 insert state;
	 
	 for(Country__c country1 : [Select Name from Country__c where id=:country.id and active__c = true]){
	   extensionController.selectedBillingCountry = country1.Name;
	   extensionController.selectedShippingCountry = country1.Name;
	 }
	 
	 extensionController.getCountries();
	 extensionController.getBillingStates();
	 extensionController.getShippingStates();
	
	 extensionController.selectedBillingState = 'London';
	 extensionController.accList.BillingCity = 'TestCity';
	 extensionController.accList.BillingPostalCode = '124578';
	 extensionController.accList.BillingStreet = 'TestStreet';
	
	 extensionController.copyAddress();
	 
	 System.assertEquals(extensionController.selectedBillingState, extensionController.selectedShippingState);
	 System.assertEquals(extensionController.selectedBillingCountry, extensionController.selectedShippingCountry );
	 extensionController.saveAccAddress();
	 List<Account> listAccount = new List<Account>([SELECT Name,BillingStreet,BillingCity,BillingCountry,BillingState,BillingPostalCode,ShippingStreet,ShippingCity,ShippingCountry,ShippingState,ShippingPostalCode FROM Account WHERE Id = : newAccount.Id]);
	 
	 //System.assertEquals(listAccount.get(0).BillingCountry, extensionController.selectedBillingCountry);
	 //System.assertEquals(listAccount.get(0).BillingState, extensionController.selectedBillingState);
	 //System.assertEquals(listAccount.get(0).BillingCountry, listAccount.get(0).ShippingCountry);
	 
	 extensionController.selectRelatedStates();
	 //extensionController.saveAndNewAccount();
   }  
	

	static testMethod void testAccountTAHelper() {
	 
		Account testAcc = TestGenerateData.createAccount();
		Contact testContact = TestGenerateData.createContact(testAcc.Id);
		
		//LDW trying to cover the assign territory logic so that my Q2C deployment will pass - but rowCause "territoryManual" is obsolete.  This wasn't my original code.
		User u = [select id from user where profile.name = 'Quest Sales Rep' and isactive = true limit 1];
		AccountShare acShare = new accountShare(AccountId=testAcc.id,AccountAccessLevel='Edit',OpportunityAccessLevel='Edit',CaseAccessLevel = 'Edit', RowCause='Manual',UserOrGroupId=u.id);	
		insert acShare;
		
		List<account> lstacc = new List<account>();
		lstacc.add(testacc);
		
		AccountTAHelper.getInstance(testAcc.Id);
		
		ApexPages.Standardcontroller sc = new ApexPages.Standardcontroller(testacc);
		ApexPages.currentPage().getParameters().put('Id',testacc.id);
		
		Country__c Country = new Country__c(Name = 'Test Country', Active__c = True);
		insert Country;
		State__c State = new State__c(Name = 'Test State', country__c = country.id);
		insert State;
		Postal_code__c pc = new postal_code__c(Country__c = country.id, State_Province__c = state.id, location_name__c = country.id + '_08812', name = '08812');
		insert pc;
		
		RecordType rTypePartner = [Select id, Name from RecordType Where Name='Partner Account Record Type'];
		Account ac = new Account();
		ac.Name = 'Test Account';
		ac.Phone = '5555555555';
		ac.CurrencyIsoCode = 'USD';
		ac.Street__c = '6000 Broken Sound';
		// ac.State__c = stateobj.Id;
		ac.State_Text__c = 'Test State';
		ac.City__c = 'Dunkin';
		//  ac.Country__c = countryobj.Id;
		ac.Country_Text__c = 'Test Country';
		ac.Zip_Postal_Code__c = '08812';
		ac.RecordTypeId = rTypePartner.Id;
		insert ac; 
		
		ac.Billingstreet='234 main st';
		ac.BillingCity='TestCity';
		ac.BillingState='Texas';
		ac.BillingCountry='United States';
		ac.Address_Update_Flag__c=false;
		
		update ac;
		 
		System.assertEquals(ac.state_text__c,state.Name);
		System.assertEquals(ac.Country_text__c,Country.Name);
		
	}
	
	static testmethod void test_otherPeoplesStuff()
	{

		Account a = [select id, name, billingstreet, billingcity, billingstate, billingcountry, billingpostalcode, (select id, location_name__c from locations__r) from account where name = 'My Test Account' limit 1];
		a.name = 'Changing the name';
		a.Zip_Postal_Code__c = '92370';
		update a;
		
	}
	
	static testmethod void test_duplicateLocation_differentAccount()
	{

		Account a = [select id, name, phone, billingstreet, billingcity, billingstate, billingcountry, billingpostalcode, (select id, location_name__c from locations__r) from account where name = 'My Test Account' limit 1];
		
		system.debug('*** ldw test q2cp2, setup account id is ' + a.id + ', locations are ' + a.locations__r);
		system.assert(a.locations__r != null && a.locations__r.size() == 1, 'Account should have one default location via setup routine on account insert');
		
		test.startTest();
		
		Account a2 = new account();
		a2.name = a.name;
		a2.phone = a.phone;
		a2.billingstreet = a.billingstreet;
		a2.billingcity = a.billingcity;
		a2.billingstate = a.billingstate;
		a2.billingcountry = a.billingcountry;
		a2.billingpostalcode = a.billingpostalcode;
		insert a2;
		
		//AccountTAHelper.createPrimaryLocation(new List<Id>{ a2.id}, true);
		
		test.stopTest();
		
		Account acc1 = [select id, name, primary_end_user_location__c, (select id, location_name__c, name from locations__r) from account where id = :a.id];
		Account acc2 = [select id, name, primary_end_user_location__c, (select id, location_name__c, name from locations__r) from account where id = :a2.id];

		system.assert(acc1.locations__r != null && acc1.locations__r.size() == 1, 'Account 1 should have 1 location');
		system.assert(acc2.locations__r != null && acc2.locations__r.size() == 1, 'Account 2 should have 1 location');
		
		system.assert(acc1.primary_end_user_location__c == acc1.locations__r[0].id, 'Primary EU Location should be locA');
		system.assert(acc2.primary_end_user_location__c == acc2.locations__r[0].id, 'Primary EU Location should be locB');
	}

	static testmethod void test_duplicateLocation_sameAccount()
	{
		Account a = [select id, name, country__c, state__c, billingstreet, billingcity, billingstate, billingcountry, billingpostalcode, (select id, location_name__c from locations__r) from account where name = 'My Test Account' limit 1];
		
		system.debug('*** ldw test q2cp2, setup account id is ' + a.id + ', locations are ' + a.locations__r);
		system.assert(a.locations__r != null && a.locations__r.size() == 1, 'Account should have one default location via setup routine on account insert');
		
		Location__c l = new location__c();
		l.account__c = a.id;
		l.Location_Name__c = 'My Test Account2';
		l.City__c = a.billingcity;
		l.Country__c = a.Country__c;
		l.State_Province__c = a.State__c;
		l.Street__c = a.billingstreet;
		l.Zip_Postal_Code__c = a.BillingPostalCode;
		insert l;

		test.startTest();

		a = [select id, name, country__c, state__c, billingstreet, billingcity, billingstate, billingcountry, billingpostalcode, (select id, location_name__c from locations__r) from account where name = 'My Test Account' limit 1];
		
		system.debug('*** ldw test q2cp2, setup account id is ' + a.id + ', locations are ' + a.locations__r);
		system.assert(a.locations__r != null && a.locations__r.size() == 2, 'Account should have two locations');
		
		//a.name = 'My Test Account2';
		//update a;
		
		test.stopTest();
		
	}

	static testmethod void test_differentLocation()
	{
		Account a = [select id, name, billingstreet, billingcity, billingstate, billingcountry, billingpostalcode, (select id, location_name__c from locations__r) from account where name = 'My Test Account' limit 1];
		
		system.debug('*** ldw test q2cp2, setup account id is ' + a.id + ', locations are ' + a.locations__r);
		
		test.startTest();
		
		Account a2 = new account();
		a2.name = 'My Other Test Account';
		a2.phone = '5555551212';
		a2.billingstreet = '117 Riverview A';
		a2.billingcity = 'Great Falls';
		a2.billingstate = a.billingstate;
		a2.billingcountry = a.billingcountry;
		a2.billingpostalcode = '59404';
		insert a2;

		
		AccountTAHelper.createPrimaryLocation(new List<Id>{ a2.id}, true);
		
		test.stopTest();
		
		Location__c locA = [select id from location__c where account__c = :a.id limit 1];
		Location__c locB = [select id from location__c where account__c = :a2.id limit 1];
		
		for (Account acc : [select id, name, primary_bill_to_location__c, primary_ship_to_location__c from account where id = :a.id or id = :a2.id])
		{
			if (acc.id == a.id)
			{
				system.assert(acc.primary_bill_to_location__c == locA.id, 'Primary BT Location for account A should be locA');
				system.assert(acc.primary_ship_to_location__c == locA.id, 'Primary ST Location for account A should be locA');
			}
			else
			{
				system.assert(acc.primary_bill_to_location__c == locB.id, 'Primary BT Location for account B should be locB');
				system.assert(acc.primary_ship_to_location__c == locB.id, 'Primary ST Location for account B should be locB');
			}
		}
	}    
	
	static testmethod void test_financialFields()
	{
		Account a = [select id, name, credit_profile__c, po_required__c, billingstreet, billingcity, billingstate, billingcountry, billingpostalcode, (select id, location_name__c from locations__r) from account where name = 'My Test Account' limit 1];
		
		test.startTest();
		
		a.Credit_Profile__c = 'Region specific';
		a.PO_Required__c = true;
		update a;
		
		Account a2 = new account();
		a2.name = 'My Other Test Account';
		a2.phone = '5555551212';
		a2.billingstreet = '117 Riverview A';
		a2.billingcity = 'Great Falls';
		a2.billingstate = a.billingstate;
		a2.billingcountry = a.billingcountry;
		a2.billingpostalcode = '59404';
		a2.Credit_Profile__c = 'Credit holds';
		a2.PO_Required__c = false;
		insert a2;
		
		a2.ParentId = a.id;
		update a2;
		
		test.stopTest();
		

		a2 = [select id, credit_profile__c, po_required__c from account where id = :a2.id];
		system.assert(a2.Credit_Profile__c == a.credit_profile__c && a2.PO_Required__c == a.PO_Required__c, 'child should have inherited the parent values');        
	}    
 
	static testmethod void test_delete()
	{
		Account a = [select id, name, credit_profile__c, po_required__c, billingstreet, billingcity, billingstate, billingcountry, billingpostalcode, (select id, location_name__c from locations__r) from account where name = 'My Test Account' limit 1];
				
		test.startTest();
		
		Location__c l = [select id from location__c where account__c = :a.id limit 1];
		delete l;
		delete a;
		
		test.stopTest();
	}    

	
	static testmethod void test_edicountrycode()
	{
		TestGenerateData.createTriggerSwitch('Account Hierarchy - Account', true);
		
		Country__c usa = new Country__C(name = 'United States', Country_Code__c = 'US', active__c = true);
		insert usa;
		State__c ok = new State__C(name = 'Texas', val__c = 'TX', country__c = usa.id);
		insert ok;
		
		RecordType rTypePartner = [Select id, Name from RecordType Where Name='Default Account Record Type'];
		
		system.debug('*** ldw test_editcountrycode');
		
		Account ac = new Account();
		ac.Name = 'Testing Country Code';
		ac.Phone = '5555555555';
		ac.CurrencyIsoCode = 'USD';
		ac.RecordTypeId = rTypePartner.Id;
		ac.Billingstreet='234 main st';
		ac.BillingCity='TestCity';
		ac.BillingState='TX';
		ac.BillingCountry='US';
		ac.Address_Update_Flag__c=false;
		
		test.startTest();
		insert ac;
		test.stopTest();
		
		ac = [select id, country__r.name, state__r.name from account where id = :ac.id limit 1];
		system.debug('*** ldw state ' + ac.state__r.name);
		system.debug('*** ldw country ' + ac.country__r.name);
		system.assert(ac.state__r.name == 'Texas' && ac.country__r.name == 'United States', 'Should have converted codes to names');
	}

	static testmethod void test_primaryEULocationChange()
	{
		Account a = [select id, primary_end_user_location__c, name, country__c, state__c, billingstreet, billingcity, billingstate, billingcountry, billingpostalcode, (select id, location_name__c from locations__r) from account where name = 'My Test Account' limit 1];
		
		system.debug('*** ldw test q2cp2, setup account id is ' + a.id + ', locations are ' + a.locations__r);
		system.assert(a.locations__r != null && a.locations__r.size() == 1, 'Account should have one default location via setup routine on account insert');
		
		Location__c l = new location__c();
		l.account__c = a.id;
		l.Location_Name__c = 'My Test Account2';
		l.City__c = 'City2';
		l.Country__c = a.Country__c;
		l.State_Province__c = a.State__c;
		l.Street__c = 'Street2';
		l.Zip_Postal_Code__c = '12345';
		insert l;

		test.startTest();

		try {
		a.Primary_End_User_Location__c = l.id;
		update a;
		} catch (Exception ex)
		{
			
		}
		
		test.stopTest();
		
		a = [select id, name, country__c, state__c, billingstreet, billingcity, billingstate, billingcountry, billingpostalcode, (select id, location_name__c from locations__r) from account where name = 'My Test Account' limit 1];
		
		system.debug('*** ldw test q2cp2, setup account id is ' + a.id + ', locations are ' + a.locations__r);
		//system.assert(a.billingstreet == 'Street2', 'Primary EU Location change should have updated billing address');
		
	}
	
	static testmethod void test_translate_country()
	{
		TestGenerateData.createTriggerSwitch('Account Hierarchy - Account', true);
		
		Country__c usa = new Country__C(name = 'United States', Country_Code__c = 'US', active__c = true);
		insert usa;
		State__c ok = new State__C(name = 'Texas', val__c = 'TX', country__c = usa.id);
		insert ok;
		
		RecordType rTypePartner = [Select id, Name from RecordType Where Name='Default Account Record Type'];
		Datadotcom_CountryName__c tx = new Datadotcom_CountryName__c(name = 'blahblahblah', sfdc_country_name__c = 'United States');
		insert tx;
		
		system.debug('*** ldw test_editcountrycode');
		
		Account ac = new Account();
		ac.Name = 'Testing Country Code';
		ac.Phone = '5555555555';
		ac.CurrencyIsoCode = 'USD';
		ac.RecordTypeId = rTypePartner.Id;
		ac.Billingstreet='234 main st';
		ac.BillingCity='TestCity';
		ac.BillingState='TX';
		ac.BillingCountry='BlahBlahBlah';
		ac.Address_Update_Flag__c=false;
		
		test.startTest();
		insert ac;
		test.stopTest();
		
		ac = [select id, country__r.name, state__r.name from account where id = :ac.id limit 1];
		system.debug('*** ldw state ' + ac.state__r.name);
		system.debug('*** ldw country ' + ac.country__r.name);
		system.assert(ac.state__r.name == 'Texas' && ac.country__r.name == 'United States', 'Should have converted codes to names');
	}   
	
	static testmethod void test_translate_stateTocountry()
	{
		TestGenerateData.createTriggerSwitch('Account Hierarchy - Account', true);
		
		Country__c usa = new Country__C(name = 'United States', Country_Code__c = 'US', active__c = true);
		insert usa;
		State__c ok = new State__C(name = 'Texas', val__c = 'TX', country__c = usa.id);
		insert ok;
		Country__c pr = new Country__C(name = 'Puerto Rico', Country_Code__c = 'PR', active__c = true);
		insert pr;
		
		RecordType rTypePartner = [Select id, Name from RecordType Where Name='Default Account Record Type'];
		Datadotcom_CountryName__c tx = new Datadotcom_CountryName__c(name = 'pr', sfdc_country_name__c = 'Puerto Rico');
		insert tx;
		
		system.debug('*** ldw test_editcountrycode');
		
		Account ac = new Account();
		ac.Name = 'Testing Country Code';
		ac.Phone = '5555555555';
		ac.CurrencyIsoCode = 'USD';
		ac.RecordTypeId = rTypePartner.Id;
		ac.Billingstreet='234 main st';
		ac.BillingCity='TestCity';
		ac.BillingState='PR';
		ac.BillingCountry='US';
		ac.Address_Update_Flag__c=false;
		
		test.startTest();
		insert ac;
		test.stopTest();
		
		ac = [select id, country__r.name, state__r.name from account where id = :ac.id limit 1];
		system.debug('*** ldw state ' + ac.state__r.name);
		system.debug('*** ldw country ' + ac.country__r.name);
		system.assert(ac.state__r.name == null && ac.country__r.name == 'Puerto Rico', 'Should have converted codes to names');
	}    
	
	static testmethod void test_translate_cityTocountry()
	{
		TestGenerateData.createTriggerSwitch('Account Hierarchy - Account', true);
		
		Country__c usa = new Country__C(name = 'Jersey', Country_Code__c = 'JY', active__c = true);
		insert usa;
		
		RecordType rTypePartner = [Select id, Name from RecordType Where Name='Default Account Record Type'];
		Datadotcom_CountryName__c tx = new Datadotcom_CountryName__c(name = 'jersey', sfdc_country_name__c = 'Jersey');
		insert tx;
		
		system.debug('*** ldw test_editcountrycode');
		
		Account ac = new Account();
		ac.Name = 'Testing Country Code';
		ac.Phone = '5555555555';
		ac.CurrencyIsoCode = 'USD';
		ac.RecordTypeId = rTypePartner.Id;
		ac.Billingstreet='234 main st';
		ac.BillingCity='Jersey';
		ac.BillingState='CHANNEL ISLANDS';
		ac.BillingCountry='United Kingdom';
		ac.Address_Update_Flag__c=false;
		
		test.startTest();
		insert ac;
		test.stopTest();
		
		ac = [select id, country__r.name, state__r.name from account where id = :ac.id limit 1];
		system.debug('*** ldw state ' + ac.state__r.name);
		system.debug('*** ldw country ' + ac.country__r.name);
		system.assert(ac.state__r.name == null && ac.country__r.name == 'Jersey', 'Should have converted codes to names');
	}    
 
	static testmethod void test_translate_stateToState()
	{
		TestGenerateData.createTriggerSwitch('Account Hierarchy - Account', true);
		
		Country__c usa = new Country__C(name = 'United States', Country_Code__c = 'US', active__c = true);
		insert usa;
		State__c ok = new State__C(name = 'Texas', val__c = 'TX', country__c = usa.id);
		insert ok;
		
		RecordType rTypePartner = [Select id, Name from RecordType Where Name='Default Account Record Type'];
		Datadotcom_StateName__c tx = new Datadotcom_StateName__c(name = 'nottexas', sfdc_state_name__c = 'TX');
		insert tx;
		
		system.debug('*** ldw test_editcountrycode');
		
		Account ac = new Account();
		ac.Name = 'Testing Country Code';
		ac.Phone = '5555555555';
		ac.CurrencyIsoCode = 'USD';
		ac.RecordTypeId = rTypePartner.Id;
		ac.Billingstreet='234 main st';
		ac.BillingCity='TestCity';
		ac.BillingState='NotTexas';
		ac.BillingCountry='US';
		ac.Address_Update_Flag__c=false;
		
		test.startTest();
		insert ac;
		test.stopTest();
		
		ac = [select id, country__r.name, state__r.name from account where id = :ac.id limit 1];
		system.debug('*** ldw state ' + ac.state__r.name);
		system.debug('*** ldw country ' + ac.country__r.name);
		system.assert(ac.state__r.name == 'Texas' && ac.country__r.name == 'United States', 'Should have converted codes to names');
	}    
	
	static testmethod void testPostalCodePrefix()
	{
		test.startTest();

		system.assert(AccountTAHelper.getPostalCodePrefix('', '12345') == '', 'should return null without error');
		system.assert(AccountTAHelper.getPostalCodePrefix('France', '12345') == '12', 'should be 2 digit');
		system.assert(AccountTAHelper.getPostalCodePrefix('Germany', '12345') == '12', 'should be 2 digit');
		system.assert(AccountTAHelper.getPostalCodePrefix('Sweden', '12345') == '123', 'should be 3 digit');
		system.assert(AccountTAHelper.getPostalCodePrefix('United Kingdom', 'EC123') == 'EC1', 'should be 3 digit');
		system.assert(AccountTAHelper.getPostalCodePrefix('United Kingdom', 'WC123') == 'WC1', 'should be 3 digit');
		system.assert(AccountTAHelper.getPostalCodePrefix('United Kingdom', 'ABCDE') == 'AB', 'should be 2 digit');
		system.assert(AccountTAHelper.getPostalCodePrefix('Brazil', '12345') == '123', 'should be 3 digit');
		system.assert(AccountTAHelper.getPostalCodePrefix('Belgium', '12345') == '12', 'should be 2 digit');
		system.assert(AccountTAHelper.getPostalCodePrefix('Italy', '12345') == '12', 'should be 2 digit');
		system.assert(AccountTAHelper.getPostalCodePrefix('United States', '12345') == '', 'should return null without error');
		
		AccountTAHelper.anAddress addr = new AccountTAHelper.anAddress('United States', 'Oklahoma', 'Edmond', '73034-1234');
		AccountTAHelper.translateAddressFields(addr);
		system.assert(addr.postalCode == '73034', 'US zip should have truncated to 5 digits');
		
		test.stopTest();
	}
    
    static testmethod void verifyAddressFieldCopy()
    {
        test.starttest();
        
        //IM partner does an account insert first without address, then an update with address. flags in copy address method
        //  was preventing the code from running on the update.
        
        Account a = new account(name = 'test account');
        insert a;
        system.debug('***************** after insert ******************');

        a.billingstreet = '123 main';
        a.billingcity = 'Edmond';
        a.billingcountry = 'United States';
        a.billingstate = 'Oklahoma';
        a.billingpostalcode = '73034';
        update a;
        system.debug('***************** after update ******************');
        
        a = [select id, name, billingstreet, billingcity, billingstate, billingcountry, billingpostalcode,
                    street__c, city__c, state__r.name, country__r.name, zip_postal_code__c 
             from account
            where id = :a.id];
        
        system.assert(a.street__c == a.billingstreet, 'street mismatch');
        system.assert(a.City__c == a.billingcity, 'city mismatch');
        system.assert(a.state__r.name == a.billingstate, 'state mismatch');
        system.assert(a.country__r.name == a.billingcountry, 'country mismatch');
        system.assert(a.zip_postal_code__c == a.billingpostalcode, 'zip mismatch');
        
        test.stoptest();
	}
    
    static testmethod void verifyAddressFieldCopy2()
    {
        test.starttest();
        
        //IM partner does an account insert first without address, then an update with address. flags in copy address method
        //  was preventing the code from running on the update.
        
        Account a = new account(name = 'test account');
        insert a;
        system.debug('***************** after insert ******************');

        Country__c usa = [select id from Country__C where name = 'United States'];
		State__c ok = [select id from State__C where name = 'Oklahoma'];
        
        a.street__c = '123 main';
        a.city__c = 'Edmond';
        a.country__c = usa.id;
        a.state__c = ok.id;
        a.zip_postal_code__c = '73034';
        update a;
        system.debug('***************** after update ******************');
        
        a = [select id, name, billingstreet, billingcity, billingstate, billingcountry, billingpostalcode,
                    street__c, city__c, state__r.val__c, country__r.name, zip_postal_code__c 
             from account
            where id = :a.id];
        
        system.assert(a.street__c == a.billingstreet, 'street mismatch');
        system.assert(a.City__c == a.billingcity, 'city mismatch');
        system.assert(a.state__r.val__c == a.billingstate, 'state mismatch');
        system.assert(a.country__r.name == a.billingcountry, 'country mismatch');
        system.assert(a.zip_postal_code__c == a.billingpostalcode, 'zip mismatch');
        
        test.stoptest();
	}    
    
    static testmethod void verifyAddressFieldCopy3()
    {
        test.starttest();
        
        //IM partner does an account insert first without address, then an update with address. flags in copy address method
        //  was preventing the code from running on the update.
        
        Account a = new account(name = 'test account');
        insert a;
        system.debug('***************** after insert ******************');

        a.billingstreet = '123 main';
        a.billingcity = 'Edmond';
        a.country_text__c = 'United States';
        a.state_text__c = 'Oklahoma';
        a.billingpostalcode = '73034';
        update a;
        system.debug('***************** after update ******************');
        
        a = [select id, name, billingstreet, billingcity, billingstate, billingcountry, billingpostalcode,
                    street__c, city__c, state__r.name, country__r.name, zip_postal_code__c, country_text__c, state_text__c 
             from account
            where id = :a.id];
        
        system.assert(a.street__c == a.billingstreet, 'street mismatch');
        system.assert(a.City__c == a.billingcity, 'city mismatch');
        system.assert(a.state__r.name == a.billingstate, 'state mismatch');
        system.assert(a.country__r.name == a.billingcountry, 'country mismatch');
        system.assert(a.zip_postal_code__c == a.billingpostalcode, 'zip mismatch');
        
        test.stoptest();
	}
    
    
}