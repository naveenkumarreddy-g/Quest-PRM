public class SBJobLogHelper {
    
    public static String JOB_TYPE_RENEWAL_NOTIFICATION = 'RENEWAL_NOTIFICATION';
    public static String JOB_TYPE_AUTO_RENEWAL = 'AUTO RENEWAL';
    
    public static void insertSBJobLog(String stackTrace, String jobType){
        SB_Job_Log__c jobLog = new SB_Job_Log__c(
            Completion_Date__c = DateTime.now(),
            Stack_Trace__c = stackTrace,
            Job_Type__c = jobType
        );
        insert jobLog;
    }
    
    public static DateTime getLastJobRunDate(String jobType){
        try{
            List<SB_Job_Log__c> lastJob = [SELECT Id, Completion_Date__c FROM SB_Job_Log__c WHERE Job_Type__c = :jobType ORDER BY Completion_Date__c DESC LIMIT 1];
            return lastJob.get(0).Completion_Date__c;
        }catch(Exception e){}
        return null;
    }
}