@isTest
public with sharing class KnowledgeArticleVersionHelperTest {

    @TestSetup
    static void makeData(){

        // Initialize Custom Settings
        Map<String,Trigger_Switch__c> triggerSwitchMap = new Map<String,Trigger_Switch__c>();
        // add in any specific triggers you want to override the default values for
        triggerSwitchMap.put('KnowledgeArticleVersion',new Trigger_Switch__c(Name='KnowledgeArticleVersion',Trigger_Function__c=true));
        triggerSwitchMap.put('KavHelper.generateKAVPlatformEvent',new Trigger_Switch__c(Name='KavHelper.generateKAVPlatformEvent',Trigger_Function__c=true));
        triggerSwitchMap.put('ArticleTopic',new Trigger_Switch__c(Name='ArticleTopic',Trigger_Function__c=true));
        triggerSwitchMap.put('ArticleSupportProduct',new Trigger_Switch__c(Name='ArticleSupportProduct',Trigger_Function__c=true));
        triggerSwitchMap = SCP_TestDataFactory.createTriggerSwitches(triggerSwitchMap);

        // get the current user to avoid any mixed dml later
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];

        // setup some knowledge articles
        Set<Id> articleIds = new Set<Id>();
        String articleTitle = 'Knowledge Article Version Service Layer Test';
        
        // create and insert solution knowledge articles.  this will also add all the releated data
        List<Knowledge__kav> articles = SCP_TestDataFactory.getDraftSolutionKnowledgeArticles(articleTitle,'en_US',3,0,true);

        for(Knowledge__kav article : articles) {
            articleIds.add(article.KnowledgeArticleId);
        }
        // create a knowledge user so they can publish
        User knowledgeUser;
        System.runAs(thisUser) {
            knowledgeUser = SCP_TestDataFactory.createUser('knowledge','user',true,true);
        }

        // publish the articles as the knowledge user
        System.runAs(knowledgeUser) {
            SCP_TestDataFactory.publishKnowledgeArticles(articleIds);
        }

    }
    
    @IsTest
    static void draftLanguageArticle_Pass(){
        
        Knowledge__kav version = [SELECT Id,KnowledgeArticleId,Article_Topics_Count__c, Article_Support_Products_Count__c FROM Knowledge__kav WHERE PublishStatus = 'Online' LIMIT 1];
        User knowledgeUser = [SELECT Id FROM User WHERE UserPermissionsKnowledgeUser = true AND IsActive = true LIMIT 1];
        
        String versionId; 
        Test.startTest();
            versionId = KbManagement.PublishingService.editOnlineArticle(version.KnowledgeArticleId, false);
        Test.stopTest();

        Knowledge__kav draftVersion = [SELECT Id,KnowledgeArticleId,Article_Topics_Count__c, Article_Support_Products_Count__c FROM Knowledge__kav WHERE Id = :versionId];
        System.assertEquals(version.Article_Topics_Count__c, draftVersion.Article_Topics_Count__c, ' Article topics count matches');
        System.assertEquals(version.Article_Support_Products_Count__c, draftVersion.Article_Support_Products_Count__c, ' Article support products count matches');

    }

    @IsTest
    static void translateLanguageArticle_Pass(){

        Knowledge__kav version = [SELECT Id,Language,KnowledgeArticleId,Article_Topics_Count__c, Article_Support_Products_Count__c FROM Knowledge__kav WHERE PublishStatus = 'Online' LIMIT 1];
        User knowledgeUser = [SELECT Id FROM User WHERE UserPermissionsKnowledgeUser = true AND IsActive = true LIMIT 1];
        
        String publishedVersionId;
        String draftVersionId;
        Test.startTest();
            publishedVersionId = KbManagement.PublishingService.submitForTranslation(version.KnowledgeArticleId, 'fr', null, null);
            KbManagement.PublishingService.completeTranslation(publishedVersionId);
            draftVersionId = KbManagement.PublishingService.submitForTranslation(version.KnowledgeArticleId, 'fr', null, null);
        Test.stopTest();

        Knowledge__kav publishedVersion = [SELECT Id,KnowledgeArticleId,PublishStatus,Language,Article_Topics_Count__c,Article_Support_Products_Count__c FROM Knowledge__kav WHERE Id = :publishedVersionId];
        Knowledge__kav draftVersion = [SELECT Id,KnowledgeArticleId,PublishStatus,Language,Article_Topics_Count__c,Article_Support_Products_Count__c FROM Knowledge__kav WHERE Id = :draftVersionId];
        System.assertEquals(publishedVersion.Language, draftVersion.Language, 'Language is different');
        System.assertNotEquals(publishedVersion.PublishStatus, draftVersion.PublishStatus, 'PublishStatus is different');
        System.assertEquals('fr', draftVersion.Language, 'Language is set to French');
        System.assertEquals(publishedVersion.Article_Topics_Count__c, draftVersion.Article_Topics_Count__c, ' Article topics count matches');
        System.assertEquals(publishedVersion.Article_Support_Products_Count__c, draftVersion.Article_Support_Products_Count__c, ' Article support products count matches');

    }

    @IsTest
    static void cloneChildRecordsFromPriorVersion_Pass(){
        
        Knowledge__kav version = [SELECT Id,KnowledgeArticleId,Article_Topics_Count__c, Article_Support_Products_Count__c FROM Knowledge__kav WHERE PublishStatus = 'Online' LIMIT 1];
        User knowledgeUser = [SELECT Id FROM User WHERE UserPermissionsKnowledgeUser = true AND IsActive = true LIMIT 1];
        
        String versionId; 
        Test.startTest();
            versionId = KbManagement.PublishingService.editOnlineArticle(version.KnowledgeArticleId, false);
        Test.stopTest();

        Knowledge__kav draftVersion = [SELECT Id,KnowledgeArticleId,Article_Topics_Count__c, Article_Support_Products_Count__c FROM Knowledge__kav WHERE Id = :versionId];
        System.assertEquals(version.Article_Topics_Count__c, draftVersion.Article_Topics_Count__c, ' Article topics count matches');
        System.assertEquals(version.Article_Support_Products_Count__c, draftVersion.Article_Support_Products_Count__c, ' Article support products count matches');

    }

    @isTest 
    static void setValuesBeforeInsertTest_Pass() {

        Knowledge__kav version = [SELECT Id,KnowledgeArticleId,Title FROM Knowledge__kav WHERE PublishStatus = 'Online' LIMIT 1];
        User knowledgeUser = [SELECT Id FROM User WHERE UserPermissionsKnowledgeUser = true AND IsActive = true LIMIT 1];
        
        String versionId; 
        Test.startTest();
            versionId = KbManagement.PublishingService.editOnlineArticle(version.KnowledgeArticleId, false);
        Test.stopTest();
        Knowledge__kav draftVersion = [SELECT Id, Title, Article_Status__c FROM Knowledge__kav WHERE Id = :versionId];
        System.assertEquals('In Progress', draftVersion.Article_Status__c, 'setValuesBeforeInsertTest_Pass - Article_Status__c status matches');
    }

    @isTest
    static void kavPlatformEventOnCreate_Pass() {
        
        System.assert(KnowledgeArticleVersionHelper.kavsEventList.size() == 0, 'There should be no platform events in the list' );
        
        Test.startTest();
            Knowledge__kav articleVersion = new Knowledge__kav();
            articleVersion.Title = 'Title';
            articleVersion.Language = 'fr';
            articleVersion.Problem_Description__c = 'problem';
            articleVersion.Cause__c = 'cause';
            articleVersion.Resolution__c = 'resolution';
            articleVersion.UrlName = 'Test-Url';
            articleVersion.RecordTypeId = Schema.SObjectType.Knowledge__kav.getRecordTypeInfosByDeveloperName().get('Solution').getRecordTypeId();
            insert articleVersion;
        Test.stopTest();

        System.assert(KnowledgeArticleVersionHelper.kavsEventList.size() > 1, 'There should be platform event(s) in the list' );
    }

    @IsTest
    static void kavPlatformEventOnUpdate_Pass() {
        Knowledge__kav version = [SELECT Id,KnowledgeArticleId,Article_Topics_Count__c, Article_Support_Products_Count__c FROM Knowledge__kav WHERE PublishStatus = 'Online' LIMIT 1];
        
        System.assert(KnowledgeArticleVersionHelper.kavsEventList.size() == 0, 'There should be no platform events in the list' );

        Test.startTest();
            Knowledge__kav articleVersion = new Knowledge__kav();
            articleVersion.Title = 'Title';
            articleVersion.Language = 'fr'; 
            articleVersion.Problem_Description__c = 'problem';
            articleVersion.Cause__c = 'cause';
            articleVersion.Resolution__c = 'resolution';
            articleVersion.UrlName = 'Test-Url';
            articleVersion.RecordTypeId = Schema.SObjectType.Knowledge__kav.getRecordTypeInfosByDeveloperName().get('Solution').getRecordTypeId();
            insert articleVersion;

            articleVersion.Cause__c = 'cause';
            update articleVersion;
        Test.stopTest();

        System.assert(KnowledgeArticleVersionHelper.kavsEventList.size() > 1, 'There should be platform event(s) in the list' );
    }
}