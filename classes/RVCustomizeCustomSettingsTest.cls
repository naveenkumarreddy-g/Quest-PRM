/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class provides unit test code coverage for the RVCustomizeCustomSettings class.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
@IsTest @TestVisible
private class RVCustomizeCustomSettingsTest {
    
    private static RVUserData userData = new RVUserData();
    @TestVisible
    static testMethod void testBehavior() {
        RVCustomizeCustomSettings customizationClass = new RVCustomizeCustomSettings();
        
        customizationClass.onEventGetSettingsForRVSFDCSyncRequiredFields(userData);
        customizationClass.onEventGetSettingsForRVSFDCSyncConditionalRequiredFields(userData);
        customizationClass.onEventGetSettingsForRVDynamicSettings(userData);
        customizationClass.onEventGetSettingsForRVSFDCSyncFieldMapping(userData);
        customizationClass.onEventGetSettingsForRVStaticSettings(userData);
    }
}