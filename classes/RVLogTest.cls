/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * Provides unit test coverage of the RVLog class.
 */
@IsTest @TestVisible
private class RVLogTest {
    /***
     * No way to verify contents of log file (to date) so all we can do here is hit
     * code points to get coverage.
     *
     * WARNING. We have to use System.debug() here instead of RVLog.debug().
     */
    
    /***
     * Try to hit as many code points that are outside of the isRunningTest() mode.
     */
    @IsTest @TestVisible
    private static void testNonUnitTestModeCodePoints() {
        RVTestEngine.initEnvironment();
    
        RVLog.IsRunningTest = false;
        
        Account sfAccount = RVTestEngine.createAccount();
    
        System.debug(LoggingLevel.DEBUG, 'RVLogTest.testNonUnitTestModeCodePoints.02_1 RVLog.IsRunningTest: ['+RVLog.IsRunningTest+']');
        
        final String TstVal_LoggingFilter = 'RVLog:RVEmail:RVSFLinkHandler';
    
        RVCustomSettingUtil.setRVStaticSettingValue(RVDefines.SETTING_DisplayErrors, 'TRUE');
        
        RVCustomSettingUtil.setRVStaticSettingValue(RVDefines.SETTING_DebugLoggingEnabled, 'TRUE');
        RVCustomSettingUtil.setRVStaticSettingValue(RVDefines.SETTING_DebugLoggingStamps, TstVal_LoggingFilter);
        RVCustomSettingUtil.setRVStaticSettingValue(RVDefines.SETTING_DebugLoggingOutput, RVDefines.LOGGINGOutput_NoLogging);
        RVCustomSettingUtil.setRVStaticSettingValue(RVDefines.SETTING_DebugLoggingLevel, RVDefines.VALUE_LoggingLevelDebug);
    
        Boolean loggingEnabled = null;
        LoggingLevel logLevel = null;
        String logEmailRecipient = null;
        String loggingOutput = null;
        Set<String> stampFilter = null;
    
        RVLog.setLoggingEnabled(false);
        RVLog.setLogEmailRecipient (null);
        RVLog.setLoggingOutput (null);
        RVLog.setLogLevel (null);
        RVLog.setLogStampFilter (null);
    
        loggingEnabled = RVLog.LoggingEnabled;
        logLevel = RVLog.LogLevel;
        logEmailRecipient = RVLog.LogEmailRecipient;
        loggingOutput = RVLog.LoggingOutput;
        stampFilter = RVLog.LogStampFilter;
    
        //
        // Test all possibilities for LogLevel
        //
    
        RVLog.LogLevel = null;
        RVCustomSettingUtil.setRVStaticSettingValue(RVDefines.SETTING_DebugLoggingLevel, RVDefines.VALUE_LoggingLevelError);
        logLevel = RVLog.LogLevel;
    
        RVLog.LogLevel = null;
        RVCustomSettingUtil.setRVStaticSettingValue(RVDefines.SETTING_DebugLoggingLevel, RVDefines.VALUE_LoggingLevelFine);
        logLevel = RVLog.LogLevel;
    
        RVLog.LogLevel = null;
        RVCustomSettingUtil.setRVStaticSettingValue(RVDefines.SETTING_DebugLoggingLevel, RVDefines.VALUE_LoggingLevelFiner);
        logLevel = RVLog.LogLevel;
    
        RVLog.LogLevel = null;
        RVCustomSettingUtil.setRVStaticSettingValue(RVDefines.SETTING_DebugLoggingLevel, RVDefines.VALUE_LoggingLevelFinest);
        logLevel = RVLog.LogLevel;
    
        RVLog.LogLevel = null;
        RVCustomSettingUtil.setRVStaticSettingValue(RVDefines.SETTING_DebugLoggingLevel, RVDefines.VALUE_LoggingLevelInfo);
        logLevel = RVLog.LogLevel;
    
        RVLog.LogLevel = null;
        RVCustomSettingUtil.setRVStaticSettingValue(RVDefines.SETTING_DebugLoggingLevel, RVDefines.VALUE_LoggingLevelInternal);
        logLevel = RVLog.LogLevel;
    
        RVLog.LogLevel = null;
        RVCustomSettingUtil.setRVStaticSettingValue(RVDefines.SETTING_DebugLoggingLevel, RVDefines.VALUE_LoggingLevelNone);
        logLevel = RVLog.LogLevel;
    
        RVLog.LogLevel = null;
        RVCustomSettingUtil.setRVStaticSettingValue(RVDefines.SETTING_DebugLoggingLevel, RVDefines.VALUE_LoggingLevelWarn);
        logLevel = RVLog.LogLevel;
    
        // Test a debug entry (non-unit test mode)
        RVLog.debug('RVLogTest.testNonUnitTestModeCodePoints.01', 'My Log Data');
    
        // Test an exception log entry
        try {
            Integer x = 1 / 0;  // Force an exception
        } catch (Exception ex) {
            RVLog.exception(ex);
        }
    
        // Test an exception log entry
        try {
            Integer x = 1 / 0;  // Force an exception
        } catch (Exception ex) {
            RVLog.exception(sfAccount, ex);
        }
    
        //
        // Test standard Salesforce debug output (non-unit test mode)
        //
    
        RVCustomSettingUtil.setRVStaticSettingValue(RVDefines.SETTING_DebugLoggingOutput, RVDefines.LOGGINGOutput_SalesforceLogging);
    
        // Test a debug entry
        RVLog.debug('RVLogTest.testNonUnitTestModeCodePoints.01_1', 'My Log Data');
        RVLog.flushLogEntries('RVLogTest.testNonUnitTestModeCodePoints.01_2');
    
        // Test an exception log entry
        try {
            Integer x = 1 / 0;  // Force an exception
        } catch (Exception ex) {
            RVLog.exception(ex);
        }
    
        // Test an exception log entry
        try {
            Integer x = 1 / 0;  // Force an exception
        } catch (Exception ex) {
            RVLog.exception(sfAccount, ex);
        }
    
        //
        // Test Email output (non-unit test mode)
        //
    
        RVCustomSettingUtil.setRVStaticSettingValue(RVDefines.SETTING_DebugLoggingOutput, RVDefines.LOGGINGOutput_EmailLogging);
    
        // Test a debug entry
        RVLog.debug('RVLogTest.testNonUnitTestModeCodePoints.02_1', 'My Log Data');
        RVLog.flushLogEntries('RVLogTest.testNonUnitTestModeCodePoints.02_2');
    
        // Test an exception log entry
        try {
            Integer x = 1 / 0;  // Force an exception
        } catch (Exception ex) {
            RVLog.exception(ex);
        }
    
        // Test an exception log entry
        try {
            Integer x = 1 / 0;  // Force an exception
        } catch (Exception ex) {
            RVLog.exception(sfAccount, ex);
        }
    
        //
        // Test Impartner Debug output (non-unit test mode)
        //
    
        RVCustomSettingUtil.setRVStaticSettingValue(RVDefines.SETTING_DebugLoggingOutput, RVDefines.LOGGINGOutput_ImpartnerLogging);
    
        // Test a debug entry
        RVLog.debug('RVLogTest.testNonUnitTestModeCodePoints.03_1', 'My Log Data');
        RVLog.flushLogEntries('RVLogTest.testNonUnitTestModeCodePoints.03_2');
    
        // Test an exception log entry
        try {
            Integer x = 1 / 0;  // Force an exception
        } catch (Exception ex) {
            RVLog.exception(ex);
        }
    
        // Test an exception log entry
        try {
            Integer x = 1 / 0;  // Force an exception
        } catch (Exception ex) {
            RVLog.exception(sfAccount, ex);
        }
    }
    
