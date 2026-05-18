public with sharing class KnowledgeArticleVersionTriggerHandler {

    public static void beforeInsert(List<Knowledge__kav> newVersions) {

        KnowledgeArticleVersionHelper.setValuesBeforeInsert(newVersions);
    }
    
    public static void afterInsert(List<Knowledge__kav> newVersions) {
        
        KnowledgeArticleVersionHelper.cloneChildRecordsFromPriorVersion(newVersions);

        // check to see if method should run
        Trigger_Switch__c methodSwitch = SCP_Utilities.getTriggerSwitchByName('KavHelper.generateKAVPlatformEvent');
        // if we have a trigger/method switch and it is true, run this specific code
        if(methodSwitch != null && methodSwitch.Trigger_Function__c) {
            System.debug('KavHelper.generateKAVPlatformEvent Trigger switch: ' + methodSwitch);
            KnowledgeArticleVersionHelper.generateKnowledgeArticleVersionPlatformEvent(newVersions);
        }
    }

    public static void afterUpdate(List<Knowledge__kav> newVersions) {

        // check to see if method should run
        Trigger_Switch__c methodSwitch = SCP_Utilities.getTriggerSwitchByName('KavHelper.generateKAVPlatformEvent');
        // if we have a trigger/method switch and it is true, run the code
        if(methodSwitch != null && methodSwitch.Trigger_Function__c) {
            System.debug('KavHelper.generateKAVPlatformEvent Trigger switch: ' + methodSwitch);
            KnowledgeArticleVersionHelper.generateKnowledgeArticleVersionPlatformEvent(newVersions);
        }
    }
}