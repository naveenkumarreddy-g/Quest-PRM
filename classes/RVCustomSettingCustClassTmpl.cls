/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class contains the template for the Apex custom setting customization class that will be generated in the
 * RVCustomSettingCustClassGen class.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
public with sharing class RVCustomSettingCustClassTmpl {

    public static final String ClassTemplate =
        '/***\n' +
            ' * @author(s): Rick Baker, Treehouse Interactive.\n' +
            ' * Description:\n' +
            ' *\n' +
            ' * This is an Apex customization class that receives events from the Impartner Reseller View PE managed package in\n' +
            ' * order to configure the packaged software to run successfully in this Salesforce environment.\n' +
            ' *\n' +
            ' * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.\n' +
            ' ***/\n' +
            'global with sharing class RVCustomizeCustomSettings implements RVCustomSettingCustomizationInf ~1\n' +
            '\n' +
            '    /***\n' +
            '     * This custom setting is used to set required field values to a default, non-conditional value in standard SFDC\n' +
            '     * objects during the RV-to-SF link integrity enforcement process whenever a standard SFDC object is created to\n' +
            '     * link to a Reseller View object.\n' +
            '     *\n' +
            '     * Return a List of RVSFDCSyncRequiredFields__c objects that represent any customizations that\n' +
            '     * are either new to the environment or that have a value that is different from the default setting or return\n' +
            '     * a null to indicate that no custom settings are affected.\n' +
            '     */\n' +
            '    global List<RVSFDCSyncRequiredFields__c> onEventGetSettingsForRVSFDCSyncRequiredFields(RVUserData userData) ~1\n' +
            '        return\n' +
            '            new List<RVSFDCSyncRequiredFields__c> ~1\n' +
            '{0}\n' +
            '            ~2;\n' +
            '    ~2\n' +
            '\n' +
            '    /***\n' +
            '     * This custom setting is used to conditionally set field values in standard SFDC objects that are created during\n' +
            '     * the RV-to-SF link integrity enforcement process.\n' +
            '     *\n' +
            '     * Return a List of RVSFDCSyncConditionalRequiredFields__c objects that represent any customizations that\n' +
            '     * are either new to the environment or that have a value that is different from the default setting or return\n' +
            '     * a null to indicate that no custom settings are affected.\n' +
            '     */\n' +
            '    global List<RVSFDCSyncConditionalRequiredFields__c> onEventGetSettingsForRVSFDCSyncConditionalRequiredFields(RVUserData userData) ~1\n' +
            '        return\n' +
            '            new List<RVSFDCSyncConditionalRequiredFields__c> ~1\n' +
            '{1}\n' +
            '            ~2;\n' +
            '    ~2\n' +
            '\n' +
            '    /***\n' +
            '     * These are dynamic settings that are determined by User, Profile or Organization defaults.\n' +
            '     *\n' +
            '     * Return a List of RVDynamicSettings__c objects that represent any customizations that\n' +
            '     * are either new to the environment or that have a value that is different from the default setting or return\n' +
            '     * a null to indicate that no custom settings are affected.\n' +
            '     */\n' +
            '    global List<RVDynamicSettings__c> onEventGetSettingsForRVDynamicSettings(RVUserData userData) ~1\n' +
            '        return // Feature not yet supported. Return empty List for now.\n' +
            '            new List<RVDynamicSettings__c> ();\n' +
            '    ~2\n' +
            '\n' +
            '    /***\n' +
            '     * This custom setting controls the behavior of synchronization of field values between Reseller View and SFDC\n' +
            '     * standard objects by mapping which field values will be transferred whenever updates occur.\n' +
            '     *\n' +
            '     * Return a List of RVSFDCSyncFieldMapping__c objects that represent any customizations that\n' +
            '     * are either new to the environment or that have a value that is different from the default setting or return\n' +
            '     * a null to indicate that no custom settings are affected.\n' +
            '     */\n' +
            '    global List<RVSFDCSyncFieldMapping__c> onEventGetSettingsForRVSFDCSyncFieldMapping(RVUserData userData) ~1\n' +
            '        return\n' +
            '            new List<RVSFDCSyncFieldMapping__c> ~1\n' +
            '{2}\n' +
            '            ~2;\n' +
            '    ~2\n' +
            '\n' +
            '    /***\n' +
            '     * These settings are static and are required independent of user, profile or organization. You may change any\n' +
            '     * setting values. These settings will never have NEW values. We will only be modifying setting values here. In\n' +
            '     * this case the Description__c field is not necessary to include; however, the Name and Value__c fields are\n' +
            '     * required.  If these fields are missing an exception may be thrown.\n' +
            '     *\n' +
            '     * Return a List of RVSFDCSyncFieldMapping__c objects that represent any customizations that have a value\n' +
            '     * that is different from the default setting or return a null to indicate that no custom settings are affected.\n' +
            '     */\n' +
            '    global List<RVStaticSettings__c> onEventGetSettingsForRVStaticSettings(RVUserData userData) ~1\n' +
            '        return\n' +
            '            new List<RVStaticSettings__c> ~1\n' +
            '{3}\n' +
            '            ~2;\n' +
            '    ~2\n' +
            '~2';
}