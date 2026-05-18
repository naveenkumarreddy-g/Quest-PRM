global class DeleteSupportCaseAttachmentsBatch implements Database.Batchable<sObject>, Database.Stateful {
    global final String Query;
    global final set<id> idSet;
    global boolean fakeDeleteError = false;
    global boolean fakeException = false;
    
    global DeleteSupportCaseAttachmentsBatch(decimal numofDays){
        Query = 'select id, linkedentityid, contentdocumentid ' +
				'from contentdocumentlink ' +
            	'where contentdocument.contentassetid = null and LinkedEntityId in ' +
            		'(select id from emailmessage where hasAttachment = true ' +
            		' and parent.recordtype.developername in (\'SCP_Technical_Support\', \'SCP_Support_Admin\', \'SCP_Licensing\') ' +
            		' and parent.closeddate <= N_DAYS_AGO:' + numOfDays + 
            		' and parent.closeddate > N_DAYS_AGO:' + (numOfDays+10) + ')';
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC){
        system.debug('QSFT:DeleteSupportCaseAttachmentsBatch:Query to be Executed:: '+ Query);
        return Database.getQueryLocator(Query);
    }
    
    global void execute(Database.BatchableContext BC, List<sObject> scope){
        List<errorlog__c> errors = new list<errorlog__c>();     
        
        try{
            if(scope != null && !scope.isEmpty()){
                system.debug('QSFT:DeleteSupportCaseAttachmentsBatch:# of documents to be analyze in this Batch is : '+ scope.size());
                
                set<id> docIdSet = new set<id>();
                for (ContentDocumentLink c : (List<ContentDocumentLink>)scope)
                {
                    docIdSet.add(c.contentDocumentId);
                }
                
                List<ContentDocument> toDel = [select id, parentid from ContentDocument where id in :docIdSet];
                if (toDel != null && toDel.size() > 0)
                {
                    Database.DeleteResult[] ret = Database.delete(toDel, false);
                    
                    // Iterate through each returned result
                    for (integer i=0; i< ret.size(); i++)
                    {
                        if (!ret[i].isSuccess() || (test.isrunningTest() && fakeDeleteError))
                        {
                            Database.error er = (ret[i].geterrors() == null || ret[i].getErrors().size() == 0) ? null : ret[i].getErrors()[0];
                            string errorMsg = (er == null) ? '' : er.getMessage();
                            
                            if (test.isrunningTest() && fakeDeleteError) errorMsg = 'dummy msg';
                            
                            system.debug('*** ldw insertSplits insert product split error ' + errorMsg);
                            string sMsg = 'ContentDocument (parentId ' + toDel[i].parentId + '): ' + errorMsg;
                            
                            errorLog__c log = new errorLog__c(Description__c = sMsg, Source__c = 'DeleteSupportCaseAttachmentsBatch:Delete',
                                                              Severity__c = 'High', Source_Record_Id__c = toDel[i].Id);
                            errors.add(log);                  
                        }
                    } 
                    
                    if (test.isRunningTest()) errors.add(new errorlog__c(description__c = 'this is a test'));
                    if (test.isRunningTest() && fakeException)
                        throw new SBException('test exception');
                }
            }
        }catch (Exception e){
            system.debug('QSFT:DeleteSupportCaseAttachmentsBatch:DMLException: '+ e);
            
            string sMsg = 'ContentDocument general error: ' + e.getMessage();
            
            errorLog__c log = new errorLog__c(Description__c = sMsg, Source__c = 'DeleteSupportCaseAttachmentsBatch:Exception',
                                              Severity__c = 'High');
            errors.add(log); 
        } finally {
            if (errors != null && errors.size() > 0)
            {
                insert errors;
            }
        }
    }
    
    global void finish(Database.BatchableContext BC){
        AsyncApexJob a = [SELECT Id, Status, NumberOfErrors, JobItemsProcessed,TotalJobItems, CreatedBy.Email FROM AsyncApexJob WHERE Id =:BC.getJobId()];
        system.debug('QSFT:DeleteSupportCaseAttachmentsBatch:Completed at: '+ System.now());
        system.debug('QSFT:DeleteSupportCaseAttachmentsBatch:Status: '+ 'The batch Apex job processed ' + a.TotalJobItems +' batches with '+ a.NumberOfErrors + ' failures.');
    }
}