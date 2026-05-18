/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description: Supports the Link-to-Standard-Objects option for Reseller View.
 *
 *  This trigger handles all before/after operations for all deleting, inserting,
 *  and updating scenarios for this sObject.  This design pattern provides two benefits:
 *  1. Employs one and only one trigger per sObject which enables the predictable
 *     ordering of the flow of all logic.
 *  2. Employs no logic in the trigger itself but calls all related logic that
 *     is placed in external classes.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this class or related logic.
 ***/
trigger RVAccount on rvpe__RVAccount__c(before insert, before update, after insert, after update) {
    /***
     * The "Use Package Trigger for RV Account" entry in the "Reseller View Static Settings" custom setting
     * determines whether this trigger, when packaged in the Reseller View managed package, is used. If
     * this setting is true then any APEX functionality provided within the managed package is invoked
     * from this trigger within the package.  Otherwise, the customer can provide their own trigger and
     * invoke any package functionality from their own SFDC standard object trigger.
     ***/
    RVLog.debug('RVAccount.Trigger.01', 'RVCustomSettingUtil.getUsePackageTriggerForRVAccount(): ['+RVCustomSettingUtil.getUsePackageTriggerForRVAccount()+']');
    if (RVCustomSettingUtil.getUsePackageTriggerForRVAccount()) {
        if (Trigger.isAfter) {              // All Trigger After operations
            if (Trigger.isInsert) {         // All Trigger Insert operations
                RVLog.debug('RVAccount.Trigger.02', 'After Insert Trigger.New: ['+Trigger.New+']');
                // Ensure the integrity of the RV children to SF parents relationships
                // Transfer any mapped fields between RV child and SF parent objects and within SF Objects
                RVSFLinkIntegrity.enforceIntegrity(Trigger.New);
            } else if (Trigger.isUpdate) {  // All Trigger Update operations
                RVLog.debug('RVAccount.Trigger.03', 'After Update Trigger.New: ['+Trigger.New+'] Trigger.oldMap: ['+Trigger.oldMap+']');
                // Ensure the integrity of the RV children to SF parents relationships
                // Transfer any mapped fields between RV child and SF parent objects and within SF Objects
                RVSFLinkIntegrity.enforceIntegrity(Trigger.New);
                // Transfer any mapped fields between RV child and SF parent objects
                RVSFSync.sync(Trigger.New, Trigger.oldMap);
                
            }
        }
    }
}