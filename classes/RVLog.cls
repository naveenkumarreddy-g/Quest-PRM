/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * Provides an alternate means of logging debug information that can be captured from within a managed package.
 *
 * The RVLog.debug() method is the only logging call that should be used in any Impartner software Apex class.
 * Throughout the entire managed package code base, the RVLog.debug() method guarantees that:
 *
 * 1. All logging statements will display a uniform prefix in the log file (Impartner Log).
 * 2. All logging by default is off, except for unit testing, so you don't have to comment out logging statements anywhere
 * 3. All logging can be toggled on or off for run time as determined by the, "Logging Enabled" custom setting. Logging
 *    is on by default during unit testing and cannot be turned off.
 * 4. All logging can uniformly use any LoggingLevel for run time as determined by the, "Logging Level" custom setting
 *    or the RVUnitTestLoggingConf class for unit testing.
 * 5. All logging can be sent to any one of three different output channels for run time as determined by the,
 *    "Logging Output" custom setting. Only the SALESFORCE_LOGGING output is available for unit tests; this is the
 *    default for unit testing and cannot be changed.
 *
 * The RVLog.exception() method should be used throughout the package code base to report exceptions.  Throughout the
 * entire managed package code base, the RVLog.exception() method guarantees that:
 *
 * 1. All exceptions will display a uniform prefix in the log file (Impartner Exception).
 * 2. All exceptions will fire off an Email to recipients listed in the, "Reseller View Dynamic Settings" custom setting
 *    or in the, "Logging Email Recipient" custom setting during run time.  Email notification of exceptions is not
 *    supported for unit testing.
 *
 *  EXAMPLE:
 *      try {
 *          Contact sfContact = [SELECT FirstName, LastName FROM Contact LIMIT 1];
 *          RVLog.debug('RVMyModuleName.myMethodName.01', 'Contact: ['+sfContact+']');
 *      } catch (Exception ex) {
 *          RVLog.exception(ex);
 *      }
 */
