trigger ArticleSupportProductVersion on Article_Support_Product_Version__c (after insert, after delete) {
    // check to see if trigger should run
    Trigger_Switch__c triggerSwitch = SCP_Utilities.getTriggerSwitchByName('ArticleSupportProductVersion');
    // if we have a trigger switch and it is false, exit
    if(triggerSwitch != null && triggerSwitch.Trigger_Function__c == false) {
        System.debug('ArticleSupportProductVersion Trigger switch: ' + triggerSwitch);
        return;
    }

    if(Trigger.isAfter) {

        if(Trigger.isInsert) {
            ASPVTriggerHandler.handleAfterInsert(Trigger.new);
        }
        if(Trigger.isDelete) {
            ASPVTriggerHandler.handleAfterDelete(Trigger.old); 
        }
    }
}