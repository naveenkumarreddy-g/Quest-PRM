/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This subclass of the base class RVTestEngine that contains common, useful unit testing
 * defines and utility methods to aid in more easily crafting unit testing of Apex classes
 * and Visualforce pages pertaining to Reseller View-to-SFDC object linking and synchronization.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
global with sharing class RVSFLinkAndSyncTestUtil extends RVTestEngine {

    /***
     * Call super class to add custom setting entries to the RVStaticCustomSetting__c setting that
     * are particular to this functionality
     */
    global static void initEnvironment () {
        RVTestEngine.initEnvironment();

        // The "Reseller View SFDC Sync Required Fields" custom settings
        List<RVSFDCSyncRequiredFields__c> syncRequiredFields = new List<RVSFDCSyncRequiredFields__c> {
            new RVSFDCSyncRequiredFields__c (Name = 'SF Account Rating', RVSObjectSchemaType__c = 'Account', RVFieldSchemaType__c = 'Rating', DefaultValue__c = 'Warm'),
            new RVSFDCSyncRequiredFields__c (Name = 'SF Account Web Site', RVSObjectSchemaType__c = 'Account', RVFieldSchemaType__c = 'Website', DefaultValue__c = 'www.somewhere.com'),
            new RVSFDCSyncRequiredFields__c (Name = 'SF Contact Languages', RVSObjectSchemaType__c = 'Contact', RVFieldSchemaType__c = 'DoNotCall', DefaultValue__c = 'true'),
            new RVSFDCSyncRequiredFields__c (Name = 'SF Contact Lead Source', RVSObjectSchemaType__c = 'Contact', RVFieldSchemaType__c = 'LeadSource', DefaultValue__c = 'Employee Referral')
        };
        insert syncRequiredFields;

        // The "Reseller View SFDC Sync Conditional Required Fields" custom settings
        List<RVSFDCSyncConditionalRequiredFields__c> syncConditionalRequiredFields = new List<RVSFDCSyncConditionalRequiredFields__c> {
            new RVSFDCSyncConditionalRequiredFields__c (Name = 'RV Account Partner Level 1', Active__c = true, ObjectAField__c = 'rvpe__RVAccount__c:rvpe__PartnerLevel__c', ObjectAFieldValue__c = 'Distributor', ObjectBField__c = 'Account:Industry', ObjectBFieldValue__c = 'Shipping'),
            new RVSFDCSyncConditionalRequiredFields__c (Name = 'RV Account Partner Level 2', Active__c = true, ObjectAField__c = 'rvpe__RVAccount__c:rvpe__PartnerLevel__c', ObjectAFieldValue__c = 'Distributor', ObjectBField__c = 'Account:AccountSource', ObjectBFieldValue__c = 'External Referral'),
            new RVSFDCSyncConditionalRequiredFields__c (Name = 'RV Member Partner Title 1', Active__c = true, ObjectAField__c = 'rvpe__RVMember__c:rvpe__Title__c', ObjectAFieldValue__c = 'The Big Cheese', ObjectBField__c = 'Contact:AssistantName', ObjectBFieldValue__c = 'The Little Cheese'),
            new RVSFDCSyncConditionalRequiredFields__c (Name = 'RV Member Partner Title 2', Active__c = true, ObjectAField__c = 'rvpe__RVMember__c:rvpe__Title__c', ObjectAFieldValue__c = 'The Big Cheese', ObjectBField__c = 'Contact:AssistantPhone', ObjectBFieldValue__c = '801-234-5678')
        };
        insert syncConditionalRequiredFields;
    }

    global static void disableSyncNames() {
        Set<String> lookupKeys = new Set<String> {
            RVCustomSettingLoaderForFldMappings.DEFAULT_AccountName,
            RVCustomSettingLoaderForFldMappings.DEFAULT_ContactFirstName,
            RVCustomSettingLoaderForFldMappings.DEFAULT_ContactLastName
        };

        RVLog.debug('RVSFLinkAndSyncTestUtil.disableSyncNames.01', 'lookupKeys: ['+lookupKeys+']');

        Map<String, RVSFDCSyncFieldMapping__c> lookupTable = RVSFDCSyncFieldMapping__c.getAll();
        RVLog.debug('RVSFLinkAndSyncTestUtil.disableSyncNames.02', 'lookupTable: ['+lookupTable+']');

        List<RVSFDCSyncFieldMapping__c> settingsToUpdate = new List<RVSFDCSyncFieldMapping__c> ();

        for (String lookupKey : lookupKeys) {
            RVSFDCSyncFieldMapping__c settingToUpdate = lookupTable.get(lookupKey);
            RVLog.debug('RVSFLinkAndSyncTestUtil.disableSyncNames.03', 'settingToUpdate: ['+settingToUpdate+']');
            if (settingToUpdate != null) {
                settingToUpdate.Active__c = false;
                settingsToUpdate.add(settingToUpdate);
            }
        }

        RVLog.debug('RVSFLinkAndSyncTestUtil.disableSyncNames.03', 'Current Settings: ['+RVSFDCSyncFieldMapping__c.getAll().values()+']');
        update settingsToUpdate;
    }
}