global class SSAPIActivityModel extends SSBaseModel{
    global String activityId {set; get;}
    global String activityURL {set; get;}
    global Integer maxProcessingTime {set; get;}
    global String xRefId {set; get;}
    global String activityType {set; get;}
    global String activityStatus {set; get;}
    global String errorStackTrace {set; get;}
    global String requestPayload {set; get;}
    global String requestURL {set; get;}
    global String responseObjectIds {set; get;}
    global String responsePayload {set; get;}
    
    global SSAPIActivityModel(){
        
    }
    
    global SSAPIActivityModel(SS_API_Activity__c job, String xRefId, Boolean status){
        this.activityId = job.Activity_Id__c;
        this.activityURL = SSUtil.getActivityAPI(job.Activity_Id__c);
        this.activityType = job.Job_Type__c;
        this.activityStatus = job.Status__c;
        this.xRefId = xRefId; 
        this.status = status;
    }
    
    global SSAPIActivityModel(String activityId, String jobType, String jobStatus, String xRefId, Boolean status){
        this.activityId = activityId;
        this.activityType = jobType;
        this.activityStatus = jobStatus;
        this.xRefId = xRefId; 
        this.status = status;
    }
}