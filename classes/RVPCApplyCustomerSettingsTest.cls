/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class provides unit test code coverage for the RVPCApplyCustomerSettings class.
 *
 * 1. default settings whose setting values have changed from the default values
 * 2. any new settings that have been introduces since the Reseller View PE package was installed
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
@IsTest @TestVisible
private class RVPCApplyCustomerSettingsTest {
    @TestVisible
    static testMethod void testBehavior() {
        
        RVPCApplyCustomerSettings custerSettings = new RVPCApplyCustomerSettings();
    
        custerSettings.applyCustomerSettings();
    
        PageReference pgRef = custerSettings.goHome();
        System.assertNotEquals(NULL, pgRef);
    }
}