global with sharing class RVLog {
    public static final String MASKLine = '{0} {1}';
    private static final String MASKBuffLine1 = '{0}\n';
    private static final String MASKBuffLine2 = '{0}{1}\n';
    private static final String MASKRVDebugSubjectLine = '{0} - {1}';
    
    private static final String ObjectDetHeader = '===== BEGIN sObject Enumeration ===================================';
    private static final String ObjectDetLine = 'Object Type: [{0}] Fields: [{1}]';
    private static final String ObjectDetFooter = '===== END sObject Enumeration =====================================';
    
    private static final String ObjFieldDetHeader = '===== BEGIN sObject Fields Enumeration ============================';
    private static final String ObjFieldDetLine = 'Object Type: [{0}] attribute: [{1}] value: [{2}]';
    private static final String ObjFieldDetFooter = '===== END sObject Fields Enumeration ==============================';
    
    private static final String RVStaticSettingFieldDetHeader = '===== BEGIN RV Static Custom Settings =================';
    private static final String RVStaticSettingFieldDetLine = 'Name: [{0}] Value: [{1}]';
    private static final String RVStaticSettingFieldDetFooter = '===== END RV Static Custom Settings ===================';
    
    // The buffer into which logging statements will be collected to send to the logging email recipient address
    @TestVisible
    private static String DebugLogEntriesBuffer;
    
    private static Integer MaxRVDebugLogEntriesBufferLength = 131072;
    
    // ===== These settings for unit test code coverage for this class only =======================
    
    @TestVisible
    private static Boolean IsRunningTest = Test.isRunningTest();
    
    @TestVisible
    public static void setLoggingEnabled (Boolean value) {
        LoggingEnabled = value;
    }
    
    @TestVisible
    public static void setLogEmailRecipient (String value) {
        LogEmailRecipient = value;
    }
    
    @TestVisible
    public static void setLoggingOutput (String value) {
        LoggingOutput = value;
    }
    
    @TestVisible
    public static void setLogLevel (System.LoggingLevel value) {
        LogLevel = value;
    }
    
    @TestVisible
    public static void setLogStampFilter (Set<String> value) {
        LogStampFilter = value;
    }
    
    // ===== These settings for unit test code coverage for this class only =======================

    // ===== BEGIN cached properties ==============================================================
    
    // Use lazy loading of test logging Email recipient.
    // The Email recipient can come from two places.  If we are in unit test mode then the string will be exracted from
    // the RVLoggingConf instance that is returned from sending the onEventGetLoggingConf event to the unit test
    // customization class, if it is present (done in the LoggingConf property). If we are not in unit test mode then
    // the string will come from the RV static custom setting identified by the RVDefines.SETTING_DebugLoggingEmailRecipient
    // identifier. If either of these methods do not provide data then this property will default to
    // 'integration@sf.treehousei.com'.
    public static String LogEmailRecipient {
        get {
            if (LogEmailRecipient == null) {
                if (IsRunningTest) { // We are unit test mode
                    LogEmailRecipient = RVLoggingConf.ClassInstance.LoggingEmailRecipient;
                } else {// We are in non-unit test mode
                    LogEmailRecipient = RVCustomSettingUtil.getLoggingEmailRecipient();
                }
                // If no value then use the default value
                if (String.isEmpty(LogEmailRecipient)) {
                    LogEmailRecipient = RVDefines.DEFAULT_LoggingEmailRecipient;  // The default value
                }
            }
            //System.debug(LoggingLevel.ERROR, 'RVLog.LogEmailRecipient.END LogEmailRecipient: [' + LogEmailRecipient + ']');
            return LogEmailRecipient;
        }
    }
    
    // Use lazy loading of unit test debug logging enabled.
    // The LoggingEnabled property can come from two places. If we are in unit test mode then the Boolean will be exracted
    // from the RVLoggingConf instance that is returned from sending the onEventGetLoggingConf event to the unit test
    // customization class, if it is present (done in the LoggingConf property). If we are not in unit test mode then
    // the Boolean will come from the RV static custom setting identified by the RVDefines.SETTING_DebugLoggingEnabled
    // identifier. If either of these methods do not provide data then this property will default to false.
    public static Boolean LoggingEnabled {
        get {
            //System.debug(LoggingLevel.ERROR, 'RVLog.LoggingEnabled.01 LoggingEnabled: [' + LoggingEnabled + ']');
            if (LoggingEnabled == null) {
                if (IsRunningTest) { // We are unit test mode
                    LoggingEnabled = RVLoggingConf.ClassInstance.LoggingEnabled;
                } else {// We are in non-unit test mode
                    LoggingEnabled = RVCustomSettingUtil.getDebugLoggingEnabled();
                }
            }
            //System.debug(LoggingLevel.ERROR, 'RVLog.LoggingEnabled.END LoggingEnabled: [' + LoggingEnabled + ']');
            return LoggingEnabled;
        }
    }
    
    // Use lazy loading of test logging mode.
    // The Email recipient can come from two places.  If we are in unit test mode then the string will be exracted from
    // the RVLoggingConf instance that is returned from sending the onEventGetLoggingConf event to the unit test
    // customization class, if it is present (done in the LoggingConf property). If we are not in unit test mode then
    // the string will come from the RV static custom setting identified by the RVDefines.SETTING_DebugLoggingEmailRecipient
    // identifier. If either of these methods do not provide data then this property will default to standard SFDC
    // logging.
    public static String LoggingOutput {
        get {
            if (LoggingOutput == null) {
                if (IsRunningTest) { // We are running in unit test mode
                    //System.debug(LoggingLevel.ERROR, 'RVLog.LoggingOutput.01_1 Instance: [' + RVLoggingConf.ClassInstance + ']');
                    //System.debug(LoggingLevel.ERROR, 'RVLog.LoggingOutput.01_2 LoggingOutput: [' + RVLoggingConf.ClassInstance.LoggingOutput + ']');
                    //
                    // This initializes the logging configuration properties.  If no RVUnitTestLoggingConf class is
                    // present then the configuration will use the established default values:
                    //
                    // LoggingEnabled           -- By default logging is turned on for unit testing
                    // LogLevel                 -- The default logging level is DEBUG since it is the most commonly used
                    // LoggingOutput            -- The default is SALESFORCE_LOGGING (standard Salesforce logging)
                    // LoggingEmailRecipient    -- The default is "integration@sf.treehousei.com"
                    // LoggingFilters           -- The default is no logging filters (which logs everything)
                    //
                    LoggingOutput = RVLoggingConf.ClassInstance.LoggingOutput;
                    //System.debug(LoggingLevel.ERROR, 'RVLog.LoggingOutput.02_1 LoggingOutput: [' + LoggingOutput + ']');
                    //System.debug(LoggingLevel.ERROR, 'RVLog.LoggingOutput.02_2 Instance: [' + RVLoggingConf.ClassInstance + ']');
                } else {// We are in non-unit test mode
                    LoggingOutput = RVCustomSettingUtil.getDebugLoggingOutput();
                }
                
                if (String.isEmpty(LoggingOutput)) {
                    LoggingOutput = RVDefines.LOGGINGOutput_NoLogging;
                }
            }
            //System.debug(LoggingLevel.ERROR, 'RVLog.LoggingOutput.END LoggingOutput: [' + LoggingOutput + ']');
            return LoggingOutput;
        }
    }
    
    // Use lazy loading of unit test debug logging level.
    // The logging level can come from two places.  If we are in unit test mode then the string will be exracted from
    // the RVLoggingConf instance that is returned from sending the onEventGetLoggingConf event to the unit test
    // customization class, if it is present (done in the LoggingConf property). If we are not in unit test mode then
    // the string will come from the RV static custom setting identified by the RVDefines.SETTING_DebugLoggingLevel
    // identifier. If either of these methods do not provide data then this property will default to LoggingLevel.ERROR.
    public static System.LoggingLevel LogLevel {
        get {
            //System.debug(LoggingLevel.ERROR, 'RVLog.LoggingLevel.01 IsRunningTest: [' + IsRunningTest + '] LogLevel: [' + LogLevel + ']');
            if (LogLevel == null) {
                if (IsRunningTest) { // We are unit test mode
                    LogLevel = RVLoggingConf.ClassInstance.LogLevel;
                    //System.debug(LoggingLevel.ERROR, 'RVLog.LoggingLevel.02_1 LogLevel: [' + LogLevel + '] RVLoggingConf.ClassInstance.LogLevel: [' + RVLoggingConf.ClassInstance.LogLevel + ']');
                    //System.debug(LoggingLevel.ERROR, 'RVLog.LoggingLevel.02_2 RVLoggingConf.ClassInstance: [' + RVLoggingConf.ClassInstance + ']');
                } else {// We are in non-unit test mode
                    final String LogLevelTxt = RVCustomSettingUtil.getDebugLoggingLevel();
                    //System.debug(LoggingLevel.ERROR, 'RVLog.LoggingLevel.03 LogLevelTxt: [' + LogLevelTxt + ']');
                    if (String.isNotEmpty(LogLevelTxt)) {
                        if (LogLevelTxt.equalsIgnoreCase(RVDefines.VALUE_LoggingLevelDebug)) {
                            LogLevel = LoggingLevel.DEBUG;
                        } else if (LogLevelTxt.equalsIgnoreCase(RVDefines.VALUE_LoggingLevelError)) {
                            LogLevel = LoggingLevel.ERROR;
                        } else if (LogLevelTxt.equalsIgnoreCase(RVDefines.VALUE_LoggingLevelFine)) {
                            LogLevel = LoggingLevel.FINE;
                        } else if (LogLevelTxt.equalsIgnoreCase(RVDefines.VALUE_LoggingLevelFiner)) {
                            LogLevel = LoggingLevel.FINER;
                        } else if (LogLevelTxt.equalsIgnoreCase(RVDefines.VALUE_LoggingLevelFinest)) {
                            LogLevel = LoggingLevel.FINEST;
                        } else if (LogLevelTxt.equalsIgnoreCase(RVDefines.VALUE_LoggingLevelInfo)) {
                            LogLevel = LoggingLevel.INFO;
                        } else if (LogLevelTxt.equalsIgnoreCase(RVDefines.VALUE_LoggingLevelInternal)) {
                            LogLevel = LoggingLevel.INTERNAL;
                        } else if (LogLevelTxt.equalsIgnoreCase(RVDefines.VALUE_LoggingLevelNone)) {
                            LogLevel = LoggingLevel.NONE;
                        } else if (LogLevelTxt.equalsIgnoreCase(RVDefines.VALUE_LoggingLevelWarn)) {
                            LogLevel = LoggingLevel.WARN;
                        } else {
                            logLevel = LoggingLevel.ERROR;
                        }
                    } else {
                        logLevel = LoggingLevel.ERROR;
                    }
                }
            }
            //System.debug(LoggingLevel.ERROR, 'RVLog.LoggingLevel.05 RVLoggingConf.ClassInstance: [' + RVLoggingConf.ClassInstance + ']');
            //System.debug(LoggingLevel.ERROR, 'RVLog.LoggingLevel.END LogLevel: [' + LogLevel + '] RVLoggingConf.ClassInstance.LogLevel: [' + RVLoggingConf.ClassInstance.LogLevel + ']');
            return LogLevel;
        }
    }
    
    // Use lazy loading of unit test debug logging filter Set.
    // This method returns a string of ":" delimited logging filters. Logging filters are unique string identifiers that
    // uniquely identify a code point.  Examples are:
    //
    // for (Account anAccount : accounts) {
    //      RVLog.debug('499V9VA998499.01');
    //      ...
    //      RVLog.debug('499V9VA998499.01_1');
    //      ...
    //      RVLog.debug('499V9VA998499.02_1 ');
    //      RVLog.debug('499V9VA998499.02_2 ');
    //      ...
    // }
    //
    // A filter string could be '499V9VA998499.01:499V9VA998499.02_2'. This will process logging statements whose                                              `
    // logging filter contains either of these delimited string values.
    //
    // The filter string can come from two places.  If we are in unit test mode then the string will be exracted from
    // the RVLoggingConf instance that is returned from sending the onEventGetLoggingConf event to the unit test
    // customization class, if it is present (done in the LoggingConf property). If we are not in unit test mode then
    // the string will come from the RV static custom setting identified by the RVDefines.SETTING_DebugLoggingStamps
    // identifier. If either of these methods do not provide data then this property will be non-null but empty.
    public static Set<String> LogStampFilter {
        get {
            //System.debug(LoggingLevel.ERROR, 'RVLog.LogStampFilter.01 LogStampFilter: [' + LogStampFilter + ']');
            if (LogStampFilter == null) {
                LogStampFilter = new Set<String>();
                String filterString;
                if (IsRunningTest) { // We are unit test mode
                    //System.debug(LoggingLevel.ERROR, 'RVLog.LogStampFilter.02_1 RVLoggingConf.ClassInstance: ['+RVLoggingConf.ClassInstance+']');
                    filterString = RVLoggingConf.ClassInstance.LoggingFilters;
                    //System.debug(LoggingLevel.ERROR, 'RVLog.LogStampFilter.02_2 RVLoggingConf.ClassInstance: ['+RVLoggingConf.ClassInstance+']');
                    //System.debug(LoggingLevel.ERROR, 'RVLog.LogStampFilter.02_3 filterString: ['+filterString+']');
                } else {// We are in non-unit test mode
                    filterString = RVCustomSettingUtil.getDebugLoggingFilters();
                    //System.debug(LoggingLevel.ERROR, 'RVLog.LogStampFilter.02_5 filterString: ['+filterString+']');
                }
                // Did we retrieve a value for the filter string?  If yes, then parse the filter values into the
                // Map lookup table.
                if (String.isNotEmpty(filterString)) {
                    for (String filter : filterString.split(RVDefines.ObjectFieldDelimiter)) {
                        //System.debug(LoggingLevel.ERROR, 'RVLog.LogStampFilter.03 filter: [' + filter + ']');
                        LogStampFilter.add(filter);
                    }
                }
            }
            //System.debug(LoggingLevel.ERROR, 'RVLog.LogStampFilter.END LogStampFilter: [' + LogStampFilter + ']');
            return LogStampFilter;
        }
    }
    
    // ===== END cached properties ================================================================
    
    // ===== BEGIN public methods =================================================================

    /***
     * This is the only logging call that should be used in any Impartner software Apex class. It guarantees that any
     * log statement will be processed inside of a managed package.
     */
    global static void debug(String uniqueLogFilter, String line) {
        //System.debug(LoggingLevel.ERROR, 'RVLog.debug.01 LoggingEnabled: [' + LoggingEnabled + '] uniqueLogFilter: [' + uniqueLogFilter + '] line: [' + line + ']');
        //System.debug(LoggingLevel.ERROR, 'RVLog.debug.02 LoggingEnabled: [' + LoggingEnabled + '] LogLevel: [' + LogLevel + '] LoggingOutput: [' + LoggingOutput + ']');
//        if (!(uniqueLogFilter == null || line == null) && LoggingEnabled) {
//            processLogEntry(uniqueLogFilter, line, null);
//        }
    }

    /***
     * For debug purposes only. Logs the name, type and fields that are currently present in an sObject collection.
     */
    global static void enumerateSObjectList(String uniqueLogFilter, List<sObject> sObjects) {
        //System.debug(LoggingLevel.DEBUG, 'RVLog.enumerateSObjectList.01 LoggingEnabled: [' + LoggingEnabled + '] uniqueLogFilter: [' + uniqueLogFilter + '] sObjects: [' + sObjects + ']');
        if (!(sObjects == null || sObjects.isEmpty() || String.isEmpty(uniqueLogFilter))) {
            if (LoggingEnabled) {
                String logEntryBuffer = String.format(MASKLine, new String[] {
                    RVDefines.HARD_RETURN, ObjectDetHeader
                });
    
                //System.debug(LoggingLevel.DEBUG, 'RVLog.enumerateSObjectList.02 logEntryBuffer: [' + logEntryBuffer + ']');
                
                for (sObject theObject : sObjects) {
                    logEntryBuffer = String.format(MASKLine, new String[] {
                        logEntryBuffer,
                        String.format(MASKLine, new String[] {
                            RVDefines.HARD_RETURN,
                            String.format(ObjectDetLine, new String[] {
                                String.valueOf(theObject.getSObjectType()),
                                String.valueOf(theObject)
                            })
                        })
                    });
                }
                
                logEntryBuffer = String.format(MASKLine, new String[] {
                    logEntryBuffer,
                    String.format(MASKLine, new String[] {
                        RVDefines.HARD_RETURN, ObjFieldDetFooter
                    })
                });

                //System.debug(LoggingLevel.DEBUG, 'RVLog.enumerateSObjectList.03 logEntryBuffer: [' + logEntryBuffer + ']');
                
                debug(uniqueLogFilter, logEntryBuffer);
            }
        }
    }

    /***
     * For debug purposes only. Logs the names of the fields that are currently present in an sObject instance.
     */
    global static void enumerateSObjectFields(String uniqueLogFilter, sObject theObject) {
        if (!(uniqueLogFilter == null || theObject == null)) {
            if (LoggingEnabled) {
                Map<String, Object> queriedObjFields = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(theObject));
                String logEntryBuffer = String.format(MASKLine, new String[] {
                    RVDefines.HARD_RETURN, ObjFieldDetHeader
                });
                
                for (String attribute : queriedObjFields.keySet()) {
                    Object value = queriedObjFields.get(attribute);
                    logEntryBuffer = String.format(MASKLine, new String[] {
                        logEntryBuffer,
                        String.format(MASKLine, new String[] {
                            RVDefines.HARD_RETURN,
                            String.format(ObjFieldDetLine, new String[] {
                                String.valueOf(theObject.getSObjectType()), attribute, String.valueOf(value)
                            })
                        })
                    });
                }
                
                logEntryBuffer = String.format(MASKLine, new String[] {
                    logEntryBuffer,
                    String.format(MASKLine, new String[] {
                        RVDefines.HARD_RETURN, ObjFieldDetFooter
                    })
                });
                
                debug(uniqueLogFilter, logEntryBuffer);
            }
        }
    }

    /***
     * Diagnostic method that logs all RVStaticSettings__c settings currently in the database.
     */
    global static void enumerateRVStaticSettings(String uniqueLogFilter) {
        if (LoggingEnabled && String.isNotEmpty(uniqueLogFilter)) {
            String logEntryBuffer = String.format(MASKLine, new String[] {
                RVDefines.HARD_RETURN, RVStaticSettingFieldDetHeader
            });
            
            for (RVStaticSettings__c setting : [
                SELECT Name, Value__c
                FROM RVStaticSettings__c
            ]) {
                logEntryBuffer = String.format(MASKLine, new String[] {
                    logEntryBuffer,
                    String.format(MASKLine, new String[] {
                        RVDefines.HARD_RETURN,
                        String.format(RVStaticSettingFieldDetLine, new String[] {
                            setting.Name, setting.Value__c
                        })
                    })
                });
            }
            
            logEntryBuffer = String.format(MASKLine, new String[] {
                logEntryBuffer,
                String.format(MASKLine, new String[] {
                    RVDefines.HARD_RETURN, RVStaticSettingFieldDetFooter
                })
            });
            
            debug(uniqueLogFilter, logEntryBuffer);
        }
    }

    /***
     * Formats and returns a standardized Reseller View log entry.
     ***/
    global static void exception(sObject theSObject, Exception ex) {
        if (!(theSObject == null || ex == null)) {
            // Make an exception log entry
            exception(ex);
            // Display log message to user interface (if "Display Errors" static custom setting is true).
            if (RVCustomSettingUtil.getDisplayErrors()) {
                theSObject.addError(ex.getMessage());
            }
        }
    }
    
    // Formats and returns a standardized Reseller View log entry.
    global static void exception(Exception ex) {
        if (ex != null) {
            // Make an exception log entry
            processLogEntry(null, null, ex);
        }
    }
    
    // If the DebugLogEntriesBuffer variable is not null and contains some content, sends the content to:
    //
    // 1. the logging Email recipient if the static custom setting, "Debug Logging Output" is "EMAIL_LOGGING"
    // 2. RVDebug__c entries if the static custom setting, "Debug Logging Output" is "IMPARTNER_LOGGING"
    //
    // The "senderDisplayName" parameter describes where the debug information was gathered.  This shows up in am
    // Email "SenderDisplayName" field or the rveexf__Subject__c field of a RVDebug__c log entry.  For example,
    // "Standard Object Integration," "Business Plan," "MDF," etc.
    global static void flushLogEntries(String senderDisplayName) {
        // Send an Email only if something is in the Email logging buffer.
        if (String.isNotEmpty(DebugLogEntriesBuffer)) {
            if (LoggingOutput.equalsIgnoreCase(RVDefines.LOGGINGOutput_EmailLogging)) {
                if (!IsRunningTest) {
                    // If Email not sent successfully then send to debug log (needs to go somewhere)
                    if (!RVEmailDebug.send(senderDisplayName, DebugLogEntriesBuffer)) {
                        processLogEntrySendToRVDebug(senderDisplayName, DebugLogEntriesBuffer);
                    }
                }
            } else if (LoggingOutput.equalsIgnoreCase(RVDefines.LOGGINGOutput_ImpartnerLogging)) {
                //System.debug(LoggingLevel.ERROR, 'RVLog.flushLogEntries.04 DebugLogEntriesBuffer: [' + DebugLogEntriesBuffer + ']');
                processLogEntrySendToRVDebug(senderDisplayName, DebugLogEntriesBuffer);
            }
            DebugLogEntriesBuffer = null;
        }
    }
    
    // ===== END public methods ===================================================================
    
    // ===== BEGIN private supporting methods =====================================================
    
    // Performs the actual writing logging of a message.
    private static void processLogEntry(String uniqueLogFilter, String line, Exception ex) {
        if (String.isEmpty(uniqueLogFilter) && String.isEmpty(line) && ex != null) { // This is an exception
            processLogEntryForException(
                String.format(System.Label.RVMaskLogEntry, new String[] {
                    ex.getMessage(), ex.getStackTraceString()
                }));
        } else if (!(String.isEmpty(uniqueLogFilter) || String.isEmpty(line)) && ex == null) { // This is a debug entry
            processLogEntryForDebugLog(uniqueLogFilter,
                String.format(System.Label.RVDebugEntry, new String[] {
                    uniqueLogFilter, line
                }));
        }
    }
    
    // Sends an Email notification that reports an Impartner software exception.  This does not need any settings to
    // control whether to send this notification.  An exception Email will always be sent whenever an exception is
    // caught.
    private static void processLogEntryForException(String line) {
        // Do we have something to log?
        try {
            if (String.isNotEmpty(line)) {
                if (!IsRunningTest) {
                    // Do not try to send an Email while unit testing
                    RVEmailExcept.send(RVCache.SFDCOrganization.Name,
                        String.format(System.Label.RVMaskEmailBodyForExceptionNotification, new String[] {
                            line
                        }));
                }
                // Send to log file even if Email sent
                processLogEntryForDebugLog(System.Label.RVMaskEmailSubjectForExceptionNotification, line);
            }
        } catch (System.EmailException ex) {
            // If this exception is caught it means that we have reached the limit of allowable Emails for the day.
            // In this situation, re-route the message from Email to standard logging.
            processLogEntryForDebugLog(System.Label.RVMaskEmailSubjectForExceptionNotification, line);
        } catch (System.HandledException ex) {
            // If this exception is caught it means that we have reached the limit of allowable Emails for the day.
            // In this situation, re-route the message from Email to standard logging.
            processLogEntryForDebugLog(System.Label.RVMaskEmailSubjectForExceptionNotification, line);
        }
    }
    
    // Appends a debug log entry to the DebugLogEntriesBuffer string.  This will eventually be flushed by sending the contents
    // of the buffer to the Email address of the recipient for debug log Emails.
    private static void processLogEntryForDebugLog(String uniqueLogFilter, String line) {
        //System.debug(LoggingLevel.DEBUG, 'RVLog.processLogEntryForDebugLog.01 LoggingEnabled: [' + LoggingEnabled + '] uniqueLogFilter: [' + uniqueLogFilter + '] line: [' + line + ']');
        // Is logging enabled?
        if (LoggingEnabled) {
            //System.debug(LoggingLevel.DEBUG, 'RVLog.processLogEntryForDebugLog.02_1 LogStampFilter: [' + LogStampFilter + ']');
            //System.debug(LoggingLevel.DEBUG, 'RVLog.processLogEntryForDebugLog.02_2 LoggingEnabled: [' + LoggingEnabled + '] uniqueLogFilter: [' + uniqueLogFilter + '] line: [' + line + ']');
            // Are we filtering logging entries by uniqueLogFilter value?
            if (!LogStampFilter.isEmpty()) {  // We are filtering by uniqueLogFilter
                //System.debug(LoggingLevel.DEBUG, 'RVLog.processLogEntryForDebugLog.03 uniqueLogFilter: [' + uniqueLogFilter + '] line: [' + line + ']');
                // Do we have a match of the uniqueLogFilter in the logging filter lookup table?
                if (meetsLogStampFilter(uniqueLogFilter)) {
                    //System.debug(LoggingLevel.DEBUG, 'RVLog.processLogEntryForDebugLog.04 uniqueLogFilter: [' + uniqueLogFilter + '] line: [' + line + ']');
                    processLogEntryRouteToOutput(uniqueLogFilter, line);
                }
            } else {    // We are NOT filtering by uniqueLogStamp.  Process all log entries.
                //System.debug(LoggingLevel.DEBUG, 'RVLog.processLogEntryForDebugLog.05 uniqueLogFilter: [' + uniqueLogFilter + '] line: [' + line + ']');
                // Do not filter by uniqueLogStamp? Just allow everything to flow through.
                processLogEntryRouteToOutput(uniqueLogFilter, line);
            }
        }
    }
    
    // Determines whether a unique debug log filter meets the filtering criteria for allowing a logging statement with
    // that unique logging filter to be processed (sent to standard Salesforce logging or to Email).
    // If LogStampFilter is null or empty then assume that we have a match for everything; otherwise, match the
    // uniqueLogFilter only to the LogStampFilter Set.
    //
    // For example, given that the LogStampFilter Set contains:
    //
    //    AQA3RVO90V98
    //    AQA3RVO90V98.01
    //    AQA3RVO90V98.01.01
    //    AQA3RVO90V98.01.02
    //
    // A uniqueLogFilter parameter value of AQA3RVO90V98.01 will meet the filtering criteria for logging statements that
    // have a logging filter of AQA3RVO90V98.01.01 or AQA3RVO90V98.01.02. A parameter value of AQA3RVO90V98 will meet
    // the criteria for logging statements that have any of the filters in the Set.
    private static Boolean meetsLogStampFilter(String uniqueLogFilter) {
        Boolean isFound = false;
    
        //System.debug(LoggingLevel.DEBUG, 'RVLog.meetsLogStampFilter.01 LogStampFilter: [' + LogStampFilter + ']');

        if (String.isNotEmpty(uniqueLogFilter)) {
            for (String aStampFilter : LogStampFilter) {
                //System.debug(LoggingLevel.DEBUG, 'RVLog.meetsLogStampFilter.02 aStampFilter: [' + aStampFilter + ']');
                if (uniqueLogFilter.containsIgnoreCase(aStampFilter)) {
                    //System.debug(LoggingLevel.DEBUG, 'RVLog.meetsLogStampFilter.03 meets filter criterion.');
                    isFound = true;
                    break;
                }
            }
        }
        return isFound;
    }
    
    // Determines which output to which to route the logging statement: standard Salesforce logging or Email?
    private static void processLogEntryRouteToOutput(String uniqueLogFilter, String line) {
        //System.debug(LoggingLevel.DEBUG, 'RVLog.processLogEntryRouteToOutput.01 uniqueLogFilter: [' + uniqueLogFilter + '] line: [' + line + ']');
        // Do we have something to log?
        if (!(uniqueLogFilter == null || line == null)) {
            // Where do we send this logging entry?  Stardard Salesforce logging or Email buffer?
            if (LoggingOutput.equalsIgnoreCase(RVDefines.LOGGINGOutput_SalesforceLogging)) {
                processLogEntrySendToSFDCLogging(uniqueLogFilter, line);
            } else if (LoggingOutput.equalsIgnoreCase(RVDefines.LOGGINGOutput_EmailLogging)) {
                processLogEntrySendToLogEntriesBuffer(uniqueLogFilter, line);
            } else if (LoggingOutput.equalsIgnoreCase(RVDefines.LOGGINGOutput_ImpartnerLogging)) {
                processLogEntrySendToLogEntriesBuffer(uniqueLogFilter, line);
            }
        }
    }
    
    // Appends the log entry to a buffer that will be sent as an Email message.
    private static void processLogEntrySendToLogEntriesBuffer(String uniqueLogFilter, String line) {
        if (!(String.isEmpty(uniqueLogFilter) || String.isEmpty(line))) {
            if (DebugLogEntriesBuffer == null) {
                DebugLogEntriesBuffer = String.format(MASKBuffLine1, new String[] {
                    line
                });
            } else {
                DebugLogEntriesBuffer = String.format(MASKBuffLine2, new String[] {
                    DebugLogEntriesBuffer, line
                });
            }
        }
    }
    
    // Creates an instance of the RVDebug__c object and initializes it with the senderDisplayName and logEntriesBuffer
    // parameters.
    private static void processLogEntrySendToRVDebug(String subject, String logEntriesBuffer) {
        if (!(String.isEmpty(subject) || String.isEmpty(logEntriesBuffer))) {
            if (logEntriesBuffer.length() > MaxRVDebugLogEntriesBufferLength) {
                // Buffer too big to fit into DebugInfo__c field
                Integer iterationNo = 1;
                Integer begOffset = 0;
                Integer endOffset = MaxRVDebugLogEntriesBufferLength;
                String bufferToLoad = logEntriesBuffer.substring(begOffset, endOffset);
                String logSubject = String.format(MASKRVDebugSubjectLine, new String[] {
                    subject, String.valueOf(iterationNo)
                });
                
                do {
                    if (endOffset < logEntriesBuffer.length()) {
                        bufferToLoad = logEntriesBuffer.substring(begOffset, endOffset);
                    } else {
                        bufferToLoad = logEntriesBuffer.substring(begOffset, logEntriesBuffer.length());
                    }
                    
                    // Create and insert the RVDebug__c package debug log record.
                    insertRVDebugObject(subject, bufferToLoad, DateTime.now());
                    
                    if (endOffset > logEntriesBuffer.length()) {
                        break;  // Get out of Dodge
                    }
                    
                    begOffset += MaxRVDebugLogEntriesBufferLength;
                    endOffset += MaxRVDebugLogEntriesBufferLength;
                    iterationNo++;
                
                } while (true);
            } else {
                // Buffer within the size limit
                // Create and insert the RVDebug__c package debug log record.
                insertRVDebugObject(subject, logEntriesBuffer, DateTime.now());
            }
        }
    }

    /***
     * Create and insert an RVDebug__c package debug log entry record.
     */
    private static void insertRVDebugObject(String subject, String logEntriesBuffer, DateTime timeStamp) {
        if (!(String.isEmpty(subject) || String.isEmpty(logEntriesBuffer) || timeStamp == null)) {
            insert
                new RVDebug__c(
                    LogTime__c = DateTime.now(),
                    Subject__c = subject,
                    DebugInfo__c = logEntriesBuffer
                );
        }
    }
    
    // Sends the log entry to standard Salesforce debug logging. This is the only place in the entire code repository
    // that a debug() method should be used, ANYWHERE in the code repository.
    private static void processLogEntrySendToSFDCLogging(String uniqueLogFilter, String line) {
        if (!(String.isEmpty(uniqueLogFilter) || String.isEmpty(line) && LoggingEnabled)) {
            // !!! IMPORT NOTE
            // WITH FEW EXCEPTIONS THIS IS THE ONE AND ONLY standard //System.debug() CALL THAT SHOULD USED BE ANYWHERE
            // IN THIS ENTIRE MANAGED PACKAGE CODE BASE
            // !!! IMPORT NOTE
            //System.debug(LoggingLevel.ERROR, 'RVLog.processLogEntrySendToSFDCLogging.END RVLoggingConf.ClassInstance: ['+RVLoggingConf.ClassInstance+']');
            System.debug(LogLevel, line);
        }
    }
    
    // ===== END private supporting methods =======================================================
}