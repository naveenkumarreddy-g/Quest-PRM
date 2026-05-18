trigger KnowledgeArticleVersion on Knowledge__kav (before insert, after insert, after update) {

    // check to see if trigger should run
    Trigger_Switch__c triggerSwitch = SCP_Utilities.getTriggerSwitchByName('KnowledgeArticleVersion');
    // if we have a trigger switch and it is false, exit
    if(triggerSwitch != null && triggerSwitch.Trigger_Function__c == false) {
        System.debug('KnowledgeArticleVersion Trigger switch: ' + triggerSwitch);
        return;
    }

    if(Trigger.isInsert) {
        if(Trigger.isBefore) {
            KnowledgeArticleVersionTriggerHandler.beforeInsert(Trigger.new);
        }

        if(Trigger.isAfter) {
            KnowledgeArticleVersionTriggerHandler.afterInsert(Trigger.new);
        }
    }

    if(Trigger.isUpdate) {
        if(Trigger.isAfter) {
            KnowledgeArticleVersionTriggerHandler.afterUpdate(Trigger.new);
        }
    }
}