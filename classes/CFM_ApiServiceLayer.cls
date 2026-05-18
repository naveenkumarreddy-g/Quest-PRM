/**
 * @description: Built for the service cloud project, this class
 *               will retrieve an Iframe Url from CFM api.  
 *               Currently only supports attachments for the following SObjects:
 *               Case
 *               Knowledge Article Versions
 *               
 *               Can be exteneded for other objects also (Quotes and Orders).
 *               https://wiki.labs.quest.com/display/ISI/CFM+-+Integration
**/

public with sharing class CFM_ApiServiceLayer {

    /**
    * @description: retrieves an iframe url from cfm api.  Can be called from 
    *               a lightning component.  Only needs to pass in 
    *               a valid Sobject type.  
    *               Case and Knowledge Article Versions are the only supported 
    *               Objects
    * @params - recordId (Sobject Record id)
    * @return - HttpResponse of callout
    *    
    **/

    @AuraEnabled(cacheable=true)
    public static String getIframeUrl(String recordId, String action) {

        CFM_ApiDomain cfmApi = new CFM_ApiDomain();
        // Case string as and Id, this will ensure it is a valid id
        Id objectId = Id.valueOf(recordId);

        // Get the SObjectType from the Id so we can figure out what function to call
        Schema.SObjectType objectType = objectId.getSobjectType();

        if(SCP_Utilities.isCaseId(objectId)) {
            return  cfmApi.getCaseUrl(objectId);
        }
        if(SCP_Utilities.isKnowledgeArticleVersionId(objectId)) {
            if(action == 'Attachments') {
                return cfmApi.getKnowledgeVersionUrl(objectId);
            }
            else {
                return cfmApi.getKnowledgeArticleManageImagesUrl(objectId);
            }
        }
        else {
            // Valid Id for an Unsupported SObject was passed in
            throw new CFM_ApiDomain.ApiException('CFM_ApiServiceLayer.getIframeUrl - Unsupported Object Type.');
        }
    }

    /**
    * @description: uploads a content document to cfm via api.  Will 
    *               use the parentid to determine what salesforce record 
    *               cfm will associate it to.
    *               Only supports parent objects:
    *               Case
    *               KnowledgeArticleVersion
    *
    * @params - ContentVersion 
    *    
    **/
    public static void uploadFile(ContentVersion version, Id parentId) {

        CFM_ApiDomain cfmApi = new CFM_ApiDomain();
        //since this is the integration user, we will give them ability to add files to Cloud Attachemnts
        String level = 'Contributor';
        cfmApi.uploadFile(version, parentId);
    }
}