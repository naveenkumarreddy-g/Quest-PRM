/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class defines object field mapping definitions for the default object field mappings that are expected to be
 * present in the, "Reseller View Field Synch Mapping" custom setting.
 *
 * The LoadDefaultObjectFieldMappings() method guarantees that the RVSFDCSyncFieldMapping__c custom setting contains
 * the minimum default Object field mappings in order to run Standard Object Integration without having to load any
 * custom settings (unless other settings need to be added for customization purposes). Any default settings the
 * customer chooses to delete will simply be restored.  Prior to the next field synchronization, whatever default custom
 * settings are missing from the RVSFDCSyncFieldMapping__c setting will be loaded into the settings (into the database).
 * Customers can always deactivate whatever Object field mappings they do not want to use.  However, they will always
 * have the default settings.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
public with sharing class RVCustomSettingLoaderForStatics implements RVCustomSettingLoaderInf {

    // This is the table of valid "Reseller View Static Settings" settings, minus the Logging settings which we would
    // rather hide from customers.  These are the exact settings that will be loaded into the database.  All setting
    // default values and descriptions are defined here.
    public static final List<RVStaticSettings__c> ExpectedRVStaticSettings = new List<RVStaticSettings__c> {

        new RVStaticSettings__c(Name = RVDefines.SETTING_FiscalYearMode, Value__c = 'STANDARD', Description__c = 'A value of STANDARD uses the standard fiscal year. A value of CUSTOM_BY_YEAR_NAME uses a custom fiscal year definition for the current year. A value of CUSTOM_BY_NAME:<name> uses a named fiscal year definition (separated by colon). Default: STANDARD.'),
        new RVStaticSettings__c(Name = RVDefines.SETTING_FiscalYearPrefix, Value__c = 'PREFIX_FISCAL', Description__c = 'Displays the fiscal year name prefix in a localizable string, as either "Fiscal" or "Calendar", for example, "Fiscal Year" or "Calendar Year".  Possible values are PREFIX_FISCAL and PREFIX_CALENDAR. Default: PREFIX_FISCAL'),
        new RVStaticSettings__c(Name = RVSFLinkAndSyncDefines.SETTING_AccountRecordTypeName, Value__c = 'Partner', Description__c = 'The Name of the Partner SFDC Account record type, if used. Does not apply to Salesforce Professional Edition.'),
        new RVStaticSettings__c(Name = RVSFLinkAndSyncDefines.SETTING_AutoRefreshFieldMappings, Value__c = 'FALSE', Description__c = 'A value of TRUE automatically populates any default "Reseller View Field Synch Mapping" field mapping custom settings that may be missing whenever Reseller View objects are linked to SFDC objects or whenever these objects are modified. Default: FALSE'),
        new RVStaticSettings__c(Name = RVSFLinkAndSyncDefines.SETTING_ContactRecordTypeName, Value__c = 'NAM_EMEA_LAT_APAC', Description__c = 'The Name of the Partner Contact SFDC Contact record type, if used. Does not apply to Salesforce Professional Edition.'),
        new RVStaticSettings__c(Name = RVSFLinkAndSyncDefines.SETTING_CreateNewSFDCAccountsToLink, Value__c = 'TRUE', Description__c = 'A value of TRUE creates new standard SFDC Accounts to link to Reseller View Accounts.  A value of FALSE will attempt to link existing standard SFDC Accounts of the same name but will not create new ones. Default: TRUE.'),
        new RVStaticSettings__c(Name = RVSFLinkAndSyncDefines.SETTING_CreateNewSFDCContactsToLink, Value__c = 'TRUE', Description__c = 'A value of TRUE creates new standard SFDC Contacts to link to Reseller View Members.  A value of FALSE will attempt to link existing standard SFDC Contacts of the same name but will not create new ones. Default: TRUE.'),
        new RVStaticSettings__c(Name = RVSFLinkAndSyncDefines.SETTING_CustomClassNameRVSFLink, Value__c = 'RVCustomizeRVSFLink', Description__c = 'Use this class name if providing an Apex customization class to configure Reseller View object creation and SFDC object Linking to run successfully in this SFDC environment. Class must implement RVSFLinkCustomClassInterface. Ignored if class not present.'),
        new RVStaticSettings__c(Name = RVSFLinkAndSyncDefines.SETTING_CustomClassNameRVSFSync, Value__c = 'RVCustomizeRVSFSync', Description__c = 'Use this class name if providing an Apex customization class to configure the Reseller View to SFDC object field synchronization to run successfully in this SFDC environment. Class must implement RVSFSyncCustomClassInterface. Ignored if class not present.'),
        new RVStaticSettings__c(Name = RVSFLinkAndSyncDefines.SETTING_LinkExistingSFDCAccountsByName, Value__c = 'FALSE', Description__c = 'A value of TRUE links existing standard SFDC Accounts to Reseller View Accounts by matching Account name if "SOI Create New SFDC Accounts to Link" is FALSE.  A value of FALSE will leave any SFDC Account with a matching name unlinked. Default: TRUE.'),
        new RVStaticSettings__c(Name = RVSFLinkAndSyncDefines.SETTING_LinkExistingSFDCContactsByName, Value__c = 'FALSE', Description__c = 'A value of TRUE links existing standard SFDC Contacts to Reseller View Members by matching Member/Contact name if "SOI Create New SFDC Contacts to Link" is FALSE.  A value of FALSE will leave any SFDC Contact with a matching name unlinked. Default: TRUE.'),
        new RVStaticSettings__c(Name = RVSFLinkAndSyncDefines.SETTING_UseObjectFieldSynchronization, Value__c = 'TRUE', Description__c = 'A value of TRUE copies the field values of objects/fields mapped with the "Reseller View Field Synch Mapping" field mapping custom settings whenever Reseller View objects are linked to SFDC objects or whenever these objects are modified. Default: TRUE'),
        new RVStaticSettings__c(Name = RVSFLinkAndSyncDefines.SETTING_UseStandardObjectIntegration, Value__c = 'TRUE', Description__c = 'A value of TRUE enables the Standard Object Integration functionality that enforces linkage between Reseller Vew and SFDC standard objects. Default: TRUE'),
        new RVStaticSettings__c(Name = RVSFLinkAndSyncDefines.SETTING_RVAccountExistingSFDCFieldAPIName, Value__c = 'Existing_SFDC_Object_Id__c', Description__c = 'A value that specifies the API name of the Reseller View Existing SFDC Object field for the RV Account object. Default: "Existing_SFDC_Object_Id__c"'),
        new RVStaticSettings__c(Name = RVSFLinkAndSyncDefines.SETTING_RVMemberExistingSFDCFieldAPIName, Value__c = 'Existing_SFDC_Object_Id__c', Description__c = 'A value that specifies the API name of the Reseller View Existing SFDC Object field for the RV Member object. Default: "Existing_SFDC_Object_Id__c"'),
        new RVStaticSettings__c(Name = RVDefines.SETTING_UsePackageTriggerForRVAccount, Value__c = 'TRUE', Description__c = 'A value of TRUE initiates Impartner software logic related to Reseller View Account objects via a trigger in the Impartner managed package.  A value of FALSE passes control to a trigger outside of the managed package. Default: TRUE.'),
        new RVStaticSettings__c(Name = RVDefines.SETTING_UsePackageTriggerForRVMember, Value__c = 'TRUE', Description__c = 'A value of TRUE initiates Impartner software logic related to Reseller View Member objects via a trigger in the Impartner managed package.  A value of FALSE passes control to a trigger outside of the managed package. Defauilt: TRUE.'),
        new RVStaticSettings__c(Name = RVDefines.SETTING_UsePackageTriggerForSFAccount, Value__c = 'TRUE', Description__c = 'A value of TRUE initiates Impartner software logic related to SFDC Account objects via a trigger in the Impartner managed package.  A value of FALSE passes control to a trigger outside of the managed package. Default: TRUE.'),
        new RVStaticSettings__c(Name = RVDefines.SETTING_UsePackageTriggerForSFContact, Value__c = 'TRUE', Description__c = 'A value of TRUE initiates Impartner software logic related to SFDC Contact objects via a trigger in the Impartner managed package.  A value of FALSE passes control to a trigger outside of the managed package. Default: TRUE.'),
        new RVStaticSettings__c(Name = RVDefines.SETTING_UsePackageTriggerForSFLead, Value__c = 'TRUE', Description__c = 'A value of TRUE initiates Impartner software logic related to SFDC Lead objects via a trigger in the Impartner managed package.  A value of FALSE passes control to a trigger outside of the managed package. Default: TRUE.'),
        new RVStaticSettings__c(Name = RVDefines.SETTING_UsePackageTriggerForSFOpportunity, Value__c = 'TRUE', Description__c = 'A value of TRUE initiates Impartner software logic related to SFDC Opportunity objects via a trigger in the Impartner managed package.  A value of FALSE passes control to a trigger outside of the managed package. Default: TRUE.')

    };

    // These are custom settings that Impartner uses for debugging and trouble-shooting.  We don't want our customers
    // to have access to or even know about these settings so, if any of these settings have been added in a sandbox
    // environmenbt to faciliate the configuration of the managed package do not include them in the Apex customiation
    // class.
    public static final Map<String, RVStaticSettings__c> LookupExcludedRVStaticSettings = new Map<String, RVStaticSettings__c> {
        RVDefines.SETTING_DebugLoggingMaxEmails => new RVStaticSettings__c(Name = RVDefines.SETTING_DebugLoggingMaxEmails, Value__c = ''),
        RVDefines.SETTING_DebugLoggingEmailRecipient => new RVStaticSettings__c(Name = RVDefines.SETTING_DebugLoggingEmailRecipient, Value__c = ''),
        RVDefines.SETTING_DebugLoggingEnabled => new RVStaticSettings__c(Name = RVDefines.SETTING_DebugLoggingEnabled, Value__c = ''),
        RVDefines.SETTING_DebugLoggingStamps => new RVStaticSettings__c(Name = RVDefines.SETTING_DebugLoggingStamps, Value__c = ''),
        RVDefines.SETTING_DebugLoggingLevel => new RVStaticSettings__c(Name = RVDefines.SETTING_DebugLoggingLevel, Value__c = ''),
        RVDefines.SETTING_DebugLoggingOutput => new RVStaticSettings__c(Name = RVDefines.SETTING_DebugLoggingOutput, Value__c = '')
    };

    // ===== Public Accessor BEGIN ====================================================================================

    /***
     * Ensure that the custom setting has the minimum required entries and default values.
     */
    public void ensureMinimalSettings() {
        loadMinimalSettings();
    }

    /***
     * Ensure that the custom setting has any customized entry values the customer's environment requires.
     */
    public void applyCustomerSpecificSettings() {
        applyCustomerSettings();
    }

    // ===== Public Accessor END ======================================================================================

    private void applyCustomerSettings() {
        // The "Reseller View Static Settings" settings will never have NEW settings. Therefore, we will only be
        // updating currently existing settings to a different value or inserting settings that may be currently
        // missing from the database, unless settings are missing.
        List<RVStaticSettings__c> customerSettings = RVCustomSettingCustomization.onEventGetSettingsForRVStaticSettings();

        if (!(customerSettings == null || customerSettings.isEmpty())) {
            List<RVStaticSettings__c> settingsToUpdate = new List<RVStaticSettings__c>();
            List<RVStaticSettings__c> settingsToInsert = new List<RVStaticSettings__c>();

            for (RVStaticSettings__c customerSetting : customerSettings) {
                RVStaticSettings__c liveSetting = RVStaticSettings__c.getAll().get(customerSetting.Name);

                RVLog.debug('RVCustomSettingLoaderForStatics.applyCustomerSpecificSettings.02_1', 'customerSetting: ' + customerSetting);
                RVLog.debug('RVCustomSettingLoaderForStatics.applyCustomerSpecificSettings.02_2', 'liveSetting: ' + liveSetting);

                if (liveSetting != null) {  // Setting exists.  Update only if Value__c field are different.
                    RVLog.debug('RVCustomSettingLoaderForStatics.applyCustomerSpecificSettings.02_3', 'Setting Exists: ' + liveSetting);
                    if (!liveSetting.Value__c.equalsIgnoreCase(customerSetting.Value__c)) {
                        RVLog.debug('RVCustomSettingLoaderForStatics.applyCustomerSpecificSettings.02_4', 'Setting has different value: ' + liveSetting);
                        liveSetting.Value__c = customerSetting.Value__c;
                        settingsToUpdate.add(liveSetting);
                    }
                } else {
                    RVLog.debug('RVCustomSettingLoaderForStatics.applyCustomerSpecificSettings.03', 'Setting missing; add it: ' + customerSetting);
                    settingsToInsert.add(customerSetting);
                }
            }

            if (!settingsToInsert.isEmpty()) {
                insert settingsToInsert;
            }

            if (!settingsToUpdate.isEmpty()) {
                update settingsToUpdate;
            }
        }
    }

    /***
     * Load the minimal set of expected "Reseller View Static Settings" settings. If a setting that is expected to be
     * present is present then preserve that setting's value.  Otherwise, load the expected setting with the default
     * setting value.
     */
    private void loadMinimalSettings() {
        Map<String, RVStaticSettings__c> lookupLiveRVStaticSettings = RVStaticSettings__c.getAll();
        List<RVStaticSettings__c> rvStaticSettingsToInsert = new List<RVStaticSettings__c>();
        RVLog.debug('RVCustomSettingLoaderForStatics.rvStaticSettingsToInsert.01_1', 'rvStaticSettingsToInsert: ' + rvStaticSettingsToInsert);
        for (RVStaticSettings__c expectedSetting : ExpectedRVStaticSettings) {
            RVStaticSettings__c liveSetting = lookupLiveRVStaticSettings.get(expectedSetting.Name);
            if (liveSetting == null) { // Setting not found in database; add it.
                rvStaticSettingsToInsert.add(expectedSetting);
            }
        }

        insert rvStaticSettingsToInsert;
    }
}