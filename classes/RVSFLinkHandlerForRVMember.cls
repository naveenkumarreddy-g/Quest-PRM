/***
 * @author(s): Rick Baker, Treeh ouse Interactive.
 * Description:
 *
 * This class is a sub-class of the RVSFLinkHandler abstract base class with specialized handling for the Reseller View
 * Member and standard SFDC Contact schame object types.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
public with sharing class RVSFLinkHandlerForRVMember extends RVSFLinkHandler {

    // Called whenever the link-integrity enforcement needs to know the name elements for an sObject.
    override public String onEventGetSObjectFullName (sObject theSObject) {
        String fullName = '';

        if (theSObject.getSObjectType() == rvpe__RVMember__c.getSObjectType()) {
            rvpe__RVMember__c theRvMember = (rvpe__RVMember__c) theSObject;
            fullName = theRvMember.rvpe__FirstName__c + ' ' + theRvMember.rvpe__LastName__c;
        } else if (theSObject.getSObjectType() == Contact.getSObjectType()) {
            Contact theSFContact = (Contact) theSObject;
            fullName = theSFContact.FirstName + ' ' + theSFContact.LastName;
        }

        return fullName;
    }

    // Called whenever the link-integrity enforcement needs to fill name fields.
    override public void onEventFillSFObjectNameElements (sObject rvObject, sObject sfObject) {
        if (!(rvObject == null || sfObject == null)) {
            sfObject.put(RVDefines.FIELD_SFFirstName, (Object) rvObject.get(RVDefines.FIELD_RVFirstName));
            sfObject.put(RVDefines.FIELD_SFLastName, (Object) rvObject.get(RVDefines.FIELD_RVLastName));
        }
    }

    // Called whenever the link-integrity enforcement needs to link the SF Object to the RV Object.
    override public void onEventLinkSFObjectToRVObject (sObject rvObject, sObject sfObject) {
        //RVLog.debug('RVSFLinkHandlerForRVMember.04.01', 'rvObject: [' + rvObject + '] sfObject: [' + sfObject + ']');

        if (!(rvObject == null || sfObject == null)) {
            if (!(rvObject == null || sfObject == null)) {
                rvpe__RVMember__c rvMember = (rvpe__RVMember__c) rvObject;
                Contact sfContact = (Contact) sfObject;

                rvMember.put('rvpe__SFContact__c', sfContact.Id);

                // Our standard implementation does not have this field; however, if the customer wants a link from
                // the SF Account to the RV Account then we can add this custom field for them.  The field must be
                // a Lookup relationship and must be named, "RVMember__c".
                try {
                    //RVLog.debug('RVSFLinkHandlerForRVMember.04.02_1', 'lookupField: [' + (RVDescribeUtil.isFieldPresent((sObject)sfContact, RVSFLinkAndSyncDefines.FIELD_LookupFromSFDCContactToRVMember) + ']'));
                    if (RVDescribeUtil.isFieldPresent(sfContact, RVSFLinkAndSyncDefines.FIELD_LookupFromSFDCContactToRVMember)) {
                        sfContact.put(RVSFLinkAndSyncDefines.FIELD_LookupFromSFDCContactToRVMember, rvObject.Id);
                        //RVLog.debug('RVSFLinkHandlerForRVMember.04.02_2', 'Linked RV Member RVMember__c field to sfObject: [' + sfObject + ']');
                    }
                    if (RVDescribeUtil.isFieldPresent(sfContact, RVSFLinkAndSyncDefines.FIELD_LookupFromSFDCAccountToRVAccount)) {
                        sfContact.put(RVSFLinkAndSyncDefines.FIELD_LookupFromSFDCAccountToRVAccount, rvMember.rvpe__RVAccount__c);
                        //RVLog.debug('RVSFLinkHandlerForRVMember.04.02_3', 'Linked RV Account RVAccount__c field to sfObject: [' + sfObject + ']');
                    }
                } catch (Exception ex) {
                    //RVLog.exception(ex);
                }
            }
        }
    }

    // Called after the link-integrity enforcement has finished.  Return true if anything changes in either list.
    // DO NOT perform a DML update for either List parameter; this will be done regardless of whether anything has changed.
    override public void onEventAfterLinkEnforcement (List<sObject> rvObjects, List<sObject> sfObjects) {
        //RVLog.debug('RVSFLinkHandlerForRVMember.05.01', 'rvObjects: [' + rvObjects + '] sfObjects: [' + sfObjects + ']');
        if (!(rvObjects == null || sfObjects == null)) {
            enforceLinkageForRVMembers(rvObjects, sfObjects);
            //RVLog.debug('RVSFLinkHandlerForRVMember.05.02', 'rvObjects: [' + rvObjects + '] sfObjects: [' + sfObjects + ']');
        }
    }

    // Called when handler needs to get existing SFDC objects by Reseller View 18-digit existing SFDC Object Id.
    override public String onEventGetRVAdminExistingSFDCObjectsFieldAPIName() {
        final String fieldName = RVSFLinkAndSyncCustomSettingUtil.getRVMemberExistingSFDCFieldAPIName();
        //RVLog.debug('RVSFLinkHandlerForRVMember.06.01', 'Fetching the RV Admin Existing SFDC Objects Field API Name: ['+fieldName+']');
        return fieldName;
    }

    // Called whenever the link-inte
    // grity enforcement needs to know whether we are creating new SFDC objects to link
    // to Reseller View objects.
    override public Boolean onEventGetCreateNewSFDCObjectToLink() {
        return RVSFLinkAndSyncCustomSettingUtil.getCreateNewSFContactsToLink();
    }

    // Called whenever the link-integrity enforcement needs to know whether we are linking existing SFDC objects to
    // to Reseller View objects by matching name.
    override public Boolean onEventLinkExistingSFDCObjectsByName() {
        return RVSFLinkAndSyncCustomSettingUtil.getLinkExistingSFDCContactsByName();
    }

    /***
     * RV Members require lateral linkage, that is, to an SF Account.
     */
    private Boolean enforceLinkageForRVMembers (List<rvpe__RVMember__c> rvMembers, List<Contact> sfContacts) {
        //RVLog.debug('RVSFLinkHandlerForRVMember.07.01 rvMembers', '[' + rvMembers + ']');
        //RVLog.debug('RVSFLinkHandlerForRVMember.07.02 sfContacts', '[' + sfContacts + ']');

        Boolean isDirty = false;

        if (!(rvMembers == null || sfContacts == null)) {
            if (!(rvMembers == null || rvMembers.isEmpty() || sfContacts == null || sfContacts.isEmpty())) {
                Map<Id, Contact> lookupSFContactByIdMap = new Map<Id, Contact> (sfContacts);
                //RVLog.debug('RVSFLinkHandlerForRVMember.07.03_1 lookupSFContactByIdMap', '[' + lookupSFContactByIdMap + ']');
                if (!(rvMembers == null || rvMembers.isEmpty())) {
                    List<Contact> contactsToUpdate = new List<Contact> ();
                    for (rvpe__RVMember__c rvMember: [
                        SELECT Name, rvpe__SFContact__c, rvpe__ExtMemberId__c, rvpe__RVAccount__r.rvpe__SFAccount__r.Id
                        FROM rvpe__RVMember__c
                        WHERE Id IN :rvMembers
                    ]) {
                        Contact sfContact = lookupSFContactByIdMap.get(rvMember.rvpe__SFContact__c);
                        //RVLog.debug('RVSFLinkHandlerForRVMember.07.03_2 Lookup sfContact', '[' + sfContact + ']');
                        if (sfContact != null) {
                            sfContact.put(RVDefines.FIELD_SFAccountId, rvMember.rvpe__RVAccount__r.rvpe__SFAccount__r.Id);
                            contactsToUpdate.add(sfContact);
                            isDirty = true;
                            //RVLog.debug('RVSFLinkHandlerForRVMember.07.03_3 Lookup sfContact', '[' + sfContact + ']');
                        }
                    }
                }
            }
        }

        //RVLog.debug('RVSFLinkHandlerForRVMember.07.05', 'isDirty: ['+ isDirty + ']');
        return isDirty;
    }
}