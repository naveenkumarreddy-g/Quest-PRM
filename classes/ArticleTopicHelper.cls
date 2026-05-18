public with sharing class ArticleTopicHelper {
    public static void updateKnowledgeArticleVersionArticleTopicsCount(List<Article_Topic__c> topics) {
    
        Set<Id> articleVersionIds = new Set<Id>();
        for(Article_Topic__c at : topics) {
            // get all the article versions for the inserted article topics
            articleVersionIds.add(at.Article__c);
        }
        
        // System.debug('updateKnowledgeArticleVersion versionArticleTopics=> ' + versionArticleTopics);
        // get the article versions with the updated counts for the article topics and article support products.
        // performing the DML here because this is called from multiple places.  
        // ArticleTopic Trigger afterInsert
        // ArticleSupportProduct Trigger afterInsert
        // KnowledgeArticleVersion Trigger afterInsert 
        KnowledgeArticleVersionHelper.updateArticleTopicsAndArticleSupportProductsCount(articleVersionIds);
    }
}