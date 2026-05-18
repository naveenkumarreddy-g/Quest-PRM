/*
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description: Supports the Link-to-Standard-Objects option for Reseller View.
 *
 * This class serves as a cache of object and field information extracted from the Describe
 * API with convenience methods for easier access to useful information from this API. Once
 * a request is made for the describe information of an sObject field then the describe
 * information for all fields of that sObject will be cached. The cache is good for the
 * duration of the Apex execution context.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this class or related logic.
 */
public with sharing class RVDescribeUtil {
    private static Map<String, Map<String, Schema.SObjectField>>
        OBJECT_FieldMapping = new Map<String, Map<String, Schema.SObjectField>>();

    private static Map<String, Schema.SObjectType> GLOBAL_ObjectMapping = null;
    
    private static final String RVNameSpace = 'rvpe__';

    // === Public convenience methods/accessors ===

    /**
     * Get a Schema.SObjectType for an sObject by sObject name.
     */
    public static Schema.SObjectType getSObjectTypeByName(String sObjectName) {
        if (GLOBAL_ObjectMapping == null) {
            GLOBAL_ObjectMapping = Schema.getGlobalDescribe();
        }
        return GLOBAL_ObjectMapping.get(sObjectName);
    }

    /**
     * Gets a Schema.sObjectField instance for a field given a Schema.sObjectType and field name.
     */
    public static Schema.SObjectField getField(Schema.SObjectType sObjectType, String fieldName) {
        return retrieveField(sObjectType, fieldName);
    }

    /**
     * Gets a Schema.DescribeFieldResult instance for a field given a Schema.sObjectType and field name.
     */
    public static Schema.DescribeFieldResult getFieldDescribe(Schema.SObjectType sObjectType, String fieldName) {
        Schema.SObjectField ssof = retrieveField(sObjectType, fieldName);
        return (ssof == null ? null : ssof.getDescribe());
    }

    /**
     * Gets a Schema.DisplayType instance for a field given a Schema.sObjectType and field name.
     */
    public static Schema.DisplayType getFieldType(Schema.SObjectType sObjectType, String fieldName) {
        Schema.SObjectField ssof = retrieveField(sObjectType, fieldName);
        return (ssof == null ? null : ssof.getDescribe().getType());
    }

    /**
     * Gets the field mapping from the cache for a given sObject type.
     */
    public static Map<String, Schema.SObjectField> getFieldMappingFor(Schema.SObjectType sObjectType) {
        final String objectLookupKey = sObjectType.getDescribe().getName().toLowerCase();
        if (OBJECT_FieldMapping.get(objectLookupKey) == null) {
            putSObjectType(sObjectType);
        }
        return OBJECT_FieldMapping.get(objectLookupKey);
    }

    /**
     * Performs a lookup in the describe cache using the name of the sObject as the lookup key.
     */
    public static Schema.SObjectField lookupObjectField(Schema.SObjectType sObjectType, String fieldName) {
        Schema.SObjectField fieldEntry = null;

        final String objectLookupKey = sObjectType.getDescribe().getName().toLowerCase();
        Map<String, Schema.SObjectField> objectMapping = getFieldMappingFor(sObjectType);
        objectMapping.get(objectLookupKey);

        if (objectMapping != null) {
            fieldEntry = objectMapping.get(fieldName);
        }

        return fieldEntry;
    }

    /***
     * Determines whether an sObject type is a Reseller View custom object type
     * by examing the leading namespace, if present.
     ***/
    public static Boolean isRVObject(sObject theObject) {
        Boolean status = false;

        if (theObject != null) {
            final String theObjectSchemaName = theObject.getSObjectType().getDescribe().getName();
            status = (theObjectSchemaName == null ? false :
                theObjectSchemaName.startsWith(RVNameSpace));
        }
        return status;
    }

    /***
     * Determines whether an sObject List type is a Reseller View custom object type
     * by examing the leading namespace, if present.
     ***/
    public static Boolean isRVObject(List<sObject> theObjects) {
        Boolean status = false;

        if (theObjects != null) {
            final String theObjectsSchemaName = theObjects.getSObjectType().getDescribe().getName();
            status = (theObjectsSchemaName == null ? false :
                theObjectsSchemaName.startsWith(RVNameSpace));
        }
        return status;
    }

    // === Private methods/accessors ===

    /**
     * Retrieves the Schema.sObjectField instance from the describe cache. If it is not cached then
     * uses the describe API to fill the cache and then retrieves the Schema.sObjectField instance.
     */
    private static Schema.SObjectField retrieveField(Schema.SObjectType sObjectType, String fieldName) {
        if (lookupObjectField(sObjectType, fieldName) == null) {
            putSObjectType(sObjectType);
        }
        return lookupObjectField(sObjectType, fieldName);
    }

    /**
     * Caches field describe information for all fields of an sObject by sObject name. First checks to
     * ensure that this sObject has not already been cached. If it has not then caches it.
     */
    private static void putSObjectType(Schema.SObjectType sObjectType) {
        final String objectLookupKey = sObjectType.getDescribe().getName().toLowerCase();
        if (OBJECT_FieldMapping.get(objectLookupKey) == null) {
            OBJECT_FieldMapping.put(
                objectLookupKey,
                sObjectType.getDescribe().fields.getMap());
        }
    }

    // Convenience method that determines whether a field is included in an sObject schema
    public static Boolean isFieldPresent(sObject theSObject, String fieldName) {
        Boolean isPresent = false;  // Assume not present unless proven otherwise
        if (!(theSObject == null || String.isEmpty(fieldName))) {
            try {
                isPresent = (RVDescribeUtil.getFieldDescribe(theSObject.getSObjectType(), fieldName) != null);
            } catch (Exception ex) { /*** swallow this exception ***/
            }
        }
        return isPresent;
    }
}