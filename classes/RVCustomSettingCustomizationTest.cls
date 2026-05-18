/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 *  This class provides unit test code coverage for an Apex customization class that implements the
 *  RVCustomSettingCustomizationInf interface. This unit test will run inside of the managed package.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
@IsTest @TestVisible
private class RVCustomSettingCustomizationTest {
    @TestVisible
    static testMethod void testBehavior() {
        // Load only the minimally required custom settings for this test.  This will avoid loading settings like
        // required fields, conditionally required fields or the dynamic settings which, to date, will have no
        // values for an initial package installation.
        RVCustomSettingInitializer.populateDefaultCustomSettings();
        
        // This will load the static settings for the unit test customization class and the unit test logging conf class
        RVTestEngine.initializeRVStaticSettings();
        
        // This renames the RV static setting customization class for custom settings to the "dummy" customization class
        // to which to send customization events for this test inside of the managed package (the "dummy" customization
        // class is inside of the managed package).
        RVCustomSettingUtil.setRVStaticSettingValue(
            RVDefines.SETTING_RVCustomSettingCustomizationClassName,
            RVDefines.CLASSNAME_RVCustomSettingCustomizationClassNameDummy);
        
        RVUserData userData = RVCustomSettingCustomization.UserData;
        
        //---- Test 1 ----------------------------------------------------------------------------
        
        /***
         * This custom setting is used to set required field values to a default, non-conditional value in standard SFDC
         * objects during the RV-to-SF link integrity enforcement process whenever a standard SFDC object is created to
         * link to a Reseller View object.
         */
        List<RVSFDCSyncRequiredFields__c> settingsRVSFDCSyncRequiredFields = RVCustomSettingCustomization.onEventGetSettingsForRVSFDCSyncRequiredFields();
        System.assertNotEquals(null, settingsRVSFDCSyncRequiredFields);
        System.assertEquals(4, settingsRVSFDCSyncRequiredFields.size());
        
        //---- Test 2 ----------------------------------------------------------------------------
        
        /***
         * This custom setting is used to conditionally set field values in standard SFDC objects that are created during
         * the RV-to-SF link integrity enforcement process.
         */
        List<RVSFDCSyncConditionalRequiredFields__c> settingsRVSFDCSyncConditionalRequiredFields = RVCustomSettingCustomization.onEventGetSettingsForRVSFDCSyncConditionalRequiredFields();
        System.assertNotEquals(null, settingsRVSFDCSyncConditionalRequiredFields);
        System.assertEquals(4, settingsRVSFDCSyncConditionalRequiredFields.size());
        
        //---- Test 3 ----------------------------------------------------------------------------
        
        /***
         * These are dynamic settings that are determined by User, Profile or Organization defaults.
         */
        List<RVDynamicSettings__c> settingsRVDynamicSettings = RVCustomSettingCustomization.onEventGetSettingsForRVDynamicSettings();
        System.assertNotEquals(null, settingsRVDynamicSettings);
        System.assertEquals(1, settingsRVDynamicSettings.size());
        
        //---- Test 4 ----------------------------------------------------------------------------
        
        /***
         * This custom setting controls the behavior of synchronization of field values between Reseller View and SFDC
         * standard objects by mapping which field values will be transferred whenever updates occur.
         */
        List<RVSFDCSyncFieldMapping__c> settingsRVSFDCSyncFieldMapping = RVCustomSettingCustomization.onEventGetSettingsForRVSFDCSyncFieldMapping();
        System.assertNotEquals(null, settingsRVSFDCSyncFieldMapping);
        System.assertEquals(6, settingsRVSFDCSyncFieldMapping.size());
        
        //---- Test 5 ----------------------------------------------------------------------------
        
        /***
         * These settings are static and are required independent of user, profile or organization. You may change any
         * setting values. These settings will never have NEW values. We will only be modifying setting values here. In
         * this case the Description__c field is not necessary to include; however, the Name and Value__c fields are
         * required.  If these fields are missing an exception may be thrown.
         */
        List<RVStaticSettings__c> settingsRVStaticSettings = RVCustomSettingCustomization.onEventGetSettingsForRVStaticSettings();
        System.assertNotEquals(null, settingsRVStaticSettings);
        System.assertEquals(7, settingsRVStaticSettings.size());
    }
}