/*
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description: Supports the Link-to-Standard-Objects option for Reseller View.
 *
 * This class handles the cracking of RVSFDCSyncRequiredFields__c custom setting entries (splitting the
 * sObject type name from the sObjectField type name and field values, if present).
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this class or related logic.
 */
public with sharing class RVSFRequiredFieldMapping extends RVSFObjectFieldMapping {
    public Object ObjectAFieldValue { get; private set; }
    public Object ObjectBFieldValue { get; private set; }

    @TestVisible private static final String APINameCustomSetting = 'RVSFDCSyncConditionalRequiredFields__c';
    @TestVisible private static final String CustomSettingLabel = RVSFDCSyncConditionalRequiredFields__c.getSObjectType().getDescribe().getLabel();
    @TestVisible private static final String ObjectAFieldLabel = RVSFDCSyncConditionalRequiredFields__c.getSObjectType().getDescribe().fields.getMap().get(RVDefines.MappingSettingFieldA).getDescribe().getlabel();
    @TestVisible private static final String ObjectBFieldLabel = RVSFDCSyncConditionalRequiredFields__c.getSObjectType().getDescribe().fields.getMap().get(RVDefines.MappingSettingFieldB).getDescribe().getlabel();

    //
    // Constructor
    //
    public RVSFRequiredFieldMapping(
        String customSettingName, String dataSetName,
        sObject objectA, String objectAEntry, String apiNameSettingFieldA, Object objectAFieldValue,
        sObject objectB, String objectBEntry, String apiNameSettingFieldB, Object objectBFieldValue) {

        super(customSettingName, dataSetName, objectA, objectAEntry, objectB, objectBEntry);

        this.ObjectAFieldValue = objectAFieldValue;
        this.ObjectBFieldValue = objectBFieldValue;
    }

    /***
     * This is a convenience method for easily creating an instance of an RVSFRequiredFieldMapping class,
     * which represents the content of an RVSFDCSyncConditionalRequiredFields__c setting.
     */
    public static RVSFRequiredFieldMapping getInstance(
        sObject objectA, sObject objectB, RVSFDCSyncConditionalRequiredFields__c customSetting) {
        return
            new RVSFRequiredFieldMapping(
                APINameCustomSetting, customSetting.Name,
                objectA, customSetting.ObjectAField__c, ObjectAFieldLabel, customSetting.ObjectAFieldValue__c,
                objectB, customSetting.ObjectBField__c, ObjectBFieldLabel, customSetting.ObjectBFieldValue__c);
    }
}