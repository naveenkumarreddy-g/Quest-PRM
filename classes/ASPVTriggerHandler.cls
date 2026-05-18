public with sharing class ASPVTriggerHandler {

    public static void handleAfterInsert(List<Article_Support_Product_Version__c> triggerNew) {
        SCP_AspAspvKnowledgeHelper.setKavEarField(null, triggerNew);
    }
    public static void handleAfterDelete(List<Article_Support_Product_Version__c> triggerOld) {
        SCP_AspAspvKnowledgeHelper.setKavEarField(null, triggerOld);
    }
}