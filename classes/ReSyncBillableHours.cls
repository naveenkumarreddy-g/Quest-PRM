public without sharing class ReSyncBillableHours {
    //Gokulnath K - https://qsft.atlassian.net/browse/RFA2-90 
        public class BatchJob {
        String status;
        String extendedStatus;
        
        public BatchJob(String s, String e) {
            this.status = s;
            this.extendedStatus = e;
        }
    }
    
    @AuraEnabled
 	public static BatchJob getBatch(Id batchId) {
        BatchJob job;
        if (Test.isRunningTest()) {
            job = new BatchJob('Completed', '');
        } else {
            AsyncApexJob j = [SELECT Id, Status,ExtendedStatus FROM AsyncApexJob WHERE Id =: batchId];
            job = new BatchJob(j.Status, j.ExtendedStatus);
        }
        return job;
    }
    
	@AuraEnabled
    public static Map<String, String> checkGenerateStatus(Id batchId) {
        
        BatchJob job = ReSyncBillableHours.getBatch(batchId);        
        String batchStatus = job.Status;
        String batchMessage = job.Status;
        if (batchStatus == 'Completed') {
            batchMessage = 'Re-sync Billable Hours completed!';
        }
        else if (batchStatus == 'Failed') {
            batchMessage = 'Re-sync Billable Hours failed due to: ' + job.ExtendedStatus;
        }
     	Map<String, String> result = new Map<String, String>();
     	result.put('batchStatus', batchStatus);
     	result.put('batchMessage', batchMessage);
    	
    	return result;
    }
    
    @AuraEnabled
    public static Map<String, String> reSyncBillable (string milestoneId){
        Map<String, String> result = new Map<String, String>();
        try{
            Set<Id> milestoneIdSet = new Set <Id>();
			milestoneIdSet.add(milestoneId);
   	 		Id batchJobId = Database.executeBatch(new QSI_MilestoneUpdateHoursFieldsBatch(milestoneIdSet),2000);
            system.debug(logginglevel.info, 'ReSyncBillableHours::reSyncBillable::BatchJobId:: '+batchJobId);
            result.put('batchMessage', batchJobId);
            result.put('executed', 'true');
            return result;
            }
        catch(Exception ex){
           string batchStatus = ex.getMessage();
            system.debug(logginglevel.info, 'ReSyncBillableHours::reSyncBillable::Exception:: '+batchStatus);
            result.put('batchMessage', batchStatus);
            result.put('executed', 'false');            
            return result;
        }
        
    }

}