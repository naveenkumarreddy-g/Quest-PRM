/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class serves as a page controller for the generation of the textual representation of the RVCustomizeCustomSettings
 * class and sends it to the standard Salesforce logging. This text then may be copied-and-pasted into the Developer
 * Console or IDE editor to create the actual Apex class.  The textual representation of the class will contain any
 * custom settings that are either:
 *
 * 1. default settings whose setting values have changed from the default values
 * 2. any new settings that have been introduces since the Reseller View PE package was installed
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
global with sharing class RVPCCustomSettingCustClassGen {

    // The textual content of the RVCustomizeCustomSettings Apex class
    public String ApexClassContent { get; /* private */ set; }

    // Contstructor
    public RVPCCustomSettingCustClassGen() {
        this.ApexClassContent = RVCustomSettingCustClassGen.generateCustomerSettingsCustomizationClass();
        RVLog.debug('RVPCCustomSettingCustClassGen.Constructor.01', 'ApexClassContent: ['+ApexClassContent+']');
    }
}