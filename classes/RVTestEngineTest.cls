/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 *  This class provides unit test coverage of the RVTestEngine class.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
@isTest
private class RVTestEngineTest {

    @IsTest
    private static void testUpdateAccounts() {
        RVTestEngine.initEnvironment();

        final String testName = 'My Dog Skip';

        // First, create some SFDC standard Accounts
        List<Account> sfAccounts = RVTestEngine.createAccounts(1);
        RVTestEngine.insertAccounts(sfAccounts);

        sfAccounts = RVTestEngine.queryAccounts(sfAccounts);

        System.assertNotEquals(null, sfAccounts);
        System.assertEquals(1, sfAccounts.size());

        // Make a change in the Account to update
        sfAccounts[0].Name = testName;

        Test.startTest();

        RVTestEngine.updateAccounts(sfAccounts);

        Test.stopTest();

        sfAccounts = RVTestEngine.queryAccounts(sfAccounts);
        System.assertEquals(testName, sfAccounts[0].Name);
    }

    @IsTest
    private static void testUpdateAccount() {
        RVTestEngine.initEnvironment();

        final String testName = 'My Dog Skip';

        // First, create an SFDC standard Account
        Account sfAccount = RVTestEngine.createAccount();
        RVTestEngine.insertAccount(sfAccount);

        sfAccount = RVTestEngine.queryAccount(sfAccount.Id);
        System.assertNotEquals(null, sfAccount);

        // Make a change in the Account to update
        sfAccount.Name = testName;

        Test.startTest();

        RVTestEngine.updateAccount(sfAccount);

        Test.stopTest();

        sfAccount = RVTestEngine.queryAccount(sfAccount.Id);
        System.assertEquals(testName, sfAccount.Name);
    }

    @IsTest
    private static void testAddToRVStaticSettings() {

        final List<RVStaticSettings__c> settingsToLoad = new List<RVStaticSettings__c>{
                new RVStaticSettings__c(Name = RVDefines.SETTING_DebugLoggingOutput, Value__c = RVDefines.LOGGINGOutput_SalesforceLogging)
        };

        RVLog.enumerateRVStaticSettings('RVTestEngine.testAddToRVStaticSettings.01');

        // Verify that no static custom settings are present
        System.assertEquals(0, RVStaticSettings__c.getAll().size());

        Test.startTest();

        RVTestEngine.addToRVStaticSettings(settingsToLoad);

        Test.stopTest();

        RVLog.enumerateRVStaticSettings('RVTestEngine.testAddToRVStaticSettings.02');

        // Verify that no static custom settings are present
        System.assertEquals(1, RVStaticSettings__c.getAll().size());
        System.assertNotEquals(null, RVStaticSettings__c.getAll().get(RVDefines.SETTING_DebugLoggingOutput));
        System.assertEquals(RVDefines.LOGGINGOutput_SalesforceLogging, RVStaticSettings__c.getAll().get(RVDefines.SETTING_DebugLoggingOutput).Value__c);
    }

    @IsTest
    private static void testQueryRVAccounts() {
        RVTestEngine.initEnvironment();

        List<rvpe__RVAccount__c> rvAccounts = RVTestEngine.createRVAccounts();
        RVTestEngine.insertRVAccounts(rvAccounts);
        System.assertNotEquals(null, rvAccounts);
        System.assertEquals(3, rvAccounts.size());

        // ----- Test 1 - Return a single RV Account by Id --------------------------------------------------
        rvpe__RVAccount__c rvAccount = RVTestEngine.queryRVAccount(rvAccounts[0].Id);
        System.assertNotEquals(null, rvAccount);
        System.assertEquals(rvAccounts[0].Id, rvAccount.Id);

        // ----- Test 2 - Return one or more RV Accounts by Ids in an sObject List --------------------------
        rvAccounts = (List<rvpe__RVAccount__c>) RVTestEngine.queryRVAccounts(rvAccounts);
        System.assertNotEquals(null, rvAccounts);
        System.assertEquals(3, rvAccounts.size());

        // ----- Test 3 - Return one or more RV Accounts by sObject type name -------------------------------
        rvAccounts = (List<rvpe__RVAccount__c>) RVTestEngine.queryRVAccounts();
        System.assertNotEquals(null, rvAccounts);
        System.assertEquals(3, rvAccounts.size());
    }

    @IsTest
    private static void testQueryRVMembers() {
        RVTestEngine.initEnvironment();

        List<rvpe__RVMember__c> rvMembers = RVTestEngine.createRVMembers();
        RVTestEngine.insertRVMembers(rvMembers);
        System.assertNotEquals(null, rvMembers);
        System.assertEquals(3, rvMembers.size());

        // ----- Test 1 - Return a single RV Member by Id ---------------------------------------------------
        rvpe__RVMember__c rvMember = RVTestEngine.queryRVMember(rvMembers[0].Id);
        System.assertNotEquals(null, rvMember);
        System.assertEquals(rvMembers[0].Id, rvMember.Id);

        // ----- Test 2 - Return one or more RV Members by Ids in an sObject List ---------------------------
        rvMembers = (List<rvpe__RVMember__c>) RVTestEngine.queryRVMembers(rvMembers);
        System.assertNotEquals(null, rvMembers);
        System.assertEquals(3, rvMembers.size());

        // ----- Test 3 - Return one or more RV Members by sObject type name --------------------------------
        rvMembers = (List<rvpe__RVMember__c>) RVTestEngine.queryRVMembers();
        System.assertNotEquals(null, rvMembers);
        System.assertEquals(3, rvMembers.size());
    }

