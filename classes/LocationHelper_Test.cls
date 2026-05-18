@isTest(seealldata=false)
public class LocationHelper_Test {

    public static testmethod void test1()
    {
        country__c usa = new country__c(name = 'United States', active__c = true);
        insert usa;
        state__c oklahoma = new state__c(name = 'Oklahoma', val__c = 'OK', country__c = usa.id);
        insert oklahoma;

        test.startTest();
        
        Account acct = new account();
        acct.name = 'test location';
        acct.billingstreet = '123 main street';
        acct.billingcity = 'mustang';
        acct.billingcountry = usa.name;
        acct.billingstate = oklahoma.name;
        acct.BillingPostalCode = '73064';
        insert acct;
        
        test.stopTest();
        
        boolean bFound = false;
        for (Location__c l : [select id, name, state_name__c, country__c, country_name__c from location__c where account__c =: acct.id])
        {
            bFound = true;
            string locName = l.name;
            system.debug('*** ldw location is ' + l);
            
            system.assert(locName.contains('123 main street') && locName.contains('mustang') && locName.contains('Oklahoma') && locName.contains('United States') && locName.contains('73064'), 'Location name was not concatenated');
        }
        
        system.assert(bfound, 'Found location for account');
    }   
    
    public static testmethod void test2()
    {
        country__c usa = new country__c(name = 'United States', active__c = true);
        insert usa;
        state__c oklahoma = new state__c(name = 'Oklahoma', val__c = 'OK', country__c = usa.id);
        insert oklahoma;

        test.startTest();
        
		Location__c l = new Location__c();
		l.Street__c = '123 main street';
        l.City__c = 'mustang';
        l.State_Province__c = oklahoma.id;
        l.Country__c = usa.id;
        l.Zip_Postal_Code__c = '73064';
        
        LocationHelper.FlowInputs fIn = new LocationHelper.FlowInputs();
        fIn.city = l.City__c;
        fIn.country = usa.name;
        fIn.state = oklahoma.name;
        fIn.street = l.Street__c;
        fIn.zip = l.Zip_Postal_Code__c;
		        
        List<LocationHelper.FlowOutputs> fOutList = LocationHelper.setLocationName(new List<LocationHelper.FlowInputs>{ fIn });
        
        test.stopTest();
        
        LocationHelper.FlowOutputs fOut = fOutList[0];
        string locName = fOut.formattedAddress;
        system.assert(locName.contains('123 main street') && locName.contains('mustang') && locName.contains('Oklahoma') && locName.contains('United States') && locName.contains('73064'), 'Location name was not concatenated');
    }  
    
}