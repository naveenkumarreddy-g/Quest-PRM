/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class provides unit test code coverage for the RVCustomSettingInitializer class.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
@IsTest @TestVisible
private class RVCustomSettingInitializerTest {
    @IsTest @TestVisible
    private static void testEnsureCustomSettingIntegrity() {
        // First, ensure that no settings exist in either the "Reseller View Static Settings" or the
        // "Reseller View Field Synch Mapping" custom settings.
        final Integer initialStaticSettingsCount = RVStaticSettings__c.getAll().size();
        System.assertEquals(0, RVSFDCSyncFieldMapping__c.getAll().size());
        
        RVCustomSettingInitializer.populateDefaultCustomSettings();
        
        System.assertEquals(RVCustomSettingLoaderForStatics.ExpectedRVStaticSettings.size() + initialStaticSettingsCount, RVStaticSettings__c.getAll().size());
        System.assertNotEquals(0, RVSFDCSyncFieldMapping__c.getAll().size());
    }
    
    @IsTest @TestVisible
    private static void testApplyCustomerSpecificSettings() {
        RVTestEngine.initEnvironment();
    
        // This renames the RV static setting customization class for custom settings to the "dummy" customization class
        // to which to send customization events for this test inside of the managed package (the "dummy" customization
        // class is inside of the managed package).
        RVCustomSettingUtil.setRVStaticSettingValue(
            RVDefines.SETTING_RVCustomSettingCustomizationClassName,
            RVDefines.CLASSNAME_RVCustomSettingCustomizationClassNameDummy);
    
        // We can expect to see the "Fiscal Year Mode" setting with an initial default value of "STANDARD".
        System.assertEquals(RVDefines.VALUE_FiscalYearModeStandard, RVStaticSettings__c.getAll().get(RVDefines.SETTING_FiscalYearMode).Value__c);
    
        Test.startTest();
        
        RVCustomSettingInitializer.applyCustomerSpecificSettings();
        
        Test.stopTest();
    
        // We can now expect (using the RVCustomSettingCustomizationDummy class as the customization class) to see the
        // "Fiscal Year Mode" setting with a value of "CUSTOM_BY_YEAR_NAME".
        System.assertEquals(RVDefines.VALUE_FiscalYearModeCustomByYearName, RVStaticSettings__c.getAll().get(RVDefines.SETTING_FiscalYearMode).Value__c);
    }
}