/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class is a repository of common and useful routines that other classes may use.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
public with sharing class RVUtil {

    /***
     * This is a Set of field names that need to be ignored when enumerating an sObject's fields in the
     * getSObjectFieldSet(Schema.sObjectType sObjectType) method. These fields may or may not be editable fields;
     * however, they are seen in the object schema as non-editable fields, even though they may be editable.
     */
    private static Map<String, String> SObjectEditableFieldsToIgnore {
        get {
            if (SObjectEditableFieldsToIgnore == null) {
                SObjectEditableFieldsToIgnore = new Map<String, String>();
                SObjectEditableFieldsToIgnore.put(RVDefines.FIELD_IsPartner, RVDefines.FIELD_IsPartner);
                SObjectEditableFieldsToIgnore.put(RVDefines.FIELD_IsCustomerPortal, RVDefines.FIELD_IsCustomerPortal);
            }
            return SObjectEditableFieldsToIgnore;
        }
    }

    /***
     * This method returns a set of Id values extracted from a sObjects' lookup or master-detail
     * relationship field in a list of sObjects.
     *
     * Sample Usage:
     *      Given a list of RV Accounts: List<rvpe__RVAccount__c> rvAccounts ...
     *      Set<Id> sfAccountIds = RVUtil.getIdSetByFieldName(rvAccounts, 'rvpe__SFAccount__c');
     ***/
    public static Set<Id> getIdSetByFieldName(List<SObject> sObjectList, String fieldName) {
        Set<Id> setIds = new Set<Id>();
        if (!(sObjectList == null || sObjectList.isEmpty() || fieldName == null)) {
            for (SObject sObj : sObjectList) {
                if (sObj.get(fieldName) != null) {
                    setIds.add((Id) sObj.get(fieldName));
                }
            }
        }
        return setIds;
    }

    /***
     * This method returns a set of Id values extracted from a sObjects' lookup or master-detail
     * relationship field in a list of sObjects.
     *
     * Sample Usage:
     *      Given a list of RV Accounts: List<rvpe__RVAccount__c> rvAccounts ...
     *      Set<Id> sfAccountIds = RVUtil.getIdSetByFieldName(rvAccounts, 'rvpe__SFAccount__c');
     ***/
    public static List<Id> getIdListByFieldName(List<SObject> sObjectList, String fieldName) {
        List<Id> listIds = new List<Id>();
        if (!(sObjectList == null || sObjectList.isEmpty() || fieldName == null)) {
            Set<Id> setIds = new Set<Id>();
            for (SObject sObj : sObjectList) {
                if (sObj.get(fieldName) != null) {
                    setIds.add((Id) sObj.get(fieldName));
                }
            }
            listIds.addAll(setIds);
        }
        return listIds;
    }

    /***
     * This method returns a set of ResellerView external Id values extracted from RV Objects'
     * external Id fields in a list of RV sObjects.
     *
     * Sample Usage:
     *      Given a list of RV Accounts: List<rvpe__RVAccount__c> rvAccounts ...
     *      Set<Decimal> rvExtIds = RVUtil.getRVExtIdSetByFieldName(rvAccounts, 'rvpe__ExtAccountId__c');
     ***/
    public static Set<Decimal> getRVExtIdSetByFieldName(List<SObject> sObjectList, String fieldName) {
        Set<Decimal> setExtIds = new Set<Decimal>();
        if (!(sObjectList == null || String.isEmpty(fieldName))) {
            for (SObject sObj : sObjectList) {
                if (sObj.Id != null) {
                    setExtIds.add((Decimal) sObj.get(fieldName));
                }
            }
        }
        return setExtIds;
    }

    /***
     * Finds and returns the Id of record type that matches the input parameters.
     * Otherwise, returns null.
     ***/
    public static Id getRecordTypeId(String sObjectType, String recTypeDevName) {
        Id returnRecTypeId = null;
        //RVLog.debug('RVUtil.getRecordTypeId.01', 'sObjectType: [' + sObjectType + '] recTypeDevName: [' + recTypeDevName + ']');

        for (RecordType recType : RVCache.RecordTypes) {
            //RVLog.debug('RVUtil.getRecordTypeId.02', 'sObjectType: ['+sObjectType+'] recTypeDevName: ['+recTypeDevName+'] recType: ['+recType+']');
            if (recType.DeveloperName == recTypeDevName && recType.sObjectType == sObjectType) {
                returnRecTypeId = recType.Id;
                //RVLog.debug('RVUtil.getRecordTypeId.03', 'sObjectType: ['+sObjectType+'] recTypeDevName: ['+recTypeDevName+'] returnRecTypeId: ['+returnRecTypeId+']');
                break;
            }
        }

        //RVLog.debug('RVUtil.getRecordTypeId.END', 'sObjectType: [' + sObjectType + '] recTypeDevName: [' + recTypeDevName + '] returnRecTypeId: [' + returnRecTypeId + ']');
        return returnRecTypeId;
    }

    /***
     * Constructs and returns a mapping of RV Account objects whose mapping key is the
     * ResellerView external Id.
     ***/
    public static Map<Decimal, rvpe__RVAccount__c> getMappingByExternalId(List<rvpe__RVAccount__c> rvAccounts) {
        Map<Decimal, rvpe__RVAccount__c> mapping = new Map<Decimal, rvpe__RVAccount__c>();
        for (rvpe__RVAccount__c rvAccount : rvAccounts) {
            mapping.put(rvAccount.rvpe__ExtAccountId__c, rvAccount);
        }
        return mapping;
    }

    /***
     * Constructs and returns a mapping of RV Member objects whose mapping key is the
     * ResellerView external Id.
     ***/
    public static Map<Decimal, rvpe__RVMember__c> getMappingByExternalId(List<rvpe__RVMember__c> rvMembers) {
        Map<Decimal, rvpe__RVMember__c> mapping = new Map<Decimal, rvpe__RVMember__c>();
        for (rvpe__RVMember__c rvMember : rvMembers) {
            mapping.put(rvMember.rvpe__ExtMemberId__c, rvMember);
        }
        return mapping;
    }

    /***
     * Returns the Id of an Active User retrieved by Username
     */
    public static Id getActiveUserIdByUserName(String username) {
        //RVLog.debug('RVUtil.getActiveUserIdByUserName.01', 'username: [' + username + ']');
        Id userId = null;

        if (String.isNotEmpty(username)) {
            User theUser = RVCache.LookupActiveUsersByUserName.get(username.toLowerCase());
            //RVLog.debug('RVUtil.getActiveUserIdByUserName.03', 'theUser: [' + theUser + ']');
            if (theUser != null) {
                userId = theUser.Id;
            }
        }

        //RVLog.debug('RVUtil.getActiveUserIdByUserName.END', 'userId: [' + userId + ']');
        return userId;
    }

    /***
     * Returns a mapping of Schema.SObjectField objects by field name for an sObject type.
     */
    public static Map<String, Schema.SObjectField> getSObjectFieldMap(Schema.sObjectType sObjectType) {
        Map<String, Schema.SObjectField> fieldMap = new Map<String, Schema.SObjectField>();

        if (sObjectType != null) {
            fieldMap = sObjectType.getDescribe().fields.getMap();
        }

        return fieldMap;
    }

    /***
     * Returns a Set collection of all of the editable fields of an sObject type.
     */
    public static Set<String> getSObjectFieldSet(Schema.sObjectType sObjectType) {
        Set<String> fieldSet = new Set<String>();

        if (sObjectType != null) {
            Map<String, Schema.SObjectField> fieldMap = getSObjectFieldMap (sObjectType);
            if (!(fieldMap == null || fieldMap.isEmpty())) {
                for (Schema.SObjectField field : fieldMap.values()) {
                    Schema.DescribeFieldResult dfr = field.getDescribe();
                    if (SObjectEditableFieldsToIgnore.get(dfr.getName()) != null) {
                        continue;
                    }
                    fieldSet.add(dfr.getName());
                }
            }
        }

        return fieldSet;
    }
}