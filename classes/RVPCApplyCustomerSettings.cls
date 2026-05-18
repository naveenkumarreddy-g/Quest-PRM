/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class serves as a page controller for the reconciliation of the default custom settings in a customer's SFDC
 * environment after the Reseller View PE manage package has been installed and:
 *
 * 1. default settings whose setting values have changed from the default values
 * 2. any new settings that have been introduces since the Reseller View PE package was installed
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
global with sharing class RVPCApplyCustomerSettings {
    // Contstructor
    public RVPCApplyCustomerSettings() {
    }

    global PageReference applyCustomerSettings() {
        RVLog.debug('RVPCApplyCustomerSettings.applyCustomerSettings', 'Calling...');
        RVCustomSettingInitializer.applyCustomerSpecificSettings();
        return null;
    }

    global PageReference goHome() {
        return new PageReference(System.URL.getSalesforceBaseUrl().toExternalForm());
    }
}