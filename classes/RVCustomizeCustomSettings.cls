/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This is an Apex customization class that receives events from the Impartner Reseller View PE managed package in
 * order to configure the packaged software to run successfully in this Salesforce environment.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
global with sharing class RVCustomizeCustomSettings implements RVCustomSettingCustomizationInf {

    /***
     * This custom setting is used to set required field values to a default, non-conditional value in standard SFDC
     * objects during the RV-to-SF link integrity enforcement process whenever a standard SFDC object is created to
     * link to a Reseller View object.
     *
     * Return a List of RVSFDCSyncRequiredFields__c objects that represent any customizations that
     * are either new to the environment or that have a value that is different from the default setting or return
     * a  to indicate that no custom settings are affected.
     */
    global List<RVSFDCSyncRequiredFields__c> onEventGetSettingsForRVSFDCSyncRequiredFields(RVUserData userData) {
        return
            new List<RVSFDCSyncRequiredFields__c> {

            };
    }

    /***
     * This custom setting is used to conditionally set field values in standard SFDC objects that are created during
     * the RV-to-SF link integrity enforcement process.
     *
     * Return a List of RVSFDCSyncConditionalRequiredFields__c objects that represent any customizations that
     * are either new to the environment or that have a value that is different from the default setting or return
     * a  to indicate that no custom settings are affected.
     */
    global List<RVSFDCSyncConditionalRequiredFields__c> onEventGetSettingsForRVSFDCSyncConditionalRequiredFields(RVUserData userData) {
        return
            new List<RVSFDCSyncConditionalRequiredFields__c> {

            };
    }

    /***
     * These are dynamic settings that are determined by User, Profile or Organization defaults.
     *
     * Return a List of RVDynamicSettings__c objects that represent any customizations that
     * are either new to the environment or that have a value that is different from the default setting or return
     * a  to indicate that no custom settings are affected.
     */
    global List<RVDynamicSettings__c> onEventGetSettingsForRVDynamicSettings(RVUserData userData) {
        return // Feature not yet supported. Return empty List for now.
            new List<RVDynamicSettings__c> ();
    }

    /***
     * This custom setting controls the behavior of synchronization of field values between Reseller View and SFDC
     * standard objects by mapping which field values will be transferred whenever updates occur.
     *
     * Return a List of RVSFDCSyncFieldMapping__c objects that represent any customizations that
     * are either new to the environment or that have a value that is different from the default setting or return
     * a  to indicate that no custom settings are affected.
     */
    global List<RVSFDCSyncFieldMapping__c> onEventGetSettingsForRVSFDCSyncFieldMapping(RVUserData userData) {
        return
            new List<RVSFDCSyncFieldMapping__c> {
            };
    }

    /***
     * These settings are static and are required independent of user, profile or organization. You may change any
     * setting values. These settings will never have NEW values. We will only be modifying setting values here. In
     * this case the Description__c field is not necessary to include; however, the Name and Value__c fields are
     * required.  If these fields are missing an exception may be thrown.
     *
     * Return a List of RVSFDCSyncFieldMapping__c objects that represent any customizations that have a value
     * that is different from the default setting or return a  to indicate that no custom settings are affected.
     */
    global List<RVStaticSettings__c> onEventGetSettingsForRVStaticSettings(RVUserData userData) {
        return
            new List<RVStaticSettings__c> {
                new RVStaticSettings__c(Name = 'SOI Record Type for SFDC Account', Value__c = 'Partner_Account_Record_Type', Description__c = 'The Name of the Partner SFDC Account record type, if used. Does not apply to Salesforce Professional Edition.'),
                new RVStaticSettings__c(Name = 'SOI Record Type for SFDC Contact', Value__c = 'NONE', Description__c = 'The Name of the Partner Contact SFDC Contact record type, if used. Does not apply to Salesforce Professional Edition.')
            };
    }
}