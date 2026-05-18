public class SBJobHelper {
    
    public static Boolean isJobRunning(String className) {
		List<AsyncApexJob> enqueuedJobs = [SELECT ID, STATUS, ApexClass.Name FROM AsyncApexJob where ApexClass.Name = 'SBEntitlementBatch' and JobType='BatchApex' 
                                    AND Status IN ('Processing','Preparing','Queued','Holding') ] ;  
        System.debug('SBJobHelper: isJobRunning: enqueuedJobs ' + enqueuedJobs);
        if (enqueuedJobs.size() > 0)
            return true;
        else
            return false;
    }

    public static Integer getActiveBatchCount(String className) {
		List<AsyncApexJob> enqueuedJobs = [SELECT ID, STATUS, ApexClass.Name FROM AsyncApexJob where ApexClass.Name = 'SBEntitlementBatch' and JobType='BatchApex' 
                                    AND Status IN ('Processing','Preparing','Queued') ] ;  
        System.debug('SBJobHelper: getActiveBatchCount: enqueuedJobs ' + enqueuedJobs.size());
        return enqueuedJobs.size();
    }
    
}