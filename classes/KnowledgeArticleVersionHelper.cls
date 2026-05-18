/**
 * Description: Helper class for Knowledge Article Versions (Knowledge__kav).
 *               
 *              
 */
public with sharing class KnowledgeArticleVersionHelper {

    private static List<String> KNOWLEDGE_ARTICLE_VERSION_FIELDS = new List<String> {
        'Id',
        'KnowledgeArticleId',
        'MasterVersionId',
        'Article_Topics_Count__c',
        'Article_Support_Products_Count__c',
        'VersionNumber',
        'IsMasterLanguage',
        'ArticleMasterLanguage',
        'PublishStatus',
        'Language'
    };

    private static List<String> ARTICLE_TOPIC_FIELDS = new List<String> {
        'Id',
        'Name',
        'Subtopic__c',
        'Topic__c',
        'RecordType.DeveloperName'
    };

    private static List<String> ARTICLE_SUPPORT_PRODUCT_FIELDS = new List<String> {
        'Id',
        'Name',
        'Support_Product__r.Name',
        'Support_Product_Version__r.Name'
    };

    private static String INTEGRATION_LOG_TYPE_PLATFORM_EVENT_KNOWLEDGE_STATE = 'Platform Event: Knowledge State';

    //Used by testing to confirm that events are being published
    @testVisible 
    private static List<Knowledge_Article_Version_State__e> kavsEventList = new List<Knowledge_Article_Version_State__e>();

    /**
    * @description: will handle the before insert call an pre-populate and fields
    * @params: List<Knowledge__kav> - vesions before insert  
    *  
    */
    public static void setValuesBeforeInsert(List<Knowledge__kav> newVersions) {
        for(Knowledge__kav version : newVersions) {
            version.Article_Status__c = 'In Progress';	//LDW SCP1-1065
        }
    }
    
    /**
    * @description: Clone child records for custom objects when a new draft is created.
    *              Knowledge articles can have Article Support Products and Article Topics and need  
    *              to be clone to new draft articles. Ignores language translation versions. Article
    * 			   Support Products & Article Topics should only exist at the Master Language level.
    * @params: List<Knowledge__kav> - new draft versions
    *  
    */
    public static void cloneChildRecordsFromPriorVersion(List<Knowledge__kav> newArticleVersions) {

        List<Knowledge__kav> kavsToAddTo = new List<Knowledge__kav>();
        Set<Id> specificVersionIds = new Set<Id>();
        Set<Id> knowledgeArticleIds = new Set<Id>();
        Set<String> languages = new Set<String>();

        try {

            // build supporting fields.  we need to get the prior versions (master language only) so we can get the records to clone
            for(Knowledge__kav newArticleVersion : newArticleVersions) {

                //Skip over brand new master articles, 1st draft
                if(newArticleVersion.IsMasterLanguage
                    && newArticleVersion.LastPublishedDate == null) {
                        continue;
                }

                kavsToAddTo.add(newArticleVersion);
                knowledgeArticleIds.add(newArticleVersion.KnowledgeArticleId);

                if (!newArticleVersion.IsMasterLanguage) {
                    specificVersionIds.add(newArticleVersion.MasterVersionId);
                    languages.add(newArticleVersion.Language);
                }
                
            }
            
            if (kavsToAddTo == null || kavsToAddTo.size() == 0)  return;
                
            // get prior version (master language only) for new draft
            List<Knowledge__kav> priorArticleVersions = getKnowledgeArticleVersionsByKnowledgeArticleIds(knowledgeArticleIds, specificVersionIds, languages);
            
            //For every draft of the master article
            Map<Id, Knowledge__kav> masterLanguageKasByKAId = new Map<Id, Knowledge__kav>();
            
            //For the first draft of a translation
            Map<Id, Knowledge__kav> kavsByKAVId = new Map<Id, Knowledge__kav>();
            
            //For the second draft+ of a translation
            Map<Id,Map<String, Knowledge__kav>> publishedPriorVersions = new Map<Id, Map<String, Knowledge__kav>>();
            for(Knowledge__kav kav : priorArticleVersions) {
                kavsByKAVId.put(kav.Id, kav);
                if(kav.IsMasterLanguage) {
                    masterLanguageKasByKAId.put(kav.KnowledgeArticleId, kav);
                }
                if(kav.PublishStatus == 'Online') {
                    if(!publishedPriorVersions.containsKey(kav.KnowledgeArticleId)) {
                        publishedPriorVersions.put(kav.KnowledgeArticleId, new Map<String, Knowledge__kav>());
                    }
                    publishedPriorVersions.get(kav.KnowledgeArticleId).put(kav.Language, kav);
                }
            }

            //Find which article to copy records from
            Map<Id,Knowledge__kav> newKavIdToPriorVersion = new Map<Id,Knowledge__kav>();
            for(Knowledge__kav newVersion : kavsToAddTo) {
                Knowledge__kav pVersion;

                if(newVersion.IsMasterLanguage) {
                    pVersion = masterLanguageKasByKAId.get(newVersion.KnowledgeArticleId);
                } else {
                    //Determine if a published version of the secondary language exists, otherwise use master version
                    if(publishedPriorVersions.containsKey(newVersion.KnowledgeArticleId) 
                        && (publishedPriorVersions.get(newVersion.KnowledgeArticleId)).containsKey(newVersion.Language)) {

                        pVersion = (publishedPriorVersions.get(newVersion.KnowledgeArticleId)).get(newVersion.Language);
                    } else {
                        pVersion = kavsByKAVId.get(newVersion.MasterVersionId);
                    }
                }
                newKavIdToPriorVersion.put(newVersion.Id, pVersion);
            }
            
            List<Article_Topic__c> articleTopicsForInsert = new List<Article_Topic__c>();
            List<Article_Support_Product__c> articleSupportProductsToInsert = new List<Article_Support_Product__c>();
            Map<Id, Article_Support_Product__c> oldAspIdToNewAsp = new Map<Id, Article_Support_Product__c>();

            // loop the Article topics and Article support products to get new records to insert
            for(Id newVersionId : newKavIdToPriorVersion.keySet()) {
                Knowledge__kav priorVersion = newKavIdToPriorVersion.get(newVersionId);
                for(Article_Topic__c topic : priorVersion?.Knowledge_Topics__r) {
                    Article_Topic__c newTopic = topic.clone();
                    newTopic.Article__c = newVersionId;
                    articleTopicsForInsert.add(newTopic);
                }
                for(Article_Support_Product__c articleSupportProduct : priorVersion?.Support_Product_Articles__r){
                    Article_Support_Product__c newArticleSupportProduct = articleSupportProduct.clone();
                    newArticleSupportProduct.Article__c = newVersionId;
                    articleSupportProductsToInsert.add(newArticleSupportProduct);
                    oldAspIdToNewAsp.put(articleSupportProduct.Id, newArticleSupportProduct);
                }
            }

            insert articleTopicsForInsert;
            insert articleSupportProductsToInsert;

            //Create map of the old asp Id to new AspId
            Map<Id, Id> oldAspIdToNewAspId = new Map<Id, Id>();
            for(Id oldAspId : oldAspIdToNewAsp.keySet()) {
                oldAspIdToNewAspId.put(oldAspId, oldAspIdToNewAsp.get(oldAspId).Id);
            }

            List<Article_Support_Product_Version__c> aspvsToClone = [
                SELECT Id, SCP_Article_Support_Product__c, SCP_Support_Product_Version2__c
                FROM Article_Support_Product_Version__c
                WHERE SCP_Article_Support_Product__c IN :oldAspIdToNewAsp.keySet()
            ];

            List<Article_Support_Product_Version__c> aspversionsToInsert = new List<Article_Support_Product_Version__c>();
            // loop the Article topics and Article support products to get new records to insert
            for(Article_Support_Product_Version__c aspv : aspvsToClone) {
                Article_Support_Product_Version__c aspvClone = aspv.clone();
                aspvClone.SCP_Article_Support_Product__c = oldAspIdToNewAspId.get(aspv.SCP_Article_Support_Product__c);
                aspversionsToInsert.add(aspvClone);
            }
            insert aspversionsToInsert;

        } catch (Exception ex) {
            SCP_Utilities.addErrorLog('KnowledgeArticleVersionHelper.cloneChildRecordsFromPriorVersion', 
                                            'High', 
                                            ex.getMessage(),
                                            ex.getStackTraceString());
        }
    }

    /**
    * @description: query for Knowledge__kav's for a Knowledge__ka (knoledge article)
    *          
    * @params: Set<Id> - knowledge article ids
    * @return: List<Knowledge__kav> - knowledge article versions
    *  
    */
    public static List<Knowledge__kav> getKnowledgeArticleVersionsByKnowledgeArticleIds(Set<Id> knowledgeArticleIds, Set<Id> knowledgeArticleVersionIds, Set<String> languages) {
        
        String query = getKnowledgeArticleVersionWithArticleTopicsAndArticleSupportProductsQuery();
        //For all draft versions of master language (From archived or Published)
        query += ' WHERE (KnowledgeArticleId IN :knowledgeArticleIds AND IsMasterLanguage = TRUE AND PublishStatus != \'Draft\')';
        //For all 1st versions of language translations
        query += ' OR (Id IN :knowledgeArticleVersionIds)';
        //For all 2nd or later versions of published language translations
        query += ' OR (KnowledgeArticleId IN :knowledgeArticleIds AND PublishStatus = \'Online\' AND Language IN :languages)';
        query += ' ORDER By KnowledgeArticleId';
        
        return System.Database.query(query);
    }

    /**
    * @description: get the query string for finding knowledge article ids
    *
    * @return: String - the query
    *  
    */
    public static String getKnowledgeArticleVersionWithArticleTopicsAndArticleSupportProductsQuery() {
        
        String articleTopicFields = String.join(ARTICLE_TOPIC_FIELDS,', ');
        String articleTopicsSubquery = ',(SELECT ' + articleTopicFields + ' FROM Knowledge_Topics__r)';

        String articleSupportProductFields = String.join(ARTICLE_SUPPORT_PRODUCT_FIELDS,', ');
        String articleSupportProductsSubquery = ',(SELECT ' + articleSupportProductFields + ' FROM Support_Product_Articles__r)';

        String knowledgeArticleVersionFields = String.join(KNOWLEDGE_ARTICLE_VERSION_FIELDS,', ');
        String fromObject = ' FROM Knowledge__kav';

        String query = 'SELECT ' + knowledgeArticleVersionFields;
        query += articleTopicsSubquery;
        query += articleSupportProductsSubquery;
        query += fromObject;
        return query; 
    }

    /**
    * @description: query for Knowledge__kav's by Id's
    *          
    * @params: Set<Id> - knowledge article version ids
    * @return: List<Knowledge__kav> - knowledge article versions
    *  
    */
    public static List<Knowledge__kav> getKnowledgeArticleVersionsByIds(Set<Id> versionIds) {

        String query = getKnowledgeArticleVersionWithArticleTopicsAndArticleSupportProductsQuery();
        query += ' WHERE Id IN :versionIds';
        
        return System.Database.query(query);
    }

    /**
    * @description: update the custom counter fields on the Knowledge Article Version.  We had to create custom fields
    *               as a roll up summay will sum all Article Topics and Support Products for all versions associated with 
    *               a knowledge article.  We need to the count to be scoped for a specific version.
    *
    * @return: List<Knowledge__kav> - updated knowledge article versions
    *  
    */
    public static List<Knowledge__kav> updateArticleTopicsAndArticleSupportProductsCount(Set<Id> articleVersionIds) {

        // get the article versions for the new topics
        List<Knowledge__kav> articleVersions = getKnowledgeArticleVersionsByIds(articleVersionIds);
        
        // the article versions query return a subquery article topics so set the count to the number of rows returned.
        for(Knowledge__kav version : articleVersions) {
            version.Article_Support_Products_Count__c = version.Support_Product_Articles__r.size();
            version.Article_Topics_Count__c = version.Knowledge_Topics__r.size();
        }

        update articleVersions;
        return articleVersions;
    }

    /**
     * @description: For each create, update, delete on a Knowledge Article Version, generate a new Platform event
     *
     * @return: null
     *  
     */
    public static void generateKnowledgeArticleVersionPlatformEvent(List<Knowledge__kav> kavs) {

        List<Knowledge_Article_Version_State__e> evsToPublish = new List<Knowledge_Article_Version_State__e>();
        for(Knowledge__kav kav : kavs) {
            Knowledge_Article_Version_State__e scpKS = new Knowledge_Article_Version_State__e();

            scpKS.SCP_KAV_Id__c = kav.Id;
            scpKS.SCP_KAV_Created_Date__c = kav.CreatedDate;
            scpKS.SCP_KAV_Modified_Date__c = kav.LastModifiedDate;
            scpKs.SCP_KAV_External_Article_Number__c = kav.SCP_External_Article_Number__c;

            if(Trigger.isInsert) {
                scpKS.SCP_KAV_Status__c = 'Created';
            }
            else if(Trigger.isDelete) {
                scpKS.SCP_KAV_Status__c = 'Deleted';
            }
            else {
                scpKS.SCP_KAV_Status__c = kav.PublishStatus;
            }
            kavsEventList.add(scpKs);
            evsToPublish.add(scpKs);
        }
   
        // Call method to publish events
        List<Database.SaveResult> results = EventBus.publish(evsToPublish);

        Map<String,Database.SaveResult> saveResultByKavId = new Map<String,Database.SaveResult>();
        for (Integer i = 0; i<evsToPublish.size(); i++) {
            saveResultByKavId.put((Id)evsToPublish.get(i).get('SCP_KAV_Id__c'), results.get(i));
        }

        List<Integration_Log__c> iLogs = new List<Integration_Log__c>();
        // Inspect publishing result for each event
        for (Id kavId : saveResultByKavId.keySet()) {
            Database.SaveResult sr = saveResultByKavId.get(kavId);
            if (!sr.isSuccess()) {
                for(Database.Error err : sr.getErrors()) {
                    Integration_Log__c ilog = IntegrationLogService.createIntegrationLogRecord(
                        kavId, 
                        null, 
                        'Error Publishing KB Event - ' + err.getMessage(),
                        '',
                        '',
                        INTEGRATION_LOG_TYPE_PLATFORM_EVENT_KNOWLEDGE_STATE, 
                        'SFDC', 
                        false,
                        ' StatusCode: ' + err.getStatusCode());

                    iLogs.add(iLog);
                }
            }       
        }
                                                            
        if(!ilogs.isEmpty()) {
            insert iLogs;
        }
    }
}