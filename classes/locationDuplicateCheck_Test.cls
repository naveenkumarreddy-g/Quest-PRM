@istest(seealldata = false)
public class locationDuplicateCheck_Test {

    @testSetup  static void setupData() {
        Country__c usa = new Country__C(name = 'United States', active__c = true);
        insert usa;
        State__c ok = new State__C(name = 'Oklahoma', country__c = usa.id);
        insert ok;
        
        Account a = TestGenerateData.createAccount('My Test Account', 'Commercial', null, 'United States', 'Oklahoma', '73064', '');
        Contact c = TestGenerateData.createContact(a.id, 'My', 'Contact', 'mycontact@blahblahblah.com');
        
        List<location__c> locations = new list<location__c>();
        Location__c loc = new location__c();
        loc.Account__c = a.id;
        loc.City__c = 'Mustang';
        loc.Country__c = usa.id;
        loc.State_Province__c = ok.id;
        loc.Location_Name__c = 'My First Location';


        loc.Street__c = '123 main street';
        loc.Zip_Postal_Code__c = '12345';
        locations.add(loc);
        insert locations;
        
    }
    
    /*
    private static testmethod void test_default()
    {
		List<Location__c> locations = [select id from location__c where account__r.name = 'My Test Account'];
        
        test.startTest();
        
        List<List<Location__c>> ret = locationDuplicateCheck.duplicateLocationsExist(locations);
        
        test.stopTest();
        
        system.assert(ret == null || ret.size() == 0, 'Should have returned no matches');
    }
    */
    private static testmethod void test_dupe()
    {
        Account a = [select id from account where name = 'My Test Account' limit 1];
        Contact c = [select id from contact where email = 'mycontact@blahblahblah.com' limit 1];
        Country__c usa = [select id from country__c where name = 'United States'];
        state__c ok = [select id from state__c where name = 'Oklahoma'];
        
        List<location__c> locations = new list<location__c>();
        for (location__c loc : [select id, account__c, street__c, city__c, state_province__c, country__c, zip_postal_code__c, location_name__c from location__c where account__c = :a.id])
        {
        	system.debug('*** ldw found location ' + loc);
            location__c dupeLoc = new location__c();
            dupeLoc.Account__c = loc.Account__c;
            dupeLoc.Street__c = loc.street__c;
            dupeLoc.city__c = loc.City__c;
            dupeLoc.State_Province__c = loc.State_Province__c;
            dupeLoc.Country__c = loc.Country__c;
            dupeLoc.Zip_Postal_Code__c = loc.Zip_Postal_Code__c;
            dupeLoc.Location_Name__c = loc.Location_Name__c;
            locations.add(dupeLoc);
        }
        
        test.startTest();
        
        List<List<Location__c>> ret = locationDuplicateCheck.duplicateLocationsExist(locations);
        
        system.debug('*** ldw ret = ' + ret);
        
        test.stopTest();
        
        system.assert(ret != null && ret.size() == 1, 'Should have returned 1 match');
    }
}