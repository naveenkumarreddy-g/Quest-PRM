/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 *  This class is used for the enabling and configuration debug logging during unit testing.
 *
 *  IMPORTANT NOTE:
 *  This class is used in unit testing during development.  Please do not remove this class from the code repository.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
public with sharing class RVUnitTestLoggingConfCustomizationDummy implements RVUnitTestLoggingConfInf {
    public static final String TstString_1 = 'onEventGetLoggingConf';
    public static final String TstDebugLoggingStamps = 'BFVVO12L3OH:RVOOI8E404R:59949983893';
    
    public static final String TstVal_LoggingEmailRecipient = 'integration@sf.treehousei.com';
    public static final String TstVal_LoggingOutput = 'SALESFORCE_LOGGING';
    public static final Boolean TstVal_LoggingEnabled = TRUE;
    public static final LoggingLevel TstVal_LogLevel = LoggingLevel.ERROR;

    public void onEventGetLoggingConf(RVUserData userData, RVLoggingConf loggingConf) {
        userData.Data = (Object) new CustomizationClass();
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_1;

        loggingConf.LoggingFilters = TstDebugLoggingStamps;
        loggingConf.LoggingEmailRecipient = TstVal_LoggingEmailRecipient;
        loggingConf.LoggingEnabled = TstVal_LoggingEnabled;
        loggingConf.LoggingOutput = TstVal_LoggingOutput;
        loggingConf.LogLevel = TstVal_LogLevel;
    }

    //
    // Sample Internal Helper Class
    //

    public class CustomizationClass {
        public String Message {
            get;
            set;
        }
    }
}