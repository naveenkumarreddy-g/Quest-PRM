/***
 * @author(s): Rick Baker, Treeh ouse Interactive.
 * Description:
 *
 * This class provides a lookup table by sObjectType name and returns, for each sObjectType
 * name found a String list of the fields that the sObjectType must have present in a SOQL
 * query and other needs, such as creating a new instance of the sObjectType and ensuring
 * that the required fields are present in the new instance, etc.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
public with sharing class RVSFSyncSoqlReqFields {
    private static final String AccountTypeName = 'Account';
    private static final String ContactTypeName = 'Contact';
    private static final String RVAccountTypeName = 'rvpe__RVAccount__c';
    private static final String RVMemberTypeName = 'rvpe__RVMember__c';
    private static final String Wildcard = 'All';

    // This table contains a mapping of settings from the RVSFDCSyncRequiredFields__c custom setting.
    //
    // Key: sObject Type
    // Value: Map<String, Object> (Key: Field Name, Value: optional default field value)
    //
    // Inner Map
    // Key: Field Name
    // Value: Optional field value (could be null)
    private static Map<String, Map<String, Object>> ReqFieldValuesTable = null;

    /***
     * Initialize the lookup table by first identifying all "non-wildcard" custom setting entries,
     * i.e., where object name is not equal to "All" then adding to the table entries for every
     * object name where the object name is equal to "All".
     ***/
    public static Map<String, Map<String, Object>> initLookupTable() {

        if (ReqFieldValuesTable == null) {
            ReqFieldValuesTable = new Map<String, Map<String, Object>>();

            List<RVSFDCSyncRequiredFields__c> settings = RVSFLinkAndSyncCustomSettingUtil.getActiveRequiredFieldSettings();

            // IMPORTANT: Make sure to initialize these two tables in this order; non-wildcard, then wildcard.
            Map<String, Map<String, Object>> nonWildcardLookup = populateNonWildcardLookupTable(settings);
            ReqFieldValuesTable = populateWildcardLookupTable(settings, nonWildcardLookup);

            RVLog.debug('RVSFSyncSoqlReqFields.initLookupTable', 'ReqFieldValuesTable: ['+ReqFieldValuesTable+']');
        }

        return ReqFieldValuesTable;
    }

    /***
     * Initialize a lookup table with all object names and their required field names (excluding wildcard entries).
     ***/
    private static Map<String, Map<String, Object>> populateNonWildcardLookupTable(List<RVSFDCSyncRequiredFields__c> settings) {
        Map<String, Map<String, Object>> lookupTable = new Map<String, Map<String, Object>>();

        RVLog.debug('RVSFSyncSoqlReqFields.populateNonWildcardLookupTable.01', 'settings: ['+settings+']');

        if (!(settings == null || settings.isEmpty())) {
            for (RVSFDCSyncRequiredFields__c setting : settings) {
                RVLog.debug('RVSFSyncSoqlReqFields.populateNonWildcardLookupTable.02', 'setting: ['+setting+']');
                if (setting.RVSObjectSchemaType__c != Wildcard) {
                    Map<String, Object> fieldNameMap = lookupTable.get(setting.RVSObjectSchemaType__c);
                    RVLog.debug('RVSFSyncSoqlReqFields.populateNonWildcardLookupTable.03', 'fieldNameMap: ['+fieldNameMap+']');
                    if (fieldNameMap == null) {
                        fieldNameMap = new Map<String, Object>();
                        fieldNameMap.put(setting.RVFieldSchemaType__c, setting.DefaultValue__c);
                        lookupTable.put(setting.RVSObjectSchemaType__c, fieldNameMap);
                        lookupTable.put(setting.RVSObjectSchemaType__c, fieldNameMap);
                        RVLog.debug('RVSFSyncSoqlReqFields.populateNonWildcardLookupTable.04', 'fieldNameMap: ['+fieldNameMap+']');
                    } else {
                        fieldNameMap.put(setting.RVFieldSchemaType__c, setting.DefaultValue__c);
                        lookupTable.put(setting.RVSObjectSchemaType__c, fieldNameMap);
                        RVLog.debug('RVSFSyncSoqlReqFields.populateNonWildcardLookupTable.05', 'fieldNameMap: ['+fieldNameMap+']');
                    }
                }
            }
        }

        RVLog.debug('RVSFSyncSoqlReqFields.populateNonWildcardLookupTable.END', 'lookupTable: ['+lookupTable+']');
        return lookupTable;
    }

    /***
     * Initialize a lookup table with only those custom settings where the object name is not "All".
     ***/
    private static Map<String, Map<String, Object>> populateWildcardLookupTable(
        List<RVSFDCSyncRequiredFields__c> settings,
        Map<String, Map<String, Object>> nonWildcardLookup) {
        Map<String, Map<String, Object>> lookupTable = nonWildcardLookup;

        RVLog.debug('RVSFSyncSoqlReqFields.populateWildcardLookupTable.01_1', 'settings: ['+settings+']');
        RVLog.debug('RVSFSyncSoqlReqFields.populateWildcardLookupTable.01_2', 'nonWildcardLookup: ['+nonWildcardLookup+']');
        RVLog.debug('RVSFSyncSoqlReqFields.populateWildcardLookupTable.01_3', 'lookupTable: ['+lookupTable+']');

        if (!(settings == null || settings.isEmpty())) {
            for (RVSFDCSyncRequiredFields__c setting : settings) {
                RVLog.debug('RVSFSyncSoqlReqFields.populateWildcardLookupTable.02_1', 'setting: ['+setting+']');
                if (setting.RVSObjectSchemaType__c == Wildcard) {
                    // Expand the wildcard field name in the lookup table
                    for (String sObjectTypeName : nonWildcardLookup.keySet()) {
                        Map<String, Object> fieldNameMap = lookupTable.get(sObjectTypeName);
                        RVLog.debug('RVSFSyncSoqlReqFields.populateWildcardLookupTable.02_2', 'sObjectTypeName: ['+sObjectTypeName+']');
                        RVLog.debug('RVSFSyncSoqlReqFields.populateWildcardLookupTable.02_3', 'fieldNameMap: ['+fieldNameMap+']');
                        if (fieldNameMap == null) {
                            fieldNameMap = new Map<String, Object>();
                            fieldNameMap.put(setting.RVFieldSchemaType__c, (Object) setting.DefaultValue__c);
                            lookupTable.put(sObjectTypeName, fieldNameMap);
                            RVLog.debug('RVSFSyncSoqlReqFields.populateWildcardLookupTable.02_4', '(fieldNameMap == null)...');
                        } else {
                            fieldNameMap.put(setting.RVFieldSchemaType__c, (Object) setting.DefaultValue__c);
                            lookupTable.put(sObjectTypeName, fieldNameMap);
                            RVLog.debug('RVSFSyncSoqlReqFields.populateWildcardLookupTable.02_5', '(fieldNameMap != null)');
                        }
                    }
                }
            }
        }

        RVLog.debug('RVSFSyncSoqlReqFields.populateWildcardLookupTable.END', 'lookupTable: ['+lookupTable+']');
        return lookupTable;
    }

    /***
     * Returns a Set of field names that are required to be present in any SOQL query related to
     * forward/reverse synchronization.
     */
    public static Set<String> getRequiredFieldSetFor(String sObjectTypeName) {
        Set<String> reqFieldSet = new Set<String>();

        Map<String, Object> lookupTable = initLookupTable().get(sObjectTypeName);

        RVLog.debug('RVSFSyncSoqlReqFields.getRequiredFieldSetFor.01', 'sObjectTypeName: ['+sObjectTypeName+']');
        RVLog.debug('RVSFSyncSoqlReqFields.getRequiredFieldSetFor.02', 'lookupTable: ['+lookupTable+']');

        if (lookupTable != null) {
            reqFieldSet.addAll(lookupTable.keyset());
            RVLog.debug('RVSFSyncSoqlReqFields.getRequiredFieldSetFor.02', 'reqFieldSet.addAll...');
        }

        RVLog.debug('RVSFSyncSoqlReqFields.getRequiredFieldSetFor.END', 'reqFieldSet: ['+reqFieldSet+']');
        return reqFieldSet;
    }

    /***
     * Returns a mapping, by field name, of field values for fields that are required to have
     * a value and are not mapped between RV and SF objects for field copy.
     *
     * Key: sObject type name
     * Value: sObject Field value
     */
    public static Map<String, Object> getRequiredFieldValuesByObjectType(Schema.SObjectType sObjectType) {
        Map<String, Object> requiredFieldValues = new Map<String, Object>();

        RVLog.debug('RVSFSyncSoqlReqFields.getRequiredFieldValuesByObjectType.01', 'sObjectType: ['+sObjectType+']');

        List<RVSFDCSyncRequiredFields__c> settings = RVSFLinkAndSyncCustomSettingUtil.getActiveRequiredFieldSettings();
        RVLog.debug('RVSFSyncSoqlReqFields.getRequiredFieldValuesByObjectType.02', 'settings: ['+settings+']');
        for (RVSFDCSyncRequiredFields__c setting : settings) {
            RVLog.debug('RVSFSyncSoqlReqFields.getRequiredFieldValuesByObjectType.03', 'setting: ['+setting+']');
            if (setting.Active__c) {    // Process active settings only
                RVLog.debug('RVSFSyncSoqlReqFields.getRequiredFieldValuesByObjectType.04', 'setting.Active__c is true...');
                if (setting.RVSObjectSchemaType__c == sObjectType.getDescribe().getName() && setting.DefaultValue__c != null) {
                    requiredFieldValues.put(setting.RVFieldSchemaType__c, (Object) setting.DefaultValue__c);
                    RVLog.debug('RVSFSyncSoqlReqFields.getRequiredFieldValuesByObjectType.03', 'Put setting value: ['+((Object) setting.DefaultValue__c)+']');
                }
            }
        }

        RVLog.debug('RVSFSyncSoqlReqFields.getRequiredFieldValuesByObjectType.END', 'requiredFieldValues: ['+requiredFieldValues+']');
        return requiredFieldValues;
    }

    /***
     * Uses settings in the RVSFDCSyncRequiredFields__c custom setting to enforce field values for fields
     * that cannot be left null. In this case, we have no condition for a value; a field simply needs some value
     * (any value) in order to create the object.  The method enforces this contract whenever a setting is found
     * where the RVSObjectSchemaType__c matches the Schema.sObjectType of the object that is to be created.  In
     * this case the value in the DefaultValue__c field is used for the field identified in RVFieldSchemaType__c.
     */
    public static void enforceRequiredFieldValuesByObjectType(sObject theSObject) {
        RVLog.debug('RVSFSyncSoqlReqFields.enforceRequiredFieldValuesByObjectType.01', 'theSObject: ['+theSObject+']');
        if (theSObject != null) {
            Map<String, Object> lookupRequiredFieldWithValue =
                RVSFSyncSoqlReqFields.getRequiredFieldValuesByObjectType(theSObject.getSObjectType());
            RVLog.debug('RVSFSyncSoqlReqFields.enforceRequiredFieldValuesByObjectType.02', 'lookupRequiredFieldWithValue: ['+lookupRequiredFieldWithValue+']');
            for (String fieldName : lookupRequiredFieldWithValue.keyset()) {
                RVLog.debug('RVSFSyncSoqlReqFields.enforceRequiredFieldValuesByObjectType.03', 'fieldName: ['+fieldName+']');
                Object fieldValue = lookupRequiredFieldWithValue.get(fieldName);
                if (RVDescribeUtil.getFieldDescribe(
                    theSObject.getSObjectType(), fieldName).getType() == Schema.DisplayType.Boolean) {
                    if (fieldValue != null) {   // Special handling required for Boolean type
                        fieldValue = Boolean.valueOf(fieldValue);
                        RVLog.debug('RVSFSyncSoqlReqFields.enforceRequiredFieldValuesByObjectType.04', 'fieldValue: ['+fieldValue+']');
                    }
                }
                if (fieldValue != null) {
                    theSObject.put(fieldName, (Object) fieldValue);
                    RVLog.debug('RVSFSyncSoqlReqFields.enforceRequiredFieldValuesByObjectType.05', 'fieldValue: ['+((Object) fieldValue)+']');
                }
            }
        }
    }

    /***
     * Sets the value of a field in the objectB object to a value specified in the RVSFDCSyncConditionalRequiredFields__c
     * custom setting if a field value in the objectA object matches a field value criterion in the ObjectAFieldValue__c
     * field of the custom setting.  This ensures that certain values may be set in an object depending on the value
     * of a field in a different object.
     */
    public static void enforceConditionalRequiredFieldValues(sObject objectA, sObject objectB) {
        Map<String, Object> requiredFieldValues = new Map<String, Object>();

        RVLog.debug('RVSFSyncSoqlReqFields.enforceConditionalRequiredFieldValues.01_1', 'objectA: ['+objectA+']');
        RVLog.debug('RVSFSyncSoqlReqFields.enforceConditionalRequiredFieldValues.01_2', 'objectB: ['+objectB+']');

        if (!(objectA == null || objectB == null)) {
            List<RVSFDCSyncConditionalRequiredFields__c> settings = RVSFDCSyncConditionalRequiredFields__c.getAll().values();
            RVLog.debug('RVSFSyncSoqlReqFields.enforceConditionalRequiredFieldValues.02', 'settings: ['+settings+']');
            for (RVSFDCSyncConditionalRequiredFields__c setting : settings) {
                RVLog.debug('RVSFSyncSoqlReqFields.enforceConditionalRequiredFieldValues.03', 'setting: ['+setting+']');
                if (setting.Active__c) {    // Process active settings only
                    RVLog.debug('RVSFSyncSoqlReqFields.enforceConditionalRequiredFieldValues.04_1', 'setting.Active__c: ['+setting.Active__c+']');
                    RVSFRequiredFieldMapping mappingInstance = RVSFRequiredFieldMapping.getInstance(objectA, objectB, setting);
                    RVLog.debug('RVSFSyncSoqlReqFields.enforceConditionalRequiredFieldValues.04_2', 'mappingInstance: ['+mappingInstance+']');
                    if (mappingInstance.ObjectA.getSObjectType() == objectA.getSObjectType() &&
                        mappingInstance.ObjectB.getSObjectType() == objectB.getSObjectType()) {
                        try {
                            if (fieldIsPresent (objectA, mappingInstance.ObjectAFieldName)) {
                                objectB.put(mappingInstance.ObjectBFieldName, mappingInstance.ObjectBFieldValue);
                                RVLog.debug('RVSFSyncSoqlReqFields.enforceConditionalRequiredFieldValues.05', 'Field is present...');
                            }
                        } catch (Exception e) {
                            RVLog.exception(e);
                        }
                    }
                }
            }
        }
    }

    /***
     * Provides a check to determine whether a field is present in the sObject hash table of field names.
     * This usually generates an exception if the field is not present; so swallow the exception and return
     * true if the field is present or false if it is not.
     */
    private static Boolean fieldIsPresent(sObject theSObject, String fieldName) {
        Boolean isPresent = false;

        RVLog.debug('RVSFSyncSoqlReqFields.enforceConditionalRequiredFieldValues.01_1', 'theSObject: ['+theSObject+']');
        RVLog.debug('RVSFSyncSoqlReqFields.enforceConditionalRequiredFieldValues.01_2', 'fieldName: ['+fieldName+']');

        if (!(theSObject == null || fieldName == null)) {
            try {
                isPresent = (theSObject.get(fieldName) != null);
                RVLog.debug('RVSFSyncSoqlReqFields.enforceConditionalRequiredFieldValues.02', 'isPresent: ['+isPresent+']');
            } catch (Exception e) {
                /*** Swallow this exception. It only means that the field name is not yet in the hash table ***/
            }
        }

        RVLog.debug('RVSFSyncSoqlReqFields.enforceConditionalRequiredFieldValues.END', 'isPresent: ['+isPresent+']');
        return isPresent;
    }
}