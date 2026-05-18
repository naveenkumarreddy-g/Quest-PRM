trigger ArticleTopic on Article_Topic__c (after insert,after delete) {

    // check to see if trigger should run
    Trigger_Switch__c triggerSwitch = SCP_Utilities.getTriggerSwitchByName('ArticleTopic');
    // if we have a trigger switch and it is false, exit
    if(triggerSwitch != null && triggerSwitch.Trigger_Function__c == false) {
        System.debug('ArticleTopicTrigger switch: ' + triggerSwitch);
        return;
    }

    if(Trigger.isAfter) {
        if(Trigger.isInsert) {
            ArticleTopicTriggerHandler.handleAfterInsert(Trigger.new);
        }

        if(Trigger.isDelete) {
            ArticleTopicTriggerHandler.handleAfterDelete(Trigger.old);
        }
    }

}