    @IsTest @TestVisible
    private static void testLogEmailRecipient() {
        RVTestEngine.initEnvironment();
        
        final String recipient = RVLog.LogEmailRecipient;
        
        RVLog.flushLogEntries('RVLogTest.testLogEmailRecipient');
    }
    
    @IsTest @TestVisible
    private static void testLoggingEnabled() {
        RVTestEngine.initEnvironment();
        
        Boolean isEnabled = RVLog.LoggingEnabled;
    }
    
    @IsTest @TestVisible
    private static void testLoggingOutput() {
        RVTestEngine.initEnvironment();
        
        String output = RVLog.LoggingOutput;
    }
    
    @IsTest @TestVisible
    private static void testLoggingLevel() {
        RVTestEngine.initEnvironment();
        
        LoggingLevel logLevel = RVLog.LogLevel;
    }
    
    @IsTest @TestVisible
    private static void testLogStampFilter() {
        RVTestEngine.initEnvironment();
        
        Set<String> logFilterSet = RVLog.LogStampFilter;
    }
    
    @IsTest @TestVisible
    private static void testEnumerateQueriedFields() {
        RVTestEngine.initEnvironment();
        
        rvpe__RVAccount__c rvAccount = RVTestEngine.createRVAccount();
        insert rvAccount;
        
        rvAccount = [
            SELECT rvpe__City__c, rvpe__Country__c
            FROM rvpe__RVAccount__c
            WHERE Id = :rvAccount.Id
            LIMIT 1
        ];
        
        System.assertNotEquals(null, rvAccount);
        
        Test.startTest();
        
        // Log the names of the fields that are currently present in an sObject.
        RVLog.enumerateSObjectFields ('RVLogTest.01', rvAccount);
        
        Test.stopTest();
    }
    
