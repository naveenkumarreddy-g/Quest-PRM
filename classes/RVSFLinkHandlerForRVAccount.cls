/***
 * @author(s): Rick Baker, Treeh ouse Interactive.
 * Description:
 *
 * This class is a sub-class of the RVSFLinkHandler abstract base class with specialized handling for the Reseller View
 * and standard SFDC Account schame object types.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
public with sharing class RVSFLinkHandlerForRVAccount extends RVSFLinkHandler {

    // Called whenever the link-integrity enforcement needs to know the name elements for an sObject.
    override public String onEventGetSObjectFullName(sObject theSObject) {
        String fullName = '';

        if (theSObject.getSObjectType() == rvpe__RVAccount__c.getSObjectType()) {
            fullName = ((rvpe__RVAccount__c) theSObject).Name;
        } else if (theSObject.getSObjectType() == Account.getSObjectType()) {
            fullName = ((Account) theSObject).Name;
        }

        return fullName ;
    }

    // Called whenever the link-integrity enforcement needs to fill name fields.
    override public void onEventFillSFObjectNameElements(sObject rvObject, sObject sfObject) {
        if (!(rvObject == null || sfObject == null)) {
            sfObject.put(RVDefines.FIELD_Name, (Object) rvObject.get(RVDefines.FIELD_Name));
        }
    }

    // Called whenever the link-integrity enforcement needs to link the SF Object to the RV Object.
    override public void onEventLinkSFObjectToRVObject(sObject rvObject, sObject sfObject) {
        RVLog.debug('RVSFLinkHandlerForRVAccount.04.01', 'rvObject: [' + rvObject + '] sfObject: [' + sfObject + ']');

        if (!(rvObject == null || sfObject == null)) {
            rvpe__RVAccount__c rvAccount = (rvpe__RVAccount__c) rvObject ;
            Account sfAccount = (Account) sfObject;

            rvAccount.put('rvpe__SFAccount__c', sfAccount.Id);

            // Our standard implementation does not have this field; however, if the customer wants a link from
            // the SF Account to the RV Account then we can add this custom field for them.  The field must be
            // a Lookup relationship and must be named, "RVAccount__c".
            try {
                RVLog.debug('RVSFLinkHandlerForRVAccount.04.02_1', 'lookupField: [' + (RVDescribeUtil.isFieldPresent((sObject)sfAccount, RVSFLinkAndSyncDefines.FIELD_LookupFromSFDCAccountToRVAccount) + ']'));
                if (RVDescribeUtil.isFieldPresent(sfAccount, RVSFLinkAndSyncDefines.FIELD_LookupFromSFDCAccountToRVAccount)) {
                    sfAccount.put(RVSFLinkAndSyncDefines.FIELD_LookupFromSFDCAccountToRVAccount, rvObject.Id);
                    RVLog.debug('RVSFLinkHandlerForRVAccount.04.02_2', 'Linked RV Account RVAccount__c field to sfObject: [' + sfObject + ']');
                }
            } catch (Exception ex) {
                //RVLog.exception(ex);
            }
        }
    }

    // Called after the link-integrity enforcement has finished.
    // DO NOT perform a DML update for either List parameter; this will be done regardless of whether anything has changed.
    override public void onEventAfterLinkEnforcement(List<sObject> rvObjects, List<sObject> sfObjects) {
        RVLog.debug('RVSFLinkHandlerForRVAccount.05.01', 'rvObjects: [' + rvObjects + '] sfObjects: [' + sfObjects + ']');
        if (!(rvObjects == null || sfObjects == null)) {
            enforceLinkageForSFParentAccounts(rvObjects, sfObjects);
            RVLog.debug('RVSFLinkHandlerForRVAccount.05.02', 'rvObjects: [' + rvObjects + '] sfObjects: [' + sfObjects + ']');
        }
    }

    // Called when handler needs to get existing SFDC objects by Reseller View 18-digit existing SFDC Object Id.
    override public String onEventGetRVAdminExistingSFDCObjectsFieldAPIName() {
        final String fieldName = RVSFLinkAndSyncCustomSettingUtil.getRVAccountExistingSFDCFieldAPIName();
        RVLog.debug('RVSFLinkHandlerForRVAccount.06.01', 'Fetching the RV Admin Existing SFDC Objects Field API Name: ['+fieldName+']');
        return fieldName;
    }

    // Called whenever the link-integrity enforcement needs to know whether we are creating new SFDC objects to link
    // to Reseller View objects.
    override public Boolean onEventGetCreateNewSFDCObjectToLink() {
        return RVSFLinkAndSyncCustomSettingUtil.getCreateNewSFAccountsToLink();
    }

    // Called whenever the link-integrity enforcement needs to know whether we are linking existing SFDC objects to
    // to Reseller View objects by matching name.
    override public Boolean onEventLinkExistingSFDCObjectsByName() {
        return RVSFLinkAndSyncCustomSettingUtil.getLinkExistingSFDCAccountsByName();
    }

    /***
     * Standard Accounts require linking sub-accounts, if the links exist in the RV Accounts
     */
    private Boolean enforceLinkageForSFParentAccounts(List<rvpe__RVAccount__c> rvAccounts, List<Account> sfAccounts) {
        RVLog.debug('RVSFLinkHandlerForRVAccount.07.01 rvAccounts', '[' + rvAccounts + ']');
        RVLog.debug('RVSFLinkHandlerForRVAccount.07.02 sfAccounts', '[' + sfAccounts + ']');

        Boolean isDirty = false;

        if (!(rvAccounts == null || rvAccounts.isEmpty() || sfAccounts == null || sfAccounts.isEmpty())) {
            Map<Id, Account> lookupSFAccountByIdMap = new Map<Id, Account>(sfAccounts);
            Set<Id> rvParentAccountIds = RVUtil.getIdSetByFieldName(rvAccounts, 'rvpe__RVParentAccount__c');

            RVLog.debug('RVSFLinkHandlerForRVAccount.07.03_1 lookupSFAccountByIdMap', '[' + lookupSFAccountByIdMap + ']');
            RVLog.debug('RVSFLinkHandlerForRVAccount.07.03_2 rvParentAccountIds', '[' + rvParentAccountIds + ']');

            if (!rvParentAccountIds.isEmpty()) {    // Some RV Accounts have associated parent RV Accounts
                Map<Id, rvpe__RVAccount__c> rvParentAccountsMap = new Map<Id, rvpe__RVAccount__c>([
                    SELECT Id, Name, rvpe__SFAccount__c, rvpe__RVParentAccount__c
                    FROM rvpe__RVAccount__c
                    WHERE Id IN :rvParentAccountIds
                ]);

                for (rvpe__RVAccount__c rvAccount : rvAccounts) {
                    // Get this RV Account's linked RV Account parent
                    rvpe__RVAccount__c rvParentAccount = rvParentAccountsMap.get(rvAccount.rvpe__RVParentAccount__c);
                    RVLog.debug('RVSFLinkHandlerForRVAccount.07.04_1', 'rvParentAccount: ['+ rvParentAccount + ']');
                    if (rvParentAccount != null) {  // Found RV Account Parent
                        Account sfAccountToLink = lookupSFAccountByIdMap.get(rvAccount.rvpe__SFAccount__c);
                        RVLog.debug('RVSFLinkHandlerForRVAccount.07.04_2', 'sfAccountToLink: ['+ sfAccountToLink + ']');
                       /* if (sfAccountToLink != null) {
                            // Here is where we link the SF Account's parent
                            sfAccountToLink.ParentId = rvParentAccount.rvpe__SFAccount__c;
                            isDirty = true;
                            RVLog.debug('RVSFLinkHandlerForRVAccount.07.04_3', 'RV Account linked to parent...');
                        }*/
                    }
                }
            }
        }

        RVLog.debug('RVSFLinkHandlerForRVAccount.07.05', 'isDirty: ['+ isDirty + ']');
        return isDirty;
    }
}