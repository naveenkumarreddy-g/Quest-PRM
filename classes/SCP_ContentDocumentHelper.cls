public with sharing class SCP_ContentDocumentHelper {

    public static void preventContentDocumentDeletion(List<ContentDocument> contentDocuments) {

        Set<Id> cdIds = new Set<Id>();
        for(ContentDocument cd : contentDocuments) {
            cdIds.add(cd.Id);
        }

        //Putting in contentdocuments directly in query is resulting in an implementation error, so had to create a set first
        List<ContentDocumentLink> cdls = [
            SELECT Id, ContentDocumentId, LinkedEntityId
            FROM ContentDocumentLink
            WHERE ContentDocumentId IN :cdIds
        ];
        
        Set<Id> linkedEntityIds = new Set<Id>();
        for(ContentDocumentLink cdl : cdls) {
            linkedEntityIds.add(cdl.LinkedEntityId);
        }

        //Retrieve all ContentDocuments that are related to a case RecordType
        //Need to query by LinkedEntityId so we can query the related recordtype
        List<ContentDocumentLink> contentDocumentLinksRelatedToSCPCases = [
            SELECT Id, ContentDocumentId
            FROM ContentDocumentLink 
            WHERE Id IN :cdls
                AND ContentDocumentId IN :contentDocuments
                AND ContentDocument.FileType = 'SNOTE'
                AND LinkedEntityId IN :linkedEntityIds
                AND LinkedEntity.RecordType.DeveloperName IN :SCP_Utilities.SCP_CASE_RECORD_TYPES];
        
        cdIds.clear();
        for(ContentDocumentLink cdl : contentDocumentLinksRelatedToSCPCases) {
            cdIds.add(cdl.ContentDocumentId);
        }

        //If ContentDocuments are related to a SCP case, add error and prevent deletion
        if(!cdIds.isEmpty()) {
            for(ContentDocument cdl : contentDocuments) {
                if(cdIds.contains(cdl.Id)) {
                    cdl.addError(SCP_Utilities.ERROR_EMAIL_TASK_DELETION);
                }
            }
        }
    }

}