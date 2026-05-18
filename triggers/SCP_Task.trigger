trigger SCP_Task on Task (before delete) {
    // check to see if trigger should run
    Trigger_Switch__c triggerSwitch = SCP_Utilities.getTriggerSwitchByName('SCP_Task');
    // if we have a trigger switch and it is false, exit
    if(triggerSwitch != null && triggerSwitch.Trigger_Function__c == false) {
        System.debug('SCP_Task Trigger switch: ' + triggerSwitch);
        return;
    }

    if(Trigger.isDelete) {

        if(Trigger.isBefore) {
            TaskTriggerHandler.handleBeforeDelete(Trigger.Old);
        }
    }
}