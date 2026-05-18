/*
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description: Supports the Link-to-Standard-Objects option for Reseller View.
 *
 * This class handles the cracking of RVSFDCSyncFieldMapping__c custom setting entries (splitting the
 * sObject type name from the sObjectField type name).
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this class or related logic.
 */
public virtual with sharing class RVSFObjectFieldMapping {
    public sObject ObjectA { get; private set; }
    public sObject ObjectB { get; private set; }

    @TestVisible private static final String APINameCustomSetting = 'RVSFDCSyncFieldMapping__c';
    @TestVisible private static final String CustomSettingLabel = RVSFDCSyncFieldMapping__c.getSObjectType().getDescribe().getLabel();
    @TestVisible private static final String ObjectAFieldLabel = RVSFDCSyncFieldMapping__c.getSObjectType().getDescribe().fields.getMap().get(RVDefines.MappingSettingFieldA).getDescribe().getlabel();
    @TestVisible private static final String ObjectBFieldLabel = RVSFDCSyncFieldMapping__c.getSObjectType().getDescribe().fields.getMap().get(RVDefines.MappingSettingFieldB).getDescribe().getlabel();

    // Returns the value to the left of the field delimiter in "sObjectName:FieldName"
    // which is the sObject Name.
    public String ObjectAName { get; private set; }

    // Returns the value to the left of the field delimiter in "sObjectName:FieldName"
    // which is the sObject Name.
    public String ObjectBName { get; private set; }

    // Returns the value to the right of the field delimiter in "sObjectName:FieldName"
    // which is the sObject Field Name.
    public String ObjectAFieldName { get; private set; }

    // Returns the value to the right of the field delimiter in "sObjectName:FieldName"
    // which is the sObject Field Name.
    public String ObjectBFieldName { get; private set; }

    //
    // Constructor
    //
    public RVSFObjectFieldMapping (
        String customSettingName, String dataSetName,
        sObject objectA, String objectAEntry,
        sObject objectB, String objectBEntry) {

        if (!(customSettingName == null || dataSetName == null ||
            objectA == null || objectAEntry == null || RVDefines.MappingSettingFieldA == null ||
            objectB == null || objectBEntry == null || RVDefines.MappingSettingFieldB == null)) {

            validateEntry(customSettingName, dataSetName, objectA, objectAEntry, objectB, objectBEntry);

            this.ObjectA = objectA;
            this.ObjectB = objectB;

            this.ObjectAName = (objectAEntry.split(RVDefines.ObjectFieldDelimiter) != null ?
                objectAEntry.split(RVDefines.ObjectFieldDelimiter)[0] : null);

            this.ObjectBName = (objectAEntry.split(RVDefines.ObjectFieldDelimiter) != null ?
                objectBEntry.split(RVDefines.ObjectFieldDelimiter)[0] : null);

            this.ObjectAFieldName = (objectAEntry.split(RVDefines.ObjectFieldDelimiter) != null ?
                objectAEntry.split(RVDefines.ObjectFieldDelimiter)[1] : null);

            this.ObjectBFieldName = (objectAEntry.split(RVDefines.ObjectFieldDelimiter) != null ?
                objectBEntry.split(RVDefines.ObjectFieldDelimiter)[1] : null);
        }
    }

    // Ensure that each custom setting entry is valid.  If not then throw an exception.
    private void validateEntry (
        String customSettingName, String dataSetName,
        sObject objectA, String objectAEntry,
        sObject objectB, String objectBEntry) {

        final String labelEntryFieldA = ObjectAFieldLabel;
        final String labelEntryFieldB = ObjectBFieldLabel;

        // Validate the format of the setting entry
        validateEntryForFormat(dataSetName, labelEntryFieldA, objectAEntry);
        validateEntryForFormat(dataSetName, labelEntryFieldB, objectBEntry);

        // Now that we know that the entry format is valid validate the sObject types specified in the entry
        validateEntryForSObjectType(customSettingName, labelEntryFieldA, objectAEntry);
        validateEntryForSObjectType(customSettingName, labelEntryFieldB, objectAEntry);

        // Now that we know that the sObject types are valid, validate the sObject fields
        validateEntryForFieldType(customSettingName, labelEntryFieldA, objectAEntry);
        validateEntryForFieldType(customSettingName, labelEntryFieldB, objectAEntry);
    }

    // Ensures that an "RV Field Mapping" custom setting entry is syntactically correct and has valid
    // sObject and field names that are defined in the Schema.
    private void validateEntryForFormat (String csEntryName, String csEntryFieldName, String csEntryFieldValue) {
        // Validate the format of the setting entry
        if (csEntryFieldValue.countMatches(RVDefines.ObjectFieldDelimiter) < 1 ||
            csEntryFieldValue.countMatches(RVDefines.ObjectFieldDelimiter) > 1 ||
            csEntryFieldValue.contains(' ') ||
            csEntryFieldValue.startsWith(RVDefines.ObjectFieldDelimiter) ||
            csEntryFieldValue.endsWith(RVDefines.ObjectFieldDelimiter)) {
            throw new RVObjectFieldMappingException (
                String.format(System.Label.RVFMapMaskInvalidSettingEntry,
                    new String[] {
                        csEntryName, csEntryFieldName, csEntryFieldValue
                    }));
        }
    }

    // Ensures that an "RV Field Mapping" custom setting entry specifies a valid sObject type that is
    // defined in the Schema.
    private void validateEntryForSObjectType (String csEntryName, String csEntryFieldName, String csEntryFieldValue) {
        String csEntrySObjectName = csEntryFieldValue.split(RVDefines.ObjectFieldDelimiter)[0];
        if (RVDescribeUtil.getSObjectTypeByName(csEntrySObjectName) == null) {
            throw new RVObjectFieldMappingException (
                String.format(System.Label.RVFMapMaskInvalidSObjectType,
                    new String[] {
                        csEntryName, csEntryFieldName, csEntryFieldValue, csEntrySObjectName
                    }));
        }
    }

    // Ensures that an "RV Field Mapping" custom setting entry specifies a valid sObject field type that is
    // defined in the Schema.
    private void validateEntryForFieldType (String csEntryName, String csEntryFieldName, String csEntryFieldValue) {
        String csEntrySObjectName = csEntryFieldValue.split(RVDefines.ObjectFieldDelimiter)[0];
        String sObjectFieldName = csEntryFieldValue.split(RVDefines.ObjectFieldDelimiter)[1];
        Schema.SObjectType sObjectType = RVDescribeUtil.getSObjectTypeByName(csEntrySObjectName);
        if (RVDescribeUtil.getField(sObjectType, sObjectFieldName) == null) {
            throw new RVObjectFieldMappingException (
                String.format(System.Label.RVFMapMaskInvalidFieldType,
                    new String[] {
                        csEntryName, csEntryFieldName, csEntryFieldValue,
                        sObjectFieldName, csEntrySObjectName, csEntrySObjectName
                    }));
        }
    }

    /***
     * This is a convenience method for easily creating an instance of an RVSFObjectFieldMapping class, which
     * represents the content of an RVSFDCSyncFieldMapping__c setting.
     */
    public static RVSFObjectFieldMapping getInstance(
        sObject objectA, sObject objectB, RVSFDCSyncFieldMapping__c customSetting) {
        return new RVSFObjectFieldMapping (
            APINameCustomSetting, customSetting.Name,
            objectA, customSetting.ObjectAField__c,
            objectB, customSetting.ObjectBField__c);
    }

    //
    // Custom exception
    //
    private class RVObjectFieldMappingException extends Exception {
    }
}