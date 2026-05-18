/**
 * This class contains unit tests for 
 * AccountAddressEditController Apex Controller.
 */

@isTest
private class TestAccountAddressEdit {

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
     country.Active__c = True;
     insert country;
     
     State__c state = new State__c();
     state.Country__c = country.Id;
     state.Name = 'London';
     state.VAL__c = 'London';
     
     insert state;
     
     for(Country__c country1 : [Select Name from Country__c where id=:country.id]){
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
}