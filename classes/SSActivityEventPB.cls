global class SSActivityEventPB {
	@InvocableMethod
    public static void method(ActivityEventRequest[] requests)
    {
        for(ActivityEventRequest eventReq: requests){
            if(String.isNotBlank(eventReq.activityId)){
                SS_API_Activity__c activity = [SELECT Id, Activity_Id__c , Last_Activity_Event__c, Last_run_date__c   
                             FROM SS_API_Activity__c WHERE Activity_Id__c =: eventReq.activityId LIMIT 1];
                activity.Last_Activity_Event__c = JSON.serialize(eventReq, true);
                activity.Last_run_date__c = DateTime.now();
                update activity;
            }
            System.enqueueJob(new SSActivityEventPBQueue(eventReq));
        }
    }
    
    global class ActivityEventRequest {
        @InvocableVariable(required=true)
        global String activityId;
        
        @InvocableVariable(required=true)
        global Integer stage;
        
        @InvocableVariable(required=false)
        global String extraData;
        
    }
}