    @IsTest
    private static void testQueryAccounts() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        List<Account> rvAccounts = RVTestEngine.createAccounts();
        RVTestEngine.insertAccounts(rvAccounts);
        System.assertNotEquals(null, rvAccounts);
        System.assertEquals(3, rvAccounts.size());

        // ----- Test 1 - Return a single  Account by Id ---------------------------------------------------
        Account rvAccount = RVTestEngine.queryAccount(rvAccounts[0].Id);
        System.assertNotEquals(null, rvAccount);
        System.assertEquals(rvAccounts[0].Id, rvAccount.Id);

        // ----- Test 2 - Return one or more  Accounts by Ids in an sObject List ---------------------------
        rvAccounts = (List<Account>) RVTestEngine.queryAccounts(rvAccounts);
        System.assertNotEquals(null, rvAccounts);
        System.assertEquals(3, rvAccounts.size());

        // ----- Test 3 - Return one or more  Accounts by sObject type name --------------------------------
        rvAccounts = (List<Account>) RVTestEngine.queryAccounts();
        System.assertNotEquals(null, rvAccounts);
        System.assertEquals(3, rvAccounts.size());
    }

    @IsTest
    private static void testQueryContacts() {
        RVTestEngine.initEnvironment();

        List<Contact> rvContacts = RVTestEngine.createContacts();
        RVTestEngine.insertContacts(rvContacts);
        System.assertNotEquals(null, rvContacts);
        System.assertEquals(3, rvContacts.size());

        // ----- Test 1 - Return a single  Contact by Id ---------------------------------------------------
        Contact rvContact = RVTestEngine.queryContact(rvContacts[0].Id);
        System.assertNotEquals(null, rvContact);
        System.assertEquals(rvContacts[0].Id, rvContact.Id);

        // ----- Test 2 - Return one or more  Contacts by Ids in an sObject List ---------------------------
        rvContacts = (List<Contact>) RVTestEngine.queryContacts(rvContacts);
        System.assertNotEquals(null, rvContacts);
        System.assertEquals(3, rvContacts.size());

        // ----- Test 3 - Return one or more  Contacts by sObject type name --------------------------------
        rvContacts = (List<Contact>) RVTestEngine.queryContacts();
        System.assertNotEquals(null, rvContacts);
        System.assertEquals(3, rvContacts.size());
    }

    @IsTest
    private static void testUpdateRVMember() {
        RVTestEngine.initEnvironment();

        rvpe__RVMember__c rvMember = RVTestEngine.createRVMember();
        RVTestEngine.insertRVMember(rvMember);

        List<rvpe__RVMember__c> rvMembers = RVTestEngine.queryRVMembers();
        System.assertNotEquals(null, rvMembers);
        System.assertEquals(1, rvMembers.size());

        final String afterFieldVal = 'Goofy';

        rvMember.rvpe__FirstName__c = afterFieldVal;

        RVTestEngine.updateRVMember(rvMember);

        rvMembers = RVTestEngine.queryRVMembers();
        System.assertNotEquals(null, rvMembers);
        System.assertEquals(1, rvMembers.size());
        System.assertEquals(afterFieldVal, rvMembers[0].rvpe__FirstName__c);
    }

    @IsTest
    private static void testUpdateRVMembers() {
        RVTestEngine.initEnvironment();

        List<rvpe__RVMember__c> rvMembers = RVTestEngine.createRVMembers();
        RVTestEngine.insertRVMembers(rvMembers);

        rvMembers = RVTestEngine.queryRVMembers();
        System.assertNotEquals(null, rvMembers);
        System.assertEquals(3, rvMembers.size());

        final String afterFieldVal = 'Goofy';

        for (rvpe__RVMember__c rvMember: rvMembers) {
            rvMember.rvpe__FirstName__c = afterFieldVal;
        }

        RVTestEngine.updateRVMembers(rvMembers);

        rvMembers = RVTestEngine.queryRVMembers();
        System.assertNotEquals(null, rvMembers);
        System.assertEquals(3, rvMembers.size());

        for (rvpe__RVMember__c rvMember: rvMembers) {
            rvMember.rvpe__FirstName__c = afterFieldVal;
            System.assertEquals(afterFieldVal, rvMember.rvpe__FirstName__c);
        }
    }

    @IsTest
    private static void testCreateAccount() {
        RVTestEngine.initEnvironment();

        Account sfAccount = RVTestEngine.createAccount();
        RVTestEngine.insertAccount(sfAccount);

        sfAccount = RVTestEngine.queryAccount(sfAccount.Id);
        System.assertNotEquals(null, sfAccount);
    }

    @IsTest
    private static void testCreateAccounts_1() {
        RVTestEngine.initEnvironment();

        List<Account> sfAccounts = RVTestEngine.createAccounts();
        RVTestEngine.insertAccounts(sfAccounts);

        sfAccounts = RVTestEngine.queryAccounts(sfAccounts);
        System.assertNotEquals(null, sfAccounts);
        System.assertEquals(3, sfAccounts.size());
    }

    @IsTest
    private static void testCreateAccounts_2() {
        RVTestEngine.initEnvironment();

        Test.startTest();

        List<Account> sfAccounts = RVTestEngine.createAccounts(2);

        Test.stopTest();

        System.assertNotEquals(null, sfAccounts);
        System.assertEquals(2, sfAccounts.size());
    }

    @IsTest
    private static void testCreateContact() {
        RVTestEngine.initEnvironment();

        Contact sfContact = RVTestEngine.createContact();
        RVTestEngine.insertContact(sfContact);

        sfContact = RVTestEngine.queryContact(sfContact.Id);
        System.assertNotEquals(null, sfContact);
    }

    @IsTest
    private static void testCreateContacts_1() {
        RVTestEngine.initEnvironment();

        List<Contact> sfContacts = RVTestEngine.createContacts();
        RVTestEngine.insertContacts(sfContacts);

        sfContacts = RVTestEngine.queryContacts(sfContacts);
        System.assertNotEquals(null, sfContacts);
        System.assertEquals(3, sfContacts.size());
    }

    @IsTest
    private static void testCreateContacts_2() {
        RVTestEngine.initEnvironment();

        List<Contact> sfContacts = RVTestEngine.createContacts(2);
        RVTestEngine.insertContacts(sfContacts);

        sfContacts = RVTestEngine.queryContacts(sfContacts);
        System.assertNotEquals(null, sfContacts);
        System.assertEquals(2, sfContacts.size());
    }

    @IsTest
    private static void testUpdateContact() {
        RVTestEngine.initEnvironment();

        final String testFirstName = 'Robert';
        final String testLastName = 'Redford';

        Contact sfContact = RVTestEngine.createContact();
        RVTestEngine.insertContact(sfContact);

        sfContact = RVTestEngine.queryContact(sfContact.Id);
        System.assertNotEquals(null, sfContact);

        // Make a change to update
        sfContact.FirstName = testFirstName;
        sfContact.LastName = testLastName;

        Test.startTest();

        RVTestEngine.updateContact(sfContact);

        Test.stopTest();

        sfContact = RVTestEngine.queryContact(sfContact.Id);
        System.assertNotEquals(null, sfContact);
        System.assertEquals(testFirstName, sfContact.FirstName);
        System.assertEquals(testLastName, sfContact.LastName);
    }

    @IsTest
    private static void testUpdateContacts() {
        RVTestEngine.initEnvironment();

        final String testFirstName = 'Robert';
        final String testLastName = 'Redford';

        List<Contact> sfContacts = RVTestEngine.createContacts(1);
        RVTestEngine.insertContacts(sfContacts);

        sfContacts = RVTestEngine.queryContacts(sfContacts);
        System.assertNotEquals(null, sfContacts);
        System.assertEquals(1, sfContacts.size());

        // Make a change to update
        sfContacts[0].FirstName = testFirstName;
        sfContacts[0].LastName = testLastName;

        Test.startTest();

        RVTestEngine.updateContacts(sfContacts);

        Test.stopTest();

        sfContacts = RVTestEngine.queryContacts(sfContacts);
        System.assertNotEquals(null, sfContacts);
        System.assertEquals(testFirstName, sfContacts[0].FirstName);
        System.assertEquals(testLastName, sfContacts[0].LastName);
    }

    @IsTest
    private static void testRVAccountExistingSFDCObjectIdFieldName() {
        RVTestEngine.initEnvironment();

        final String fieldName = RVTestEngine.RVAccountExistingSFDCObjectIdFieldName;
        System.assertNotEquals(null, fieldName);
    }

    @IsTest
    private static void testRVMemberExistingSFDCObjectIdFieldName() {
        RVTestEngine.initEnvironment();

        final String fieldName = RVTestEngine.RVMemberExistingSFDCObjectIdFieldName;
        System.assertNotEquals(null, fieldName);
    }

    @isTest
    private static void testCreateRVAccount() {
        // At this level in the code hierarchy we do not have object linking setup
        // so we cannot expect the automatic creation and linking of SFDC objects
        RVTestEngine.initEnvironment();

        Test.startTest();

        rvpe__RVAccount__c rvAccount = RVTestEngine.createRVAccount();
        RVTestEngine.insertRVAccount(rvAccount);

        Test.stopTest();

        rvpe__RVAccount__c verifyRVAccount = RVTestEngine.queryRVAccount(rvAccount.Id);

        System.assertNotEquals(null, verifyRVAccount);
        System.assertEquals(rvAccount.Id, verifyRVAccount.Id);
    }

    @isTest
    private static void testCreateRVAccounts() {
        // At this level in the code hierarchy we do not have object linking setup
        // so we cannot expect the automatic creation and linking of SFDC objects
        RVTestEngine.initEnvironment();

        Test.startTest();

        List<rvpe__RVAccount__c> rvAccounts = RVTestEngine.createRVAccounts(5);
        RVTestEngine.insertRVAccounts(rvAccounts);

        Test.stopTest();

        Map<Id, rvpe__RVAccount__c> lookupVerifyRVAccountMap = new Map<Id, rvpe__RVAccount__c>(
                RVTestEngine.queryRVAccounts(rvAccounts)
        );

        System.assertNotEquals(null, lookupVerifyRVAccountMap.values());
        System.assertEquals(5, lookupVerifyRVAccountMap.values().size());

        for (rvpe__RVAccount__c rvAccount : rvAccounts) {
            rvpe__RVAccount__c verifyRVAccount = lookupVerifyRVAccountMap.get(rvAccount.Id);
            System.assertNotEquals(null, verifyRVAccount);
        }
    }

    @isTest
    private static void testCreateRVMember() {
        // At this level in the code hierarchy we do not have object linking setup
        // so we cannot expect the automatic creation and linking of SFDC objects
        RVTestEngine.initEnvironment();

        Test.startTest();

        rvpe__RVMember__c rvMember = RVTestEngine.createRVMember();
        RVTestEngine.insertRVMember(rvMember);

        Test.stopTest();

        rvpe__RVMember__c verifyRvMember = RVTestEngine.queryRVMember(rvMember.Id);

        System.assertNotEquals(null, verifyRvMember);
    }

    @isTest
    private static void testCreateRVMembers() {
        // At this level in the code hierarchy we do not have object linking setup
        // so we cannot expect the automatic creation and linking of SFDC objects
        RVTestEngine.initEnvironment();

        Test.startTest();

        List<rvpe__RVMember__c> rvMembers = RVTestEngine.createRVMembers(5);
        RVTestEngine.insertRVMembers(rvMembers);

        Test.stopTest();

        Map<Id, rvpe__RVMember__c> lookupVerifyRVMemberMap = new Map<Id, rvpe__RVMember__c>(
                RVTestEngine.queryRVMembers(rvMembers)
        );

        System.assertNotEquals(null, lookupVerifyRVMemberMap.values());
        System.assertEquals(5, lookupVerifyRVMemberMap.values().size());

        for (rvpe__RVMember__c RVMember : RVMembers) {
            rvpe__RVMember__c verifyRVMember = lookupVerifyRVMemberMap.get(RVMember.Id);
            System.assertNotEquals(null, verifyRVMember);
        }
    }

    @isTest
    private static void testLogDisplayRVStaticSettings() {
        RVTestEngine.initEnvironment();
        RVLog.enumerateRVStaticSettings('RVTestEngine.001');
    }

    @isTest
    private static void testGetStandardUserId() {
        System.assertNotEquals(null, RVTestEngine.getStandardUserId());
    }

