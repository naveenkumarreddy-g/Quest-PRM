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
trigger RVSFAccount on Account(after update) {
   

    /***
     * The "Use Package Trigger for SF Account" entry in the "Reseller View Static Settings" custom setting
     * determines whether this trigger, when packaged in the Reseller View managed package, is used. If
     * this setting is true then any APEX functionality provided within the managed package is invoked
     * from this trigger within the package.  Otherwise, the customer can provide their own trigger and
     * invoke any package functionality from their own SFDC standard object trigger.
     ***/
    RVLog.debug('RVSFAccount.Trigger.01', 'RVCustomSettingUtil.getUsePackageTriggerForSFAccount(): ['+RVCustomSettingUtil.getUsePackageTriggerForSFAccount()+']');
    if (RVCustomSettingUtil.getUsePackageTriggerForSFAccount()) {
        if (Trigger.isAfter) {       // All Trigger After operations
            if (Trigger.isUpdate) {  // All Trigger Update operations
                RVLog.debug('RVSFAccount.Trigger.02', 'After Update Trigger.New: ['+Trigger.New+'] Trigger.oldMap: ['+Trigger.oldMap+']');
                // Transfer any mapped fields between RV child and SF parent objects
                RVSFSync.sync(Trigger.New, Trigger.oldMap);
            }
        }
    }
}