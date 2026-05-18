/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an organization are executed whenever Apex code is deployed
 * to a production organization to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production organization. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the organization size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
private class TestCheckbox_Class {

    static testMethod void myUnitTest() {
        // TO DO: implement unit test
                
        RecordType rt = [Select Id,Name from RecordType Where SobjectType='Account' and Name='Partner Account Record Type' limit 1];
        /*Account testAccount = [select id,name,RecordTypeId from Account where RecordTypeId = :rt.id limit 1];
        //Lead testLead = [Select l.Name, l.IsConverted, l.Id From Lead l where l.IsConverted = false limit 1];
        Country__c testCountry = [Select c.Name, c.Id From Country__c c where name = 'United States' limit 1];
        State__c testState = [Select s.Name, s.Id, s.Country__c From State__c s where s.Country__c = :testCountry.Id limit 1];*/
        User usr=[Select Id,Name from User Where isActive = true LIMIT 1];
        
        //Insert Account
        Account ac = new Account();
        ac.billingstreet = '123 main street';
        ac.billingcity = '1830 Breezewood Court';
        ac.Name = 'Test Account';
        ac.RecordTypeId = rt.Id;
        insert ac;
        
                
        //Insert dependent objects for Creating a Contact
        List<Country__c> testCountryList = TestGenerateData.createCountries();
        List<State__c> testStateList = TestGenerateData.createStates(testCountryList[0]);

        // 3. Create and insert the Custom Setting record
        // Create a Trigger Switch record for 'LeadTrigger'
        Trigger_Switch__c leadTriggerSetting = new Trigger_Switch__c(
            Name = 'LeadTrigger',
            Trigger_Function__c = true // Set the custom setting to true for the test
        );
        insert leadTriggerSetting;
        
        Lead testLead=new Lead();
        testLead.LastName='testContact';
        testLead.Company='testAccount';
        testLead.Phone='9876543210';
        testLead.Country__c = testCountryList[0].Id;
        testLead.Email='testEmail@hisoft.com';
        testLead.Zip_Postal_Code__c = '99999';
        testLead.Street__c = 'testStreet';
        testLead.City__c = 'testCity';
        testLead.OwnerId=usr.Id;
        testLead.State__c = testStateList[0].Id;
        System.Debug('testLead'+testLead);
        insert testLead;
        
        Contact testContact =  new Contact();
        testContact.AccountId = ac.id;
        testContact.LastName = 'testContact';
        testContact.FirstName = 'testContact';
        testContact.CurrencyIsoCode = 'AUD';
        testContact.Email = 'testEmail@hisoft.com';
        testContact.Phone = '1234569790';
        insert testContact;
                
        ApexPages.Standardcontroller stdController = new ApexPages.Standardcontroller(testLead);
        Checkbox_Class ctrl1 = new Checkbox_Class(stdController);    
        
        Checkbox_Class ctrl2 = new Checkbox_Class();    

        ApexPages.currentPage().getParameters().put('accName',ac.Name);
        ApexPages.currentPage().getParameters().put('accEmail',testContact.Email);
        ApexPages.currentPage().getParameters().put('leadId',testLead.Id);
        
        ctrl1.validate();
        
        for(Checkbox_Class.accountwrapper aw: ctrl1.getAccounts()){
            aw.selected = true;
        }
        
        ctrl1.getSelected();
        ctrl1.getAccounts();
        ctrl1.getContacts();
        ctrl1.GetSelectedAccounts();
        ctrl1.getSelectedContact();
        ctrl1.GetSelectedContacts();
        //ctrl1.redirectExistingPartner();
        ctrl1.redirectNewPartner();
        ctrl1.cancel();
        ApexPages.currentPage().getParameters().put('accName','');
        ctrl1.validate();
        ctrl2.getSelected();
        ctrl2.redirectExistingPartner();       
    }
}