// below we call all the tests from one class to try and get the gode coverage to work correctly on a deploy where specific tests are listed to run.
/*
    @isTest
    private static void testGetSObjectFieldSet() {
        RVUtilTest.testGetSObjectFieldSet();
    }
    @isTest
    private static void testGetActiveUserIdByName() {
        RVUtilTest.testGetActiveUserIdByName();
    }
    @isTest
    private static void testGetActiveUsers() {
        RVUtilTest.testGetActiveUsers();
    }
    @isTest
    private static void testGetIdListByFieldName() {
        RVUtilTest.testGetIdListByFieldName();
    }
    @isTest
    private static void testGetIdSetByFieldName() {
        RVUtilTest.testGetIdSetByFieldName();
    }
    @isTest
    private static void testGetMappingByExternalId() {
        RVUtilTest.testGetMappingByExternalId();
    }
    @isTest
    private static void testGetRVExtIdSetByFieldName() {
        RVUtilTest.testGetRVExtIdSetByFieldName();
    }
    @isTest
    private static void testWriteLogEntry() {
        RVUtilTest.testWriteLogEntry();
    }
    @isTest
    private static void RVCacheTestTestBehavior() {
        RVCacheTest.testBehavior();
    }
    @isTest
    private static void RVDMLHandlerTestTestInsertRecord() {
        RVDMLHandlerTest.testInsertRecord();
    }
    @isTest
    private static void RVDMLHandlerTestTestInsertRecords() {
        RVDMLHandlerTest.testInsertRecords();
    }
    @isTest
    private static void RVDMLHandlerTestTestUpdateRecord() {
        RVDMLHandlerTest.testUpdateRecord();
    }
    @isTest
    private static void RVDMLHandlerTestTestUpdateRecords() {
        RVDMLHandlerTest.testUpdateRecords();
    }
    @isTest
    private static void loadTestFieldMappings() {
        RVSFLinkIntegrityTest.loadTestFieldMappings();
    }
    @isTest
    private static void testAutoPopulateDefaultFieldMappings() {
        RVSFLinkIntegrityTest.testAutoPopulateDefaultFieldMappings();
    }
    @isTest
    private static void testConditionalReqFieldsForSFAccount() {
        RVSFLinkIntegrityTest.testConditionalReqFieldsForSFAccount();
    }
    @isTest
    private static void testConditionalReqFieldsForSFContact() {
        RVSFLinkIntegrityTest.testConditionalReqFieldsForSFContact();
    }
    @isTest
    private static void testCopyBillingToShippingAddress_1() {
        RVSFLinkIntegrityTest.testCopyBillingToShippingAddress_1();
    }
    @isTest
    private static void testCreateNewSFDCAccountsToLink_1() {
        RVSFLinkIntegrityTest.testCreateNewSFDCAccountsToLink_1();
    }
    @isTest
    private static void testCreateNewSFDCAccountsToLink_2() {
        RVSFLinkIntegrityTest.testCreateNewSFDCAccountsToLink_2();
    }
    @isTest
    private static void testCreateRVAccountLinkToExistingSFAccount() {
        RVSFLinkIntegrityTest.testCreateRVAccountLinkToExistingSFAccount();
    }
    @isTest
    private static void testCreateRVAccountLinkToExistingSFAccountPreserveName() {
        RVSFLinkIntegrityTest.testCreateRVAccountLinkToExistingSFAccountPreserveName();
    }
    @isTest
    private static void RVSFLinkIntegrityTesttestCreateRVAccounts() {
        RVSFLinkIntegrityTest.testCreateRVAccounts();
    }
    @isTest
    private static void RVSFLinkIntegrityTesttestCreateRVAccountsWith18DigitRVId() {
        RVSFLinkIntegrityTest.testCreateRVAccountsWith18DigitRVId();
    }
    @isTest
    private static void RVSFLinkIntegrityTesttestCreateRVMemberLinkToExistingSFContact() {
        RVSFLinkIntegrityTest.testCreateRVMemberLinkToExistingSFContact();
    }
    @isTest
    private static void RVSFLinkIntegrityTesttestCreateRVMemberLinkToExistingSFContactPreserveName() {
        RVSFLinkIntegrityTest.testCreateRVMemberLinkToExistingSFContactPreserveName();
    }
    @isTest
    private static void RVSFLinkIntegrityTesttestCreateRVMemberLinkToNewSFObjects_1() {
        RVSFLinkIntegrityTest.testCreateRVMemberLinkToNewSFObjects_1();
    }
    @isTest
    private static void RVSFLinkIntegrityTesttestCreateRVMemberLinkToNewSFObjects_2() {
        RVSFLinkIntegrityTest.testCreateRVMemberLinkToNewSFObjects_2();
    }
    @isTest
    private static void RVSFLinkIntegrityTesttestCreateRVMembers() {
        RVSFLinkIntegrityTest.testCreateRVMembers();
    }
    @isTest
    private static void RVSFLinkIntegrityTesttestFieldSyncFromRVToSFAccount_2() {
        RVSFLinkIntegrityTest.testFieldSyncFromRVToSFAccount_2();
    }
    @isTest
    private static void RVSFLinkIntegrityTesttestLinkSFParentAccounts() {
        RVSFLinkIntegrityTest.testLinkSFParentAccounts();
    }
    @isTest
    private static void RVSFLinkIntegrityTesttestNonConditionalReqFieldsForSFAccount() {
        RVSFLinkIntegrityTest.testNonConditionalReqFieldsForSFAccount();
    }
    @isTest
    private static void RVSFLinkIntegrityTesttestNonConditionalReqFieldsForSFContact() {
        RVSFLinkIntegrityTest.testNonConditionalReqFieldsForSFContact();
    }
    @isTest
    private static void testGetSOQLFieldListStringBySObject_4() {
        RVSoqlUtilTest.testGetSOQLFieldListStringBySObject_4();
    }
    @isTest
    private static void testGetSOQLFieldListStringBySObject_3() {
        RVSoqlUtilTest.testGetSOQLFieldListStringBySObject_3();
    }
    @isTest
    private static void testGetSOQLFieldListStringBySObject_2() {
        RVSoqlUtilTest.testGetSOQLFieldListStringBySObject_2();
    }
    @isTest
    private static void testGetSOQLFieldListStringBySObject_1() {
        RVSoqlUtilTest.testGetSOQLFieldListStringBySObject_1();
    }
    @isTest
    private static void testGetRVSFDCSyncFieldMappingDeltas() {
        RVCustomSettingCustClassGenTest.testGetRVSFDCSyncFieldMappingDeltas();
    }
    @isTest
    private static void RVCustomSettingCustomizationTesttestBehavior() {
        RVCustomSettingCustomizationTest.testBehavior();
    }
    @isTest
    private static void testEnsureCustomSettingIntegrity() {
        RVCustomSettingInitializerTest.testEnsureCustomSettingIntegrity();
    }
    @isTest
    private static void testApplyCustomerSpecificSettings() {
        RVCustomSettingInitializerTest.testApplyCustomerSpecificSettings();
    }
    @isTest
    private static void RVCustomizeUnitTestingTesttestBehavior() {
        RVCustomizeUnitTestingTest.testBehavior();
    }
    @isTest
    private static void testLoadDefaultObjectFieldMappings_3() {
        RVCustomSettingLoaderForFldMappingsTest.testLoadDefaultObjectFieldMappings_3();
    }
    @isTest
    private static void testLoadDefaultObjectFieldMappings_2() {
        RVCustomSettingLoaderForFldMappingsTest.testLoadDefaultObjectFieldMappings_2();
    }
    @isTest
    private static void testLoadDefaultObjectFieldMappings_1() {
        RVCustomSettingLoaderForFldMappingsTest.testLoadDefaultObjectFieldMappings_1();
    }
    @isTest
    private static void testgetDebugLoggingFilters() {
        RVCustomSettingUtilTest.testgetDebugLoggingFilters();
    }
    @isTest
    private static void testGetDebugLoggingLevel_1() {
        RVCustomSettingUtilTest.testGetDebugLoggingLevel_1();
    }
    @isTest
    private static void testGetDebugLoggingLevel_2() {
        RVCustomSettingUtilTest.testGetDebugLoggingLevel_2();
    }
    @isTest
    private static void testGetDebugLoggingLevel_3() {
        RVCustomSettingUtilTest.testGetDebugLoggingLevel_3();
    }
    @isTest
    private static void testGetDebugLoggingLevel_4() {
        RVCustomSettingUtilTest.testGetDebugLoggingLevel_4();
    }
    @isTest
    private static void testGetDisplayErrors() {
        RVCustomSettingUtilTest.testGetDisplayErrors();
    }
    @isTest
    private static void testGetEmailRecipientForExceptionNotification() {
        RVCustomSettingUtilTest.testGetEmailRecipientForExceptionNotification();
    }
    @isTest
    private static void testGetFiscalYearMode() {
        RVCustomSettingUtilTest.testGetFiscalYearMode();
    }
    @isTest
    private static void testGetLoggingEmailRecipient_1() {
        RVCustomSettingUtilTest.testGetLoggingEmailRecipient_1();
    }
    @isTest
    private static void testGetLoggingEmailRecipient_2() {
        RVCustomSettingUtilTest.testGetLoggingEmailRecipient_2();
    }
    @isTest
    private static void testGetUsePackageTriggerForRVAccount() {
        RVCustomSettingUtilTest.testGetUsePackageTriggerForRVAccount();
    }
    @isTest
    private static void testGetUsePackageTriggerForRVMember() {
        RVCustomSettingUtilTest.testGetUsePackageTriggerForRVMember();
    }
    @isTest
    private static void testGetUsePackageTriggerForSFAccount() {
        RVCustomSettingUtilTest.testGetUsePackageTriggerForSFAccount();
    }
    @isTest
    private static void testGetUsePackageTriggerForSFContact() {
        RVCustomSettingUtilTest.testGetUsePackageTriggerForSFContact();
    }
    @isTest
    private static void testGetUsePackageTriggerForSFLead() {
        RVCustomSettingUtilTest.testGetUsePackageTriggerForSFLead();
    }
    @isTest
    private static void testGetUsePackageTriggerForSFOpportunity() {
        RVCustomSettingUtilTest.testGetUsePackageTriggerForSFOpportunity();
    }
    @isTest
    private static void testLoggingOutput_1() {
        RVCustomSettingUtilTest.testLoggingOutput_1();
    }
    @isTest
    private static void testLoggingOutput_2() {
        RVCustomSettingUtilTest.testLoggingOutput_2();
    }
    @isTest
    private static void testLoggingOutput_3() {
        RVCustomSettingUtilTest.testLoggingOutput_3();
    }
    @isTest
    private static void RVPCCustomSettingCustClassGenTest() {
        RVPCCustomSettingCustClassGenTest.testBehavior();
    }
    @isTest
    private static void RVCustomizeCustomSettingsTest() {
        RVCustomizeCustomSettingsTest.testBehavior();
    }
    @isTest
    private static void RVDebugTest() {
        RVDebugTest.testSubstringSearch();
    }
    @isTest
    private static void RVEmailExceptTest() {
        RVEmailExceptTest.testBehavior();
    }
    @isTest
    private static void RVLogTesttestWriteLogEntry_2() {
        RVLogTest.testWriteLogEntry_2();
    }
    @isTest
    private static void RVLogTesttestWriteLogEntry_1() {
        RVLogTest.testWriteLogEntry_1();
    }
    @isTest
    private static void RVLogTesttestNonUnitTestModeCodePoints() {
        RVLogTest.testNonUnitTestModeCodePoints();
    }
    @isTest
    private static void RVLogTesttestLogStampFilter() {
        RVLogTest.testLogStampFilter();
    }
    @isTest
    private static void RVLogTesttestLoggingOutput() {
        RVLogTest.testLoggingOutput();
    }
    @isTest
    private static void RVLogTesttestLoggingLevel() {
        RVLogTest.testLoggingLevel();
    }
    @isTest
    private static void RVLogTesttestLoggingEnabled() {
        RVLogTest.testLoggingEnabled();
    }
    @isTest
    private static void RVLogTesttestLogFilters() {
        RVLogTest.testLogFilters();
    }
    @isTest
    private static void RVLogTesttestLogEmailRecipient() {
        RVLogTest.testLogEmailRecipient();
    }
    @isTest
    private static void RVLogTesttestLogDisplayRVStaticSettings() {
        RVLogTest.testLogDisplayRVStaticSettings();
    }
    @isTest
    private static void RVLogTesttestFlushLogEntries() {
        RVLogTest.testFlushLogEntries();
    }
    @isTest
    private static void RVLogTesttestEnumerateSObjectList() {
        RVLogTest.testEnumerateSObjectList();
    }
    @isTest
    private static void RVLogTesttestEnumerateQueriedFields() {
        RVLogTest.testEnumerateQueriedFields();
    }
    @isTest
    private static void RVLogTesttestDebug() {
        RVLogTest.testDebug();
    }
    @isTest
    private static void RVObjectStatusesCacheTesttestOpportunityStages() {
        RVObjectStatusesCacheTest.testOpportunityStages();
    }
    @isTest
    private static void RVObjectStatusesCacheTesttestLeadStatuses() {
        RVObjectStatusesCacheTest.testLeadStatuses();
    }
    @isTest
    private static void RVObjectStatusesCacheTesttestIsOpportunityClosedWon() {
        RVObjectStatusesCacheTest.testIsOpportunityClosedWon();
    }
    @isTest
    private static void RVObjectStatusesCacheTesttestIsOpportunityClosedLost() {
        RVObjectStatusesCacheTest.testIsOpportunityClosedLost();
    }
    @isTest
    private static void RVObjectStatusesCacheTesttestGetOppStageForOpen() {
        RVObjectStatusesCacheTest.testGetOppStageForOpen();
    }
    @isTest
    private static void RVObjectStatusesCacheTesttestGetOppStageForClosedWon() {
        RVObjectStatusesCacheTest.testGetOppStageForClosedWon();
    }
    @isTest
    private static void RVObjectStatusesCacheTesttestGetOppStageForClosedLost() {
        RVObjectStatusesCacheTest.testGetOppStageForClosedLost();
    }
    @isTest
    private static void RVObjectStatusesCacheTesttestGetOpportunityConvertStatus() {
        RVObjectStatusesCacheTest.testGetOpportunityConvertStatus();
    }
    @isTest
    private static void RVObjectStatusesCacheTesttestGetLeadStatusForRejected() {
        RVObjectStatusesCacheTest.testGetLeadStatusForRejected();
    }
    @isTest
    private static void RVObjectStatusesCacheTesttestGetLeadStatusForOpenOrClosedNotConverted() {
        RVObjectStatusesCacheTest.testGetLeadStatusForOpenOrClosedNotConverted();
    }
    @isTest
    private static void RVObjectStatusesCacheTesttestGetLeadStatusForOpenNotContacted() {
        RVObjectStatusesCacheTest.testGetLeadStatusForOpenNotContacted();
    }
    @isTest
    private static void RVLoggingConfTesttestBehavior() {
        RVLoggingConfTest.testBehavior();
    }
    @isTest
    private static void RVPCApplyCustomerSettingsTest() {
        RVPCApplyCustomerSettingsTest.testBehavior();
    }
    @isTest
    private static void RVSFAccountTriggerTest() {
        RVSFAccountTriggerTest.testBehavior();
    }
    @isTest
    private static void RVSFContactTriggerTest() {
        RVSFContactTriggerTest.testBehavior();
    }
    @isTest
    private static void RVSFFieldMappingTest() {
        RVSFFieldMappingTest.testGetMappedObjectFor();
    }
    @isTest
    private static void RVSFLinkAndSyncCustomSettingUtilTesttestSetRVStaticSettingValue() {
        RVSFLinkAndSyncCustomSettingUtilTest.testSetRVStaticSettingValue();
    }
    @isTest
    private static void RVSFLinkAndSyncCustomSettingUtilTesttestSetRVSFDCSyncFieldMappingValues() {
        RVSFLinkAndSyncCustomSettingUtilTest.testSetRVSFDCSyncFieldMappingValues();
    }
    @isTest
    private static void RVSFLinkAndSyncCustomSettingUtilTesttestRemoveRVSFDCSyncFieldMappingValues() {
        RVSFLinkAndSyncCustomSettingUtilTest.testRemoveRVSFDCSyncFieldMappingValues();
    }
    @isTest
    private static void RVSFLinkAndSyncCustomSettingUtilTesttestGetUseStandardObjectIntegration() {
        RVSFLinkAndSyncCustomSettingUtilTest.testGetUseStandardObjectIntegration();
    }
    @isTest
    private static void RVSFLinkAndSyncCustomSettingUtilTesttestGetRVContactExistingSFDCFieldAPIName() {
        RVSFLinkAndSyncCustomSettingUtilTest.testGetRVContactExistingSFDCFieldAPIName();
    }
    @isTest
    private static void RVSFLinkAndSyncCustomSettingUtilTesttestGetRVAccountExistingSFDCFieldAPIName() {
        RVSFLinkAndSyncCustomSettingUtilTest.testGetRVAccountExistingSFDCFieldAPIName();
    }
    @isTest
    private static void RVSFLinkAndSyncCustomSettingUtilTesttestGetCustomClassNameForRVSFSync() {
        RVSFLinkAndSyncCustomSettingUtilTest.testGetCustomClassNameForRVSFSync();
    }
    @isTest
    private static void RVSFLinkAndSyncCustomSettingUtilTesttestGetCustomClassNameForRVSFLink() {
        RVSFLinkAndSyncCustomSettingUtilTest.testGetCustomClassNameForRVSFLink();
    }
    @isTest
    private static void RVSFLinkAndSyncCustomSettingUtilTesttestGetCreateNewSFContactsToLink() {
        RVSFLinkAndSyncCustomSettingUtilTest.testGetCreateNewSFContactsToLink();
    }
    @isTest
    private static void RVSFLinkAndSyncCustomSettingUtilTesttestGetCreateNewSFAccountsToLink_2() {
        RVSFLinkAndSyncCustomSettingUtilTest.testGetCreateNewSFAccountsToLink_2();
    }
    @isTest
    private static void RVSFLinkAndSyncCustomSettingUtilTesttestGetCreateNewSFAccountsToLink() {
        RVSFLinkAndSyncCustomSettingUtilTest.testGetCreateNewSFAccountsToLink();
    }
    @isTest
    private static void RVSFLinkAndSyncCustomSettingUtilTesttestgetActiveRequiredFieldSettings() {
        RVSFLinkAndSyncCustomSettingUtilTest.testgetActiveRequiredFieldSettings();
    }
    @isTest
    private static void RVSFLinkAndSyncLogTesttestEnumerateForwardOnlyMappingsTable() {
        RVSFLinkAndSyncLogTest.testEnumerateForwardOnlyMappingsTable();
    }
    @isTest
    private static void RVSFLinkAndSyncLogTesttestEnumerateForwardReverseMappingsTable() {
        RVSFLinkAndSyncLogTest.testEnumerateForwardReverseMappingsTable();
    }
    @isTest
    private static void RVSFLinkAndSyncTestUtilTesttestDisableLinkAndSync() {
        RVSFLinkAndSyncTestUtilTest.testDisableLinkAndSync();
    }
    @isTest
    private static void RVSFLinkAndSyncTestUtilTesttestGetIdSetByFieldName() {
        RVSFLinkAndSyncTestUtilTest.testGetIdSetByFieldName();
    }
    @isTest
    private static void RVSFLinkAndSyncTestUtilTesttestInitializeCustomSettings() {
        RVSFLinkAndSyncTestUtilTest.testInitializeCustomSettings();
    }
    @isTest
    private static void RVSFLinkCustomizationTest() {
        RVSFLinkCustomizationTest.testBehavior();
    }
    @isTest
    private static void RVSFObjectFieldMappingTesttestCreateObjectFieldMapping() {
        RVSFObjectFieldMappingTest.testCreateObjectFieldMapping();
    }
    @isTest
    private static void RVSFObjectFieldMappingTesttestTransferMappedFields() {
        RVSFObjectFieldMappingTest.testTransferMappedFields();
    }
    @isTest
    private static void RVSFObjectFieldMappingTesttestValidateEntry() {
        RVSFObjectFieldMappingTest.testValidateEntry();
    }
    @isTest
    private static void RVSFObjectFieldPairTesttestGetMappingObjectType_1() {
        RVSFObjectFieldPairTest.testGetMappingObjectType_1();
    }
    @isTest
    private static void RVSFObjectFieldPairTesttestGetMappingObjectType_2() {
        RVSFObjectFieldPairTest.testGetMappingObjectType_2();
    }
    @isTest
    private static void RVSFRequiredFieldMappingTest() {
        RVSFRequiredFieldMappingTest.testCreateMappingInstance();
    }
    @isTest
    private static void RVSFSyncCustomizationTest() {
        RVSFSyncCustomizationTest.testBehavior();
    }
    @isTest
    private static void RVSFSyncSoqlReqFieldsTesttestEnforceConditionalFieldValues() {
        RVSFSyncSoqlReqFieldsTest.testEnforceConditionalFieldValues();
    }
    @isTest
    private static void RVSFSyncSoqlReqFieldsTesttestLookupRequiredFields() {
        RVSFSyncSoqlReqFieldsTest.testLookupRequiredFields();
    }
    @isTest
    private static void RVUnitTestCustomizationTest() {
        RVUnitTestCustomizationTest.testBehavior();
    }
    @isTest
    private static void RVUtilTesttestWriteLogEntry() {
        RVUtilTest.testWriteLogEntry();
    }
    @isTest
    private static void RVUtilTesttestGetSObjectFieldSet() {
        RVUtilTest.testGetSObjectFieldSet();
    }
    @isTest
    private static void RVUtilTesttestGetRVExtIdSetByFieldName() {
        RVUtilTest.testGetRVExtIdSetByFieldName();
    }
    @isTest
    private static void RVUtilTesttestGetMappingByExternalId() {
        RVUtilTest.testGetMappingByExternalId();
    }
    @isTest
    private static void RVUtilTesttestGetIdSetByFieldName() {
        RVUtilTest.testGetIdSetByFieldName();
    }
    @isTest
    private static void RVUtilTesttestGetIdListByFieldName() {
        RVUtilTest.testGetIdListByFieldName();
    }
    @isTest
    private static void RVUtilTesttestGetActiveUsers() {
        RVUtilTest.testGetActiveUsers();
    }
    @isTest
    private static void RVUtilTesttestGetActiveUserIdByName() {
        RVUtilTest.testGetActiveUserIdByName();
    }
    @isTest
    private static void testEmailForExceptionNotification() {
        RVEmailTest.testEmailForExceptionNotification();
    }
    @isTest
    private static void testEmailForDebugLogging() {
        RVEmailTest.testEmailForDebugLogging();
    }
    @isTest
    private static void testEmptyEmailRecipient() {
        RVEmailTest.testEmptyEmailRecipient();
    }
    @isTest
    private static void RVDescribeUtilTesttestGetField() {
        RVDescribeUtilTest.testGetField();
    }
    @isTest
    private static void RVDescribeUtilTesttestGetFieldDescribe() {
        RVDescribeUtilTest.testGetFieldDescribe();
    }
    @isTest
    private static void RVDescribeUtilTesttestGetFieldMappingFor() {
        RVDescribeUtilTest.testGetFieldMappingFor();
    }
    @isTest
    private static void RVDescribeUtilTesttestGetFieldType() {
        RVDescribeUtilTest.testGetFieldType();
    }
    @isTest
    private static void RVDescribeUtilTesttestGetSObjectTypeByName() {
        RVDescribeUtilTest.testGetSObjectTypeByName();
    }
    @isTest
    private static void RVDescribeUtilTesttestIsFieldPresent() {
        RVDescribeUtilTest.testIsFieldPresent();
    }
    @isTest
    private static void RVDescribeUtilTesttestIsRVObject() {
        RVDescribeUtilTest.testIsRVObject();
    }
    @isTest
    private static void RVDescribeUtilTesttestLookupObjectField() {
        RVDescribeUtilTest.testLookupObjectField();
    }
*/
}