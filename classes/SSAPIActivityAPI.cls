@RestResource(urlMapping='/api/v1/jobUpdate')
global without sharing class SSAPIActivityAPI {
    
    global class RequestModel{
        global String updateType {set; get;}
        global SSAPIActivityModel apiActivityModel {set; get;}
    }
    
	@HttpPost
    global static void updateApiActivity() { 
        RestResponse res = RestContext.response;
        if (res == null)
            res = new RestResponse();
        RestRequest req = RestContext.request;
        res.statusCode = 200;
        String requestBody = RestContext.request.requestBody.toString();
        System.debug('SSAPIActivityAPI: updateActivity: RequestBody: '+requestBody);
        RequestModel request = (RequestModel)JSON.deserialize(requestBody, RequestModel.class);
        SS_API_Activity__c activity = [SELECT Id, Activity_Id__c , Job_Type__c, Request_Payload__c, Request_URL__c, Error_Message__c, 
                         Error_Stack_Trace__c, Response_Object_Ids__c, Response_Payload__c, Name, Status__c, X_Ref_Id__c 
                         FROM SS_API_Activity__c WHERE Activity_Id__c =: request.apiActivityModel.activityId LIMIT 1];
        System.debug('SSAPIActivityAPI: updateActivity: type: '+request.updateType);
        if(request.updateType == SSAPIActivityHelper.JOB_STATUS_INPROGRESS){
            SSAPIActivityHelper.updateSSJobStatusToInProgress(activity);
        }else if(request.updateType == SSAPIActivityHelper.JOB_STATUS_ERROR){
            SSAPIActivityHelper.updateSSJobWithError(activity, request.apiActivityModel.message, request.apiActivityModel.errorStackTrace);
        }else if(request.updateType == SSAPIActivityHelper.JOB_STATUS_SUCCESS){
            SSAPIActivityHelper.updateSSJobWithSuccessAndPayload(activity, request.apiActivityModel.responsePayload);
        }else if(request.updateType == SSAPIActivityHelper.JOB_OBJECTID_UPDATE){
            String[] dataObj = request.apiActivityModel.responseObjectIds.split(':');
            SSAPIActivityHelper.updateSSJobWithNewObjectId(activity, dataObj[0], dataObj[1]);
        }
        System.debug('SSAPIActivityAPI: updateActivity: activity: '+activity);
        res.responseBody = Blob.valueOf(JSON.serialize(request.apiActivityModel, true));
        res.addHeader('Content-Type', 'application/json');
    }
}