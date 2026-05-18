/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * WARNING!!! This class SHOULD NEVER be included in the manage package!!! Use externally from the managed package.
 *
 * This class can be used to discover the nuances of a particular Salesforce environment BEFORE deploying Impartner
 * managed packages with features, such as object link-and-sync, business plan, marketing development funds, etc. For
 * example, an sObject may have one or more required fields that must have certain values in order to create the object,
 * or may require the presence of certain custom settings before unit tests will run successfully, etc.  Once these
 * nuances are discovered using this class then they may be provided for in Apex customization classes so that the
 * package unit testing will run successfully during package deployment.
 *
 * The class contains tests for creating the bare minimum of standard Salesforce sObjects that Impartner software uses.
 * Unit tests within the package must be able to successfully create these sObjects in order for them to run successfully,
 * as well as, core software features.
 *
 * Copy this class to the target Salesforce environment and run it in that environment BEFORE before attempting to deploy
 * a managed package that contains Apex classes and triggers whose unit tests must pass in order to successfully deploy
 * the package. Once the managed package has been deployed you can use the RVEnvSetupPostDeployTool class to help you
 * customize the SFDC environment.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
@IsTest
public with sharing class RVEnvSetupPreDeployTool {
    private static final String TestName_1 = 'Test Name 1';
    private static final String TestName_2 = 'Test Name 2';
    
    private static final String TestFirstName_1 = 'Richard';
    private static final String TestLastName_1 = 'Starky';
    private static final String TestFirstName_2 = 'Ringo';
    private static final String TestLastName_2 = 'Starr';
    
    private static final String TestPhone_1 = '111-111-1111';
    private static final String TestPhone_2 = '222-222-2222';
    
    private static final String TestCompany_1 = 'King of the Hill, Inc.';
    private static final String TestCompany_2 = 'Mountains out of Moe Hills, Inc.';
    
    private static final Date TestCloseDate_1 = Date.today().addYears(-1);
    private static final Date TestCloseDate_2 = Date.today();
    
    private static final String TestStageName_1 = 'Prospecting';
    private static final String TestStageName_2 = 'Qualification';
    
    @IsTest
    private static void testCreateAccount() {
        
        Account testAccount = new Account(Name = TestName_1, Phone = TestPhone_1);
        insert testAccount;
        
        List<Account> testAccounts = [SELECT Name, Phone FROM Account];
        System.assertNotEquals(null, testAccounts, 'Failed to create a standard SFDC Account object.');
        System.assertEquals(1, testAccounts.size(), 'Failed to create a standard SFDC Account object.');
        System.assertEquals(TestName_1, testAccounts[0].Name, 'Failed to create a standard SFDC Account object.');
        System.assertEquals(TestPhone_1, testAccounts[0].Phone, 'Failed to create a standard SFDC Account object.');
        
        testAccount.Name = TestName_2;
        testAccount.Phone = TestPhone_2;
        update testAccount;
        
        testAccounts = [SELECT Name, Phone FROM Account];
        System.assertNotEquals(null, testAccounts, 'Failed to update a standard SFDC Account object.');
        System.assertEquals(1, testAccounts.size(), 'Failed to update a standard SFDC Account object.');
        System.assertEquals(TestName_2, testAccounts[0].Name, 'Failed to update a standard SFDC Account object.');
        System.assertEquals(TestPhone_2, testAccounts[0].Phone, 'Failed to update a standard SFDC Account object.');
    }
    
    @IsTest
    private static void testCreateContact() {
        
        Contact testContact = new Contact(FirstName = TestFirstName_1, LastName = TestLastName_1, Phone = TestPhone_1);
        insert testContact;
        
        List<Contact> testContacts = [SELECT FirstName, LastName, Phone FROM Contact];
        System.assertNotEquals(null, testContacts, 'Failed to create a standard SFDC Contact object.');
        System.assertEquals(1, testContacts.size(), 'Failed to create a standard SFDC Contact object.');
        System.assertEquals(TestFirstName_1, testContacts[0].FirstName, 'Failed to create a standard SFDC Contact object.');
        System.assertEquals(TestLastName_1, testContacts[0].LastName, 'Failed to create a standard SFDC Contact object.');
        System.assertEquals(TestPhone_1, testContacts[0].Phone, 'Failed to create a standard SFDC Contact object.');
        
        testContact.FirstName = TestFirstName_2;
        testContact.LastName = TestLastName_2;
        testContact.Phone = TestPhone_2;
        update testContact;
        
        testContacts = [SELECT FirstName, LastName, Phone FROM Contact];
        System.assertNotEquals(null, testContacts, 'Failed to update a standard SFDC Contact object.');
        System.assertEquals(1, testContacts.size(), 'Failed to update a standard SFDC Contact object.');
        System.assertEquals(TestFirstName_2, testContacts[0].FirstName, 'Failed to update a standard SFDC Contact object.');
        System.assertEquals(TestLastName_2, testContacts[0].LastName, 'Failed to update a standard SFDC Contact object.');
        System.assertEquals(TestPhone_2, testContacts[0].Phone, 'Failed to update a standard SFDC Contact object.');
    }
}