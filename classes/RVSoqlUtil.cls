/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class is a repository of common and useful routines that support SOQL handling.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
public with sharing class RVSoqlUtil {

    /***
     * Returns a String that contains a complete comma-delimited field list for a SOQL query of editable fields
     * by sObject Type String.
     */
    public static String getSOQLFieldListStringBySObject(String sObjectTypeName) {
        String fieldSetString = null;

        if (!String.isEmpty(sObjectTypeName)) {
            fieldSetString = getSOQLFieldListStringBySObject(sObjectTypeName, true);
        }

        return fieldSetString;
    }

    /***
     * Returns a String that contains a complete comma-delimited field list for a SOQL query of editable fields only
     * or all fields by sObject Type String.
     */
    public static String getSOQLFieldListStringBySObject(String sObjectTypeName, Boolean editableFieldsOnly) {
        String fieldSetString = null;

        if (!String.isEmpty(sObjectTypeName)) {
            Type sObjectType = Type.forName(sObjectTypeName);
            sObject theSObject = (sObject) sObjectType.newInstance();
            fieldSetString = getSOQLFieldListStringBySObject (theSObject.getSObjectType(), editableFieldsOnly);
        }

        return fieldSetString;
    }

    /***
     * Returns a String that contains a complete comma-delimited field list for a SOQL query of editable fields
     * by sObject Type.
     */
    public static String getSOQLFieldListStringBySObject(Schema.sObjectType sObjectType) {
        String fieldSetString = null;

        if (sObjectType != null) {
            fieldSetString = getSOQLFieldListStringBySObject(sObjectType, true);
        }

        return fieldSetString;
    }

    /***
     * Returns a String that contains a complete comma-delimited field list for a SOQL query of editable fields only
     * or all fields by sObject Type.
     */
    public static String getSOQLFieldListStringBySObject(Schema.sObjectType sObjectType, Boolean editableFieldsOnly) {
        String fieldSetString = null;

        if (sObjectType != null) {
            Map<String, Schema.SObjectField> fieldMap = RVUtil.getSObjectFieldMap (sObjectType);
            if (!(fieldMap == null || fieldMap.isEmpty())) {
                Set<String> fieldNameSet = new Set<String>();
                for (Schema.SObjectField schemaField : fieldMap.values()) {
                    final String fieldName = schemaField.getDescribe().getName();
                    if (editableFieldsOnly) {
                        if (fieldMap.get(fieldName).getDescribe().isUpdateable()) {
                            fieldNameSet.add(schemaField.getDescribe().getName());
                        }
                    } else {
                        fieldNameSet.add(schemaField.getDescribe().getName());
                    }
                }
                // Use the String.join() method to generate a comma-delimited list of field names
                fieldSetString = String.join(new List<String>(fieldNameSet), RVDefines.FieldDelimiter);
            }
        }

        return fieldSetString;
    }
}