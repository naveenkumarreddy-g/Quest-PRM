/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 *  This interface defines one event method that allows for the configuration of properties that direct the RVLog class
 *  on how to handle logging in a unit testing execution context.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
global interface RVUnitTestLoggingConfInf {

    // Called before any unit test activity to load the configuration for debug logging.
    //
    // The RVLoggingConf class contains properties that direct the RVDug class how to handle logging.
    //
    // Properties:
    //
    // LoggingEmailRecipient: This is the Email address to which logging statements will be sent.
    // The default value is 'integration@sf.treehousei.com' if this property is null; otherwise, uses the value set.
    //
    // LoggingFilters: This is a 255-maximum-length String that contains debug filters delimited with a colon character.
    // All Impartner software Apex classes should use unique identifying strings to uniquely identify code points in the
    // code and SHOULD ONLY use the RVLog.debug() method, NOT the standard System.debug() method.  For example,
    //
    //   RVLog.debug('AModuleName.methodName.01, 'Something happened here...');
    //
    // In this example, the string, "AModuleName.01" should be unique to a particular module in this code base.  Including
    // this filter in the LoggingFilters property will open up that debug statement to be processed and included in either
    // standard Salesforce debug logging or an debug logging Email.  Multiple filters may be included be delimiting them
    // with the colon character.  For example:
    //
    //   "AModuleName.01:AModuleName.03.01:AnotherModuleName.12.03"
    //
    // Default property values are:
    //   LoggingEnabled = true
    //   LogLevel = LoggingLevel.DEBUG
    //   LoggingOutput = 'NO_LOGGING'
    //   LoggingEmailRecipient: 'integration@sf.treehousei.com'
    //
    // Example of using this event:
    // public onEventGetLoggingConf(RVUserData userData, RVLoggingConf loggingConf) {
    //    loggingConf.LogLevel = LoggingLevel.ERROR;
    //    loggingConf.LoggingOutput = 'EMAIL_LOGGING';
    //    loggingConf.LoggingEmailRecipient = 'joe.schmoe@cocomoe.com';
    //    loggingConf.LoggingFilters = 'AModuleName.01:AModuleName.03.01:AnotherModuleName.12.03';
    //
    //    return loggingConf;
    // }
    //
    void onEventGetLoggingConf(RVUserData userData, RVLoggingConf loggingConf);
}