@isTest
public class SSAccountModelTest {
    
    @isTest
    public static void SSAccountModelTestMethod(){
        SSAccountModel mod = new SSAccountModel();
        mod.accountId = '';
        mod.accountName = '';
        mod.salesOffice = '';
        mod.accountSiebelRowId = '';
        SSAddressModel addr = new SSAddressModel();
        addr.city = '';
        addr.streetAddress = '';
        addr.stateProvince = '';
        addr.country = '';
        addr.postalCode = '';
        mod.address = addr;
        
        Country__c country = new Country__c();
        country.Name = 'US';
        country.Active__c = true;
        insert country;
        State__c state = new State__c();
        state.Name = 'CA';
        state.Country__c = country.Id;
        insert state;
        Contact contact = SBSSTestUtils.createDummyContact('');
        Account account = SBSSTestUtils.createAccount(null, contact.Id);
        account.Street__c = 'Test';
        account.City__c = 'Test';
        account.State__c = state.Id;
        account.Country__c = country.Id;
        account.Zip_Postal_Code__c = '12345';
        update account;
        mod = new SSAccountModel(account);
    }
    
}