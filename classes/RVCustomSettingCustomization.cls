/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 *  This class handles the instantiation of an RV Customization Class, if it exists in the SFDC environment
 *  and implements the RVCustomSettingCustomizationInf interface.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
public with sharing class RVCustomSettingCustomization extends RVCustomizationClassLoader {
    
    private static final String ClassName = RVCustomSettingUtil.getCustomClassNameForCustomSettings();
    private static final RVCustomSettingCustomization ClassLoader = new RVCustomSettingCustomization(ClassName);
    private static final RVCustomSettingCustomizationInf ClassInstance = (RVCustomSettingCustomizationInf) ClassLoader.getInstance();
    
    // This needs to be visible for some cases in which the outside world has use for it.
    public static final RVUserData UserData = ClassLoader.UserData;
    
    // Constructor registers the Apex custom class name.
    public RVCustomSettingCustomization(String classNameToRegister) {
        super(classNameToRegister);
        RVLog.debug('RVCustomSettingCustomization.constructor.01', 'classNameToRegister: [' + classNameToRegister + ']');
    }
    
    // Perform verification that the Apex custom class imlements the expected interface.
    override public Boolean onEventVerifyClassInterfaceImplementation(Type classType) {
        RVLog.debug('RVCustomSettingCustomization.onEventVerifyClassInterfaceImplementation', 'Implements Interface?: [' + ((RVCustomSettingCustomizationInf) classType.newInstance() != null) + ']');
        return ((RVCustomSettingCustomizationInf) classType.newInstance() != null);
    }
    
    //
    // Event processing entry points
    //

    /***
     * This custom setting is used to set required field values to a default, non-conditional value in standard SFDC
     * objects during the RV-to-SF link integrity enforcement process whenever a standard SFDC object is created to
     * link to a Reseller View object.
     *
     * Return a List of RVSFDCSyncRequiredFields__c objects that represent any customizations that
     * are either new to the environment or that have a value that is different from the default setting or return
     * a null to indicate that no custom settings are affected.
     */
    public static List<RVSFDCSyncRequiredFields__c> onEventGetSettingsForRVSFDCSyncRequiredFields() {
        List<RVSFDCSyncRequiredFields__c> settingsToReturn = new List<RVSFDCSyncRequiredFields__c>();
        RVLog.debug('RVBizPlanCustomization.onEventGetSettingsForRVSFDCSyncRequiredFields.01', 'ClassLoader.getInstance(): [' + ClassLoader.getInstance() + ']');
        RVLog.debug('RVBizPlanCustomization.onEventGetSettingsForRVSFDCSyncRequiredFields.02', 'UserData: [' + UserData + ']');
        if (ClassInstance != null) {
            List<RVSFDCSyncRequiredFields__c> affectedSettings = ClassInstance.onEventGetSettingsForRVSFDCSyncRequiredFields(UserData);
            RVLog.debug('RVBizPlanCustomization.onEventGetSettingsForRVSFDCSyncRequiredFields.03', 'affectedSettings: [' + affectedSettings + ']');
            if (!(affectedSettings == null || affectedSettings.isEmpty())) {
                settingsToReturn.addAll(affectedSettings);
            }
        }
        RVLog.debug('RVBizPlanCustomization.onEventGetSettingsForRVSFDCSyncRequiredFields.END', 'settingsToReturn: [' + settingsToReturn + ']');
        return settingsToReturn;
    }

    /***
     * This custom setting is used to conditionally set field values in standard SFDC objects that are created during
     * the RV-to-SF link integrity enforcement process.
     *
     * Return a List of RVSFDCSyncConditionalRequiredFields__c objects that represent any customizations that
     * are either new to the environment or that have a value that is different from the default setting or return
     * a null to indicate that no custom settings are affected.
     */
    public static List<RVSFDCSyncConditionalRequiredFields__c> onEventGetSettingsForRVSFDCSyncConditionalRequiredFields() {
        List<RVSFDCSyncConditionalRequiredFields__c> settingsToReturn = new List<RVSFDCSyncConditionalRequiredFields__c>();
        RVLog.debug('RVBizPlanCustomization.onEventGetSettingsForRVSFDCSyncConditionalRequiredFields.01', 'ClassLoader.getInstance(): [' + ClassLoader.getInstance() + ']');
        RVLog.debug('RVBizPlanCustomization.onEventGetSettingsForRVSFDCSyncConditionalRequiredFields.02', 'UserData: [' + UserData + ']');
        if (ClassInstance != null) {
            List<RVSFDCSyncConditionalRequiredFields__c> affectedSettings = ClassInstance.onEventGetSettingsForRVSFDCSyncConditionalRequiredFields(UserData);
            if (!(affectedSettings == null || affectedSettings.isEmpty())) {
                settingsToReturn.addAll(affectedSettings);
            }
        }
        return settingsToReturn;
    }

    /***
     * These are dynamic settings that are determined by User, Profile or Organization defaults.
     *
     * Return a List of RVDynamicSettings__c objects that represent any customizations that
     * are either new to the environment or that have a value that is different from the default setting or return
     * a null to indicate that no custom settings are affected.
     */
    public static List<RVDynamicSettings__c> onEventGetSettingsForRVDynamicSettings() {
        List<RVDynamicSettings__c> settingsToReturn = new List<RVDynamicSettings__c>();
        RVLog.debug('RVBizPlanCustomization.onEventGetSettingsForRVDynamicSettings.01', 'ClassLoader.getInstance(): [' + ClassLoader.getInstance() + ']');
        RVLog.debug('RVBizPlanCustomization.onEventGetSettingsForRVDynamicSettings.02', 'UserData: [' + UserData + ']');
        if (ClassInstance != null) {
            List<RVDynamicSettings__c> affectedSettings = ClassInstance.onEventGetSettingsForRVDynamicSettings(UserData);
            if (!(affectedSettings == null || affectedSettings.isEmpty())) {
                settingsToReturn.addAll(affectedSettings);
            }
        }
        return settingsToReturn;
    }

    /***
     * This custom setting controls the behavior of synchronization of field values between Reseller View and SFDC
     * standard objects by mapping which field values will be transferred whenever updates occur.
     *
     * Return a List of RVSFDCSyncFieldMapping__c objects that represent any customizations that
     * are either new to the environment or that have a value that is different from the default setting or return
     * a null to indicate that no custom settings are affected.
     */
    public static List<RVSFDCSyncFieldMapping__c> onEventGetSettingsForRVSFDCSyncFieldMapping() {
        List<RVSFDCSyncFieldMapping__c> settingsToReturn = new List<RVSFDCSyncFieldMapping__c>();
        RVLog.debug('RVBizPlanCustomization.onEventGetSettingsForRVSFDCSyncFieldMapping.01', 'ClassLoader.getInstance(): [' + ClassLoader.getInstance() + ']');
        RVLog.debug('RVBizPlanCustomization.onEventGetSettingsForRVSFDCSyncFieldMapping.02', 'UserData: [' + UserData + ']');
        if (ClassInstance != null) {
            List<RVSFDCSyncFieldMapping__c> affectedSettings = ClassInstance.onEventGetSettingsForRVSFDCSyncFieldMapping(UserData);
            if (!(affectedSettings == null || affectedSettings.isEmpty())) {
                settingsToReturn.addAll(affectedSettings);
            }
        }
        return settingsToReturn;
    }

    /***
     * These settings are static and are required independent of user, profile or organization. You may change any
     * setting values. These settings will never have NEW values. We will only be modifying setting values here. In
     * this case the Description__c field is not necessary to include; however, the Name and Value__c fields are
     * required.  If these fields are missing an exception may be thrown.
     *
     * Return a List of RVSFDCSyncFieldMapping__c objects that represent any customizations that
     * are either new to the environment or that have a value that is different from the default setting or return
     * a null to indicate that no custom settings are affected.
     */
    public static List<RVStaticSettings__c> onEventGetSettingsForRVStaticSettings() {
        List<RVStaticSettings__c> settingsToReturn = new List<RVStaticSettings__c>();
        RVLog.debug('RVBizPlanCustomization.onEventGetSettingsForRVStaticSettings.01', 'ClassLoader.getInstance(): [' + ClassLoader.getInstance() + ']');
        RVLog.debug('RVBizPlanCustomization.onEventGetSettingsForRVStaticSettings.02', 'UserData: [' + UserData + ']');
        if (ClassInstance != null) {
            List<RVStaticSettings__c> affectedSettings = ClassInstance.onEventGetSettingsForRVStaticSettings(UserData);
            if (!(affectedSettings == null || affectedSettings.isEmpty())) {
                settingsToReturn.addAll(affectedSettings);
            }
        }
        return settingsToReturn;
    }
}