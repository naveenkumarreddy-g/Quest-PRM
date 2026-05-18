trigger ArticleSupportProduct on Article_Support_Product__c (after insert, after delete) {

    // check to see if trigger should run
    Trigger_Switch__c triggerSwitch = SCP_Utilities.getTriggerSwitchByName('ArticleSupportProduct');
    // if we have a trigger switch and it is false, exit
    if(triggerSwitch != null && triggerSwitch.Trigger_Function__c == false) {
        System.debug('ArticleSupportProduct Trigger switch: ' + triggerSwitch);
        return;
    }

    if(Trigger.isAfter) {

        if(Trigger.isInsert) {
            ArticleSupportProductTriggerHandler.handleAfterInsert(Trigger.new);
        }
        if(Trigger.isDelete) {
            ArticleSupportProductTriggerHandler.handleAfterDelete(Trigger.old); 
        }
    }
}