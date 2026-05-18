public with sharing class ArticleSupportProductTriggerHandler {

    public static void handleAfterInsert(List<Article_Support_Product__c> triggerNew) {
        ArticleSupportProductHelper.updateKnowledgeArticleVersionArticleSupportProductsCount(triggerNew);
        SCP_AspAspvKnowledgeHelper.setKavEarField(triggerNew, null);
    }
    public static void handleAfterDelete(List<Article_Support_Product__c> triggerOld) {
        ArticleSupportProductHelper.updateKnowledgeArticleVersionArticleSupportProductsCount(triggerOld);
        SCP_AspAspvKnowledgeHelper.setKavEarField(triggerOld, null);
    }
}