/* 
####################################
Developer Name : Quest
Description: Batch class to process quote documents that are ready for processing
Test Class Name: CloudAttachmentServiceBatch_Test
Referenced in :   
Reviewed By:
####################################
*/
global class CloudAttachmentServiceBatch implements Database.Batchable<sObject>, Database.Stateful,Database.AllowsCallouts, schedulable{
    
    global Database.QueryLocator start(Database.BatchableContext BC)
    {
        String query = 'SELECT Id,Name,SBQQ__Quote__c, SBQQ__SignatureStatus__c,SBQQ__Quote__r.Name,SBQQ__Quote__r.Siebel_Row_Id__c, SBQQ__Quote__r.Doc_Cloud_Upload_Status__c FROM SBQQ__QuoteDocument__c WHERE SBQQ__SignatureStatus__c =\'Signed\' And SBQQ__Quote__r.Doc_Cloud_Upload_Status__c=false AND SBQQ__Quote__r.Siebel_Row_Id__c != null ';
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<SBQQ__QuoteDocument__c> scope){
        Set<Id> sDocIDs = new SeT<Id>();
        for(SBQQ__QuoteDocument__c myDoc : scope){
            sDocIDs.add(myDoc.ID);
        }
        CloudAttachmentService.processCloudAttachment(sDocIDs);
    }
    global void execute(SchedulableContext sc) {
        
        CloudAttachmentServiceBatch b = new CloudAttachmentServiceBatch(); 
        database.executebatch(b);
    }
    global void finish(Database.BatchableContext BC)
    {

    }

}