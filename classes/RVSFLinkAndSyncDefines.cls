/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class contains common and useful static definitions for Standard Object Integration (link-and-sync)
 * functionality.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
public with sharing class RVSFLinkAndSyncDefines {
    // System setting names for static custom settings
    public static final String SETTING_AutoRefreshFieldMappings = 'SOI Auto Refresh Object Field Mappings';
    public static final String SETTING_CreateNewSFDCAccountsToLink = 'SOI Create New SFDC Accounts to Link';
    public static final String SETTING_CreateNewSFDCContactsToLink = 'SOI Create New SFDC Contacts to Link';
    public static final String SETTING_RVAccountExistingSFDCFieldAPIName = 'SOI Existing Obj Id Field for Account';
    public static final String SETTING_RVMemberExistingSFDCFieldAPIName = 'SOI Existing Obj Id Field for Contact';
    public static final String SETTING_LinkExistingSFDCAccountsByName = 'SOI Link Existing Accounts By Name';
    public static final String SETTING_LinkExistingSFDCContactsByName = 'SOI Link Existing Contacts By Name';
    public static final String SETTING_NewSFDCObjectsOwner = 'SOI New SFDC Standard Objects Owner';// Future feature
    public static final String SETTING_AccountRecordTypeName = 'SOI Record Type for SFDC Account';
    public static final String SETTING_ContactRecordTypeName = 'SOI Record Type for SFDC Contact';
    public static final String SETTING_UseObjectFieldSynchronization = 'SOI Use Object Field Synchronization';
    public static final String SETTING_UseStandardObjectIntegration = 'SOI Use Standard Object Integration';

    // These names are names that the core code expects to find present in the RV static settings custom setting. When
    // populating RV static settings make sure to use these names exactly as provided here.
    public static final String SETTING_CustomClassNameRVSFSync = 'SOI Customization Class for Field Sync';
    public static final String SETTING_CustomClassNameRVSFLink = 'SOI Customization Class for Obj Link';

    // These are used to implement reverse SFDC-to-RV object linking
    public static final String FIELD_ResellerViewExistingSFDCObjectId = 'Existing_SFDC_Object_Id__c';
    public static final String FIELD_LookupFromSFDCAccountToRVAccount = 'RVAccount__c';
    public static final String FIELD_LookupFromSFDCContactToRVMember = 'RVMember__c';

    public static final String SETTING_AccountRecordType = 'Account Record Type Name';
    public static final String SETTING_ContactRecordType = 'Contact Record Type Name';

    // The default setting value for the API name of the Reseller View Existing SFDC Object field for RV Account.
    public static final String DEFAULT_RVAccountExistingSFDCFieldAPIName = FIELD_ResellerViewExistingSFDCObjectId;

    // The default setting value for the API name of the Reseller View Existing SFDC Object field for RV Member.
    public static final String DEFAULT_RVMemberExistingSFDCFieldAPIName = FIELD_ResellerViewExistingSFDCObjectId;

    // The default Reseller View record type name for the Account object
    public static final String DEFAULT_RecordTypeDevNameForAccount = 'Partner';

    // The default Reseller View record type name for the Contact object
    public static final String DEFAULT_RecordTypeDevNameForContact = 'NAM_EMEA_LAT_APAC';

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
    public static final String CLASSNAME_RVSFLinkCustomizationClassNameDummy = 'RVSFLinkCustomizationDummy';
    public static final String CLASSNAME_RVSFSyncCustomizationClassNameDummy = 'RVSFSyncCustomizationDummy';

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
    public static final String CLASSNAME_RVSFLinkCustomizationClassName = 'RVCustomizeRVSFLink';
    public static final String CLASSNAME_RVSFSyncCustomizationClassName = 'RVCustomizeRVSFSync';

    /***
     * These are "SenderDisplayName" tags used in the RVLog.flushLogEntries() method for identifying from what feature
     * ("Standard Object Linking," "Business Plan," or "MDF") debug information was compiled and sent to Email.
     */
    public static final String LOGGINGSubjectForObjectFieldSync = 'Object Field Synchronization';
    public static final String LOGGINGSubjectForStandardObjectLinking = 'Standard Object Linking';
}