    @IsTest @TestVisible
    private static void testLogDisplayRVStaticSettings() {
        RVTestEngine.initEnvironment();
        
        RVLog.enumerateRVStaticSettings('My.Log.Stamp');
    }

     /***
     * No way to verify contents of log file (to date) so all we can do here is hit
     * code points to get coverage.
     */
    @IsTest @TestVisible
    private static void testDebug() {
        RVTestEngine.initEnvironment();
        
        RVLog.debug('My.Log.Filter', 'My Log Data');
    }
    
    @IsTest @TestVisible
    private static void testWriteLogEntry_1() {
        RVTestEngine.initEnvironment();
        
        try {
            // Generate an exception
            Integer result = 100 / 0;
        } catch (Exception ex) {
            RVLog.exception(ex);
        }
    }
    
    @IsTest @TestVisible
    private static void testWriteLogEntry_2() {
        RVTestEngine.initEnvironment();
        
        Account sfAccount = RVTestEngine.createAccount();
        RVTestEngine.insertAccount(sfAccount);
        
        try {
            // Generate an exception
            Integer result = 100 / 0;
        } catch (Exception ex) {
            RVLog.exception(sfAccount, ex);
        }
    }
    
    @IsTest @TestVisible
    private static void testEnumerateSObjectList() {
        RVTestEngine.initEnvironment();
        
        // We can't check the contents of the log file so just touch the code points
        List<rvpe__RVAccount__c> rvAccounts = RVTestEngine.createRVAccounts();
        RVLog.enumerateSObjectList('RVLogTest.enumerateSObjectList', rvAccounts);
    }
    
    @IsTest @TestVisible
    private static void testFlushLogEntries() {
        RVTestEngine.initEnvironment();
        
        final String logEntries = 'My Log Entries...';
        
        // We can't check the contents of the log file so just touch the code points
        
        // SALESFORCE_LOGGING
        RVLog.DebugLogEntriesBuffer = logEntries;
        RVLog.LoggingOutput = RVDefines.LOGGINGOutput_SalesforceLogging;
        RVLog.flushLogEntries(logEntries);
        
        // EMAIL_LOGGING
        RVLog.DebugLogEntriesBuffer = logEntries;
        RVLog.LoggingOutput = RVDefines.LOGGINGOutput_EmailLogging;
        RVLog.flushLogEntries(logEntries);
        
        // IMPARTNER_LOGGING
        RVLog.DebugLogEntriesBuffer = logEntries;
        RVLog.LoggingOutput = RVDefines.LOGGINGOutput_ImpartnerLogging;
        RVLog.flushLogEntries(logEntries);
    }
    
    @IsTest @TestVisible
    private static void testLogFilters() {
        RVTestEngine.initEnvironment();
        
        final String logFilter = 'RVLogTest.testLogFilters';
        RVLog.LogStampFilter = new Set<String>{
            logFilter
        };
        
        // We can't check the contents of the log file so just touch the code points
        RVLog.debug(logFilter, 'Some Message...');
    }
}