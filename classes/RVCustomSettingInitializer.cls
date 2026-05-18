/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class provides functionality for initializing custom settings for:
 *
 * -- the Impartner Onboarding Team, after the package is installed initially and before any customization work, and
 * -- the customer, after the package is installed in their production environment and after any customized settings
 *    have been identified by adding a customization Apex class that contains the customized settings.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
global with sharing class RVCustomSettingInitializer {
    // Current list of custom settings whose minimum required settings will be ensured.
    private static List<RVCustomSettingLoaderInf> rvCustomSettingLoaders = new List<RVCustomSettingLoaderInf> {
        new RVCustomSettingLoaderForReqFlds(),      // For "Reseller View Required Fields" settings
        new RVCustomSettingLoaderForCondReqFlds(),  // For "Reseller View Conditional Req Fields" settings
        new RVCustomSettingLoaderForDynamic(),      // For "Reseller View Dynamic Settings" settings
        new RVCustomSettingLoaderForFldMappings(),  // For "Reseller View Field Synch Mapping" settings
        new RVCustomSettingLoaderForStatics()       // For "Reseller View Static Settings" settings
    };

    /***
     * This method will ensure that all minimally required custom settings and their default values are populated
     * in the database.
     */
    global static void populateDefaultCustomSettings() {
        RVLog.debug('RVCustomSettingInitializer.populateDefaultCustomSettings.01', 'Begin...');
        for (RVCustomSettingLoaderInf settingLoader : rvCustomSettingLoaders) {
            RVLog.debug('RVCustomSettingInitializer.populateDefaultCustomSettings.02', 'settingLoader: [' + settingLoader + ']');
            settingLoader.ensureMinimalSettings();
        }
    }

    /***
     * This method applies all customer specific settings to the customer's environment.
     */
    global static void applyCustomerSpecificSettings() {
        RVLog.debug('RVCustomSettingInitializer.applyCustomerSpecificSettings.01', 'Begin...');
        for (RVCustomSettingLoaderInf settingLoader : rvCustomSettingLoaders) {
            RVLog.debug('RVCustomSettingInitializer.applyCustomerSpecificSettings.02', 'settingLoader: [' + settingLoader + ']');
            settingLoader.applyCustomerSpecificSettings();
        }
    }
}