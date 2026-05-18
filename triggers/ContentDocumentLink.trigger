trigger ContentDocumentLink on ContentDocumentLink (after insert) {
    // check to see if trigger should run
    Trigger_Switch__c triggerSwitch = SCP_Utilities.getTriggerSwitchByName('ContentDocumentLink');
    // if we have a trigger switch and it is false, exit
    if(triggerSwitch != null && triggerSwitch.Trigger_Function__c == false) {
        System.debug('ContentDocumentLink Trigger switch: ' + triggerSwitch);
        return;
    }

    if(Trigger.isInsert) {
        if(Trigger.isAfter) {
            ContentDocumentLinkHelper.afterInsert(Trigger.new);
        }
    }
}