/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class provides unit test code coverage of the RVSFLinkAndSyncCustomSettingUtil class.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
@IsTest @TestVisible
private with sharing class RVSFLinkAndSyncCustomSettingUtilTest {

    @IsTest @TestVisible
    private static void testGetCustomClassNameForRVSFLink() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        // Remove current custom setting
        delete [SELECT Id FROM RVStaticSettings__c WHERE Name = :RVSFLinkAndSyncDefines.SETTING_CustomClassNameRVSFLink];

        // Replace with same custom setting but with a different value
        insert
            new RVStaticSettings__c(
                Name = RVSFLinkAndSyncDefines.SETTING_CustomClassNameRVSFLink,
                Value__c = RVSFLinkAndSyncDefines.CLASSNAME_RVSFLinkCustomizationClassName);

        final String className = RVSFLinkAndSyncCustomSettingUtil.getCustomClassNameForRVSFLink();
        System.assertEquals(RVSFLinkAndSyncDefines.CLASSNAME_RVSFLinkCustomizationClassName, className);
    }

    @IsTest @TestVisible
    private static void testGetCustomClassNameForRVSFSync() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        // Remove current custom setting
        delete [SELECT Id FROM RVStaticSettings__c WHERE Name = :RVSFLinkAndSyncDefines.SETTING_CustomClassNameRVSFSync];

        // Replace with same custom setting but with a different value
        insert
            new RVStaticSettings__c(
                Name = RVSFLinkAndSyncDefines.SETTING_CustomClassNameRVSFSync,
                Value__c = RVSFLinkAndSyncDefines.CLASSNAME_RVSFSyncCustomizationClassName);

        final String className = RVSFLinkAndSyncCustomSettingUtil.getCustomClassNameForRVSFSync();
        System.assertEquals(RVSFLinkAndSyncDefines.CLASSNAME_RVSFSyncCustomizationClassName, className);
    }

    /***
     * Returns true if the customer wants to create and link new standard SFDC Accounts
     * whenever new RV Accounts are created.
     */
    @IsTest @TestVisible
    private static void testGetCreateNewSFAccountsToLink() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        Test.startTest();

        // This is the expected default setting value
        System.assertEquals(true, RVSFLinkAndSyncCustomSettingUtil.getCreateNewSFAccountsToLink());

        // Set the setting to false then verify
        RVCustomSettingUtil.setRVStaticSettingValue(RVSFLinkAndSyncDefines.SETTING_CreateNewSFDCAccountsToLink, 'false');
        System.assertEquals(false, RVSFLinkAndSyncCustomSettingUtil.getCreateNewSFAccountsToLink());

        Test.stopTest();
    }

    /***
     * Returns true if the customer wants to create and link new standard SFDC Contacts
     * whenever new RV Contacts are created.
     */
    @IsTest @TestVisible
    private static void testGetCreateNewSFContactsToLink() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        Test.startTest();

        // This is the expected default setting value
        System.assertEquals(true, RVSFLinkAndSyncCustomSettingUtil.getCreateNewSFContactsToLink());

        // Set the setting to false then verify
        RVCustomSettingUtil.setRVStaticSettingValue(RVSFLinkAndSyncDefines.SETTING_CreateNewSFDCContactsToLink, 'false');
        System.assertEquals(false, RVSFLinkAndSyncCustomSettingUtil.getCreateNewSFContactsToLink());

        Test.stopTest();
    }

    /***
     * Returns true if the customer wants to create and link new SF objects
     * whenever new RV objects are created.
     */
    @IsTest @TestVisible
    private static void testGetCreateNewSFAccountsToLink_2() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        RVCustomSettingUtil.setRVStaticSettingValue(RVSFLinkAndSyncDefines.SETTING_CreateNewSFDCAccountsToLink, 'false');

        Test.startTest();

        System.assertEquals(false, RVSFLinkAndSyncCustomSettingUtil.getCreateNewSFAccountsToLink());

        Test.stopTest();
    }

    @IsTest @TestVisible
    private static void testSetRVStaticSettingValue() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        String TstSettingValue = RVSFLinkAndSyncCustomSettingUtil.getCustomClassNameForRVSFSync();
        System.assertEquals(RVSFLinkAndSyncDefines.CLASSNAME_RVSFSyncCustomizationClassName, TstSettingValue);

        Test.startTest();

        String TstSettingNewValue = 'CustomizeSomething';
        RVCustomSettingUtil.setRVStaticSettingValue(RVSFLinkAndSyncDefines.SETTING_CustomClassNameRVSFSync, TstSettingNewValue);

        TstSettingValue = RVSFLinkAndSyncCustomSettingUtil.getCustomClassNameForRVSFSync();
        System.assertEquals(TstSettingNewValue, TstSettingValue);

        Test.stopTest();
    }

    /***
     * This setting value determines the API name of the Reseller View Existing SFDC Object field for RV Account.
     * If the setting is not present then the default value returned is: "Existing_SFDC_Object_Id__c"
     */
    @IsTest @TestVisible
    private static void testGetRVAccountExistingSFDCFieldAPIName() {

        final String expectedValue_1 = 'Existing_SFDC_Object_Id__c';
        final String expectedValue_2 = 'Existing_SFDC_Account_Id__c';

        // Test default value when setting is not present
        System.assertEquals(expectedValue_1, RVSFLinkAndSyncCustomSettingUtil.getRVAccountExistingSFDCFieldAPIName());

        // This will load the minimal required custom settings
        RVSFLinkAndSyncTestUtil.initEnvironment();

        RVCustomSettingUtil.setRVStaticSettingValue(
            RVSFLinkAndSyncDefines.SETTING_RVAccountExistingSFDCFieldAPIName,
            expectedValue_2);

        // Test return value when setting is present
        System.assertEquals(expectedValue_2, RVSFLinkAndSyncCustomSettingUtil.getRVAccountExistingSFDCFieldAPIName());
    }

    /***
     * This setting value determines the API name of the Reseller View Existing SFDC Object field for RV Member.
     * If the setting is not present then the default value returned is: "Existing_SFDC_Object_Id__c"
     */
    @IsTest @TestVisible
    private static void testGetRVContactExistingSFDCFieldAPIName() {

        final String expectedValue_1 = 'Existing_SFDC_Object_Id__c';
        final String expectedValue_2 = 'Existing_SFDC_Contact_Id__c';

        // Test default value when setting is not present
        System.assertEquals(expectedValue_1, RVSFLinkAndSyncCustomSettingUtil.getRVMemberExistingSFDCFieldAPIName());

        // This will load the minimal required custom settings
        RVSFLinkAndSyncTestUtil.initEnvironment();

        RVCustomSettingUtil.setRVStaticSettingValue(
            RVSFLinkAndSyncDefines.SETTING_RVMemberExistingSFDCFieldAPIName,
            expectedValue_2);

        // Test return value when setting is present
        System.assertEquals(expectedValue_2, RVSFLinkAndSyncCustomSettingUtil.getRVMemberExistingSFDCFieldAPIName());
    }

    /***
     * Finds and returns the Id of record type that matches the ResellerView custom setting
     * and sObject name. Otherwise, returns null.
     ***/
