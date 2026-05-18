@isTest
public class CopyAddressFromPostalCodeTest {
    @testSetup
    static void setupTestData() {
        List<Postal_Code__c> postalCodes = new List<Postal_Code__c>();
        
        Country__c ctry = new Country__c(Name = 'United States', active__c = true, Global_Geographic_Region__c = 'NAM');
        insert ctry;
        State__c s = new State__c(name = 'Oklahoma', val__c = 'OK', country__c = ctry.id); 
        insert s;

        
        postalCodes.add(new Postal_Code__c(
            Name = '12345',
            Country__c = ctry.Id,
            State_Province__c = s.Id,
            Location_Name__c = 'Oklahoma City'
        ));
                
        insert postalCodes;
    }
    
    @isTest
    static void testGetAddressData() {
        state__c ok = [select id, name, val__c from state__c where name = 'Oklahoma' limit 1];
        country__c usa = [select id, name from country__c where name = 'United States' limit 1];
        Postal_Code__c Pc = [select id, name, Country__c, State_Province__c, Location_Name__c  from Postal_Code__c where name = '12345' limit 1];

        Set<String> testPostalCodes = new Set<String>{'12345'};
        
        // Call the method being tested
        CopyAddressFromPostalCode.GetAddressData(testPostalCodes);

        // Validate results
        System.assertEquals('Oklahoma City', CopyAddressFromPostalCode.CityMap.get(Pc.Country__c + '_' + Pc.Name));
        System.assertEquals(Pc.State_Province__c, CopyAddressFromPostalCode.StateMap.get(Pc.Country__c + '_' + Pc.Name));
        System.assertEquals(Pc.Country__c, CopyAddressFromPostalCode.CountryMap.get(Pc.Country__c + '_' + Pc.Name));
        
    }
}