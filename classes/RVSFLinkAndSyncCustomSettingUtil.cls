/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This subclass of the base class RVCustomSettingUtil that contains common, useful utility methods to aid in
 * more easily crafting unit testing of Apex classes* and Visualforce pages pertaining to Reseller View-to-SFDC
 * object linking and synchronization.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
global with sharing class RVSFLinkAndSyncCustomSettingUtil extends RVCustomSettingUtil {
    private static final String MaskValidationLookupKey = '{0}:{1}';
    private static List<RVSFDCSyncRequiredFields__c> ActiveSettings = null;

    /***
     * Returns true if the customer wants to copy fields from object to object or within the same object
     * that are mapped in the Reseller View Field Synch Mapping custom setting.
     *
     * Default: true
     */
    global static Boolean getCopyMappedFields() {
        return
            RVCustomSettingUtil.ClassInstance.getRVStaticSettingBooleanType(
                RVSFLinkAndSyncDefines.SETTING_UseObjectFieldSynchronization,
                true); // Default setting
    }

    /***
     * Returns true if the customer wants to automatically populate and re-populate field mapping settings
     * that are mapped in the Reseller View Field Synch Mapping custom setting everytime a field copy
     * operation is performed.
     *
     * Default: false
     */
    global static Boolean getAutoRefreshFieldMappings() {
        return
            RVCustomSettingUtil.ClassInstance.getRVStaticSettingBooleanType(
                RVSFLinkAndSyncDefines.SETTING_AutoRefreshFieldMappings,
                false); // Default setting
    }

    /***
     * Returns true if the customer wants to create and link new standard SFDC Accounts whenever new RV Accounts are
     * created (and we are not linking up to existing standard SFDC Accounts).
     *
     * Default: true
     */
    global static Boolean getCreateNewSFAccountsToLink() {
        return
            RVCustomSettingUtil.ClassInstance.getRVStaticSettingBooleanType(
                RVSFLinkAndSyncDefines.SETTING_CreateNewSFDCAccountsToLink,
                true); // Default setting
    }

    /***
     * Returns true if the customer wants to create and link new standard SFDC Contacts whenever new RV Contacts are
     * created (and we are not linking up to existing standard SFDC Contacts).
     *
     * Default: true
     */
    global static Boolean getCreateNewSFContactsToLink() {
        return
            RVCustomSettingUtil.ClassInstance.getRVStaticSettingBooleanType(
                RVSFLinkAndSyncDefines.SETTING_CreateNewSFDCContactsToLink,
                true); // Default setting
    }

    /***
     * Returns true if the customer wants to link Reseller View Accounts to existing standard SFDC Accounts
     * by matching name whenever new RV Accounts are created (and we are not linking up to existing standard
     * SFDC Accounts by Account Id).
     *
     * Default: true
     */
    global static Boolean getLinkExistingSFDCAccountsByName() {
        return
            RVCustomSettingUtil.ClassInstance.getRVStaticSettingBooleanType(
                RVSFLinkAndSyncDefines.SETTING_LinkExistingSFDCAccountsByName,
                true); // Default setting
    }

    /***
     * Returns true if the customer wants to link Reseller View Contacts to existing standard SFDC Contacts
     * by matching name whenever new RV Contacts are created (and we are not linking up to existing standard
     * SFDC Contacts by Contact Id).
     *
     * Default: true
     */
    global static Boolean getLinkExistingSFDCContactsByName() {
        return
            RVCustomSettingUtil.ClassInstance.getRVStaticSettingBooleanType(
                RVSFLinkAndSyncDefines.SETTING_LinkExistingSFDCContactsByName,
                true); // Default setting
    }

    /***
     * Returns true if Standard Object Integration is in use; otherwise, Standard Object Integration functionality
     * is ignored.
     *
     * Default: true
     */
    global static Boolean getUseStandardObjectIntegration() {
        return
            RVCustomSettingUtil.ClassInstance.getRVStaticSettingBooleanType(
                RVSFLinkAndSyncDefines.SETTING_UseStandardObjectIntegration,
                true); // Default setting
    }

    /***
     * This setting value determines the API name of the Reseller View Existing SFDC Object field for RV Account.
     * If the setting is not present then the default value returned is: "Existing_SFDC_Object_Id__c"
     *
     * Default: RVSFLinkAndSyncDefines.DEFAULT_RVAccountExistingSFDCFieldAPIName
     */
    global static String getRVAccountExistingSFDCFieldAPIName() {
        return
            RVCustomSettingUtil.ClassInstance.getRVStaticSettingStringType(
                RVSFLinkAndSyncDefines.SETTING_RVAccountExistingSFDCFieldAPIName,
                RVSFLinkAndSyncDefines.DEFAULT_RVAccountExistingSFDCFieldAPIName);    // The default
    }

    /***
     * This setting value determines the API name of the Reseller View Existing SFDC Object field for RV Member.
     * If the setting is not present then the default value returned is: "Existing_SFDC_Object_Id__c"
     *
     * Default: RVSFLinkAndSyncDefines.DEFAULT_RVMemberExistingSFDCFieldAPIName
     */
    global static String getRVMemberExistingSFDCFieldAPIName() {
        return
            RVCustomSettingUtil.ClassInstance.getRVStaticSettingStringType(
                RVSFLinkAndSyncDefines.SETTING_RVMemberExistingSFDCFieldAPIName,
                RVSFLinkAndSyncDefines.DEFAULT_RVMemberExistingSFDCFieldAPIName);    // The default
    }

    /***
     * Returns the name of the Reseller View RV-to-SF link integrity enforcement customization class.
     *
     * Default: RVSFLinkAndSyncDefines.CLASSNAME_RVSFLinkCustomizationClassName
     */
    global static String getCustomClassNameForRVSFLink() {
        return
            RVCustomSettingUtil.ClassInstance.getRVStaticSettingStringType(
                RVSFLinkAndSyncDefines.SETTING_CustomClassNameRVSFLink,
                RVSFLinkAndSyncDefines.CLASSNAME_RVSFLinkCustomizationClassName);    // The default
    }

    /***
     * Returns the name of the Reseller View RV-to-SF Forward/Reverse Synchronization customization class.
     *
     * Default: RVSFLinkAndSyncDefines.CLASSNAME_RVSFSyncCustomizationClassName
     */
    global static String getCustomClassNameForRVSFSync() {
        return
            RVCustomSettingUtil.ClassInstance.getRVStaticSettingStringType(
                RVSFLinkAndSyncDefines.SETTING_CustomClassNameRVSFSync,
                RVSFLinkAndSyncDefines.CLASSNAME_RVSFSyncCustomizationClassName);    // The default
    }

    /***
     * Returns the name of the Reseller View record type for the Account object type.
     *
     * Default: RVSFLinkAndSyncDefines.DEFAULT_RecordTypeDevNameForAccount
     */
    global static String getRVRecordTypeNameForAccount() {
        return
            RVCustomSettingUtil.ClassInstance.getRVStaticSettingStringType(
                RVSFLinkAndSyncDefines.SETTING_AccountRecordTypeName,
                null);    // The default
    }

    /***
     * Returns the name of the Reseller View record type for the Contact object type.
     *
     * Default: RVSFLinkAndSyncDefines.DEFAULT_RecordTypeDevNameForContact
     */
    global static String getRVRecordTypeNameForContact() {
        return
            RVCustomSettingUtil.ClassInstance.getRVStaticSettingStringType(
                RVSFLinkAndSyncDefines.SETTING_ContactRecordTypeName,
                null);    // The default
    }

    /***
     * Finds and returns the Id of record type that matches the ResellerView custom setting
     * and sObject name. Otherwise, returns null.
     ***/
    public static Id getRecordTypeIdBySObjectType(String sObjectType) {
        RVLog.debug('RVSFLinkAndSyncCustomSettingUtil.getRecordTypeIdBySObjectType.01', 'sObjectType: [' + sObjectType + ']');

        Id returnRecTypeId = null;
        String recTypeDevName = null;

        if (sObjectType == RVDefines.SOBJECT_Account) {
            recTypeDevName = getRVRecordTypeNameForAccount();
        } else if (sObjectType == RVDefines.SOBJECT_Contact) {
            recTypeDevName = getRVRecordTypeNameForContact();
        }

        RVLog.debug('RVSFLinkAndSyncCustomSettingUtil.getRecordTypeIdBySObjectType.02', 'sObjectType: [' + sObjectType + '] recTypeDevName: [' + recTypeDevName + ']');

        if (recTypeDevName != null) {
            returnRecTypeId = RVUtil.getRecordTypeId(sObjectType, recTypeDevName);
            RVLog.debug('RVSFLinkAndSyncCustomSettingUtil.getRecordTypeIdBySObjectType.03', 'sObjectType: [' + sObjectType + '] recTypeDevName: [' + recTypeDevName + '] returnRecTypeId: [' + returnRecTypeId + ']');
        }

        RVLog.debug('RVSFLinkAndSyncCustomSettingUtil.getRecordTypeIdBySObjectType.END', 'sObjectType: [' + sObjectType + '] recTypeDevName: [' + recTypeDevName + '] returnRecTypeId: [' + returnRecTypeId + ']');
        return returnRecTypeId;
    }

    // ===== Supporting Methods BEGIN =======================================================================

    /***
     * Will either update an existing RV static setting if present or insert it if not present.
     */
    global static void setRVSFDCSyncFieldMappingValues(String settingName, Boolean active, String objFieldAValue, String objFieldBValue) {
        RVLog.debug('RVCustomSettingUtil.setRVSFDCSyncFieldMappingValue.01', 'Setting Name: [' + settingName + '] active: [' + active + '] objFieldAValue: [' + objFieldAValue + '] objFieldBValue: [' + objFieldBValue + ']');
        RVSFDCSyncFieldMapping__c setting = null;
        try {
            setting = [
                SELECT Active__c, ObjectAField__c, ObjectBField__c
                FROM RVSFDCSyncFieldMapping__c
                WHERE Name = :settingName
                LIMIT 1
            ];
            setting.Active__c = active;
            setting.ObjectAField__c = objFieldAValue;
            setting.ObjectBField__c = objFieldBValue;
            RVDMLHandler.updateRecord(setting);
            RVLog.debug('RVCustomSettingUtil.setRVSFDCSyncFieldMappingValue.02', 'Setting Name: [' + settingName + '] active: [' + active + '] objFieldAValue: [' + objFieldAValue + '] objFieldBValue: [' + objFieldBValue + ']');
        } catch (Exception ex) {
            insert new RVSFDCSyncFieldMapping__c(Name = settingName, Active__c = active, ObjectAField__c = objFieldAValue, ObjectBField__c = objFieldBValue);
            RVLog.debug('RVCustomSettingUtil.setRVSFDCSyncFieldMappingValue.EXCEPTION', 'Setting Name: [' + settingName + '] active: [' + active + '] objFieldAValue: [' + objFieldAValue + '] objFieldBValue: [' + objFieldBValue + ']');
        }
    }

    /***
     * Remove an RV static custom setting by name
     */
    global static void removeRVSFDCSyncFieldMappingValues(String settingName) {
        RVLog.debug('RVTestEngine.removeRVSFDCSyncFieldMappingValue.01', 'setting to remove: [' + settingName + ']');
        delete [
            SELECT Id
            FROM RVSFDCSyncFieldMapping__c
            WHERE Name = :settingName
            LIMIT 1
        ];
        RVLog.debug('RVTestEngine.removeRVSFDCSyncFieldMappingValue.02', 'setting removed: [' + settingName + ']');
    }

    /***
     * Loads all active settings from the RVSFDCSyncRequiredFields__c custom settings and ensures that any
     * settings that are vital for the forward/reverse synchronization or creation of SF objects whenever
     * any RV objects are created to function correctly are added to the return list if they are missing
     * from the custom setting.
     */
    global static List<RVSFDCSyncRequiredFields__c> getActiveRequiredFieldSettings() {

        if (ActiveSettings == null) {
            ActiveSettings = new List<RVSFDCSyncRequiredFields__c>();

            // This map is used to lookup settings by sObject type and and field type
            Map<String, RVSFDCSyncRequiredFields__c> lookupSettingBySObjectAndFieldTypeMap =
                new Map<String, RVSFDCSyncRequiredFields__c>();

            // This is the list of setting present right now.
            List<RVSFDCSyncRequiredFields__c> settings = RVSFDCSyncRequiredFields__c.getAll().values();
            RVLog.debug('RVSFLinkAndSyncCustomSettingUtil.01', 'settings: [' + settings + ']');

            // Build validation map.  Format a lookup key and add it with the setting to the validation map
            for (RVSFDCSyncRequiredFields__c setting : settings) {
                String lookupKey =
                    String.format(MaskValidationLookupKey, new String[]{
                        setting.RVSObjectSchemaType__c, setting.RVFieldSchemaType__c
                    });

                // Add this setting to the setting validation map for quick lookup
                lookupSettingBySObjectAndFieldTypeMap.put(lookupKey, setting);

                // Fill the ActiveSettings list with all current, active settings
                if (setting.Active__c) {    // Only consider settings that are currently active
                    ActiveSettings.add(setting);
                }
            }
        }

        RVLog.debug('RVSFLinkAndSyncCustomSettingUtil.02', 'ActiveSettings: [' + ActiveSettings + ']');
        return ActiveSettings;
    }

    // ===== Supporting Methods END =========================================================================
}