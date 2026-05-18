/***
 * @author(s): Rick Baker, Treeh ouse Interactive.
 * Description:
 *
 *  This class provides the functionality of Forward- and Reverse-synchronization between
 *  standard SFDC sObjects and custom ResellerView sObjects.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
public without sharing class RVSFSync {
    public static Boolean InProgress = false;

    /***
     * Syncronizes mapped fields of the records in the srcObjects parameter with the fields
     * of related records. This method should be used only when inserting new RV/RV objects.
     ***/
//  Dan O. 10/28 - this is not used anywhere
//    public static void sync(List<sObject> srcObjects) {
//        try {
//            System.debug(LoggingLevel.DEBUG, 'RVSFSync.sync.01 srcObjects: [' + srcObjects + ']');
//            RVSFSync.callGatekeeper(srcObjects);
//        } finally {
//            // Sends an Email with debug statements if RVLoggingConf configured for Email logging
//            RVLog.flushLogEntries(RVSFLinkAndSyncDefines.LOGGINGSubjectForObjectFieldSync);
//        }
//    }

    /***
     * Syncronizes mapped fields of the records in the srcObjects parameter with the fields
     * of related records. This method should be used only when updating existing RV/RV objects.
     ***/
    public static void sync(List<sObject> srcObjects, Map<Id, sObject> oldMap) {
        System.debug(LoggingLevel.DEBUG, 'RVSFSync.sync.02 srcObjects: [' + srcObjects + ']');
        try {
            RVSFSync.callGatekeeper(srcObjects, oldMap);
        } finally {
            // Sends an Email with debug statements if RVLoggingConf configured for Email logging
            RVLog.flushLogEntries(RVSFLinkAndSyncDefines.LOGGINGSubjectForObjectFieldSync);
        }
    }

    // Do not allow any processing beyond this point if already processing
