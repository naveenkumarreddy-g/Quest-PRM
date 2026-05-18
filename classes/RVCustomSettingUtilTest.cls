/***
 * @author(s): Rick Baker, Treeh ouse Interactive.
 * Description:
 *
 * This class provides unit test coverage of the functionality in the RVCustomSettingUtil class.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
@IsTest @TestVisible
private class RVCustomSettingUtilTest {

    /***
     * Gets the Email address of the person to notify for errors.  The setting value may be different
     * depending on the currently authenticated user.  The default value, if the setting is not present, is
     * integration@sf.treehousei.com.
     */
    @IsTest @TestVisible
    private static void testGetEmailRecipientForExceptionNotification() {
        RVTestEngine.initEnvironment();

        final String expectedValue_1 = RVDefines.DEFAULT_LoggingEmailRecipient;
        final String expectedValue_2 = 'joe.schmoe@cocomoe.com';

        // Test default value when setting is not present
        System.assertEquals(expectedValue_1, RVCustomSettingUtil.getEmailRecipientForExceptionNotification());

        RVDynamicSettings__c setting = new RVDynamicSettings__c (
            Name = RVDefines.FIELD_NotificationEmail,
            NotificationEmail__c = expectedValue_2);
        insert setting;

        // Test return value when setting is present
        System.assertEquals(expectedValue_2, RVCustomSettingUtil.getEmailRecipientForExceptionNotification());
    }

    /***
     * A value of STANDARD uses the standard fiscal year. A value of CUSTOM_BY_NAME:<name> uses a named fiscal year
     * definition (separated by colon). A value of CUSTOM_BY_YEAR_NAME uses a custom fiscal year by year name definition.
     * Default: STANDARD.
     */
    @IsTest @TestVisible
    private static void testGetFiscalYearMode() {
        RVTestEngine.initEnvironment();

        final String expectedValue_1 = 'STANDARD';
        final String expectedValue_2 = 'CUSTOM';

        // Test default value when setting is not present
        System.assertEquals(expectedValue_1, RVCustomSettingUtil.getFiscalYearMode());

        RVCustomSettingUtil.setRVStaticSettingValue(RVDefines.SETTING_FiscalYearMode, expectedValue_2);

        // Test return value when setting is present
        System.assertEquals(expectedValue_2, RVCustomSettingUtil.getFiscalYearMode());
    }

    /***
     * This setting determines whether to process any debug log entries.  If true, processes debug log entries;
     * otherwise, suppresses the processing of any debug log entries.
     */
    @IsTest @TestVisible
    private static void testGetDebugLoggingEnabled() {
        RVTestEngine.initEnvironment();

        RVStaticSettings__c setting = new RVStaticSettings__c (
            Name = RVDefines.SETTING_DebugLoggingEnabled,
            Value__c = 'false');
        insert setting;

        Boolean expectedValue = Boolean.valueOf(setting.Value__c);

        System.assertEquals(expectedValue, RVCustomSettingUtil.getDebugLoggingEnabled());

        expectedValue = !expectedValue;

        setting.Value__c = String.valueOf(expectedValue);
        update setting;

        System.assertEquals(expectedValue, RVCustomSettingUtil.getDebugLoggingEnabled());
    }

    /***
     * Determines whether the RVStaticSettings is set to use the RVAccount trigger within the managed package.  If true,
     * then invoke managed package functionality from this trigger within the package.  Otherwise, allow the customer to
     * call the functionality from their own trigger external to the managed package.
     ***/
    @IsTest @TestVisible
    private static void testGetUsePackageTriggerForRVAccount() {
        RVTestEngine.initEnvironment();

        Test.startTest();

        System.assertEquals(true, RVCustomSettingUtil.getUsePackageTriggerForRVAccount());

        Test.stopTest();
    }

    /***
     * Determines whether the RVStaticSettings is set to use the RVMember trigger within the managed package.  If true,
     * then invoke managed package functionality from this trigger within the package.  Otherwise, allow the customer to
     * call the functionality from their own trigger external to the managed package.
     ***/
    @IsTest @TestVisible
    private static void testGetUsePackageTriggerForRVMember() {
        RVTestEngine.initEnvironment();

        Test.startTest();

        System.assertEquals(true, RVCustomSettingUtil.getUsePackageTriggerForRVMember());

        Test.stopTest();
    }

    /***
     * Determines whether the RVStaticSettings is set to use the RVSFAccount trigger within the managed package.  If true,
     * then invoke managed package functionality from this trigger within the package.  Otherwise, allow the customer to
     * call the functionality from their own trigger external to the managed package.
     ***/
    @IsTest @TestVisible
    private static void testGetUsePackageTriggerForSFAccount() {
        RVTestEngine.initEnvironment();

        Test.startTest();

        System.assertEquals(true, RVCustomSettingUtil.getUsePackageTriggerForSFAccount());

        Test.stopTest();
    }

    /***
     * Determines whether the RVStaticSettings is set to use the RVSFContact trigger within the managed package.  If true,
     * then invoke managed package functionality from this trigger within the package.  Otherwise, allow the customer to
     * call the functionality from their own trigger external to the managed package.
     ***/
    @IsTest @TestVisible
    private static void testGetUsePackageTriggerForSFContact() {
        RVTestEngine.initEnvironment();

        Test.startTest();

        System.assertEquals(true, RVCustomSettingUtil.getUsePackageTriggerForSFContact());

        Test.stopTest();
    }

    /***
     * Determines whether the RVStaticSettings is set to use the RVSFLead trigger within the managed package.  If true,
     * then invoke managed package functionality from this trigger within the package.  Otherwise, allow the customer to
     * call the functionality from their own trigger external to the managed package.
     ***/
    @IsTest @TestVisible
    private static void testGetUsePackageTriggerForSFLead() {
        RVTestEngine.initEnvironment();

        Test.startTest();

        System.assertEquals(true, RVCustomSettingUtil.getUsePackageTriggerForSFLead());

        Test.stopTest();
    }

    /***
     * Determines whether the RVStaticSettings is set to use the RVSFOpportunity trigger within the managed package.  If true,
     * then invoke managed package functionality from this trigger within the package.  Otherwise, allow the customer to
     * call the functionality from their own trigger external to the managed package.
     ***/
    @IsTest @TestVisible
    private static void testGetUsePackageTriggerForSFOpportunity() {
        RVTestEngine.initEnvironment();

        Test.startTest();

        System.assertEquals(true, RVCustomSettingUtil.getUsePackageTriggerForSFOpportunity());

        Test.stopTest();
    }

    /***
     * This setting value should NEVER be present in the RV static custom settings in a unit testing environment.
     * We want this to be dynamic, not a static (hard-coded) value for unit testing so we want to get this information
     * from the RVCustomizeUnitTesting Apex customization class for unit testing, if that class is present in the SFDC
     * environment.
     *
     * Tests whether the default value of this setting is RVDefines.DEFAULT_LoggingEmailRecipient in a unit test
     * environment.  This is the default if the custom setting is not present.
     */
    @IsTest @TestVisible
    private static void testGetLoggingEmailRecipient_1() {
        RVTestEngine.initEnvironment();

        Test.startTest();

        // We can expect, in a testing environment, a default setting value of RVDefines.DEFAULT_LoggingEmailRecipient
        System.assertEquals(
            RVDefines.DEFAULT_LoggingEmailRecipient,
            RVCustomSettingUtil.getLoggingEmailRecipient());

        Test.stopTest();
    }

    /***
     * This setting value should NEVER be present in the RV static custom settings in a unit testing environment.
     * We want this to be dynamic, not a static (hard-coded) value for unit testing so we want to get this information
     * from the RVCustomizeUnitTesting Apex customization class for unit testing, if that class is present in the SFDC
     * environment.
     *
     * Tests whether a value in the RV static settings custom setting, SETTING_DebugLoggingEmailRecipient can be
     * retrieved with the RVCustomSettingUtil.getLoggingEmailRecipient() method.
     */
    @IsTest @TestVisible
    private static void testGetLoggingEmailRecipient_2() {
        RVTestEngine.initEnvironment();

        final String testEmailAddr = 'joe.schmoe@cocamoe.com';

        RVStaticSettings__c setting = new RVStaticSettings__c(
            Name = RVDefines.SETTING_DebugLoggingEmailRecipient,
            Value__c = testEmailAddr
        );
        insert setting;

        Test.startTest();

        // We can expect an setting value of the value in the variable testEmailAddr.
        System.assertEquals(
            testEmailAddr,
            RVCustomSettingUtil.getLoggingEmailRecipient());

        Test.stopTest();
    }

    /***
     * Tests whether the default value of this setting is RVDefines.LOGGINGOutput_NoLogging. This setting value should
     * NEVER be present in the RV static custom settings in a unit testing environment.  We want this to be dynamic, not
     * a static (hard-coded) value for unit testing so we want to get this information from the RVCustomizeUnitTesting
     * Apex customization class for unit testing, if that class is present in the SFDC environment.
     */
    @IsTest @TestVisible
    private static void testLoggingOutput_1() {
        RVTestEngine.initEnvironment();

        Test.startTest();

        // We can expect, in a testing environment, a default setting value of RVDefines.LOGGINGOutput_NoLogging
        System.assertEquals(
            RVDefines.LOGGINGOutput_NoLogging,
            RVCustomSettingUtil.getDebugLoggingOutput());

        Test.stopTest();
    }

    /***
     * Tests getting a value of RVDefines.LOGGINGOutput_SalesforceLogging from this setting.
     */
    @IsTest @TestVisible
    private static void testLoggingOutput_2() {
        RVTestEngine.initEnvironment();

        // Test false setting
        RVStaticSettings__c setting = new RVStaticSettings__c(
            Name = RVDefines.SETTING_DebugLoggingOutput,
            Value__c = RVDefines.LOGGINGOutput_SalesforceLogging
        );
        insert setting;

        Test.startTest();

        // We can expect an setting value of the value in the RVDefines.LOGGINGOutput_SalesforceLogging define.
        System.assertEquals(
            RVDefines.LOGGINGOutput_SalesforceLogging,
            RVCustomSettingUtil.getDebugLoggingOutput());

        Test.stopTest();
    }

    /***
     * Tests getting a value of RVDefines.LOGGINGOutput_EmailLogging from this setting.
     */
    @IsTest @TestVisible
    private static void testLoggingOutput_3() {
        RVTestEngine.initEnvironment();

        // Test false setting
        RVStaticSettings__c setting = new RVStaticSettings__c(
            Name = RVDefines.SETTING_DebugLoggingOutput,
            Value__c = RVDefines.LOGGINGOutput_EmailLogging
        );
        insert setting;

        Test.startTest();

        // We can expect an setting value of the value in the RVDefines.SETTING_DebugLoggingOutput define.
        System.assertEquals(
            RVDefines.LOGGINGOutput_EmailLogging,
            RVCustomSettingUtil.getDebugLoggingOutput());

        Test.stopTest();
    }

    /***
     * This setting value should NEVER be present in the RV static custom settings in a unit testing environment.
     * We want this to be dynamic, not a static (hard-coded) value for unit testing so we want to get this information
     * from the RVCustomizeUnitTesting Apex customization class for unit testing, if that class is present in the SFDC
     * environment.
     *
     * Tests whether a value in the RV static settings custom setting, SETTING_DebugLoggingStamps can be
     * retrieved with the RVCustomSettingUtil.getDebugLoggingFilters() method.
     */
    @IsTest @TestVisible
    private static void testgetDebugLoggingFilters () {
        RVTestEngine.initEnvironment();

        final String testLoggingStampString = '499VV34943:54599RE33:499984939.01:499984939.02:499984939.03';

        RVStaticSettings__c setting = new RVStaticSettings__c (
            Name = RVDefines.SETTING_DebugLoggingStamps,
            Value__c = testLoggingStampString
        );
        insert setting;

        Test.startTest();

        // We can expect an setting value of the value in the testLoggingStampString variable.
        System.assertEquals(
            testLoggingStampString,
            RVCustomSettingUtil.getDebugLoggingFilters());

        Test.stopTest();
    }

    /***
     * This setting value should NEVER be present in the RV static custom settings in a unit testing environment.
     * We want this to be dynamic, not a static (hard-coded) value for unit testing so we want to get this information
     * from the RVCustomizeUnitTesting Apex customization class for unit testing, if that class is present in the SFDC
     * environment.
     *
     * Tests whether a value in the RV static settings custom setting, SETTING_DebugLoggingLevel can be
     * retrieved with the RVCustomSettingUtil.getLoggingEmailRecipient() method.
     */
    @IsTest @TestVisible
    private static void testGetDebugLoggingLevel () {
        RVTestEngine.initEnvironment();

        final String DEFValue = RVDefines.DEFAULT_LoggingLevel;
        final String TstValue = 'ERROR';

        // We can expect a default setting value of DEBUG if the setting is not present.
        System.assertEquals(
            DEFValue,
            RVCustomSettingUtil.getDebugLoggingLevel());

        RVStaticSettings__c setting = new RVStaticSettings__c (
            Name = RVDefines.SETTING_DebugLoggingLevel,
            Value__c = TstValue
        );
        insert setting;

        Test.startTest();

        // We can expect an setting value of the value in the testLoggingStampString variable.
        System.assertEquals(
            TstValue,
            RVCustomSettingUtil.getDebugLoggingLevel());

        Test.stopTest();
    }

    /***
     * Tests returning default value for a missing "Logging Emails per Execution Context" setting.
     */
    @IsTest @TestVisible
    private static void testGetDebugLoggingLevel_1 () {
        RVTestEngine.initEnvironment();

        final Integer DEFValue = RVCustomSettingUtil.DEFAULTDebugEmails;

        Test.startTest();

        // We can expect a default setting value of "RVCustomSettingUtil.DEFAULTDebugEmails" if the setting is not present.
        System.assertEquals(
            DEFValue,
            RVCustomSettingUtil.getDebugEmailsPerExecutionContext());

        Test.stopTest();
    }

    /***
     * Tests handling a non-numberic value in the "Logging Emails per Execution Context" setting.
     * -- Setting value is non-numeric returns default number of Emails
     */
    @IsTest @TestVisible
    private static void testGetDebugLoggingLevel_2 () {
        RVTestEngine.initEnvironment();

        final Integer DEFValue = RVCustomSettingUtil.DEFAULTDebugEmails;

        RVStaticSettings__c setting = new RVStaticSettings__c (Name = RVDefines.SETTING_DebugLoggingMaxEmails, Value__c = 'non-numeric value');
        insert setting;

        Test.startTest();

        // We can expect a default setting value of "RVCustomSettingUtil.DEFAULTDebugEmails" if the setting is non-numeric
        System.assertEquals(
            DEFValue,
            RVCustomSettingUtil.getDebugEmailsPerExecutionContext());

        Test.stopTest();
    }

    /***
     * Tests handling a value that is less than or equal to zero in the "Logging Emails per Execution Context" setting.
     * -- Setting value is less than or equal to zero then return 1.
     */
    @IsTest @TestVisible
    private static void testGetDebugLoggingLevel_3 () {
        RVTestEngine.initEnvironment();

        RVStaticSettings__c setting = new RVStaticSettings__c (Name = RVDefines.SETTING_DebugLoggingMaxEmails, Value__c = '0');
        insert setting;

        Test.startTest();

        // We can expect a default return value of 1 if the setting is less than or equal to zero.
        System.assertEquals(
            1,
            RVCustomSettingUtil.getDebugEmailsPerExecutionContext());

        Test.stopTest();
    }

    /***
     * Tests handling a setting value that is greater than the maximum allowed number of Debug Emails in the
     * "Logging Emails per Execution Context" setting.
     * -- Setting value is greater than the maximum allowed number of Debug Emails returns the maximum allowed.
     */
    @IsTest @TestVisible
    private static void testGetDebugLoggingLevel_4 () {
        RVTestEngine.initEnvironment();

        RVStaticSettings__c setting = new RVStaticSettings__c (Name = RVDefines.SETTING_DebugLoggingMaxEmails, Value__c = '20');
        insert setting;

        Test.startTest();

        // We can expect a default return value of 1 if the setting is less than or equal to zero.
        System.assertEquals(
            RVCustomSettingUtil.MAXDebugEmails,
            RVCustomSettingUtil.getDebugEmailsPerExecutionContext());

        Test.stopTest();
    }

    /***
     * Returns true if the log entries of errors and exceptions should be displayed in the user interface.
     * Otherwise, do not display any errors (errors and exceptions will be logged by default).
     */
    @IsTest @TestVisible
    private static void testGetDisplayErrors() {
        RVTestEngine.initEnvironment();

        Test.startTest();

        // We have no static custom settings loaded.
        // We can expect a default setting value of false.
        System.assertEquals(
            false,
            RVCustomSettingUtil.getDisplayErrors());

        // Test true setting
        RVCustomSettingUtil.setRVStaticSettingValue(RVDefines.SETTING_DisplayErrors, 'true');

        // We can expect a setting value of true
        System.assertEquals(
            true,
            RVCustomSettingUtil.getDisplayErrors());

        // Test invalid setting
        RVCustomSettingUtil.setRVStaticSettingValue(RVDefines.SETTING_DisplayErrors, 'trae');

        // We can expect a setting value of false
        System.assertEquals(
            false,
            RVCustomSettingUtil.getDisplayErrors());

        Test.stopTest();
    }
}