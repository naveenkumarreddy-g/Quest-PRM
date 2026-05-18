/*********************************************************************************
Name : TestContact
Created Date : 03rd Feb 2011
Usages : Class to cover test coverage for trigger Contact.
*********************************************************************************/

@isTest
private class TestContact {
    
    // test method to test copying of country and State fields to MailingCountry and MailingState address fields
    private static testMethod void testCopyAddressFields1(){
        
        User u = TestGenerateData.createUser();
        system.runas(u){
            system.debug(':::::::::::::::::::: Country State');
            List<Country__c> testCountryList = TestGenerateData.createCountries();
            List<State__c> testStateList = TestGenerateData.createStates(testCountryList[0]);
            Account testAcc = TestGenerateData.createAccount();
            Contact testCon = TestGenerateData.createContact(testAcc.Id, testCountryList[0].Id, testStateList[0].Id);
            
            Contact retrievedContact = [Select MailingCountry,MailingState from Contact where Id =: testCon.Id ];
            system.assertEquals(retrievedContact.MailingCountry,'Test Country0');
            system.assertEquals(retrievedContact.MailingState,'TestVAL0');
            
            testStateList = TestGenerateData.createStates(testCountryList[1]);
            testCon = TestGenerateData.createContact(testAcc.Id, testCountryList[1].Id, testStateList[1].Id);
            retrievedContact = [Select MailingCountry,MailingState from Contact where Id =: testCon.Id ];
            system.assertEquals(retrievedContact.MailingCountry,'Test Country1');
            //	        system.assertEquals(retrievedContact.MailingState,'TestVAL1');
        }
    }
    
    private static testMethod void testCopyAddressFields2(){
        
        User u = TestGenerateData.createUser();
        system.runas(u){
            system.debug(':::::::::::::::::::: Country State');
            List<Country__c> testCountryList = TestGenerateData.createCountries();
            List<State__c> testStateList = TestGenerateData.createStates(testCountryList[0]);
            Account testAcc = TestGenerateData.createAccount();
            Contact testCon = TestGenerateData.createContact(testAcc.Id);
            Contact testCon1 = TestGenerateData.createContact(testAcc.Id);
            
            testCon1.Primary_Billing_Contact__c = True;
             
            Test.startTest();
            testCon.State__c = testStateList[0].Id;
            testCon.Country__c = testCountryList[0].Id;
            testCon.Primary_Billing_Contact__c = True;
            update testCon;
            update testCon1;
            
            
            
            Contact retrievedContact = [Select MailingCountry,MailingState,Primary_Billing_Contact__c from Contact where Id =: testCon.Id ];
            system.assertEquals(retrievedContact.MailingCountry,'Test Country0');
            system.assertEquals(retrievedContact.MailingState,'TestVAL0');
            
            
            
            testStateList = TestGenerateData.createStates(testCountryList[1]);
            testCon = TestGenerateData.createContact(testAcc.Id, testCountryList[1].Id, testStateList[1].Id);
            retrievedContact = [Select MailingCountry,MailingState from Contact where Id =: testCon.Id ];
            system.assertEquals(retrievedContact.MailingCountry,'Test Country1');
            //		        system.assertEquals(retrievedContact.MailingState,'TestVAL1');
            Test.stopTest();
        }
    }
    
  
    //Added below method to improve coverage for the Contact helper class as part of User Story 8410: Apex Triggers: Update API Version to 62.
    private static testMethod void testCopyAddressFieldsExceptionHandling(){
        List<Contact> C = new List<Contact>();
        ContactHelper.copyAddressFields(C);
    }
}