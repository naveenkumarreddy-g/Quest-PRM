global class SSActivityEventSchedulable implements Schedulable{
    
    String activityId {set; get;}
    
    global SSActivityEventSchedulable(String activityId){
        this.activityId = activityId;
    }
    
	global void execute(SchedulableContext ctx) {
        SS_API_Activity__c actJob = [SELECT Id, Number_of_retries__c, Last_run_date__c, Last_Activity_Event__c FROM 
                                    SS_API_Activity__c WHERE Activity_Id__c =: activityId LIMIT 1];
        
        SSActivityEventPB.ActivityEventRequest eventReq = 
            (SSActivityEventPB.ActivityEventRequest)JSON.deserialize(actJob.Last_Activity_Event__c, SSActivityEventPB.ActivityEventRequest.class);
        
        actJob.Last_run_date__c = DateTime.now();
        Decimal noOfRetries = 1;
        if(actJob.Number_of_retries__c != null){
            noOfRetries = Integer.valueOf(actJob.Number_of_retries__c);
        }
        actJob.Number_of_retries__c = noOfRetries+1;
        update actJob;
        System.enqueueJob(new SSActivityEventPBQueue(eventReq));
    }
}