//  Dan O. 10/28 - this is not used anywhere
//    private static void callGatekeeper(List<sObject> srcObjects) {
//        System.debug(LoggingLevel.DEBUG, 'RVSFSync.callGatekeeper_1.1.01 InProgress: [' + InProgress + '] srcObjects: [' + srcObjects + ']');
//        if (!InProgress) {  // Avoid trigger recursion
//            if (!(srcObjects == null || srcObjects.isEmpty())) {
//                try {
//                    InProgress = true;  // Disallow re-entry
//
//                    // Perform only if custom setting to use SFDC standard objects is turned on
//                    System.debug(LoggingLevel.DEBUG, 'RVSFSync.callGatekeeper_1.1.01 RVSFLinkAndSyncCustomSettingUtil.getUseStandardObjectIntegration(): [' + RVSFLinkAndSyncCustomSettingUtil.getUseStandardObjectIntegration() + ']');
//                    if (RVSFLinkAndSyncCustomSettingUtil.getUseStandardObjectIntegration() &&
//                        RVSFLinkAndSyncCustomSettingUtil.getCopyMappedFields()) {
//                        // Do the field synchronization
//                        new RVSFSync().doSync(srcObjects);
//                    }
//                } catch (Exception ex) {
//                    RVLog.exception(srcObjects[0], ex);
//                } finally {
//                    InProgress = false; // Allow re-entry
//                }
//            }
//        }
//    }

    // Do not allow any processing beyond this point if already processing
    private static void callGatekeeper(List<sObject> srcObjects, Map<Id, sObject> oldMap) {

        System.debug(LoggingLevel.DEBUG, 'RVSFSync.callGatekeeper_2.01 srcObjects: [' + srcObjects + ']');
        System.debug(LoggingLevel.DEBUG, 'RVSFSync.callGatekeeper_2.02 oldMap: [' + oldMap.values() + ']');
        System.debug(LoggingLevel.DEBUG, 'RVSFSync.callGatekeeper_2.03 InProgress: [' + InProgress + ']');

        if (!InProgress) {  // Avoid trigger recursion
            if (!(srcObjects == null || srcObjects.isEmpty())) {
                try {
                    InProgress = true;  // Disallow re-entry

                    System.debug(LoggingLevel.DEBUG, 'RVSFSync.callGatekeeper_2.04 RVCustomSettingUtil.getUseStandardObjectIntegration(): [' +
                        RVSFLinkAndSyncCustomSettingUtil.getUseStandardObjectIntegration() + ']');
                    // Perform only if custom setting to use SFDC standard objects is turned on
                    if (RVSFLinkAndSyncCustomSettingUtil.getUseStandardObjectIntegration() &&
                        RVSFLinkAndSyncCustomSettingUtil.getCopyMappedFields()) {
                        if (hasDirtyMappedFields(srcObjects, oldMap)) {
                            System.debug(LoggingLevel.DEBUG, 'RVSFSync.callGatekeeper_2.04 InProgress: [' + InProgress + ']');
                            // Do the field synchronization
                            new RVSFSync().doSync(srcObjects);
                        }
                    }
                } catch (Exception ex) {
                    RVLog.exception(srcObjects[0], ex);
                } finally {
                    InProgress = false; // Allow re-entry
                }
            }
        }
    }

    /***
     * Performs the heavy lifting of the synchronization.  The SOQLComponents instance parameter will contain the
     * result sets of locked records for both the source and the detination records.
     ***/
    private void doSync(List<sObject> srcObjects) {
        System.debug(LoggingLevel.DEBUG, 'RVSFSync.doSync.1.01 srcObjects: [' + srcObjects + ']');
        if (!(srcObjects == null || srcObjects.isEmpty())) {
            RVSFSyncSoql rvsfSOQL = new RVSFSyncSoql();
            rvsfSOQL.doQuery(srcObjects);

            System.debug(LoggingLevel.DEBUG, 'RVSFSync.doSync.1.02 rvsfSOQL: [' + rvsfSOQL + ']');

            if (rvsfSOQL.resultSets.DstObjects != null) {
                final String srcObjectsTypeName = rvsfSOQL.resultSets.SrcObjects.getSObjectType().getDescribe().getName();
                final String dstObjectsTypeName = rvsfSOQL.resultSets.DstObjects.getSObjectType().getDescribe().getName();

                List<sObject> parentRecords = srcObjectsTypeName == rvsfSOQL.ParentSObjectTypeName ?
                    rvsfSOQL.resultSets.DstObjects : rvsfSOQL.resultSets.SrcObjects;
                List<sObject> childRecords = srcObjectsTypeName != rvsfSOQL.ParentSObjectTypeName ?
                    rvsfSOQL.resultSets.DstObjects : rvsfSOQL.resultSets.SrcObjects;

                System.debug(LoggingLevel.DEBUG, 'RVSFSync.doSync.1.03_1 srcObjectsTypeName: [' + srcObjectsTypeName + ']');
                System.debug(LoggingLevel.DEBUG, 'RVSFSync.doSync.1.03_2 dstObjectsTypeName: [' + dstObjectsTypeName + ']');
                System.debug(LoggingLevel.DEBUG, 'RVSFSync.doSync.1.03_3 parentRecords: [' + parentRecords + ']');
                System.debug(LoggingLevel.DEBUG, 'RVSFSync.doSync.1.03_4 childRecords: [' + childRecords + ']');

                // Build a lookup mapping of parent sObject records related by child sObject
                Map<Id, sObject> parentRecordLookup = new Map<Id, sObject>(parentRecords);
                Map<Id, sObject> childRecordLookup = buildChildRecordLookup(childRecords, rvsfSOQL.ChildReferenceFieldName);

                System.debug(LoggingLevel.DEBUG, 'RVSFSync.doSync.1.03_5 parentRecordLookup: [' + parentRecordLookup + ']');
                System.debug(LoggingLevel.DEBUG, 'RVSFSync.doSync.1.03_6 childRecordLookup: [' + childRecordLookup + ']');

                // To proceed, these variables need to be not null
                if (!(parentRecords == null || parentRecords.isEmpty() ||
                    childRecords == null || childRecords.isEmpty() ||
                    parentRecordLookup == null || parentRecordLookup.isEmpty())) {

                    System.debug(LoggingLevel.DEBUG, 'RVSFSync.doSync.1.04 rvsfSOQL.ResultSets.SrcObjects: [' + rvsfSOQL.ResultSets.SrcObjects + ']');
                    if (rvsfSOQL.isChildObjectType(rvsfSOQL.ResultSets.SrcObjects)) {
                        // The following enumerates child objects (the RV objects)
                        for (sObject childRecord : childRecords) {
                            final String parentLookupKey = (Id) childRecord.get(rvsfSOQL.ChildReferenceFieldName);
                            sObject parentRecord = parentRecordLookup.get(parentLookupKey);
                            System.debug(LoggingLevel.DEBUG, 'RVSFSync.doSync.1.05_1 parentRecord: [' + parentRecord + ']');
                            if (parentRecord != null) {
                                processRecord(parentRecord, childRecord, rvsfSOQL);
                            }
                        }
                    } else {
                        // The following enumerates parent objects (the SF objects)
                        for (sObject parentRecord : parentRecords) {
                            sObject childRecord = childRecordLookup.get(parentRecord.Id);
                            System.debug(LoggingLevel.DEBUG, 'RVSFSync.doSync.1.05_2 childRecord: [' + childRecord + ']');
                            if (childRecord != null) {
                                processRecord(childRecord, parentRecord, rvsfSOQL);
                            }
                        }
                    }
                }

                RVDMLHandler.updateRecords(rvsfSOQL.ResultSets.DstObjects);
                RVDMLHandler.updateRecords(rvsfSOQL.ResultSets.SrcObjects);
            }
        }
    }

    private void processRecord(sObject recordA, sObject recordB, RVSFSyncSoql rvsfSOQL) {
        System.debug(LoggingLevel.DEBUG, 'RVSFSync.processRecord.01.01 recordA: [' + recordA + '] recordB: [' + recordB + ']');

        sObject srcRecord = recordB.getSObjectType().getDescribe().getName() == rvsfSOQL.SObjectTypeSrcName ?
            recordB : recordA;
        sObject dstRecord = recordB.getSObjectType().getDescribe().getName() != rvsfSOQL.SObjectTypeSrcName ?
            recordB : recordA;

        // If the destination record is a child record (an RV sObject) then set the SyncRequestedAt__c
        // field to true to inform any subsequent trigger/workflows that these field updates are the result of
        // a previous RV/SF synchronization and not to copy them back to their original source.
        if (rvsfSOQL.isChildObjectType(srcRecord)) {
            System.debug(LoggingLevel.DEBUG, 'RVSFSync.processRecord.01.02_2 srcRecord: [' + srcRecord + ']');
            srcRecord.put(RVDefines.FIELD_SyncRequestedAt, System.Now());
        } else if (rvsfSOQL.isChildObjectType(dstRecord)) {
            System.debug(LoggingLevel.DEBUG, 'RVSFSync.processRecord.01.02_3 dstRecord: [' + dstRecord + ']');
            dstRecord.put(RVDefines.FIELD_SyncRequestedAt, System.Now());
        }

        // Here is where field values of mapped fields of the source record are copied
        // to the destination record.
        System.debug(LoggingLevel.DEBUG, 'RVSFSync.processRecord.01.04_1 srcRecord: [' + srcRecord + '] dstRecord: [' + dstRecord + ']');
        RVSFFieldMapping.transferMappedFields(srcRecord, dstRecord);
        System.debug(LoggingLevel.DEBUG, 'RVSFSync.processRecord.01.04_2 srcRecord: [' + srcRecord + '] dstRecord: [' + dstRecord + ']');
    }

    private Map<Id, sObject> buildChildRecordLookup(List<sObject> childRecords, String childReferenceFieldName) {
        System.debug(LoggingLevel.DEBUG, 'RVSFSync.buildChildRecordLookup.BEG_1 childRecords: [' + childRecords + ']');
        System.debug(LoggingLevel.DEBUG, 'RVSFSync.buildChildRecordLookup.BEG_2 childReferenceFieldName: [' + childReferenceFieldName + ']');
        Map<Id, sObject> childRecoredLookup = new Map<Id, sObject>();
        if (!(childRecords == null || childRecords.isEmpty())) {
            for (sObject childRecord : childRecords) {
                childRecoredLookup.put((Id) childRecord.get(childReferenceFieldName), childRecord);
            }
        }
        System.debug(LoggingLevel.DEBUG, 'RVSFSync.buildChildRecordLookup.RETURN childRecoredLookup: [' + childRecoredLookup + ']');
        return childRecoredLookup;
    }

    /***
     * Determines whether any mapped fields (listed in the RV Field Mapping custom setting) are dirty.
     * Returns true if any mapped fields are dirty; otherwise, returns false.
     */
    public static Boolean hasDirtyMappedFields(List<sObject> sObjects, Map<Id, sObject> oldMap) {
        System.debug(LoggingLevel.DEBUG, 'RVSFSync.hasDirtyMappedFields.01_1 sObjects: [' + sObjects + ']');
        System.debug(LoggingLevel.DEBUG, 'RVSFSync.hasDirtyMappedFields.01_2 oldMap: [' + oldMap + ']');

        Boolean dirtyFieldFound = false;
        if (!(sObjects == null || sObjects.isEmpty() || oldMap == null || oldMap.isEmpty())) {
            Map<String, Schema.sObjectField> lookupFieldTypeTable = sObjects.getSObjectType().getDescribe().fields.getMap();
            System.debug(LoggingLevel.DEBUG, 'RVSFSync.hasDirtyMappedFields.02 lookupFieldTypeTable: [' + lookupFieldTypeTable + ']');
            for (sObject newObject : sObjects) {
                for (String fieldName : lookupFieldTypeTable.keySet()) {
                    System.debug(LoggingLevel.DEBUG, 'RVSFSync.hasDirtyMappedFields.03 fieldName: [' + fieldName + ']');
                    if (RVSFFieldMapping.getMappedObjectFieldForDisparateObjects(newObject, fieldName) != null ||
                        fieldName == RVSFLinkAndSyncDefines.FIELD_ResellerViewExistingSFDCObjectId ||
                        fieldName == 'rvpe__SFAccount__c' ||
                        fieldName == 'rvpe__SFContact__c') {
                        // Found field mapped in custom setting.  Is dirty?
                        sObject oldObject = oldMap.get(newObject.Id);
                        Object oldFieldValue = oldObject.get(fieldName);
                        Object newFieldValue = newObject.get(fieldName);

                        System.debug(LoggingLevel.DEBUG, 'RVSFSync.hasDirtyMappedFields.04_1 oldObject: [' + oldObject + ']');
                        System.debug(LoggingLevel.DEBUG, 'RVSFSync.hasDirtyMappedFields.04_2 newObject: [' + newObject + ']');
                        System.debug(LoggingLevel.DEBUG, 'RVSFSync.hasDirtyMappedFields.04_3 fieldName: [' + fieldName + '] oldFieldValue: [' + oldFieldValue + '] newFieldValue: [' + newFieldValue + ']');

                        if (oldFieldValue != newFieldValue) {
                            System.debug(LoggingLevel.DEBUG, 'RVSFSync.hasDirtyMappedFields.05 fieldName: [' + fieldName + '] oldFieldValue: [' + oldFieldValue + '] newFieldValue: [' + newFieldValue + ']');
                            dirtyFieldFound = true;
                            break;
                        }
                    }
                }
            }
        }
        System.debug(LoggingLevel.DEBUG, 'RVSFSync.hasDirtyMappedFields.RETURN dirtyFieldFound: [' + dirtyFieldFound + ']');
        return dirtyFieldFound;
    }

    //
    // Custom exception
    //
    private class RVSFSyncException extends Exception {
    }
}