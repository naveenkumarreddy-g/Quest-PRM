public with sharing class ArticleTopicTriggerHandler {
    
    public static void handleAfterInsert(List<Article_Topic__c> triggerNew) {
        ArticleTopicHelper.updateKnowledgeArticleVersionArticleTopicsCount(triggerNew);
    }

    public static void handleAfterDelete(List<Article_Topic__c> triggerOld) {
        ArticleTopicHelper.updateKnowledgeArticleVersionArticleTopicsCount(triggerOld);
    }
}