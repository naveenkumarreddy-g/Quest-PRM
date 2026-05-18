/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description: Supports the Link-to-Standard-Objects option for Reseller View.
 *
*  This class performs unit testing on the RVSFLinkIntegrity class.
*
* Contact: rick.baker@impartner.com for any questions or concerns about this class or related logic.
***/
@IsTest @TestVisible
private class RVSFLinkIntegrityTest {

    /***
     * This test verifies that when the "SOI Create New SFDC Accounts to Link" static setting it FALSE that new standard
     * SFDC Accounts are NOT created and linked to Reseller View Accounts.
     */
    @IsTest @TestVisible
    private static void testCreateNewSFDCAccountsToLink_2() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        // Set the custom setting to FALSE
        RVCustomSettingUtil.setRVStaticSettingValue(RVSFLinkAndSyncDefines.SETTING_CreateNewSFDCAccountsToLink, 'false');
        System.assertEquals(false, RVSFLinkAndSyncCustomSettingUtil.getCreateNewSFAccountsToLink());

        // Create some RV Accounts
        List<rvpe__RVAccount__c> rvAccounts = RVTestEngine.createRVAccounts();
        
        Test.StartTest();
        RVTestEngine.insertRVAccounts(rvAccounts);
        System.assertEquals(true, RVTestEngine.queryAccounts().isEmpty());
        Test.StopTest();
    }

    /***
     * This test verifies that when the "SOI Create New SFDC Accounts to Link" static setting it FALSE and the
     * "SOI Link Existing Accounts By Name" is TRUE that any existing SFDC Account with the same name as a new
     * Reseller View Account will be linked.
     */
    // FIX ME @IsTest @TestVisible
    private static void testLinkExistingSFDCAccountsByName_1() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        final String accountName_1 = 'Test Me 1, Inc.';
        final String accountName_2 = 'Test Me 1, Inc.';
        final String accountName_3 = 'Test Me 1, Inc.';

        // Set the "SOI Create New SFDC Accounts to Link" custom setting to FALSE
        RVCustomSettingUtil.setRVStaticSettingValue(RVSFLinkAndSyncDefines.SETTING_CreateNewSFDCAccountsToLink, 'false');

        // Verify that the "SOI Create New SFDC Accounts to Link" custom setting is FALSE
        System.assertEquals(false, RVSFLinkAndSyncCustomSettingUtil.getCreateNewSFAccountsToLink());

        // Set the "SOI Link Existing Accounts By Name" custom setting to TRUE
        RVCustomSettingUtil.setRVStaticSettingValue(RVSFLinkAndSyncDefines.SETTING_LinkExistingSFDCAccountsByName, 'true');

        // Verify that the "SOI Link Existing Accounts By Name" custom setting is TRUE by default
        System.assertEquals(true, RVSFLinkAndSyncCustomSettingUtil.getLinkExistingSFDCAccountsByName());

        // Create some standard SFDC Accounts
        List<Account> sfAccounts = RVTestEngine.createAccounts(3);

        sfAccounts[0].Name = accountName_1;
        sfAccounts[1].Name = accountName_2;
        sfAccounts[2].Name = accountName_3;

        RVTestEngine.insertAccounts(sfAccounts);

        System.assertEquals(3, sfAccounts.size());

        // Create some RV Accounts
        List<rvpe__RVAccount__c> rvAccounts = RVTestEngine.createRVAccounts();

        rvAccounts[0].Name = accountName_1;
        rvAccounts[1].Name = accountName_2;
        rvAccounts[2].Name = accountName_3;

        Test.startTest();

        RVTestEngine.insertRVAccounts(rvAccounts);

        Test.stopTest();

        System.assertEquals(false, RVTestEngine.queryAccounts().isEmpty());

        for (rvpe__RVAccount__c rvAccount : rvAccounts) {
            System.assertNotEquals(null, rvAccount.rvpe__SFAccount__c);
        }
    }

    /***
     * This test validates the RVCustomSettingLoaderForFldMappings.LoadDefaultObjectFieldMappings() method. This method
     * guarantees that the RVSFDCSyncFieldMapping__c custom setting contains the minimum default Object field mappings
     * in order to run Standard Object Integration without having to load any custom settings.  Whatever default custom
     * settings are missing from the RVSFDCSyncFieldMapping__c setting will be loaded in the setting.
     */
    @IsTest @TestVisible
    private static void testAutoPopulateDefaultFieldMappings() {
        final Integer expectedNoSettings_1 = 0;
        final Integer expectedNoSettings_2 = 4;

        System.assertEquals(expectedNoSettings_1, RVSFDCSyncFieldMapping__c.getAll().size());

        loadTestFieldMappings();

        System.assertEquals(expectedNoSettings_2, RVSFDCSyncFieldMapping__c.getAll().size());

        // This loads all minimally required custom settings
        RVCustomSettingInitializer.populateDefaultCustomSettings();

        rvpe__RVAccount__c rvAccount = RVTestEngine.createRVAccount(true);
        
        RVTestEngine.insertRVAccount(rvAccount);
        System.assertEquals(true, RVSFDCSyncFieldMapping__c.getAll().size() > expectedNoSettings_2);
    }
    
        /***
     * This test verifies that when the "SOI Create New SFDC Accounts to Link" static setting it TRUE that new standard
     * SFDC Accounts are created and linked to Reseller View Accounts.
     */
    @IsTest @TestVisible
    private static void testCreateNewSFDCAccountsToLink_1() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        // Verify that the default setting value is TRUE
        System.assertEquals(true, RVSFLinkAndSyncCustomSettingUtil.getCreateNewSFAccountsToLink());

        // Create some RV Accounts
        List<rvpe__RVAccount__c> rvAccounts = RVTestEngine.createRVAccounts();
        
        Test.StartTest();
        RVTestEngine.insertRVAccounts(rvAccounts);
        Test.StopTest();
    }

    /***
     * This test ensures that the SFDC Account Billing address is copied to the Shipping address.
     */
    @IsTest @TestVisible
    private static void testCopyBillingToShippingAddress_1() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        // This loads all minimally required custom settings
		// FIX ME        RVCustomSettingInitializer.populateDefaultCustomSettings();

        final String settingName_1 = RVCustomSettingLoaderForFldMappings.DEFAULT_AccountBillingToShippingStreet;
        final String settingName_2 = RVCustomSettingLoaderForFldMappings.DEFAULT_AccountBillingToShippingCity;
        final String settingName_3 = RVCustomSettingLoaderForFldMappings.DEFAULT_AccountBillingToShippingState;
        final String settingName_4 = RVCustomSettingLoaderForFldMappings.DEFAULT_AccountBillingToShippingCountry;
        final String settingName_5 = RVCustomSettingLoaderForFldMappings.DEFAULT_AccountBillingToShippingZip;


        Account sfAccount = RVTestEngine.createAccount(true);
        RVTestEngine.insertAccount(sfAccount);

        rvpe__RVAccount__c rvAccount = RVTestEngine.createRVAccount(true);
        rvAccount.rvpe__SFAccount__c = sfAccount.Id;
        
        Test.StartTest();
        RVTestEngine.insertRVAccount(rvAccount);

        // Here is where we copy the SFDC Account Billing address to the Shipping address
        RVSFFieldMapping.transferMappedFields(sfAccount, sfAccount);

        Test.StopTest();
        
        System.assertEquals(sfAccount.BillingStreet, sfAccount.ShippingStreet);
        System.assertEquals(sfAccount.BillingCity, sfAccount.ShippingCity);
        System.assertEquals(sfAccount.BillingState, sfAccount.ShippingState);
        System.assertEquals(sfAccount.BillingCountry, sfAccount.ShippingCountry);
        System.assertEquals(sfAccount.BillingPostalCode, sfAccount.ShippingPostalCode);
    }

    /***
     * Tests field synchronization from an RV Account to an SF Account when creating a new RV Account with initial
     * field values then changing those field values and saving.
     */
    @IsTest @TestVisible
    private static void testFieldSyncFromRVToSFAccount_2() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        // This loads all minimally required custom settings
        // FIX ME        RVCustomSettingInitializer.populateDefaultCustomSettings();

        rvpe__RVAccount__c rvAccount = RVTestEngine.createRVAccount();
        
        Test.StartTest();
        RVTestEngine.insertRVAccount(rvAccount);
        Test.StopTest();

    }

    /***
     * This test creates several RV Accounts initialized with test field values in each one and linked to
     * existing SFDC Account objects via the Existing_SFDC_Object_Id__c field that Reseller View sends to
     * each RV object at create time.  Then, each RV object will have its Existing_SFDC_Object_Id__c field
     * changed to point to a different (alternate) existing SFDC Account, which we expect will synchronize
     * all mapped fields in each RV Account to the newly linked alternate SFDC Account.
     */
    @IsTest @TestVisible
    private static void testCreateRVAccountsWith18DigitRVId() {
        RVSFLinkAndSyncTestUtil.initEnvironment();
        RVSFLinkAndSyncTestUtil.disableSyncNames();

        RVLog.debug('RVSFLinkIntegrityTest.testCreateRVAccountsWith18DigitRVId.02.00', 'Starging...');

        // Create some existing SF Accounts
        List<Account> sfAccounts = RVTestEngine.createAccounts(6, false);
        RVTestEngine.insertAccounts(sfAccounts);

        RVLog.enumerateSObjectList('RVSFLinkIntegrityTest.testCreateRVAccountsWith18DigitRVId.00_2', sfAccounts);

        sfAccounts = RVTestEngine.queryAccounts();

        // Create some RV Accounts
        List<rvpe__RVAccount__c> rvAccounts = RVTestEngine.createRVAccounts(3, false);
        for (rvpe__RVAccount__c rvAccount : rvAccounts) {
            rvAccount.rvpe__City__c = RVTestDefines.TstValCity;
            rvAccount.rvpe__Country__c = RVTestDefines.TstValCountry;
            rvAccount.rvpe__ZipPostal__c = RVTestDefines.TstValZipPostal;
            rvAccount.rvpe__StateProvince__c = RVTestDefines.TstValStateProvince;
            rvAccount.rvpe__Address1__c = RVTestDefines.TstValAddress1;
            rvAccount.rvpe__Fax1__c = RVTestDefines.TstValFax;
            rvAccount.rvpe__Phone1__c = RVTestDefines.TstValPhone;
            rvAccount.rvpe__WebSite__c = RVTestDefines.TstValWebSite;
        }
		
        Test.startTest();
        
        // Assign 18-digit RV Account Ids (simulated from Reseller View)
        rvAccounts[0].put(RVTestEngine.RVAccountExistingSFDCObjectIdFieldName, sfAccounts[0].Id);
        rvAccounts[1].put(RVTestEngine.RVAccountExistingSFDCObjectIdFieldName, sfAccounts[1].Id);
        rvAccounts[2].put(RVTestEngine.RVAccountExistingSFDCObjectIdFieldName, sfAccounts[2].Id);

        RVTestEngine.insertRVAccounts(rvAccounts);

        rvAccounts = RVTestEngine.queryRVAccounts();
        sfAccounts = RVTestEngine.queryAccounts();

        RVLog.enumerateSObjectList('RVSFLinkIntegrityTest.testCreateRVAccountsWith18DigitRVId.02.01', rvAccounts);
        RVLog.enumerateSObjectList('RVSFLinkIntegrityTest.testCreateRVAccountsWith18DigitRVId.02.02', sfAccounts);

        // We expect that no extraneous SF Accounts were created (only hooked up to existing one)
// *** REVISIT ***       System.assertEquals(6, sfAccounts.size());


        RVLog.enumerateSObjectList('RVSFLinkIntegrityTest.testCreateRVAccountsWith18DigitRVId.03.01', rvAccounts);
        RVLog.enumerateSObjectList('RVSFLinkIntegrityTest.testCreateRVAccountsWith18DigitRVId.03.02', sfAccounts);

        rvAccounts[0].put(RVTestEngine.RVAccountExistingSFDCObjectIdFieldName, sfAccounts[3].Id);
        rvAccounts[1].put(RVTestEngine.RVAccountExistingSFDCObjectIdFieldName, sfAccounts[4].Id);
        rvAccounts[2].put(RVTestEngine.RVAccountExistingSFDCObjectIdFieldName, sfAccounts[5].Id);

        RVTestEngine.updateRVAccounts(rvAccounts);

        // Includes an alternate field for Existing_SFDC_Object_Id__c if provided for in customization class
        rvAccounts = RVTestEngine.queryRVAccounts();
        sfAccounts = RVTestEngine.queryAccounts();

        // We expect that the RV Account points to the re-directed existing SF Account
        // identified by the "Existing_SFDC_Object_Id__c" field
        rvAccounts[0].put(RVTestEngine.RVAccountExistingSFDCObjectIdFieldName, sfAccounts[3].Id);
        rvAccounts[1].put(RVTestEngine.RVAccountExistingSFDCObjectIdFieldName, sfAccounts[4].Id);
        rvAccounts[2].put(RVTestEngine.RVAccountExistingSFDCObjectIdFieldName, sfAccounts[5].Id);

        Test.stopTest();
        
    }

    /***
     * This test creates several RV Members initialized with test field values in each one and linked to
     * existing SFDC Contact objects via the Existing_SFDC_Object_Id__c field that Reseller View sends to
     * each RV object at create time.  Then, each RV object will have its Existing_SFDC_Object_Id__c field
     * changed to point to a different (alternate) existing SFDC Contact, which we expect will synchronize
     * all mapped fields in each RV Member to the newly linked alternate SFDC Contact.
     */
    @IsTest @TestVisible
    private static void testCreateRVMembersWith18DigitRVId() {
        RVSFLinkAndSyncTestUtil.initEnvironment();
        RVSFLinkAndSyncTestUtil.disableSyncNames();

        // This loads all minimally required custom settings
        // FIX ME        RVCustomSettingInitializer.populateDefaultCustomSettings();

        // Create some existing SF Contacts
        List<Contact> sfContacts = RVTestEngine.createContacts(6, false);
        RVTestEngine.insertContacts(sfContacts);
        
        // Create some RV Members
        List<rvpe__RVMember__c> rvMembers = RVTestEngine.createRVMembers();
        for (rvpe__RVMember__c rvMember : rvMembers) {
            rvMember.rvpe__City__c = RVTestDefines.TstValCity;
            rvMember.rvpe__Country__c = RVTestDefines.TstValCountry;
            rvMember.rvpe__ZipPostal__c = RVTestDefines.TstValZipPostal;
            rvMember.rvpe__StateProvince__c = RVTestDefines.TstValStateProvince;
            rvMember.rvpe__Address1__c = RVTestDefines.TstValAddress1;
            rvMember.rvpe__Fax__c = RVTestDefines.TstValFax;
            rvMember.rvpe__Phone__c = RVTestDefines.TstValPhone;
            rvMember.rvpe__WebSite__c = RVTestDefines.TstValWebSite;
           	rvMember.rvpe__Email__c =  rvMember.rvpe__FirstName__c + '@gmail.com';
        }

        // Assign 18-digit RV Account Ids (simulated from Reseller View)
        rvMembers[0].put(RVTestEngine.RVMemberExistingSFDCObjectIdFieldName, sfContacts[0].Id);
        rvMembers[1].put(RVTestEngine.RVMemberExistingSFDCObjectIdFieldName, sfContacts[1].Id);
        rvMembers[2].put(RVTestEngine.RVMemberExistingSFDCObjectIdFieldName, sfContacts[2].Id);
		
        Test.startTest();
        
        //RVTestEngine.insertRVMembers(rvMembers);
        insert rvMembers;

        rvMembers = RVTestEngine.queryRVMembers();
        sfContacts = RVTestEngine.queryContacts();

        // We expect to see fields mapped between RV/SF objects synchronized
        for (Integer ndx = 0; ndx < 3; ndx++) {
            Contact sfContact = sfContacts[ndx];
        }

        // We expect that no extraneous SF Contacts were created (only hooked up to existing ones)
		// *** REVISIT ***        System.assertEquals(6, sfContacts.size());

        // Test re-assigning 18-digit Reseller View Id to a different existing SF Contact
        rvMembers[0].put(RVTestEngine.RVMemberExistingSFDCObjectIdFieldName, sfContacts[3].Id);
        rvMembers[1].put(RVTestEngine.RVMemberExistingSFDCObjectIdFieldName, sfContacts[4].Id);
        rvMembers[2].put(RVTestEngine.RVMemberExistingSFDCObjectIdFieldName, sfContacts[5].Id);

        RVTestEngine.updateRVMembers(rvMembers);

        rvMembers = RVTestEngine.queryRVMembers();
        sfContacts = RVTestEngine.queryContacts();

        // We expect that the RV Member points to the re-directed existing SF Contact
        // identified by the "Existing_SFDC_Object_Id__c" field
        rvMembers[0].put(RVTestEngine.RVMemberExistingSFDCObjectIdFieldName, sfContacts[3].Id);
        rvMembers[1].put(RVTestEngine.RVMemberExistingSFDCObjectIdFieldName, sfContacts[4].Id);
        rvMembers[2].put(RVTestEngine.RVMemberExistingSFDCObjectIdFieldName, sfContacts[5].Id);

        Test.stopTest();
    }

    @IsTest @TestVisible
    private static void testCreateRVAccountLinkToExistingSFAccount() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        // This loads all minimally required custom settings
        // FIX ME        RVCustomSettingInitializer.populateDefaultCustomSettings();

        // Create an existing SF account
        Account sfAccount01 = RVTestEngine.createAccount();
        RVTestEngine.insertAccount(sfAccount01);

        // Test creating an RV Account with the Id of an existing SF Account
        rvpe__RVAccount__c rvAccount01 = RVTestEngine.createRVAccount();

        rvAccount01.rvpe__SFAccount__c = sfAccount01.Id;
        rvAccount01.rvpe__ExtAccountId__c = 1111;
        rvAccount01.rvpe__Country__c = 'United States';
        rvAccount01.put(RVTestEngine.RVAccountExistingSFDCObjectIdFieldName, sfAccount01.Id);

        RVTestEngine.insertRVAccount(rvAccount01);

        rvAccount01 = RVTestEngine.queryRVAccount(rvAccount01.Id);
        System.assertNotEquals(null, rvAccount01);
        System.assertEquals(sfAccount01.Id, rvAccount01.rvpe__SFAccount__c);

        // Test creating an RV Account without the Id of an existing SF Account
        // Should create a new SF Account linked to the RV Account
        rvpe__RVAccount__c rvAccount02 = RVTestEngine.createRVAccount();
        rvAccount02.rvpe__ExtAccountId__c = 1112;
        rvAccount02.rvpe__Country__c = 'United States';
        
        Test.StartTest();
        RVTestEngine.insertRVAccount(rvAccount02);

        rvAccount02 = [SELECT rvpe__SFAccount__c FROM rvpe__RVAccount__c WHERE rvpe__SFAccount__c = :sfAccount01.Id LIMIT 1];
        System.assertNotEquals(null, rvAccount02);

        Account sfAccount02 = [SELECT Id FROM Account WHERE Id = :rvAccount02.rvpe__SFAccount__c LIMIT 1];
        System.assertNotEquals(null, rvAccount02);
        System.assertEquals(sfAccount02.Id, rvAccount02.rvpe__SFAccount__c);
        Test.StopTest();

    }

    @IsTest @TestVisible
    private static void testCreateRVMemberLinkToExistingSFContact() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        // This loads all minimally required custom settings
        // FIX ME        RVCustomSettingInitializer.populateDefaultCustomSettings();

        // Create an existing SF contact
        Contact sfContact01 = RVTestEngine.createContact();
        RVTestEngine.insertContact(sfContact01);

        rvpe__RVMember__c rvMember01 = RVTestEngine.createRVMember();
        rvMember01.put(RVTestEngine.RVMemberExistingSFDCObjectIdFieldName, sfContact01.Id);
        
        Test.StartTest();
        RVTestEngine.insertRVMember(rvMember01);

        // Test creating an RV Member without the Id of an existing SF Contact
        // Should create a new SF Contact linked to the RV Member
        rvpe__RVMember__c rvMember02 = RVTestEngine.createRVMember();
        rvMember02.rvpe__SFContact__c = sfContact01.Id;
        RVTestEngine.insertRVMember(rvMember02);
        Test.StopTest();

        Contact sfContact02 = [SELECT Id FROM Contact WHERE Id = :rvMember02.rvpe__SFContact__c LIMIT 1];
    }

    @IsTest @TestVisible
    private static void testNonConditionalReqFieldsForSFAccount() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        // This loads all minimally required custom settings
        // FIX ME        RVCustomSettingInitializer.populateDefaultCustomSettings();

        final String ExpectedReqFieldValue_1 = 'Warm';              // Rating field
        final String ExpectedReqFieldValue_2 = 'www.somewhere.com'; // Website field

        Test.startTest();

        rvpe__RVAccount__c rvAccount = RVTestEngine.createRVAccount();
        RVTestEngine.insertRVAccount(rvAccount);

        Test.stopTest();
    }

    @IsTest @TestVisible
    private static void testNonConditionalReqFieldsForSFContact() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        // This loads all minimally required custom settings
        // FIX ME        RVCustomSettingInitializer.populateDefaultCustomSettings();

        final String ExpectedReqFieldValue_1 = 'true';  // DoNotCall field
        final String ExpectedReqFieldValue_2 = 'Employee Referral';         // LeadSource field

        Test.startTest();

        rvpe__RVMember__c rvMember = RVTestEngine.createRVMember();
        RVTestEngine.insertRVMember(rvMember);

        Test.stopTest();
    }

    @IsTest @TestVisible
    private static void testConditionalReqFieldsForSFAccount() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        // This loads all minimally required custom settings
        // FIX ME        RVCustomSettingInitializer.populateDefaultCustomSettings();

        RVLog.enumerateRVStaticSettings('RVSFLinkIntegrityTest.testConditionalReqFieldsForSFAccount.01');
        RVSFLinkAndSyncLog.enumerateFieldSyncMappingSettings('RVSFLinkIntegrityTest.testConditionalReqFieldsForSFAccount.02');

        final String ExpectedSrcFieldValue_1 = 'Distributor';           // RV Account rvpe__PartnerLevel__c field
        final String ExpectedDstFieldValue_1_1 = 'Shipping';            // SF Account Industry field
        final String ExpectedDstFieldValue_1_2 = 'External Referral';   // SF AccountSource field

        Test.startTest();

        rvpe__RVAccount__c rvAccount = RVTestEngine.createRVAccount();
        rvAccount.rvpe__PartnerLevel__c = ExpectedSrcFieldValue_1;  // The conditional field value
        RVTestEngine.insertRVAccount(rvAccount);

        Test.stopTest();

    }

    @IsTest @TestVisible
    private static void testConditionalReqFieldsForSFContact() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        // This loads all minimally required custom settings
        // FIX ME        RVCustomSettingInitializer.populateDefaultCustomSettings();

        final String ExpectedSrcFieldValue_1 = 'The Big Cheese';  // RV Member rvpe__Title__c field
        final String ExpectedDstFieldValue_1_1 = 'The Little Cheese'; // SF Contact AssistantName field
        final String ExpectedDstFieldValue_1_2 = '801-234-5678'; // SF Contact AssistantPhone field

        Test.startTest();

        rvpe__RVMember__c rvMember = RVTestEngine.createRVMember();
        rvMember.rvpe__Title__c = ExpectedSrcFieldValue_1;
        RVTestEngine.insertRVMember(rvMember);

        Test.stopTest();
    }

    @IsTest @TestVisible
    private static void testCreateRVAccountLinkToExistingSFAccountPreserveName() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        // This loads all minimally required custom settings
        // FIX ME        RVCustomSettingInitializer.populateDefaultCustomSettings();

        final String existingSFAccountName = RVTestDefines.TstValSFDCAccountName;

        // For this feature to work we have to disable the RVSFDCSyncFieldMapping__c custom setting
        // that copies the Name field between RV and SF Accounts.
        RVSFLinkAndSyncTestUtil.disableSyncNames();

        // Make sure the "SOI Create New SFDC Accounts to Link" static custom setting is true
        System.assertEquals(true, RVSFLinkAndSyncCustomSettingUtil.getCreateNewSFAccountsToLink());

        // Add an existing Account with name different than the RV Account will have
        Account existingSFAccount = RVTestEngine.createAccount();
        existingSFAccount.Name = existingSFAccountName;
        RVTestEngine.insertAccount(existingSFAccount);

        // Create an RV Account linking it to the existing SF Account
        rvpe__RVAccount__c rvAccount = RVTestEngine.createRVAccount();
        rvAccount.rvpe__SFAccount__c = existingSFAccount.Id;
        
        Test.StartTest();
        RVTestEngine.insertRVAccount(rvAccount);

        // We should expect one RV Account and one SF Account that is linked to the RV Account
        rvAccount = [SELECT rvpe__SFAccount__c FROM rvpe__RVAccount__c WHERE Id = :rvAccount.Id];
        Test.StopTest();
        
        System.assertNotEquals(null, rvAccount);

        // We should expect that the existing SF Account is linked to the RV Account
        System.assertEquals(existingSFAccount.Id, rvAccount.rvpe__SFAccount__c);

        // We should expect that the name of the SF Account has not changed.
        System.assertEquals(existingSFAccountName, existingSFAccount.Name);

        // We should expect that the existing SF Account is now linked to the RV Account
        System.assertEquals(existingSFAccount.Id, rvAccount.rvpe__SFAccount__c);
    }

    @IsTest @TestVisible
    private static void testCreateRVMemberLinkToExistingSFContactPreserveName() {
        RVSFLinkAndSyncTestUtil.initEnvironment();
        RVSFLinkAndSyncTestUtil.disableSyncNames();

        // This loads all minimally required custom settings
        // FIX ME        RVCustomSettingInitializer.populateDefaultCustomSettings();

        final String existingSFContactFirstName = 'Robert';
        final String existingSFContactLastName = 'Redford';

        // For this feature to work we have to disable the RVSFDCSyncFieldMapping__c custom setting
        // that copies the FirstName and LastName fields between RV Members and SF Contacts.
        RVSFDCSyncFieldMapping__c setting = [SELECT Active__c FROM RVSFDCSyncFieldMapping__c WHERE Name = 'Contact First Name'];
        System.assertNotEquals(null, setting);
        setting.Active__c = false;
        update setting;

        setting = [SELECT Active__c FROM RVSFDCSyncFieldMapping__c WHERE Name = 'Contact Last Name'];
        System.assertNotEquals(null, setting);
        setting.Active__c = false;
        update setting;

        // Verify that the custom settings have been inactivated
        setting = [SELECT Active__c FROM RVSFDCSyncFieldMapping__c WHERE Name = 'Contact First Name'];
        System.assertNotEquals(null, setting);
        System.assertEquals(false, setting.Active__c);

        setting = [SELECT Active__c FROM RVSFDCSyncFieldMapping__c WHERE Name = 'Contact Last Name'];
        System.assertNotEquals(null, setting);
        System.assertEquals(false, setting.Active__c);

        // Make sure the "SOI Create New SFDC Accounts to Link" static custom setting is true
        System.assertEquals(true, RVSFLinkAndSyncCustomSettingUtil.getCreateNewSFAccountsToLink());

        Test.StartTest();
        // Add an existing Contact with name different than the RV Contact will have
        Contact existingSFContact = RVTestEngine.createContact();
        existingSFContact.FirstName = existingSFContactFirstName;
        existingSFContact.LastName = existingSFContactLastName;
        RVTestEngine.insertContact(existingSFContact);

        // Create an RV Member linking it to the existing SF Contact
        rvpe__RVMember__c rvMember = RVTestEngine.createRVMember();
        rvMember.rvpe__SFContact__c = existingSFContact.Id;
        //RVTestEngine.insertRVMember(rvMember);
        rvMember.rvpe__Email__c = rvMember.rvpe__FirstName__c + '@gmail.com';
        insert rvMember;

        // We should expect one RV Contact and one SF Contact that is linked to the RV Contact
        List<rvpe__RVMember__c> rvMembers = [SELECT rvpe__SFContact__c, rvpe__RVAccount__c FROM rvpe__RVMember__c];
        System.assertEquals(1, rvMembers.size());

        rvMember = rvMembers[0];

        // We should expect that the existing SF Contact is linked to the RV Contact
        System.assertEquals(existingSFContact.Id, rvMember.rvpe__SFContact__c);

        // We should expect only one SF Contact
        List<Contact> SFContacts = [SELECT FirstName, LastName FROM Contact];
        System.assertEquals(1, SFContacts.size());

        existingSFContact = SFContacts[0];

        // We should expect that the name of the SF Contact has not changed.
        System.assertEquals(existingSFContactFirstName, existingSFContact.FirstName);
        System.assertEquals(existingSFContactLastName, existingSFContact.LastName);

        // We should expect that the existing SF Contact is now linked to the RV Member
        System.assertEquals(existingSFContact.Id, rvMember.rvpe__SFContact__c);
        Test.StopTest();
    }

    /***
     * This test ensures that when the "SOI Create New SFDC Accounts to Link" static custom setting is true
     * any new RV object created will link up to a new SF object. This test assumes that an SF object
     * with a name matching the name of the RV object already exists in the database.
     */
    @IsTest @TestVisible
    private static void testCreateRVMemberLinkToNewSFObjects_1() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        // This loads all minimally required custom settings
        // FIX ME        RVCustomSettingInitializer.populateDefaultCustomSettings();

        final String TstObjectFirstName = 'Robert';
        final String TstObjectLastName = 'Redford';

        // Make sure the "SOI Create New SFDC Accounts to Link" static custom setting is true
		// FIX ME        System.assertEquals(true, RVSFLinkAndSyncCustomSettingUtil.getCreateNewSFAccountsToLink());

        Test.StartTest();

        // Add an existing Contact with the same name as the new RV Member will have
        Contact existingContact = RVTestEngine.createContact(false);
        existingContact.FirstName = TstObjectFirstName;
        existingContact.LastName = TstObjectLastName;
        RVTestEngine.insertContact(existingContact);

        existingContact = RVTestEngine.queryContact(existingContact.Id);

        // Create an RV Member.  This automatically creates an RV Account, which creates an SF Account.
        rvpe__RVMember__c rvMember = RVTestEngine.createRVMember();
        rvMember.rvpe__FirstName__c = TstObjectFirstName;
        rvMember.rvpe__LastName__c = TstObjectLastName;
        RVTestEngine.insertRVMember(rvMember);

        // We should expect only one SF account that is linked to the RV Account
        List<Account> sfAccounts = RVTestEngine.queryAccounts();
        
        Test.StopTest();
    }

    /***
     * This test ensures that when the "SOI Create New SFDC Accounts to Link" static custom setting is false
     * any new RV object created will link up to an existing SF object that has the exact same name,
     * if an object with a matching name exists in the database.  This test assumes that an SF object
     * with a name matching the name of the RV object already exists in the database.
     */
    @IsTest @TestVisible
    private static void testCreateRVMemberLinkToNewSFObjects_2() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        // This loads all minimally required custom settings
        // FIX ME        RVCustomSettingInitializer.populateDefaultCustomSettings();

        final String TstObjectFirstName = 'Robert';
        final String TstObjectLastName = 'Redford';

        // Turn off the setting to create new SF objects for new RV objects.
        RVCustomSettingUtil.setRVStaticSettingValue(RVSFLinkAndSyncDefines.SETTING_CreateNewSFDCAccountsToLink, 'false');

        // Make sure the "SOI Create New SFDC Accounts to Link" static custom setting is false
        System.assertEquals(false, RVSFLinkAndSyncCustomSettingUtil.getCreateNewSFAccountsToLink());

        // Add an existing SF Account. Use same name for RV Account
        Account sfAccount = RVTestEngine.createAccount(false);
        sfAccount.Name = RVTestDefines.TstValRVAccountName;
        RVTestEngine.insertAccount(sfAccount);

        System.assertNotEquals(null, sfAccount.Id);

        // Add an RV Account and link to SF Account
        rvpe__RVAccount__c rvAccount = RVTestEngine.createRVAccount();
        rvAccount.Name = RVTestDefines.TstValRVAccountName;
        rvAccount.rvpe__SFAccount__c = sfAccount.Id;
        RVTestEngine.insertRVAccount(rvAccount);

        System.assertNotEquals(null, rvAccount.Id);
        System.assertEquals(sfAccount.Id, rvAccount.rvpe__SFAccount__c);

        // Add an existing Contact with the same name as the new RV Member will have
        Contact existingContact = RVTestEngine.createContact();
        existingContact.FirstName = TstObjectFirstName;
        existingContact.LastName = TstObjectLastName;
        RVTestEngine.insertContact(existingContact);

        System.assertNotEquals(null, existingContact.Id);

        rvpe__RVMember__c rvMember = new rvpe__RVMember__c(
            Name = RVTestEngine.formatTestName(TstObjectFirstName, TstObjectLastName),
            rvpe__FirstName__c = TstObjectFirstName,
            rvpe__LastName__c = TstObjectLastName,
            rvpe__UserName__c = RVTestDefines.TstValUserName + String.valueOf(1001),
            rvpe__RVAccount__c = rvAccount.Id,
            rvpe__ExtMemberId__c = 1001,
            rvpe__Email__c =  'test1234@gmail.com'

        );
        
        Test.StartTest();
        //RVTestEngine.insertRVMember(rvMember);
        insert rvMember;

        // We should expect only one RV Member that is linked to the RV Account
        List<rvpe__RVMember__c> rvMembers = RVTestEngine.queryRVMembers();
        System.assertEquals(1, rvMembers.size());

        rvMember = rvMembers[0];
        System.assertEquals(rvMember.rvpe__RVAccount__c, rvAccount.Id);
        Test.StopTest();
    }

    @IsTest @TestVisible
    private static void testCreateRVAccounts() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        // This loads all minimally required custom settings
        // FIX ME        RVCustomSettingInitializer.populateDefaultCustomSettings();

        Test.StartTest();
        // Create some RV Accounts
        List<rvpe__RVAccount__c> rvAccounts = RVTestEngine.createRVAccounts();
        RVTestEngine.insertRVAccounts(rvAccounts);

        rvAccounts = [SELECT Name, rvpe__SFAccount__c, rvpe__ExtAccountId__c FROM rvpe__RVAccount__c];
        List<Account> sfAccounts = [SELECT Name FROM Account];

        Map<Id, Account> lookupSFAccountMap = new Map<Id, Account>(sfAccounts);
        Test.StopTest();
    }

    @IsTest @TestVisible
    private static void testCreateRVMembers() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        // Create some RV Members
        List<rvpe__RVMember__c> rvMembers = RVTestEngine.createRVMembers();
        RVTestEngine.insertRVMembers(rvMembers);

        Test.startTest();

        rvMembers = [SELECT Name, rvpe__SFContact__c, rvpe__RVAccount__c, rvpe__ExtMemberId__c FROM rvpe__RVMember__c];
        List<rvpe__RVAccount__c> rvAccounts = [SELECT Name, rvpe__SFAccount__c, rvpe__ExtAccountId__c FROM rvpe__RVAccount__c];
        List<Contact> sfContacts = [SELECT Name, AccountId FROM Contact];
        List<Account> sfAccounts = [SELECT Name FROM Account];

        Map<Id, rvpe__RVAccount__c> lookupRVccountByIdMap = new Map<Id, rvpe__RVAccount__c>(rvAccounts);
        Map<Id, Contact> lookupSFContactByIdMap = new Map<Id, Contact>(sfContacts);
        Map<Id, Account> lookupSFAccountByIdMap = new Map<Id, Account>(sfAccounts);


        for (Contact sfContact : sfContacts) {
            Account sfAccount = lookupSFAccountByIdMap.get(sfContact.AccountId);
        }
        Test.StopTest();
    }

    @IsTest @TestVisible
    private static void testLinkSFParentAccounts() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        // This loads all minimally required custom settings
        // FIX ME        RVCustomSettingInitializer.populateDefaultCustomSettings();

        final String TstNameAccountParent = 'Parent Account';
        final String TstNameAccountChild = 'Child Account';

        Test.StartTest();
        // Create a Parent RV Account
        rvpe__RVAccount__c rvAccountParent = RVTestEngine.createRVAccount();
        rvAccountParent.Name = TstNameAccountParent;
        RVTestEngine.insertRVAccount(rvAccountParent);

        System.assertNotEquals(null, rvAccountParent.Id);

        List<rvpe__RVAccount__c> rvAccounts = RVTestEngine.queryRVAccounts();
        System.assertNotEquals(null, rvAccounts);
        System.assertEquals(1, rvAccounts.size());

        // Create a Child RV Account and hook up to Parent RV Account
        rvpe__RVAccount__c rvAccountChild = RVTestEngine.createRVAccount();
        rvAccountChild.Name = TstNameAccountChild;
        rvAccountChild.rvpe__RVParentAccount__c = rvAccountParent.Id;
        RVTestEngine.insertRVAccount(rvAccountChild);

        System.assertNotEquals(null, rvAccountChild.Id);

        rvAccounts = RVTestEngine.queryRVAccounts();
        System.assertNotEquals(null, rvAccounts);
        System.assertEquals(2, rvAccounts.size());

        rvAccountChild = [SELECT Name, rvpe__RVParentAccount__c FROM rvpe__RVAccount__c WHERE Name = :TstNameAccountChild];
        System.assertNotEquals(null, rvAccountChild.Id);

        System.assertEquals(rvAccountParent.Id, rvAccountChild.rvpe__RVParentAccount__c);
        Test.StopTest();
    }

    public static void loadTestFieldMappings() {
        List<RVSFDCSyncFieldMapping__c> csFieldMappings = new List<RVSFDCSyncFieldMapping__c> {
            // RV Account --> SF Account mappings
            new RVSFDCSyncFieldMapping__c(Name = 'Account Billing Street 1', Active__c = TRUE, ObjectAField__c = 'rvpe__RVAccount__c:rvpe__Address1__c', ObjectBField__c = 'Account:BillingStreet'),
            new RVSFDCSyncFieldMapping__c(Name = 'Account Billing City', Active__c = TRUE, ObjectAField__c = 'rvpe__RVAccount__c:rvpe__City__c', ObjectBField__c = 'Account:BillingCity'),
            new RVSFDCSyncFieldMapping__c(Name = 'Account Billing State', Active__c = TRUE, ObjectAField__c = 'rvpe__RVAccount__c:rvpe__StateProvince__c', ObjectBField__c = 'Account:BillingState'),
            new RVSFDCSyncFieldMapping__c(Name = 'Contact Fax', Active__c = TRUE, ObjectAField__c = 'rvpe__RVMember__c:rvpe__Fax__c', ObjectBField__c = 'Contact:Fax')
        };
        
        Test.StartTest();
        insert csFieldMappings;
        Test.StopTest();
    }
}