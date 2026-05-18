/***
 * @author(s): Rick Baker, Treeh ouse Interactive.
 * Description:
 *
 * This is a base class that provides convenience methods for easily checking states and values
 * in any of the Reseller View custom settings.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
global virtual with sharing class RVCustomSettingUtil {

    private static final String MaskSettingName = '{0} {1}';
    @TestVisible private static final Integer MAXDebugEmails = 15;
    @TestVisible private static final Integer DEFAULTDebugEmails = 1;

    // The class instance
    global static RVCustomSettingUtil ClassInstance {
        get {
            if (ClassInstance == null) {
                ClassInstance = new RVCustomSettingUtil();
            }
            return ClassInstance;
        }
    }

    /***
     * Determines which of two localized terms to use to prefix the fiscal year label.  Possible
     * values are PREFIX_FISCAL or PREFIX_CALENDAR (example, "Fiscal Year" or "Calendar Year").
     *
     * Default: PREFIX_FISCAL.
     */
    global static String getFiscalYearNamePrefix() {
        return
            RVCustomSettingUtil.ClassInstance.getRVStaticSettingStringType(
                RVDefines.SETTING_FiscalYearPrefix,
                RVDefines.DEFAULT_FiscalYearPrefix); // The default
    }

    /***
     * Returns true if the log entries of errors and exceptions should be displayed in the user interface.
     * Otherwise, do not display any errors (errors and exceptions will be logged by default).
     */
    global static Boolean getDisplayErrors() {
        return
            ClassInstance.getRVStaticSettingBooleanType(
                RVDefines.SETTING_DisplayErrors,
                false); // Default setting
    }

    /***
     * Gets the Email address of the person to notify for errors.  The setting value may be different
     * depending on the currently authenticated user.  The default value, if the setting is not present, is
     * integration@sf.treehousei.com.
     */
    global static String getEmailRecipientForExceptionNotification() {
        final String recipient = (String) RVDynamicSettings__c.getInstance().get(RVDefines.FIELD_NotificationEmail);
        return recipient == null ? RVDefines.DEFAULT_LoggingEmailRecipient : recipient;
    }

    /***
     * This setting value should NEVER be present in the RV static custom settings in a unit testing environment.
     * We want this to be dynamic, not a static (hard-coded) value for unit testing so we want to get this information
     * from the RVCustomizeUnitTesting Apex customization class for unit testing, if that class is present in the SFDC
     * environment.
     *
     * For a non-unit testing environment the Impartner software that uses this setting can expect the following default
     * value if the setting is not present: "integration@sf.treehousei.com"
     *
     * If the setting is not present then the default value returned is: integration@sf.treehousei.com
     */
    global static String getLoggingEmailRecipient() {
        return
            ClassInstance.getRVStaticSettingStringType(
                RVDefines.SETTING_DebugLoggingEmailRecipient,
                RVDefines.DEFAULT_LoggingEmailRecipient);    // The default
    }

    /***
     * This setting value should NEVER be present in the RV static custom settings in a unit testing environment.
     * We want this to be dynamic, not a static (hard-coded) value for unit testing so we want to get this information
     * from the RVCustomizeUnitTesting Apex customization class for unit testing, if that class is present in the SFDC
     * environment.
     *
     * This setting determines whether to process any debug log entries.  If true, processes debug log entries;
     * otherwise, suppresses the processing of any debug log entries.
     *
     * If the setting is not present then the default value returned is false.
     */
    global static Boolean getDebugLoggingEnabled() {
        return
            ClassInstance.getRVStaticSettingBooleanType(
                RVDefines.SETTING_DebugLoggingEnabled,
                false); // Default setting
    }

    /***
     * This setting value should NEVER be present in the RV static custom settings in a unit testing environment.
     * We want this to be dynamic, not a static (hard-coded) value for unit testing so we want to get this information
     * from the RVCustomizeUnitTesting Apex customization class for unit testing, if that class is present in the SFDC
     * environment.
     *
     * For a non-unit testing environment the Impartner software that uses this setting can expect the following values:
     *   RVDefines.LOGGINGOutput_SalesforceLogging
     *   RVDefines.LOGGINGOutput_EmailLogging
     *   RVDefines.LOGGINGOutput_ImpartnerLogging
     *
     * If the setting is not present then the default value returned is: RVDefines.LOGGINGOutput_NoLogging
     */
    global static String getDebugLoggingOutput() {
        return
            ClassInstance.getRVStaticSettingStringType(
                RVDefines.SETTING_DebugLoggingOutput,
                RVDefines.LOGGINGOutput_NoLogging);    // The default
    }

    /***
     * This setting value should NEVER be present in the RV static custom settings in a unit testing environment.  We
     * want this to be dynamic, not a static (hard-coded) value for unit testing so we want to get this information from
     * the RVCustomizeUnitTesting Apex customization class for unit testing, if that class is present in the SFDC
     * environment.
     *
     * Returns a 255-length String that is expected to contain debug filters delimited with a colon character. All
     * Impartner software Apex classes should use unique identifying strings to uniquely identify code points in the
     * code and SHOULD ONLY use the RVLog.debug() method, NOT the standard System.debug() method.
     */
    global static String getDebugLoggingFilters() {
        return
            ClassInstance.getRVStaticSettingStringType(
                RVDefines.SETTING_DebugLoggingStamps,
                null);    // The default
    }

    /***
     * This setting value should NEVER be present in the RV static custom settings in a unit testing environment.  We
     * want this to be dynamic, not a static (hard-coded) value for unit testing so we want to get this information from
     * the RVCustomizeUnitTesting Apex customization class for unit testing, if that class is present in the SFDC
     * environment.
     *
     * Returns a textual representation of the logging level to use when processing debug logging to either standard
     * Salesforce logging or to an Email log buffer. The default value is DEBUG.
     */
    global static String getDebugLoggingLevel() {
        return
            ClassInstance.getRVStaticSettingStringType(
                RVDefines.SETTING_DebugLoggingLevel,
                RVDefines.DEFAULT_LoggingLevel);    // The default
    }

    /***
     * This setting value should NEVER be present in the RV static custom settings in a unit testing environment.  We
     * want this to be dynamic, not a static (hard-coded) value for unit testing so we want to get this information from
     * the RVCustomizeUnitTesting Apex customization class for unit testing, if that class is present in the SFDC
     * environment.
     *
     * Returns a numeric value that represents the maximum number of debug Emails to be sent during a single Apex
     * execution context. Must be a numeric value between 1 and 15.  Criteria:
     *
     * -- Setting value is non-numeric returns default number of Emails (define in DEFAULTDebugEmails)
     * -- Setting value is greater than maximum returns maximum number of allowed Emails.
     * -- Setting value is zero or less returns 1 allowed Email.
     * -- Setting valis is value numeric value within the range of 1 to 15 returns that numeric value.
     */
    global static Integer getDebugEmailsPerExecutionContext() {
        Integer returnValue =
            ClassInstance.getRVStaticSettingIntegerType(
                ClassInstance.getRVStaticSetting(RVDefines.SETTING_DebugLoggingMaxEmails),
                DEFAULTDebugEmails);    // The default

        return (returnValue < 1 ? 1 : (returnValue > MAXDebugEmails) ? MAXDebugEmails : returnValue);
    }

    /***
     * This setting value determines the type of fiscal year to use, i.e, standard or custom fiscal year. If setting is
     * not present then the default value returned is, "STANDARD".
     */
    global static String getFiscalYearMode() {
        return
            ClassInstance.getRVStaticSettingStringType(
                RVDefines.SETTING_FiscalYearMode,
                RVDefines.DEFAULT_FiscalYearMode);    // The default
    }

    /***
     * Determines whether the RVStaticSettings is set to use the RVAccount trigger within the managed package.  If true,
     * then invoke managed package functionality from this trigger within the package.  Otherwise, allow the customer to
     * call the functionality from their own trigger external to the managed package.
     ***/
    global static Boolean getUsePackageTriggerForRVAccount() {
        return
            ClassInstance.getRVStaticSettingBooleanType(
                RVDefines.SETTING_UsePackageTriggerForRVAccount,
                true); // Default setting
    }

    /***
     * Determines whether the RVStaticSettings is set to use the RVMember trigger within the managed package.  If true,
     * then invoke managed package functionality from this trigger within the package.  Otherwise, allow the customer to
     * call the functionality from their own trigger external to the managed package.
     ***/
    global static Boolean getUsePackageTriggerForRVMember() {
        return
            ClassInstance.getRVStaticSettingBooleanType(
                RVDefines.SETTING_UsePackageTriggerForRVMember,
                true); // Default setting
    }

    /***
     * Determines whether the RVStaticSettings is set to use the RVSFContact trigger within the managed package.  If true,
     * then invoke managed package functionality from this trigger within the package.  Otherwise, allow the customer to
     * call the functionality from their own trigger external to the managed package.
     ***/
    global static Boolean getUsePackageTriggerForSFContact() {
        return
            ClassInstance.getRVStaticSettingBooleanType(
                RVDefines.SETTING_UsePackageTriggerForSFContact,
                true); // Default setting
    }

    /***
     * Determines whether the RVStaticSettings is set to use the RVSFLead trigger within the managed package.  If true,
     * then invoke managed package functionality from this trigger within the package.  Otherwise, allow the customer to
     * call the functionality from their own trigger external to the managed package.
     ***/
    global static Boolean getUsePackageTriggerForSFLead() {
        return
            ClassInstance.getRVStaticSettingBooleanType(
                RVDefines.SETTING_UsePackageTriggerForSFLead,
                true); // Default setting
    }

    /***
     * Determines whether the RVStaticSettings is set to use the RVSFOpportunity trigger within the managed package.  If true,
     * then invoke managed package functionality from this trigger within the package.  Otherwise, allow the customer to
     * call the functionality from their own trigger external to the managed package.
     ***/
    global static Boolean getUsePackageTriggerForSFOpportunity() {
        return
            ClassInstance.getRVStaticSettingBooleanType(
                RVDefines.SETTING_UsePackageTriggerForSFOpportunity,
                true); // Default setting
    }

    /***
     * Determines whether the RVStaticSettings is set to use the RVSFAccount trigger within the managed package.  If true,
     * then invoke managed package functionality from this trigger within the package.  Otherwise, allow the customer to
     * call the functionality from their own trigger external to the managed package.
     ***/
    global static Boolean getUsePackageTriggerForSFAccount() {
        return
            ClassInstance.getRVStaticSettingBooleanType(
                RVDefines.SETTING_UsePackageTriggerForSFAccount,
                true); // Default setting
    }

    /***
     * Returns the name of the Apex class that implements overall unit testing customization.
     */
    global static String getCustomClassNameForCustomSettings() {
        return
            ClassInstance.getRVStaticSettingStringType(
                RVDefines.SETTING_RVCustomSettingCustomizationClassName,
                RVDefines.CLASSNAME_RVCustomSettingCustomizationClassName);    // The default
    }

    /***
     * Returns the name of the Apex class that implements overall unit testing customization.
     */
    global static String getCustomClassNameForUnitTesting() {
        return
            ClassInstance.getRVStaticSettingStringType(
                RVDefines.SETTING_CustomClassNameForUnitTesting,
                RVDefines.CLASSNAME_RVUnitTestCustomizationClassName);    // The default
    }

    /***
     * Returns the name of the Apex class that implements unit test logging configuration.
     */
    global static String getCustomClassNameForUnitTestingLoggingConf() {
        return
            ClassInstance.getRVStaticSettingStringType(
                RVDefines.SETTING_CustomClassNameForUnitTestingLoggingConf,
                RVDefines.CLASSNAME_RVUnitTestCustomizationClassDebugConfName);    // The default
    }

    // ===== Supporting Methods BEG =========================================================================

    /***
     * Given a setting Name returns the RVStaticSettings__c setting if the setting Name is found.
     */
    global RVStaticSettings__c getRVStaticSetting(String settingName) {
        Map<String, RVStaticSettings__c> lookupSettingsMap = RVStaticSettings__c.getAll();
        return lookupSettingsMap.get(settingName);
    }

    /***
     * Returns the default setting designated by the defaultSetting parameter if the custom setting is not present in
     * the SFDC database. Otherwise, returns the value present in the database.
     */
    global Boolean getRVStaticSettingBooleanType(String settingName, Boolean defaultSetting) {
        Boolean settingValue = defaultSetting;    // The default

        if (getRVStaticSetting(settingName) != null) {
            try {
                settingValue = Boolean.valueOf(getRVStaticSetting(settingName).Value__c.toLowerCase());
            } catch (Exception e) {
                // Swallow exception.
            }
        }

        return settingValue;
    }

    /***
     * Returns the default setting designated by the defaultSetting parameter if the custom setting is not present in
     * the SFDC database. Otherwise, returns the value present in the database.
     */
    global String getRVStaticSettingStringType(String settingName, String defaultSetting) {
        String settingValue = defaultSetting;

        if (getRVStaticSetting(settingName) != null) {
            try {
                settingValue = getRVStaticSetting(settingName).Value__c;
            } catch (Exception e) {
                // Swallow exception.
            }
        }

        return settingValue;
    }

    /***
     * Returns the default setting designated by the defaultSetting parameter if the custom setting is not present in
     * the SFDC database. Otherwise, returns the value present in the database.
     */
    global Integer getRVStaticSettingIntegerType(RVStaticSettings__c setting, Integer defaultSetting) {
        Integer settingValue = defaultSetting;

        if (setting != null) {
            try {
                settingValue = Integer.valueOf(setting.Value__c);
            } catch (Exception e) {
                // Swallow exception.
            }
        }

        return settingValue;
    }

    /***
     * Will either update an existing RV static setting if present or insert it if not present.
     */
    global static void setRVStaticSettingValue(String settingName, String settingValue) {
        RVLog.debug('RVCustomSettingUtil.setRVStaticSettingValue.01', 'setting name: [' + settingName + '] value: [' + settingValue + ']');
        RVStaticSettings__c setting = null;
        try {
            setting = [
                SELECT Value__c
                FROM RVStaticSettings__c
                WHERE Name = :settingName
                LIMIT 1
            ];
            setting.Value__c = settingValue;
            RVDMLHandler.updateRecord(setting);
            RVLog.debug('RVCustomSettingUtil.setRVStaticSettingValue.02', 'setting updated: [' + setting + ']');
        } catch (Exception ex) {
            setting = new RVStaticSettings__c(Name = settingName, Value__c = settingValue);
            insert setting;
            RVLog.debug('RVCustomSettingUtil.setRVStaticSettingValue.03', 'setting inserted: [' + setting + ']');
        }
    }

    /***
     * Remove an RV static custom setting by name
     */
    global static void removeRVStaticSettingValue(String settingName) {
        RVLog.debug('RVTestEngine.removeRVStaticSettingValue.01', 'setting to remove: [' + settingName + ']');
        try {
            delete [
                SELECT Value__c
                FROM RVStaticSettings__c
                WHERE Name = :settingName
                LIMIT 1
            ];
            RVLog.debug('RVTestEngine.removeRVStaticSettingValue.02', 'setting removed: [' + settingName + ']');
        } catch (Exception ex) {
            // Swallow this exception
        }
    }

    // ===== Supporting Methods END =========================================================================
}