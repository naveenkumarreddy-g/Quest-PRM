/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 *  This class is used for the customization of unit testing of Impartner products.  Customization is achieved by
 *  capturing and processing events from Impartner product unit tests.  This allows Impartner products to run in any
 *  SFDC environment without the modification of any unit test source code.
 *
 *  IMPORTANT NOTE:
 *  This class is used in unit testing during development.  Please do not remove this class from the code repository.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
public with sharing class RVCustomSettingCustomizationDummy implements RVCustomSettingCustomizationInf {

    /***
     * This custom setting is used to set required field values to a default, non-conditional value in standard SFDC
     * objects during the RV-to-SF link integrity enforcement process whenever a standard SFDC object is created to
     * link to a Reseller View object.
     *
     * Return a List of RVSFDCSyncRequiredFields__c objects that represent any customizations that
     * are either new to the environment or that have a value that is different from the default setting or return
     * a null to indicate that no custom settings are affected.
     */
    public List<RVSFDCSyncRequiredFields__c> onEventGetSettingsForRVSFDCSyncRequiredFields(RVUserData userData) {
        return
            new List<RVSFDCSyncRequiredFields__c> {
                new RVSFDCSyncRequiredFields__c(Name = 'SF Account Rating', RVSObjectSchemaType__c = 'Account', RVFieldSchemaType__c = 'Rating', DefaultValue__c = 'Warm'),
                new RVSFDCSyncRequiredFields__c(Name = 'SF Account Web Site', RVSObjectSchemaType__c = 'Account', RVFieldSchemaType__c = 'Website', DefaultValue__c = 'www.somewhere.com'),
                new RVSFDCSyncRequiredFields__c(Name = 'SF Contact Languages', RVSObjectSchemaType__c = 'Contact', RVFieldSchemaType__c = 'DoNotCall', DefaultValue__c = 'true'),
                new RVSFDCSyncRequiredFields__c(Name = 'SF Contact Lead Source', RVSObjectSchemaType__c = 'Contact', RVFieldSchemaType__c = 'LeadSource', DefaultValue__c = 'Employee Referral')
            };
    }

    /***
     * This custom setting is used to conditionally set field values in standard SFDC objects that are created during
     * the RV-to-SF link integrity enforcement process.
     *
     * Return a List of RVSFDCSyncConditionalRequiredFields__c objects that represent any customizations that
     * are either new to the environment or that have a value that is different from the default setting or return
     * a null to indicate that no custom settings are affected.
     */
    public List<RVSFDCSyncConditionalRequiredFields__c> onEventGetSettingsForRVSFDCSyncConditionalRequiredFields(RVUserData userData) {
        return
            new List<RVSFDCSyncConditionalRequiredFields__c> {
                new RVSFDCSyncConditionalRequiredFields__c(Name = 'RV Account Partner Level 1', Active__c = true, ObjectAField__c = 'rvpe__RVAccount__c:rvpe__PartnerLevel__c', ObjectAFieldValue__c = 'Distributor', ObjectBField__c = 'Account:Industry', ObjectBFieldValue__c = 'Shipping'),
                new RVSFDCSyncConditionalRequiredFields__c(Name = 'RV Account Partner Level 2', Active__c = true, ObjectAField__c = 'rvpe__RVAccount__c:rvpe__PartnerLevel__c', ObjectAFieldValue__c = 'Distributor', ObjectBField__c = 'Account:AccountSource', ObjectBFieldValue__c = 'External Referral'),
                new RVSFDCSyncConditionalRequiredFields__c(Name = 'RV Member Partner Title 1', Active__c = true, ObjectAField__c = 'rvpe__RVMember__c:rvpe__Title__c', ObjectAFieldValue__c = 'The Big Cheese', ObjectBField__c = 'Contact:AssistantName', ObjectBFieldValue__c = 'The Little Cheese'),
                new RVSFDCSyncConditionalRequiredFields__c(Name = 'RV Member Partner Title 2', Active__c = true, ObjectAField__c = 'rvpe__RVMember__c:rvpe__Title__c', ObjectAFieldValue__c = 'The Big Cheese', ObjectBField__c = 'Contact:AssistantPhone', ObjectBFieldValue__c = '801-234-5678')
            };
    }

    /***
     * These are dynamic settings that are determined by User, Profile or Organization defaults.
     *
     * Return a List of RVDynamicSettings__c objects that represent any customizations that
     * are either new to the environment or that have a value that is different from the default setting or return
     * a null to indicate that no custom settings are affected.
     */
    public List<RVDynamicSettings__c> onEventGetSettingsForRVDynamicSettings(RVUserData userData) {
        return
            new List<RVDynamicSettings__c> {
                new RVDynamicSettings__c(NotificationEmail__c = RVDefines.DEFAULT_LoggingEmailRecipient)
            };
    }

    /***
     * This custom setting controls the behavior of synchronization of field values between Reseller View and SFDC
     * standard objects by mapping which field values will be transferred whenever updates occur.
     *
     * Return a List of RVSFDCSyncFieldMapping__c objects that represent any customizations that
     * are either new to the environment or that have a value that is different from the default setting or return
     * a null to indicate that no custom settings are affected.
     */
    public List<RVSFDCSyncFieldMapping__c> onEventGetSettingsForRVSFDCSyncFieldMapping(RVUserData userData) {
        return
            new List<RVSFDCSyncFieldMapping__c> {
                new RVSFDCSyncFieldMapping__c(Name = RVCustomSettingLoaderForFldMappings.DEFAULT_AccountBillingCity, Active__c = FALSE, ObjectAField__c = 'rvpe__RVAccount__c:rvpe__City__c', ObjectBField__c = 'Account:BillingCity'),
                new RVSFDCSyncFieldMapping__c(Name = RVCustomSettingLoaderForFldMappings.DEFAULT_AccountBillingCountry, Active__c = FALSE, ObjectAField__c = 'rvpe__RVAccount__c:rvpe__Country__c', ObjectBField__c = 'Account:BillingCountry'),
                new RVSFDCSyncFieldMapping__c(Name = RVCustomSettingLoaderForFldMappings.DEFAULT_AccountBillingPostalCode, Active__c = FALSE, ObjectAField__c = 'rvpe__RVAccount__c:rvpe__ZipPostal__c', ObjectBField__c = 'Account:BillingPostalCode'),
                new RVSFDCSyncFieldMapping__c(Name = RVCustomSettingLoaderForFldMappings.DEFAULT_AccountBillingState, Active__c = FALSE, ObjectAField__c = 'rvpe__RVAccount__c:rvpe__StateProvince__c', ObjectBField__c = 'Account:BillingState'),
                new RVSFDCSyncFieldMapping__c(Name = RVCustomSettingLoaderForFldMappings.DEFAULT_AccountBillingStreet, Active__c = FALSE, ObjectAField__c = 'rvpe__RVAccount__c:rvpe__Address1__c', ObjectBField__c = 'Account:BillingStreet'),
                new RVSFDCSyncFieldMapping__c(Name = 'Account Description', Active__c = true, ObjectAField__c = 'rvpe__RVAccount__c:Comments__c', ObjectBField__c = 'Account:Description')
            };
    }

    /***
     * These settings are static and are required independent of user, profile or organization. You may change any
     * setting values. These settings will never have NEW values. We will only be modifying setting values here. In
     * this case the Description__c field is not necessary to include; however, the Name and Value__c fields are
     * required.  If these fields are missing an exception may be thrown.
     *
     * Return a List of RVSFDCSyncFieldMapping__c objects that represent any customizations that have a value that
     * is different from the default setting or return a null to indicate that no custom settings are affected.
     */
    public List<RVStaticSettings__c> onEventGetSettingsForRVStaticSettings(RVUserData userData) {
        return
            new List<RVStaticSettings__c> {
                new RVStaticSettings__c(Name = RVDefines.SETTING_FiscalYearMode, Value__c = RVDefines.VALUE_FiscalYearModeCustomByYearName, Description__c = 'A value of STANDARD uses the standard fiscal year. A value of CUSTOM_BY_NAME:<name> uses a named fiscal year definition (separated by colon). A value of CUSTOM_BY_YEAR_NAME uses a custom fiscal year by year name definition. Default: STANDARD.'),
                new RVStaticSettings__c(Name = RVDefines.SETTING_UsePackageTriggerForRVAccount, Value__c = 'FALSE', Description__c = 'A value of TRUE initiates Impartner software logic related to Reseller View Account objects via a trigger in the Impartner managed package.  A value of FALSE passes control to a trigger outside of the managed package. Default: TRUE.'),
                new RVStaticSettings__c(Name = RVDefines.SETTING_UsePackageTriggerForRVMember, Value__c = 'FALSE', Description__c = 'A value of TRUE initiates Impartner software logic related to Reseller View Member objects via a trigger in the Impartner managed package.  A value of FALSE passes control to a trigger outside of the managed package. Defauilt: TRUE.'),
                new RVStaticSettings__c(Name = RVDefines.SETTING_UsePackageTriggerForSFAccount, Value__c = 'FALSE', Description__c = 'A value of TRUE initiates Impartner software logic related to SFDC Account objects via a trigger in the Impartner managed package.  A value of FALSE passes control to a trigger outside of the managed package. Default: TRUE.'),
                new RVStaticSettings__c(Name = RVDefines.SETTING_UsePackageTriggerForSFContact, Value__c = 'FALSE', Description__c = 'A value of TRUE initiates Impartner software logic related to SFDC Contact objects via a trigger in the Impartner managed package.  A value of FALSE passes control to a trigger outside of the managed package. Default: TRUE.'),
                new RVStaticSettings__c(Name = RVDefines.SETTING_UsePackageTriggerForSFLead, Value__c = 'FALSE', Description__c = 'A value of TRUE initiates Impartner software logic related to SFDC Lead objects via a trigger in the Impartner managed package.  A value of FALSE passes control to a trigger outside of the managed package. Default: TRUE.'),
                new RVStaticSettings__c(Name = RVDefines.SETTING_UsePackageTriggerForSFOpportunity, Value__c = 'FALSE', Description__c = 'A value of TRUE initiates Impartner software logic related to SFDC Opportunity objects via a trigger in the Impartner managed package.  A value of FALSE passes control to a trigger outside of the managed package. Default: TRUE.')
            };
    }
}