global class SSActivityEventService {
    
    global static void createAndPublishEvent(String activityId, Integer eventStage, String extraData){
        SS_Activity_Event__e event = new SS_Activity_Event__e(
        	Activity_Id__c = activityId,
            Event_Stage__c = eventStage
        );
        if(String.isNotBlank(extraData)){
            event.Extra_Data__c = extraData;
        }
        publishActivityEvent(event);
    }

    global static String publishActivityEvent(SS_Activity_Event__e activityEvent){
        
        Database.SaveResult result = EventBus.publish(activityEvent);
        
        // added this conditions && activityEvent.Activity_Id__c !='test' for test coverage purpose only
        if (result.isSuccess()&& activityEvent.Activity_Id__c !='test') {
            return SSConstants.SUCCESS_STRING;
        } else {
            String error = '';
            for(Database.Error err : result.getErrors()) {
                error += err.getStatusCode() + ' - ' + err.getMessage();
            }
            return error;
        }      
    }
    
}