//    @IsTest @TestVisible
//    private static void testGetRecordTypeIdBySObjectType() {
//        RVSFLinkAndSyncTestUtil.initEnvironment();
//
//        Test.startTest();
//
//        Id recTypeId = RVSFLinkAndSyncCustomSettingUtil.getRecordTypeIdBySObjectType('Account');
//        System.assertNotEquals(null, recTypeId);
//
//        recTypeId = RVSFLinkAndSyncCustomSettingUtil.getRecordTypeIdBySObjectType('Contact');
//        System.assertNotEquals(null, recTypeId);
//
//        Test.stopTest();
//    }

    @IsTest @TestVisible
    private static void testSetRVSFDCSyncFieldMappingValues() {

        final String SettingName = RVCustomSettingLoaderForFldMappings.DEFAULT_AccountBillingCity;
        final String ObjectAField = 'rvpe__RVAccount__c:rvpe__City__c';
        final String ObjectBField = 'Account:BillingCity';

        // Verify that no default custom settings are currently present in the Database
        System.assertEquals(0, RVSFDCSyncFieldMapping__c.getAll().size());

        // Insert a mapping for Account City with test values
        RVSFLinkAndSyncCustomSettingUtil.setRVSFDCSyncFieldMappingValues(
            SettingName,     // Custom setting Name
            true,            // Custom setting active?
            ObjectAField,    // Custom setting ObjectAField
            ObjectBField);   // Custom setting ObjectBField

        // Verify that the custom settings is now present in the Database
        RVSFDCSyncFieldMapping__c setting = RVSFDCSyncFieldMapping__c.getAll().get(SettingName);
        System.assertNotEquals(null, setting);

        // Ensure that all default custom settings are loaded into the database.
        new RVCustomSettingLoaderForFldMappings().LoadDefaultObjectFieldMappings();

        // Verify that the setting has preserved its test values (has not been overwritten by the
        // LoadDefaultObjectFieldMappings() method)
        setting = RVSFDCSyncFieldMapping__c.getAll().get(SettingName);
        System.assertEquals(ObjectAField, setting.ObjectAField__c);
        System.assertEquals(ObjectBField, setting.ObjectBField__c);

        // Set the setting to inactive
        RVSFLinkAndSyncCustomSettingUtil.setRVSFDCSyncFieldMappingValues(
            SettingName,     // Custom setting Name
            false,           // Custom setting active?
            ObjectAField,    // Custom setting ObjectAField
            ObjectBField);   // Custom setting ObjectBField

        // Verify that the setting has been de-activated.
        setting = RVSFDCSyncFieldMapping__c.getAll().get(SettingName);
        System.assertEquals(false, setting.Active__c);

        // Ensure that all default custom settings are loaded into the database.
        new RVCustomSettingLoaderForFldMappings().LoadDefaultObjectFieldMappings();

        // Verify that the setting has preserved its test values (is still de-activated)
        setting = RVSFDCSyncFieldMapping__c.getAll().get(SettingName);
        System.assertEquals(false, setting.Active__c);
        System.assertEquals(ObjectAField, setting.ObjectAField__c);
        System.assertEquals(ObjectBField, setting.ObjectBField__c);
    }

    @IsTest @TestVisible
    private static void testgetActiveRequiredFieldSettings() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        List<RVSFDCSyncRequiredFields__c> settings = RVSFLinkAndSyncCustomSettingUtil.getActiveRequiredFieldSettings();
        System.assertNotEquals(null, settings);
        System.assertEquals(false, settings.isEmpty());
    }

    @IsTest @TestVisible
    private static void testGetUseStandardObjectIntegration() {
        RVSFLinkAndSyncTestUtil.initEnvironment();

        Boolean testValue = RVSFLinkAndSyncCustomSettingUtil.getUseStandardObjectIntegration();
        // The default setting value is true
        System.assertEquals(true, RVSFLinkAndSyncCustomSettingUtil.getUseStandardObjectIntegration());
    }

    @IsTest @TestVisible
    private static void testRemoveRVSFDCSyncFieldMappingValues() {

        final String SettingName = RVCustomSettingLoaderForFldMappings.DEFAULT_AccountBillingCity;
        final String ObjectAField = 'rvpe__RVAccount__c:rvpe__City__c';
        final String ObjectBField = 'Account:BillingCity';

        // Verify that no default custom settings are currently present in the Database
        System.assertEquals(0, RVSFDCSyncFieldMapping__c.getAll().size());

        Test.startTest();

        // Insert a mapping for Account City with test values
        RVSFLinkAndSyncCustomSettingUtil.setRVSFDCSyncFieldMappingValues(
            SettingName,     // Custom setting Name
            true,            // Custom setting active?
            ObjectAField,    // Custom setting ObjectAField
            ObjectBField);   // Custom setting ObjectBField

        // Verify that the custom settings is now present in the Database
        RVSFDCSyncFieldMapping__c setting = RVSFDCSyncFieldMapping__c.getAll().get(SettingName);
        System.assertNotEquals(null, setting);

        Test.stopTest();

        // Verify that the custom settings is no longer present in the Database
        RVSFLinkAndSyncCustomSettingUtil.removeRVSFDCSyncFieldMappingValues(settingName);
        setting = RVSFDCSyncFieldMapping__c.getAll().get(SettingName);
        System.assertEquals(null, setting);
    }
}