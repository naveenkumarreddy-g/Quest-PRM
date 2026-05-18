global class AutoPurgeGenericBatchable  implements Database.Batchable<sObject>, Database.Stateful {
	global final String Query;
    global string objectName='';
    global AutoPurgeGenericBatchable(string objName,decimal numofDays){
        objectName=objName;
        Query = 'select Id FROM '+objName+' WHERE createddate < LAST_N_DAYS:'+numofDays.intValue();
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC){
			system.debug('QSFT:AutoPurgeGenericBatchable:Query to be Executed:: '+ Query);
      		return Database.getQueryLocator(Query);        
   }
    
    global void execute(Database.BatchableContext BC, List<sObject> scope){
        try{
            if(scope != null && !scope.isEmpty()){
                system.debug('QSFT:AutoPurgeGenericBatchable:# of records to be deleted in this Batch is : '+ scope.size());
                delete scope;  
            }
        }catch (Exception e){
           system.debug('QSFT:AutoPurgeGenericBatchable:DMLException: '+ e);
        }
    }

    global void finish(Database.BatchableContext BC){
        AsyncApexJob a = [SELECT Id, Status, NumberOfErrors, JobItemsProcessed,TotalJobItems, CreatedBy.Email FROM AsyncApexJob WHERE Id =:BC.getJobId()];
        system.debug('QSFT:AutoPurgeGenericBatchable:Completed for the Object : '+ objectName);
        system.debug('QSFT:AutoPurgeGenericBatchable:Completed at: '+ System.now());
        system.debug('QSFT:AutoPurgeGenericBatchable:Status: '+ 'The batch Apex job processed ' + a.TotalJobItems +' batches with '+ a.NumberOfErrors + ' failures.');
    }
}