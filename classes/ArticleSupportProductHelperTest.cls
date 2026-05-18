@isTest
public with sharing class ArticleSupportProductHelperTest {

    @TestSetup
    static void makeData(){

        // Initialize Custom Settings
        Map<String,Trigger_Switch__c> triggerSwitchMap = new Map<String,Trigger_Switch__c>();
        triggerSwitchMap.put('ArticleSupportProduct',new Trigger_Switch__c(Name='ArticleSupportProduct',Trigger_Function__c=true));
        triggerSwitchMap = SCP_TestDataFactory.createTriggerSwitches(triggerSwitchMap);
        
        String articleTitle = 'ArticleSupportProductHelperTest';
        // create and insert solution knowledge articles.  this will also add all the related data
        List<Knowledge__kav> articles = SCP_TestDataFactory.getDraftSolutionKnowledgeArticles(articleTitle,1,true);
        
    }
    @isTest
    static void updateKnowledgeArticleVersionArticleSupportProductsCountAdd_Pass() {

        String articleRecordTypeName = 'Solution';
        Knowledge__kav version = [SELECT Id, Article_Topics_Count__c,Article_Support_Products_Count__c FROM Knowledge__kav 
        WHERE PublishStatus = 'Draft' AND RecordType.DeveloperName = :articleRecordTypeName LIMIT 1];
        
        Support_Product_Version__c spVersion = [SELECT Id,Support_Product__c FROM Support_Product_Version__c LIMIT 1];

        Article_Support_Product__c articleSupportProduct = SCP_TestDataFactory.getArticleSupportProduct(version.Id,spVersion,false);
        Test.startTest();
            insert articleSupportProduct;
        Test.stopTest();

        Knowledge__kav updatedVersion = [SELECT Id, Article_Topics_Count__c,Article_Support_Products_Count__c FROM Knowledge__kav WHERE Id = :version.Id];
        system.assertEquals(version.Article_Support_Products_Count__c+1, updatedVersion.Article_Support_Products_Count__c, 'article support products count incremented');
    }

    @isTest
    static void updateKnowledgeArticleVersionArticleSupportProductsCountDelete_Pass() {

        String articleRecordTypeName = 'Solution';
        Knowledge__kav version = [SELECT Id, Article_Topics_Count__c,Article_Support_Products_Count__c FROM Knowledge__kav 
        WHERE PublishStatus = 'Draft' AND RecordType.DeveloperName = :articleRecordTypeName LIMIT 1];
        
        Article_Support_Product__c articleSupportProduct = [SELECT Id FROM Article_Support_Product__c WHERE Article__c = :version.Id LIMIT 1];
        Test.startTest();
            delete articleSupportProduct;
        Test.stopTest();

        Knowledge__kav updatedVersion = [SELECT Id, Article_Topics_Count__c,Article_Support_Products_Count__c FROM Knowledge__kav WHERE Id = :version.Id];
        system.assertEquals(version.Article_Support_Products_Count__c-1, updatedVersion.Article_Support_Products_Count__c, 'delete removed the article support product');
    }

    @isTest
    static void setKavEar_ASP_Create_Test() {
        String articleRecordTypeName = 'Solution';
        Knowledge__kav kav = [
            SELECT Id, SCP_EAR_Support_Product_Details__c 
            FROM Knowledge__kav 
            WHERE PublishStatus = 'Draft' 
                AND RecordType.DeveloperName = :articleRecordTypeName 
            LIMIT 1];

        kav.SCP_EAR_Support_Product_Details__c = '';
        update kav;

        Support_Product_Version__c spVersion = [SELECT Id, Name, Support_Product__c, Support_product__r.Name FROM Support_Product_Version__c LIMIT 1];

        String kavEar = spVersion.Support_Product__r.Name + ' ' + spVersion.Name;

        System.assert(kav.SCP_EAR_Support_Product_Details__c.contains(kavEar) == false, 'The KAV EAR should not include this spversion/product combo');

        Article_Support_Product__c articleSupportProduct = SCP_TestDataFactory.getArticleSupportProduct(kav.Id,spVersion,false);
        Test.startTest();
            insert articleSupportProduct;
        Test.stopTest();

        Knowledge__kav updatedKav = [SELECT Id, SCP_EAR_Support_Product_Details__c FROM Knowledge__kav WHERE Id = :kav.Id];
        System.assert(updatedKav.SCP_EAR_Support_Product_Details__c.contains(kavEar) == true, 'The KAV EAR should include this spversion/product combo');
    }

    @isTest
    static void setKavEar_ASP_Delete_Test() {
        String articleRecordTypeName = 'Solution';
        Knowledge__kav kav = [
            SELECT Id, SCP_EAR_Support_Product_Details__c 
            FROM Knowledge__kav 
            WHERE PublishStatus = 'Draft' 
                AND RecordType.DeveloperName = :articleRecordTypeName 
            LIMIT 1];
        
        Article_Support_Product__c articleSupportProduct = [SELECT Id, Support_Product__c, Support_Product__r.Name FROM Article_Support_Product__c WHERE Article__c = :kav.Id LIMIT 1];

        System.assert(kav.SCP_EAR_Support_Product_Details__c.contains(articleSupportProduct.Support_Product__r.Name) == true, 'The KAV EAR should include this product');

        Test.startTest();
            delete articleSupportProduct;
        Test.stopTest();

        Knowledge__kav updatedKav = [SELECT Id, SCP_EAR_Support_Product_Details__c FROM Knowledge__kav WHERE Id = :kav.Id];
        System.assert(updatedKav.SCP_EAR_Support_Product_Details__c.contains(articleSupportProduct.Support_Product__r.Name) == false, 'The KAV EAR should not include this product');
    }

    @isTest
    static void setKavEar_ASPV_Delete_Test() {

        String articleRecordTypeName = 'Solution';
        Knowledge__kav kav = [
            SELECT Id, SCP_EAR_Support_Product_Details__c 
            FROM Knowledge__kav 
            WHERE PublishStatus = 'Draft' 
                AND RecordType.DeveloperName = :articleRecordTypeName 
            LIMIT 1];
        
            Article_Support_Product_Version__c aspv = [
            SELECT Id, SCP_Support_Product_Version2__r.Name, SCP_Article_Support_Product__r.Support_Product__r.Name 
            FROM Article_Support_Product_Version__c
            WHERE SCP_Article_Support_Product__r.Article__c = :kav.Id 
            LIMIT 1];

        
        String kavEar = aspv.SCP_Article_Support_Product__r.Support_Product__r.Name + ' ' + aspv.SCP_Support_Product_Version2__r.Name;

        System.assert(kav.SCP_EAR_Support_Product_Details__c.contains(kavEar) == true, 'The KAV EAR should include this product + version');

        Test.startTest();
            delete aspv;
        Test.stopTest();

        Knowledge__kav updatedKav = [SELECT Id, SCP_EAR_Support_Product_Details__c FROM Knowledge__kav WHERE Id = :kav.Id];
        System.assert(updatedKav.SCP_EAR_Support_Product_Details__c.contains(kavEar) == false, 'The KAV EAR should not include this product + version');

    }
}