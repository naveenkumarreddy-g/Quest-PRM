/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class provides unit test code coverage for the RVCustomSettingLoaderForFldMappings class.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
@IsTest @TestVisible
private class RVCustomSettingLoaderForFldMappingsTest {

    /***
     * This test verifies that the RVCustomSettingLoaderForFldMappings.LoadDefaultObjectFieldMappings() method will load
     * all default Object field mapping custom settings into the database.
     */
    @IsTest @TestVisible
    static void testLoadDefaultObjectFieldMappings_1() {
        RVTestEngine.initEnvironment();
        
        RVLog.enumerateRVStaticSettings('TestMe.01');
        
        // Verify that default custom settings loaded.
        Map<String, RVSFDCSyncFieldMapping__c> LookupTable = RVSFDCSyncFieldMapping__c.getAll();
        
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_AccountBillingCity));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_AccountBillingCountry));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_AccountBillingPostalCode));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_AccountBillingState));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_AccountBillingStreet));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_AccountBillingToShippingCity));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_AccountBillingToShippingCountry));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_AccountBillingToShippingState));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_AccountBillingToShippingStreet));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_AccountBillingToShippingZip));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_AccountFax));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_AccountName));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_AccountOwner));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_AccountPhone));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_AccountWebsite));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_ContactEmail));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_ContactFax));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_ContactFirstName));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_ContactLastName));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_ContactMailingCity));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_ContactMailingCountry));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_ContactMailingState));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_ContactMailingStreet));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_ContactMailingToOtherCity));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_ContactMailingToOtherCountry));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_ContactMailingToOtherState));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_ContactMailingToOtherStreet));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_ContactMailingToOtherZip));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_ContactMobilePhone));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_ContactOwner));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_ContactPhone));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_ContactPostalCode));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_ContactSalutation));
        System.assertNotEquals(null, LookupTable.get(RVCustomSettingLoaderForFldMappings.DEFAULT_ContactTitle));
    }

    /***
     * This test verifies that the RVCustomSettingLoaderForFldMappings.LoadDefaultObjectFieldMappings() method will load
     * all default Object field mapping custom settings into the database and preserve any existing default settings.
     */
    @IsTest @TestVisible
    private static void testLoadDefaultObjectFieldMappings_2() {
        RVTestEngine.initEnvironment();
        
        final String SettingName = RVCustomSettingLoaderForFldMappings.DEFAULT_AccountBillingCity;
        final String ObjectAField = 'rvpe__RVAccount__c:rvpe__City__c';
        final String ObjectBField = 'Account:BillingCity';
        
        // Verify that no default custom settings are currently present in the Database
        System.assertNotEquals(0, RVSFDCSyncFieldMapping__c.getAll().size());
        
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

    /***
     * This test verifies that the RVCustomSettingLoaderForFldMappings.LoadDefaultObjectFieldMappings() method will load
     * all default Object field mapping custom settings into the database and use a collision name if a mapping already
     * exists that has the same name as a default setting name but uses a different mapping.
     */
    @IsTest @TestVisible
    private static void testLoadDefaultObjectFieldMappings_3() {
        
        final String SettingName = RVCustomSettingLoaderForFldMappings.DEFAULT_AccountBillingCity;
        final String ObjectAField = 'rvpe__RVAccount__c:bogus_city';
        final String ObjectBField = 'Account:bogus_city';
        
        // Insert a mapping for Account City with test values
        RVSFLinkAndSyncCustomSettingUtil.setRVSFDCSyncFieldMappingValues(
            SettingName,     // Custom setting Name
            true,            // Custom setting active?
            ObjectAField,    // Custom setting ObjectAField
            ObjectBField);   // Custom setting ObjectBField
        
        RVTestEngine.initEnvironment();
        
        // Verify that no default custom settings are currently present in the Database
        System.assertNotEquals(0, RVSFDCSyncFieldMapping__c.getAll().size());
        
        RVSFLinkAndSyncLog.enumerateFieldSyncMappingSettings('RVCustomSettingLoaderForFldMappingsTest.testLoadDefaultObjectFieldMappings_3.01');
        
        // Verify that the custom settings is now present in the Database
        RVSFDCSyncFieldMapping__c setting = RVSFDCSyncFieldMapping__c.getAll().get(SettingName);
        System.assertNotEquals(null, setting);
        System.assertEquals(SettingName, setting.Name);
        System.assertEquals(ObjectAField, setting.ObjectAField__c);
        System.assertEquals(ObjectBField, setting.ObjectBField__c);
        
        // Ensure that all default custom settings are loaded into the database.
        new RVCustomSettingLoaderForFldMappings().LoadDefaultObjectFieldMappings();
        
        // Verify that we now have two settings in the database
        setting = RVSFDCSyncFieldMapping__c.getAll().get('Name Collision 1');
        System.assertNotEquals(null, setting);
        
        // Verify that we have a setting with a collision name in the database
        System.assertNotEquals(null, RVSFDCSyncFieldMapping__c.getAll().get('Name Collision 1'));
        
        RVSFLinkAndSyncLog.enumerateFieldSyncMappingSettings('RVCustomSettingLoaderForMappingsTest.testLoadDefaultObjectFieldMappings_3');
    }
}