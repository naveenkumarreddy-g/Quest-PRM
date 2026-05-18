trigger ContentDocument on ContentDocument (after update, before delete) {

    // check to see if trigger should run
    Trigger_Switch__c triggerSwitch = SCP_Utilities.getTriggerSwitchByName('ContentDocument');
    // if we have a trigger switch and it is false, exit
    if(triggerSwitch != null && triggerSwitch.Trigger_Function__c == false) {
        System.debug('ContentDocument Trigger switch: ' + triggerSwitch);
        return;
    }

    if(Trigger.isUpdate) {
        if(Trigger.isAfter) {
            SCP_ContentDocumentTriggerHandler.handleAfterUpdate(Trigger.new, Trigger.newMap);
        }
    }

    if(Trigger.isDelete) {
        if(Trigger.isBefore) {
            SCP_ContentDocumentTriggerHandler.handleBeforeDelete(Trigger.Old);
        }
    }
}