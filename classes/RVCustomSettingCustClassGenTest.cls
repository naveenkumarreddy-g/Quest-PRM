/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class will provides unit test code coveraage for the RVCustomSettingCustClassGen class.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
@IsTest @TestVisible
private class RVCustomSettingCustClassGenTest {
    
    @IsTest @TestVisible
    private static void testGetRVSFDCSyncFieldMappingDeltas() {
        RVSFLinkAndSyncTestUtil.initEnvironment();
        RVCustomSettingInitializer.populateDefaultCustomSettings();
    
        // These new settings should now be in the database
        System.assertNotEquals(null, RVSFDCSyncRequiredFields__c.getAll().get('SF Account Rating'));
        System.assertNotEquals(null, RVSFDCSyncRequiredFields__c.getAll().get('SF Account Web Site'));
        System.assertNotEquals(null, RVSFDCSyncRequiredFields__c.getAll().get('SF Contact Languages'));
        System.assertNotEquals(null, RVSFDCSyncRequiredFields__c.getAll().get('SF Contact Lead Source'));
    
        // This renames the RV static setting customization class for custom settings to the "dummy" customization class
        // to which to send customization events for this test inside of the managed package (the "dummy" customization
        // class is inside of the managed package).
        RVCustomSettingUtil.setRVStaticSettingValue(
            RVDefines.SETTING_RVCustomSettingCustomizationClassName,
            RVDefines.CLASSNAME_RVCustomSettingCustomizationClassNameDummy);
        
        RVCustomSettingInitializer.applyCustomerSpecificSettings();
    
        // These settings should now be in the database
        System.assertNotEquals(null, RVStaticSettings__c.getAll().get('Customization Class for Logging Conf'));
        System.assertEquals('RVUnitTestLoggingConf', RVStaticSettings__c.getAll().get('Customization Class for Logging Conf').Value__c);

        RVCustomSettingCustClassGen.generateCustomerSettingsCustomizationClass();
    }
}