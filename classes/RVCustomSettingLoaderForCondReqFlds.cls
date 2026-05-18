/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class defines object field mapping definitions for the default object field mappings that are expected to be
 * present in the, "Reseller View Conditional Req Fields" custom setting.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
public with sharing class RVCustomSettingLoaderForCondReqFlds implements RVCustomSettingLoaderInf {

    // ===== Public Accessor BEGIN ====================================================================================

    /***
     * Ensure that the custom setting has the minimum required entries and default values.
     */
    public void ensureMinimalSettings() {
    }

    /***
     * Ensure that the custom setting has any customized entry values the customer's environment requires.  To date we
     * do not pre-popuate this setting with any values so we will never be updating settings here; only inserting them.
     */
    public void applyCustomerSpecificSettings() {
        List<RVSFDCSyncConditionalRequiredFields__c> customerSettings =
            RVCustomSettingCustomization.onEventGetSettingsForRVSFDCSyncConditionalRequiredFields();

        RVLog.enumerateSObjectList('RVCustomSettingLoaderForCondReqFlds.applyCustomerSpecificSettings.01 Settings Unique to Customer Environment', customerSettings);

        if (!(customerSettings == null || customerSettings.isEmpty())) {
            List<RVSFDCSyncConditionalRequiredFields__c> settingsToInsert = new List<RVSFDCSyncConditionalRequiredFields__c>();

            for (RVSFDCSyncConditionalRequiredFields__c customerSetting : customerSettings) {
                RVSFDCSyncConditionalRequiredFields__c liveSetting = RVSFDCSyncConditionalRequiredFields__c.getAll().get(customerSetting.Name);

                RVLog.debug('RVCustomSettingLoaderForCondReqFlds.applyCustomerSpecificSettings.02_1', 'customerSetting: ' + customerSetting);
                RVLog.debug('RVCustomSettingLoaderForCondReqFlds.applyCustomerSpecificSettings.02_2', 'liveSetting: ' + liveSetting);

                if (liveSetting == null) {  // Setting exists.  Update only if any setting values are different.
                    RVLog.debug('RVCustomSettingLoaderForCondReqFlds.applyCustomerSpecificSettings.03', 'Setting missing; add it: ' + customerSetting);
                    settingsToInsert.add(customerSetting);
                }
            }

            if (!settingsToInsert.isEmpty()) {
                insert settingsToInsert;
            }
        }
    }

    // ===== Public Accessor END ======================================================================================
}