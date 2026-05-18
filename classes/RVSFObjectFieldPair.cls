/*
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description: Supports the Link-to-Standard-Objects option for Reseller View.
 *
 * Contains a pairing of an sObject type name and an sObject Field type name.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this class or related logic.
 */
public virtual with sharing class RVSFObjectFieldPair {
    public String ObjectName { get; private set; }
    public String FieldName { get; private set; }

    /***
     * Contains the sObject and field name that is the result of cracking an RV Field Mapping
     * custom setting field entry (either ObjectAField or ObjectBField).
     ***/
    public RVSFObjectFieldPair(String customSettingEntry) {
        ObjectName = customSettingEntry.split(RVDefines.ObjectFieldDelimiter)[0];
        FieldName = customSettingEntry.split(RVDefines.ObjectFieldDelimiter)[1];
    }

    /***
     * Returns the textual representation of the sObject type indicated in the mapping,
     * for example, given a mapping of, "rvpe__RVAccount__c:rvpe__City__c" returns
     * "rvpe__RVAccount__c".
     */
    public static String getMappingObjectType(String customSettingEntry) {
        String objectType = null;

        RVSFObjectFieldPair pair = null;
        try {
            pair = new RVSFObjectFieldPair(customSettingEntry);
            if (pair != null) {
                objectType = pair.ObjectName;
            }
        } catch (Exception ex) {
            RVLog.exception(ex);
        }

        return objectType;
    }
}