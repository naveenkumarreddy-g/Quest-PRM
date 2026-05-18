/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class contains properties that direct the RVLog class how to handle logging in a unit testing execution context.
 * NOTES:
 *  -- This class is provided for unit testing only; it does not apply to non-unit test execution contexts.
 *  -- DO NOT use the RVLog.debug() method here. It will cause stack exceptions. Use the SFDC standard logging method.
 *
 * Properties:
 *
 * These properties can be overridden by assigning values in the RVUnitTestLoggingConf class:
 *
 * LogLevel                 -- The default is DEBUG.  Possible values for this property are DEBUG, ERROR, FINE, FINER,
 *                             FINEST, INFO, WARN, INTERNAL or NONE and will automatically filter all debug log entries
 *                             throughout the package code base accordingly.
 *                             Example: loggingConf.LogLevel = LoggingLevel.DEBUG;
 *
 * LoggingFilters           -- The default is no logging filters (which logs everything)
 *                             Example: "RVSFSync.doSync.1:RVSFLinkHandler.enforceIntegrity"
 *
 * These properties cannot be overridden during unit testing:
 *
 * LoggingEnabled           -- The default is logging is turned on for unit testing and cannot be turned off.
 * LoggingOutput            -- The default is SALESFORCE_LOGGING (standard Salesforce logging) and cannot be changed here.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
global with sharing class RVLoggingConf {
    global String LoggingFilters { get; set; }
    global System.LoggingLevel LogLevel { get; set; }
    
    global Boolean LoggingEnabled { get; set; }
    global String LoggingEmailRecipient { get; set; }
    global String LoggingOutput { get; set; }
    
    // This is a convenience property.  If this value is true it means that the class instance has a logging filter
    // filter string that is not null and has a value (is not empty).
    public Boolean HasLogStampFilter {
        get {
            return (!String.isEmpty(LoggingFilters));
        }
    }
    
    // Constructor
    global RVLoggingConf() {
        // Set all logging configuration defaults. If no RVUnitTestLoggingConf class is present then these are the defaults
        this.LoggingEnabled = Test.isRunningTest(); // By default logging is turned on for unit testing
        this.LogLevel = LoggingLevel.DEBUG; // The default logging level DEBUG since it is the most common
        this.LoggingOutput = RVDefines.LOGGINGOutput_SalesforceLogging;   // The default is SALESFORCE_LOGGING (the only valid output for unit testing)
        this.LoggingEmailRecipient = RVDefines.DEFAULT_LoggingEmailRecipient;
        this.LoggingFilters = '';   // The default is no logging filters
    }
    
    public static RVLoggingConf ClassInstance {
        get {
            //System.debug(LoggingLevel.DEBUG, 'RVLoggingConf.ClassInstance.01 ClassInstance: ['+ClassInstance+']');
            if (ClassInstance == null) {
                ClassInstance = new RVLoggingConf();
                // Send this event before any unit test activity to load the configuration for debug logging.
                RVUnitTestLoggingConfCustomization.onEventGetLoggingConf(ClassInstance);
    
                //System.debug(LoggingLevel.DEBUG, 'RVLoggingConf.ClassInstance.02_2 ClassInstance: ['+ClassInstance+']');
            }
            //System.debug(LoggingLevel.DEBUG, 'RVLoggingConf.ClassInstance.END ClassInstance: ['+ClassInstance+']');
            return ClassInstance;
        }
    }
}