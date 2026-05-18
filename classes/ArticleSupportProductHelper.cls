/**
* Description: Helper class for Knowledge Article Versions (Knowledge__kav).
*                          
*/
public with sharing class ArticleSupportProductHelper {

    /**
    * @description: get the knowledge article version ids to the need their counts updated.  Pass
    *               those to the KnowledgeArticleVersionHelper to make the update.
    *    
    * @params: List<Article_Support_Product__c> - list of article topics that were added or deleted
    *  
    */
    public static void updateKnowledgeArticleVersionArticleSupportProductsCount(List<Article_Support_Product__c> supportProducts) {
        
        Set<Id> articleVersionIds = new Set<Id>();
        
        for(Article_Support_Product__c sp : supportProducts) {
            // get all the article versions for the inserted article topics
            articleVersionIds.add(sp.Article__c);
        }
        // get the article versions with the updated counts for the article topics and article support products.
        // performing the DML here because this is called from multiple places.  
        // ArticleTopic Trigger afterInsert
        // ArticleSupportProduct Trigger afterInsert
        // KnowledgeArticleVersion Trigger afterInsert 
        KnowledgeArticleVersionHelper.updateArticleTopicsAndArticleSupportProductsCount(articleVersionIds);
        
    }   
}