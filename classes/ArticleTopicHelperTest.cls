@isTest
public with sharing class ArticleTopicHelperTest {
    @TestSetup
    static void makeData(){

        // Initialize Custom Settings
        Map<String,Trigger_Switch__c> triggerSwitchMap = new Map<String,Trigger_Switch__c>();
        // add in any specific triggers you want to override the default values for
        triggerSwitchMap.put('ArticleTopic',new Trigger_Switch__c(Name='ArticleTopic',Trigger_Function__c=true));
        triggerSwitchMap = SCP_TestDataFactory.createTriggerSwitches(triggerSwitchMap);
        String articleTitle = 'ArticleTopicHelperTest';
        // create and insert solution knowledge articles.  this will also add all the related data
        List<Knowledge__kav> articles = SCP_TestDataFactory.getDraftSolutionKnowledgeArticles(articleTitle,1,true);
        
    }
    @isTest
    static void updateKnowledgeArticleVersionArticleSupportProductsCountAdd_Pass() {

        String articleRecordTypeName = 'Solution';
        Knowledge__kav version = [SELECT Id, Article_Topics_Count__c,Article_Support_Products_Count__c FROM Knowledge__kav 
        WHERE PublishStatus = 'Draft' AND RecordType.DeveloperName = :articleRecordTypeName LIMIT 1];

        Article_Topic__c topic = SCP_TestDataFactory.getArticleTopic(version.Id,'Installation',articleRecordTypeName,false);
        Test.startTest();
            insert topic;
        Test.stopTest();

        Knowledge__kav updatedVersion = [SELECT Id, Article_Topics_Count__c,Article_Support_Products_Count__c FROM Knowledge__kav WHERE Id = :version.Id];
        system.assertEquals(version.Article_Topics_Count__c+1, updatedVersion.Article_Topics_Count__c, 'article topics count incremented');
    }

    @isTest
    static void updateKnowledgeArticleVersionArticleSupportProductsCountDelete_Pass() {

        String articleRecordTypeName = 'Solution';
        Knowledge__kav version = [SELECT Id, Article_Topics_Count__c,Article_Support_Products_Count__c FROM Knowledge__kav 
        WHERE PublishStatus = 'Draft' AND RecordType.DeveloperName = :articleRecordTypeName LIMIT 1];
        
        Article_Topic__c topic = [SELECT Id FROM Article_Topic__c WHERE Article__c = :version.Id];
        Test.startTest();
            delete topic;
        Test.stopTest();

        Knowledge__kav updatedVersion = [SELECT Id, Article_Topics_Count__c,Article_Support_Products_Count__c FROM Knowledge__kav WHERE Id = :version.Id];
        system.assertEquals(version.Article_Topics_Count__c-1, updatedVersion.Article_Topics_Count__c, 'delete removed the topic');
    }
}