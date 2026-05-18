/*
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description: Supports the Link-to-Standard-Objects option for Reseller View.
 *
 *    Produces a mapping of RV object fields to Salesforce object standard fields.  The
 *    mapping is pulled from the RVSFDCSyncFieldMapping__c custom setting.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this class or related logic.
 */
public without sharing class RVSFFieldMapping {
    public static final String MaskSettingLookupKey = '{0}:{1}';
    public static final String FieldDelimiter = ':';

    private static Map<String, String> MappedSObjectTypes = null;
    private static Map<String, String> ForwardReverseMappings = null;
    private static Map<String, String> ForwardOnlyMappings = null;

    // Lazy-loaded object/field mappings Map
    // 1st Map key: the name of sObject in the ObjectAField field
    // 2nd Map key: the name of sObject in the ObjectBField field
    @testVisible
    private static Map<String, RVSFObjectFieldMapping> ObjectFieldMappings = null;

    /***
     * Copies field values from the srcObject to the dstObject whose field names are
     * mapped in the ObjectFieldMappings table of (from RV Field Mapping custom setting).
     * Loads the destination sObjects where queried fields in the source sObject intersects
     * with the mapped objects.
     ***/
    public static void transferMappedFields(sObject srcObject, sObject dstObject) {
        //RVLog.debug('RVSFFieldMapping.transferMappedFields.01_1', 'srcObject: [' + srcObject + ']');
        //RVLog.debug('RVSFFieldMapping.transferMappedFields.01_2', 'dstObject: [' + dstObject + ']');

        if (srcObject != null && dstObject != null) {
            // Before copying field values from the source to the destination object allow
            // any customization by calling into the Apex customization class, if it exists.
            //RVLog.debug('RVSFFieldMapping.transferMappedFields.02_1', 'srcObject: ['+srcObject+'] dstObject: ['+dstObject+']');
            RVSFSyncCustomization.onEventBeforeRVSFFieldSync(srcObject, dstObject);
            //RVLog.debug('RVSFFieldMapping.transferMappedFields.02_2', 'srcObject: ['+srcObject+'] dstObject: ['+dstObject+']');

            if (srcObject.getSObjectType() == dstObject.getSObjectType()) {
                //RVLog.debug('RVSFFieldMapping.transferMappedFields.03_1', 'srcObject: [' + srcObject + ']');
                transferMappedFieldsBetweenSameObject(srcObject);
            } else {
                //RVLog.debug('RVSFFieldMapping.transferMappedFields.03_2', 'srcObject: [' + srcObject + ']');
                transferMappedFieldsBetweenDisparateObjects(srcObject, dstObject);
            }

            // After copying field values from the source to the destination object allow
            // any customization by calling into the Apex customization class, if it exists.
            //RVLog.debug('RVSFFieldMapping.transferMappedFields.04_1', 'srcRecord: ['+srcObject+'] dstObject: ['+dstObject+']');
            RVSFSyncCustomization.onEventAfterRVSFFieldSync(srcObject, dstObject);
            //RVLog.debug('RVSFFieldMapping.transferMappedFields.04_2', 'srcObject: ['+srcObject+'] dstObject: ['+dstObject+']');
        }
    }

    // We are sychronizing object fields between Reseller View and standard SFDC objects.
    public static void transferMappedFieldsBetweenDisparateObjects(sObject srcObject, sObject dstObject) {
        ////RVLog.debug('RVSFFieldMapping.transferMappedFieldsBetweenDisparateObjects.01_1', 'srcObject: [' + srcObject + ']');
        ////RVLog.debug('RVSFFieldMapping.transferMappedFieldsBetweenDisparateObjects.01_2', 'dstObject: [' + dstObject + ']');
        ////RVLog.debug('RVSFFieldMapping.transferMappedFieldsBetweenDisparateObjects.01_3', 'ObjectFieldMappings: [' + ObjectFieldMappings + ']');

        initObjectMappingTable(srcObject, dstObject);
        ////RVLog.debug('RVSFFieldMapping.transferMappedFieldsBetweenDisparateObjects.01_4', 'ObjectFieldMappings: [' + ObjectFieldMappings + ']');

        // This builds a Set of field names that belong to the source sObject, including those
        // that are currently null in the database (a SOQL query does not return fields that are
        // null).  This ensures that we have all pertinent fields in the Set.
        Set<String> srcObjectFieldSet = new Set<String>(
            RVSoqlUtil.getSOQLFieldListStringBySObject (
                srcObject.getSObjectType()).split(RVDefines.FieldDelimiter));

        ////RVLog.debug('RVSFFieldMapping.transferMappedFieldsBetweenDisparateObjects.02', 'srcObjectFieldSet: [' + srcObjectFieldSet + ']');

        for (String srcFieldName : srcObjectFieldSet) {
            String mappedEntryValue = getMappedObjectFieldForDisparateObjects(srcObject, srcFieldName);
            ////RVLog.debug('RVSFFieldMapping.transferMappedFieldsBetweenDisparateObjects.03_1', 'srcObject: [' + srcObject.getSObjectType() + '] srcFieldName: [' + srcFieldName + '] mappedEntryValue: [' + mappedEntryValue + ']');
            if (mappedEntryValue != null) {
                // The RV Field Mapping custom setting has a mapping between this source and
                // destination objects and fields
                RVSFObjectFieldPair dstRVObjectFieldPair = getRVObjectFieldPair(mappedEntryValue);
                ////RVLog.debug('RVSFFieldMapping.transferMappedFieldsBetweenDisparateObjects.03_2', 'dstRVObjectFieldPair: [' + dstRVObjectFieldPair + ']');
                if (dstRVObjectFieldPair != null) {
                    // This source object field maps to a destination object field
                    String dstFieldName = dstRVObjectFieldPair.FieldName;
                    Object srcFieldValue = srcObject.get(srcFieldName);

                    ////RVLog.debug('RVSFFieldMapping.transferMappedFieldsBetweenDisparateObjects.03_3', 'dstFieldName: [' + dstFieldName + ']');
                    ////RVLog.debug('RVSFFieldMapping.transferMappedFieldsBetweenDisparateObjects.03_4', 'srcFieldValue: [' + srcFieldValue + ']');

                    try {
                        dstObject.put(dstFieldName, srcFieldValue);
                        ////RVLog.debug('RVSFFieldMapping.transferMappedFieldsBetweenDisparateObjects.03_6', 'dstObject: [' + dstObject + ']');
                    } catch (Exception ex) {
                        ////RVLog.debug('RVSFFieldMapping.transferMappedFieldsBetweenDisparateObjects.03_7', 'Dest Obj Type: [' + dstObject.getSObjectType() + '] dstFieldName: [' + dstFieldName + '] srcFieldValue: [' + srcFieldValue + ']');
                    }
                }
            }
        }
    }

    // We are sychronizing object fields between same object instance or two objects of the same type.
    public static void transferMappedFieldsBetweenSameObject(sObject srcObject) {
        ////RVLog.debug('RVSFFieldMapping.transferMappedFieldsBetweenSameObject.01_1', 'srcObject: [' + srcObject + ']');

        initObjectMappingTable(srcObject, srcObject);
        ////RVLog.debug('RVSFFieldMapping.transferMappedFieldsBetweenSameObject.01_4', 'ObjectFieldMappings: [' + ObjectFieldMappings + ']');

        // This builds a Set of field names that belong to the source sObject, including those
        // that are currently null in the database (a SOQL query does not return fields that are
        // null).  This ensures that we have all pertinent fields in the Set.
        Set<String> srcObjectFieldSet = new Set<String>(
            RVSoqlUtil.getSOQLFieldListStringBySObject (
                srcObject.getSObjectType()).split(RVDefines.FieldDelimiter));

        ////RVLog.debug('RVSFFieldMapping.transferMappedFieldsBetweenSameObject.02', 'srcObjectFieldSet: [' + srcObjectFieldSet + ']');

        for (String srcFieldName : srcObjectFieldSet) {
            String mappedEntryValue = getMappedObjectFieldForSameObject(srcObject, srcFieldName);
            ////RVLog.debug('RVSFFieldMapping.transferMappedFieldsBetweenSameObject.03_1', 'mappedEntryValue: [' + mappedEntryValue + ']');
            if (mappedEntryValue != null) {
                // The Field Mapping custom setting has a mapping between this objects source and destination field
                RVSFObjectFieldPair dstRVObjectFieldPair = getRVObjectFieldPair(mappedEntryValue);
                ////RVLog.debug('RVSFFieldMapping.transferMappedFieldsBetweenSameObject.03_2', 'dstRVObjectFieldPair: [' + dstRVObjectFieldPair + ']');
                if (dstRVObjectFieldPair != null) {
                    // This source object field maps to a destination object field
                    String dstFieldName = dstRVObjectFieldPair.FieldName;
                    Object srcFieldValue = srcObject.get(srcFieldName);

                    ////RVLog.debug('RVSFFieldMapping.transferMappedFieldsBetweenSameObject.03_3', 'dstFieldName: [' + dstFieldName + ']');
                    ////RVLog.debug('RVSFFieldMapping.transferMappedFieldsBetweenSameObject.03_4', 'srcFieldValue: [' + srcFieldValue + ']');

                    srcObject.put(dstFieldName, srcFieldValue);
                    ////RVLog.debug('RVSFFieldMapping.transferMappedFieldsBetweenSameObject.03_5', 'srcObject: [' + srcObject + ']');
                }
            }
        }
    }

    // We are retrieving a mapping between objects that are dissimilar in type. This mapping will include a reverse
    // mapping.  This is what allows us to avoid having to enter two custom setting entries to synchronize in both
    // directions.
    public static String getMappedObjectFieldForDisparateObjects(sObject theObject, String fieldName) {
        final String srcObjectTypeName = theObject.getSObjectType().getDescribe().getName();
        final String srcLookupKey = String.format(MaskSettingLookupKey, new String[]{
            srcObjectTypeName, fieldName
        }).toLowerCase();

        ////RVLog.debug('RVSFFieldMapping.getMappedObjectFieldForDisparateObjects.01_1', 'theObject: [' + theObject + ']');
        ////RVLog.debug('RVSFFieldMapping.getMappedObjectFieldForDisparateObjects.01_2', 'fieldName: [' + fieldName + ']');
        ////RVLog.debug('RVSFFieldMapping.getMappedObjectFieldForDisparateObjects.01_3', 'srcLookupKey: [' + srcLookupKey + ']');

        final String mappedObjField = getForwardReverseMappingsTable().get(srcLookupKey);
        ////RVLog.debug('RVSFFieldMapping.getMappedObjectFieldForDisparateObjects.01_4', 'Lookup Key: [' + srcLookupKey + '] Returned Mapping: [' + mappedObjField + ']');

        return mappedObjField;
    }

    // We are retrieving a mapping of an object's field mappings to itself. We will not do a reverse synchronization of
    // of mapped fields for this condition.  We will do it once; most probably, on the creation of the standard SFDC object
    public static String getMappedObjectFieldForSameObject(sObject theObject, String fieldName) {
        final String srcObjectTypeName = theObject.getSObjectType().getDescribe().getName();
        final String srcLookupKey = String.format(MaskSettingLookupKey, new String[]{
            srcObjectTypeName, fieldName
        }).toLowerCase();

        ////RVLog.debug('RVSFFieldMapping.getMappedObjectFieldForSameObject.01_1', 'theObject: [' + theObject + ']');
        ////RVLog.debug('RVSFFieldMapping.getMappedObjectFieldForSameObject.01_2', 'fieldName: [' + fieldName + ']');
        ////RVLog.debug('RVSFFieldMapping.getMappedObjectFieldForSameObject.01_3', 'srcLookupKey: [' + srcLookupKey + ']');

        final String mappedObjField = getForwardOnlyMappingsTable().get(srcLookupKey);
        ////RVLog.debug('RVSFFieldMapping.getMappedObjectFieldForSameObject.01_5', 'Lookup Key: [' + srcLookupKey + '] Returned Mapping: [' + mappedObjField + ']');

        return getForwardOnlyMappingsTable().get(srcLookupKey);
    }

    // This is a mapping of disparate objects in both directions. Any mappings of like objects will be omitted.
    public static Map<String, String> getForwardReverseMappingsTable() {
        if (ForwardReverseMappings == null) {
            ForwardReverseMappings = new Map<String, String>();
            for (RVSFDCSyncFieldMapping__c setting : RVSFDCSyncFieldMapping__c.getAll().values()) {
                if (setting.Active__c) {
                    final String sObjectType_A = RVSFObjectFieldPair.getMappingObjectType(setting.ObjectAField__c);
                    final String sObjectType_B = RVSFObjectFieldPair.getMappingObjectType(setting.ObjectBField__c);
                    ////RVLog.debug('RVSFFieldMapping.getForwardReverseMappingsTable.01', 'sObjectType_A: [' + sObjectType_A + '] sObjectType_B: [' + sObjectType_B + ']');
                    // Only load mappings for disparate object types
                    if (sObjectType_A != sObjectType_B) {
                        // Lookup by ObjectA name
                        ForwardReverseMappings.put(setting.ObjectAField__c.toLowerCase(), setting.ObjectBField__c);
                        // Lookup by ObjectB name
                        ForwardReverseMappings.put(setting.ObjectBField__c.toLowerCase(), setting.ObjectAField__c);
                    }
                }
            }
        }
        return ForwardReverseMappings;
    }

    public static Map<String, String> getForwardOnlyMappingsTable() {
        if (ForwardOnlyMappings == null) {
            ForwardOnlyMappings = new Map<String, String>();
            for (RVSFDCSyncFieldMapping__c setting : RVSFDCSyncFieldMapping__c.getAll().values()) {
                if (setting.Active__c) {
                    // Lookup by ObjectA name
                    ForwardOnlyMappings.put(setting.ObjectAField__c.toLowerCase(), setting.ObjectBField__c);
                }
            }
        }
        return ForwardOnlyMappings;
    }

    /***
     * Examines all "RV Field Mapping" custom setting entries and returns a Map
     * of all sObject types that are currently mapped in this custom setting that
     * can be fetched by ObjectA key to retrieve ObjectB or visa versa.
     * This sObject type Set then contains the names of all sObjects that are
     * included in the custom setting and can use this class to transfer values.
     *
     * The mapping will look like this:
     *  key: [Contact]              value: [rvpe__RVMember__c]
     *  key: [rvpe__RVMember__c]    value: [Contact]
     *  key: [Account]              value: [rvpe__RVAccount__c]
     *  key: [rvpe__RVAccount__c]   value: [Account]
     ***/
    public static Map<String, String> getCurrentlyMappedSObjectTypesTable() {
        if (MappedSObjectTypes == null) {
            MappedSObjectTypes = new Map<String, String>();

            List<RVSFDCSyncFieldMapping__c> settings = RVSFDCSyncFieldMapping__c.getAll().values();
            for (RVSFDCSyncFieldMapping__c setting : settings) {
                if (setting.Active__c) {
                    //
                    // Throw exception here if ObjectAField or ObjectBField null or empty
                    //
                    String sObjectAName = setting.ObjectAField__c.split(RVDefines.ObjectFieldDelimiter)[0];
                    String sObjectBName = setting.ObjectBField__c.split(RVDefines.ObjectFieldDelimiter)[0];
                    // Lookup by ObjectA name
                    if (MappedSObjectTypes.get(sObjectAName) == null) {
                        MappedSObjectTypes.put(sObjectAName, sObjectBName);
                    }
                    // For Reverse Lookup by ObjectB name
                    if (MappedSObjectTypes.get(sObjectBName) == null) {
                        MappedSObjectTypes.put(sObjectBName, sObjectAName);
                    }
                }
            }
        }

        return MappedSObjectTypes;
    }

    public static void initObjectMappingTable(sObject objectA, sObject objectB) {
        if (ObjectFieldMappings == null) {
            final String KEY_ObjectA = objectA.getSObjectType().getDescribe().getName();
            final String KEY_ObjectB = objectB.getSObjectType().getDescribe().getName();
            final Map<String, String> currentlyMappedSObjectTypes = getCurrentlyMappedSObjectTypesTable();

            ////RVLog.debug('RVSFFieldMapping.initObjectMappingTable.01_1', 'KEY_ObjectA: [' + KEY_ObjectA + ']');
            ////RVLog.debug('RVSFFieldMapping.initObjectMappingTable.01_2', 'KEY_ObjectB: [' + KEY_ObjectB + ']');
            ////RVLog.debug('RVSFFieldMapping.initObjectMappingTable.01_3', 'currentlyMappedSObjectTypes: [' + currentlyMappedSObjectTypes + ']');

            // Instantiate the lazy-loaded ObjectFieldMappings table
            ObjectFieldMappings = new Map<String, RVSFObjectFieldMapping>();

            // Ensure that both the source and dest sObjects are currently mapped
            for (RVSFDCSyncFieldMapping__c customSetting : RVSFDCSyncFieldMapping__c.getAll().values()) {
                ////RVLog.debug('RVSFFieldMapping.initObjectMappingTable.02_1', 'customSetting: [' + customSetting + ']');
                if (customSetting.Active__c) {
                    ObjectFieldMappings.put(
                        customSetting.ObjectAField__c.toLowerCase(),
                        RVSFObjectFieldMapping.getInstance(objectA, objectB, customSetting)
                    );

                    //RVSFObjectFieldMapping objectAEntryReverseSync = ObjectFieldMappings.get(customSetting.ObjectAField__c);
                    RVSFDCSyncFieldMapping__c transposedSetting = transposeCustomSetting(customSetting);
                    ////RVLog.debug('RVSFFieldMapping.initObjectMappingTable.02_2', 'transposedSetting: [' + transposedSetting + ']');
                    ObjectFieldMappings.put(
                        customSetting.ObjectAField__c.toLowerCase(),
                        RVSFObjectFieldMapping.getInstance(objectA, objectB, customSetting)
                    );
                }
            }
            ////RVLog.debug('RVSFFieldMapping.initObjectMappingTable.END', 'ObjectFieldMappings: [' + ObjectFieldMappings + ']');
        }
    }

    /***
     * Accepts an RVSFDCSyncFieldMapping__c custom setting entry and returns a new RVSFDCSyncFieldMapping__c setting instance
     * that swaps the ObjectAField__c and ObjectBField__c values.  This is to implement a reverse-sync lookup table.
     ***/
    private static RVSFDCSyncFieldMapping__c transposeCustomSetting(RVSFDCSyncFieldMapping__c aMapping) {
        RVSFDCSyncFieldMapping__c transposedMapping = null;
        if (aMapping != null) {
            transposedMapping = new RVSFDCSyncFieldMapping__c(
                ObjectAField__c = aMapping.ObjectBField__c,
                ObjectBField__c = aMapping.ObjectAField__c);
        }
        return transposedMapping;
    }

    /***
     * Given an sObject name of theObjectAPIName parameter, returns the sibling sObject
     * that is mapped to the theObjectAPIName name.
     *
     * Example:
     *  Given rvpe__RVAccount__c returns Account
     *  Given Account returns rvpe__RVAccount__c
     ***/
    @testVisible
    public static String getMappedObjectFor(String theObjectAPIName) {
        return getCurrentlyMappedSObjectTypesTable().get(theObjectAPIName);
    }

    /***
     * Given an sObject type of theObjectType parameter, returns the sibling sObject
     * that is mapped to the theObjectType type.
     *
     * Example:
     *  Given rvpe__RVAccount__c returns Account
     *  Given Account returns rvpe__RVAccount__c
     ***/
    public static Schema.SObjectType getMappedObjectFor(Schema.SObjectType theObjectType) {
        final String theObjectTypeName = getCurrentlyMappedSObjectTypesTable().get(theObjectType.getDescribe().getName());
        final Type objectType = Type.ForName(theObjectTypeName);
        return (((sObject) objectType.newInstance()).getSObjectType());
    }

    private static RVSFObjectFieldPair getRVObjectFieldPair(String customSettingEntry) {
        return new RVSFObjectFieldPair(customSettingEntry);
    }
}