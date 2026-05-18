/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class contains common and useful static definitions for basic, fundamental Reseller View functionality.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
public with sharing class RVDefines {
    // The Salesforce Professional Edition namespace that determines
    // whether an sObject is a ResellerView sObject
    public static final String RVForSFPENamespace = '';

    // The namespace our managed package is using
    public static final String RVManagedPackageNamespace = RVForSFPENamespace;

    public static final Integer FIELD_IdLength = 18;
    public static final Integer FIELD_IdLengthShort = 15;

    public static final String KeyId = 'Id';
    public static final String KeyRetUrl = 'retURL';
    public static final String DefFieldDelimiter = ',';
    public static final String FullStop = '.';

    // Standard object type names
    public static final String SOBJECT_Account = 'Account';
    public static final String SOBJECT_Contact = 'Contact';

    // These are used to implement reverse SFDC-to-RV object linking
    public static final String FIELD_Id = 'Id';
    public static final String FIELD_Name = 'Name';
    public static final String FIELD_IsPartner = 'isPartner';
    public static final String FIELD_IsCustomerPortal = 'IsCustomerPortal';
    public static final String FIELD_NotificationEmail = 'NotificationEmail__c';
    public static final String FIELD_OpportunityAmountField = 'Amount';
    public static final String FIELD_RVAccountParent = 'rvpe__RVParentAccount__c';
    public static final String FIELD_RVFirstName = 'rvpe__FirstName__c';
    public static final String FIELD_RVLastName = 'rvpe__LastName__c';
    public static final String FIELD_SFAccountParent = 'ParentId';
    public static final String FIELD_SFAccountId = 'AccountId';
    public static final String FIELD_SFFirstName = 'FirstName';
    public static final String FIELD_SFContactAccountId = 'Account';
    public static final String FIELD_SFLastName = 'LastName';
    public static final String FIELD_SyncRequestedAt = 'SyncRequestedAt__c';

    public static final String ObjectFieldDelimiter = ':';
    public static final String FieldDelimiter = ',';
    public static final String MappingSettingFieldA = RVManagedPackageNamespace + 'ObjectAField__c';
    public static final String MappingSettingFieldB = RVManagedPackageNamespace + 'ObjectBField__c';
    
    public static final String HARD_RETURN = '\n';
    public static final String VALUE_None = 'NONE';

    // System setting names for static custom settings
    public static final String SETTING_DisplayErrors = 'Display Errors in User Interface';
    public static final String SETTING_DebugLoggingMaxEmails = 'Logging Emails per Execution Context';
    public static final String SETTING_DebugLoggingEmailRecipient = 'Logging Email Recipient';
    public static final String SETTING_DebugLoggingEnabled = 'Logging Enabled';
    public static final String SETTING_DebugLoggingStamps = 'Logging Filter';
    public static final String SETTING_DebugLoggingLevel = 'Logging Level';
    public static final String SETTING_DebugLoggingOutput = 'Logging Output';
    public static final String SETTING_UsePackageTriggerForRVAccount = 'Use Package Trigger for RV Account';
    public static final String SETTING_UsePackageTriggerForRVMember = 'Use Package Trigger for RV Member';
    public static final String SETTING_UsePackageTriggerForSFAccount = 'Use Package Trigger for SF Account';
    public static final String SETTING_UsePackageTriggerForSFContact = 'Use Package Trigger for SF Contact';
    public static final String SETTING_UsePackageTriggerForSFLead = 'Use Package Trigger for SF Lead';
    public static final String SETTING_UsePackageTriggerForSFOpportunity = 'Use Package Trigger for SF Opportunity';
    public static final String SETTING_FiscalYearMode = 'Fiscal Year Mode';
    public static final String SETTING_FiscalYearPrefix = 'Fiscal Year Name Prefix';

    // These names are names that the core code expects to find present in the RV static settings custom setting. When
    // populating RV static settings make sure to use these names exactly as provided here.
    public static final String SETTING_CustomClassNameForUnitTesting = 'Customization Class for Unit Testing';
    public static final String SETTING_CustomClassNameForUnitTestingLoggingConf = 'Customization Class for Logging Conf';
    
    // This setting contains the name of the customization class that will be used to specify which custom settings are
    // either new or have changed to accommodate the particular SFDC environment.
    public static final String SETTING_RVCustomSettingCustomizationClassName = 'Customization Class for Cust Settings';

    // Logging defines
    public static final String VALUE_LoggingLevelDebug = 'DEBUG';
    public static final String VALUE_LoggingLevelError = 'ERROR';
    public static final String VALUE_LoggingLevelFine = 'FINE';
    public static final String VALUE_LoggingLevelFiner = 'FINER';
    public static final String VALUE_LoggingLevelFinest = 'FINEST';
    public static final String VALUE_LoggingLevelInfo = 'INFO';
    public static final String VALUE_LoggingLevelInternal = 'INTERNAL';
    public static final String VALUE_LoggingLevelNone = VALUE_None;
    public static final String VALUE_LoggingLevelWarn = 'WARN';
    public static final String DEFAULT_LoggingLevel = VALUE_LoggingLevelDebug;

    // Fiscal Year RVDefines)
    public static final String VALUE_FiscalYearModeStandard = 'STANDARD';
    public static final String VALUE_FiscalYearModeCustomByName = 'CUSTOM_BY_NAME';
    public static final String VALUE_FiscalYearModeCustomByYearName = 'CUSTOM_BY_YEAR_NAME';
    public static final String DEFAULT_FiscalYearMode = VALUE_FiscalYearModeStandard;

    public static final String VALUE_FiscalYearPrefixForFiscal = 'PREFIX_FISCAL';
    public static final String VALUE_FiscalYearPrefixForCalendar = 'PREFIX_CALENDAR';
    public static final String DEFAULT_FiscalYearPrefix = VALUE_FiscalYearPrefixForFiscal;

    /***
     * The default Email address to use to which to send debug logging statements if the RV statuc custom setting
     * SETTING_DebugLoggingMode is set to 'integration@sf.treehousei.com'.
     */
    public static final String DEFAULT_LoggingEmailRecipient = 'integration@sf.treehousei.com';

    /***
     * Debug logging modes.
     * NO_LOGGING           - No debug statements will be processed (the default if the custom setting is not present).
     * SALESFORCE_LOGGING   - Send debug statements to the standard Salesforce debug logs.
     * IMPARTNER_LOGGING    - Send debug statements to the RVDebug_c log objects.
     * EMAIL_LOGGING        - Send debug statements to an Email address specified in the SETTING_DebugLoggingEmailAddress custom setting.
     */
    public static final String LOGGINGOutput_NoLogging = 'NO_LOGGING';
    public static final String LOGGINGOutput_SalesforceLogging = 'SALESFORCE_LOGGING';
    public static final String LOGGINGOutput_EmailLogging = 'EMAIL_LOGGING';
    public static final String LOGGINGOutput_ImpartnerLogging = 'IMPARTNER_LOGGING';

    /***
     * IMPORTANT CONCEPT: The RV static settings custom setting in the live, run-time environment can use any name for
     * an Apex customization class. Impartner software will read these values and load the classes indicated in the
     * custom setting, if they are present in the SFDC environment. However, in a unit testing environment the RV static
     * settings custom setting has to be populated with values; therefore, during unit testing we need to provide names
     * of customization classes that will be loaded and used for customization. This presents a dilemma: we need a
     * customization class for testing the customzation of unit testing within the managed package (and our core code
     * repository) and also for the actual customization of unit testing outside of the managed package for a customer's
     * SFDC environment.
     *
     * To date, we are providing customization of basic, overall unit testing and for business plan unit testing.
     * This allows us to configure unit testing to run in any SFDC environment. This means that we need Apex class
     * names for testing inside and outside of the managed package. The names listed here are names of "dummy"
     * classes that will all be included inside of the managed package. These classes handle the actual unit testing
     * and code coverage of the unit testing customization interfaces for each of these classes. Classes that provide
     * unit testing inside of the managed package will use these class names. Test classes that provide unit testing
     * of unit test customization within the managed package will need to modify the RV static custom setting to use
     * the name of the "dummy" class. This is because the core code needs to hard-code a class name to load into the
     * RV static setting which will be used outside of the managed to customize unit testing in an actual SFDC
     * environment. So to test the unit testing customization within the managed package the test will need to change
     * the class name to one that exists inside of the managed package, which will be one of these "dummy" classes.
     */
    public static final String CLASSNAME_RVUnitTestCustomizationClassNameDummy = 'RVUnitTestCustomizationDummy';
    public static final String CLASSNAME_RVUnitTestLoggingConfCustomizationClassNameDummy = 'RVUnitTestLoggingConfCustomizationDummy';
    
    // This customization class will be used to specify which custom settings are either new or have changed to
    // accommodate the particular SFDC environment.
    public static final String CLASSNAME_RVCustomSettingCustomizationClassName = 'RVCustomizeCustomSettings';
    
    // This class will be used for unit testing only.
    public static final String CLASSNAME_RVCustomSettingCustomizationClassNameDummy = 'RVCustomSettingCustomizationDummy';


    /***
     * IMPORTANT NOTE: No classes using these names may exist inside of the managed package! These are Apex class names
     * of customization classes that, if provided, will exist outside of the managed package and to which Impartner
     * software will send events to customize a customer's SFDC environment. If any class using these names are present
     * inside of the managed package then the Impartner software will use those classes instead of the ones we may
     * provide for the customer outside of the managed package, if customization is required. This will nullify any
     * efforts to customize the SFDC environment because the Impartner software inside of the managed package will be
     * sending customization events to a customization class inside of the package instead of to the one we create
     * outside of the package.
     */
    public static final String CLASSNAME_RVUnitTestCustomizationClassName = 'RVCustomizeUnitTesting';
    public static final String CLASSNAME_RVUnitTestCustomizationClassDebugConfName = 'RVUnitTestLoggingConf';
}