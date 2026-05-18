/**
 *  @description Trigger handler class for ContentDocument object
 */
public with sharing class SCP_ContentDocumentTriggerHandler {
    
    /**
    *  @description after update method for trigger
    * 
    *  @params List<ContentDocument> Trigger.new
    *  @params Map<Id, ContentDocument> Trigger.newMap
    */
    public static void handleAfterUpdate(List<ContentDocument> newContentDocuments, Map<Id, ContentDocument> newMap) {

    }

    /**
     *  @description before delete method for trigger
     * 
     *  @params List<ContentDocument> Trigger.old
     */
    public static void handleBeforeDelete(List<ContentDocument> oldContentDocuments) {
        SCP_ContentDocumentHelper.preventContentDocumentDeletion(oldContentDocuments);
    }
}