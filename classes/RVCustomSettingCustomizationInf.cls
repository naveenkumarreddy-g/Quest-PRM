/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 *  This interface defines event methods that are called to retrieve custom settings that have values that are different
 *  from the custom setting defaults or that are new settings.  These are settings that are particular to a customer's
 *  SFDC environment apart from the default settings.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
global interface RVCustomSettingCustomizationInf {

    /***
     * This custom setting is used to set required field values to a default, non-conditional value in standard SFDC
     * objects during the RV-to-SF link integrity enforcement process whenever a standard SFDC object is created to
     * link to a Reseller View object.
     *
     * Return a List of RVSFDCSyncRequiredFields__c objects that represent any customizations that
     * are either new to the environment or that have a value that is different from the default setting or return
     * a null to indicate that no custom settings are affected.
     */
    List<RVSFDCSyncRequiredFields__c> onEventGetSettingsForRVSFDCSyncRequiredFields(RVUserData userData);

    /***
     * This custom setting is used to conditionally set field values in standard SFDC objects that are created during
     * the RV-to-SF link integrity enforcement process.
     *
     * Return a List of RVSFDCSyncConditionalRequiredFields__c objects that represent any customizations that
     * are either new to the environment or that have a value that is different from the default setting or return
     * a null to indicate that no custom settings are affected.
     */
    List<RVSFDCSyncConditionalRequiredFields__c> onEventGetSettingsForRVSFDCSyncConditionalRequiredFields(RVUserData userData);

    /***
     * These are dynamic settings that are determined by User, Profile or Organization defaults.
     *
     * Return a List of RVDynamicSettings__c objects that represent any customizations that
     * are either new to the environment or that have a value that is different from the default setting or return
     * a null to indicate that no custom settings are affected.
     */
    List<RVDynamicSettings__c> onEventGetSettingsForRVDynamicSettings(RVUserData userData);

    /***
     * This custom setting controls the behavior of synchronization of field values between Reseller View and SFDC
     * standard objects by mapping which field values will be transferred whenever updates occur.
     *
     * Return a List of RVSFDCSyncFieldMapping__c objects that represent any customizations that
     * are either new to the environment or that have a value that is different from the default setting or return
     * a null to indicate that no custom settings are affected.
     */
    List<RVSFDCSyncFieldMapping__c> onEventGetSettingsForRVSFDCSyncFieldMapping(RVUserData userData);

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
    List<RVStaticSettings__c> onEventGetSettingsForRVStaticSettings(RVUserData userData);
}