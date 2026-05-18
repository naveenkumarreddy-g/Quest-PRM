@RestResource(urlMapping='/api/v1/activity/*')
global without sharing class SSGetApiActivityAPI {
	
    @HttpGet
    global static void getActivityDetails() {
        RestResponse res = RestContext.response;
        if (res == null)
            res = new RestResponse();
       	RestRequest req = RestContext.request;
        List<String> queryStrings = req.requestURI.split('activity/');
        String activityId = '';
        if(queryStrings.size() > 0){
            activityId = queryStrings.get(1);
        }
        SS_API_Activity__c activity = [SELECT Id, Activity_Id__c , Job_Type__c, Request_Payload__c, Request_URL__c, Error_Message__c, 
                         Error_Stack_Trace__c, Response_Object_Ids__c, Response_Payload__c, Name, Status__c, X_Ref_Id__c, Next_scheduled_run__c  
                         FROM SS_API_Activity__c WHERE Activity_Id__c =: activityId LIMIT 1];
        String responseString = '{"activityId":"'+activity.Activity_Id__c+'", "status": "'+activity.Status__c+'"';
        if(String.isNotBlank(activity.Error_Message__c) && 
          activity.Status__c != SSAPIActivityHelper.JOB_STATUS_SUCCESS){
            responseString += ',"error": "'+activity.Error_Message__c.replace('\"', '\\"')+'"';
        }
        if(activity.Next_scheduled_run__c != null && 
          activity.Status__c == SSAPIActivityHelper.JOB_STATUS_RESCHEDULED){
            responseString += ',"nextScheduledRun": "'+activity.Next_scheduled_run__c.formatGMT('yyyy-MM-dd\'T\'HH:mm:ss.SSS\'Z\'')+'"';
        }
        if(String.isNotBlank(activity.Job_Type__c)){
            responseString += ',"activityType": "'+activity.Job_Type__c+'"';
        }
        if(String.isNotBlank(activity.X_Ref_Id__c)){
            responseString += ',"xRefId": "'+activity.X_Ref_Id__c+'"';
        }
        String objectCreated = getJsonObjectForResponseObjects(activity.Response_Object_Ids__c);
        if(String.isNotBlank(objectCreated)){
            responseString += ',"objectsCreated": '+getJsonObjectForResponseObjects(activity.Response_Object_Ids__c);
        }
        if(String.isNotBlank(activity.Response_Payload__c)){
            String finalResponse = activity.Response_Payload__c;
            if(activity.Job_Type__c == 'TRIAL' || activity.Job_Type__c == 'TRIAL_AMEND_EXTEND'){
                try{
                    SSSubscriptionServiceModels.ResponseModel resp = (SSSubscriptionServiceModels.ResponseModel)
                        JSON.deserialize(finalResponse, SSSubscriptionServiceModels.ResponseModel.class);
                    Set<String> entIds = new Set<String>();
                    String evalReqId = '';
                    if(resp.entitlements != null && resp.entitlements.size() > 0){
                        for(PRVEntitlementModel.SSEntitlement ent: resp.entitlements){
                            if(String.isNotBlank(ent.entitlementId)){
                                entIds.add(ent.entitlementId);
                            }
                            if(String.isNotBlank(ent.evalRequestId)){
                                evalReqId = ent.evalRequestId;
                            }
                        }
                    }
                    String dbQuery = PRVEntitlementHelper.getEntSearchQueryForEntitlementIds(entIds);
                    List<Entitlement> entitlementList = Database.query(dbQuery);
                    resp.entitlements = new List<PRVEntitlementModel.SSEntitlement>();
                    for(Entitlement ent: entitlementList){
                        resp.entitlements.add(PRVEntitlementHelper.getEntitlementModel(ent));
                    }
                    if(String.isNotBlank(evalReqId)){
                        try{
                            String evalReqQuery = 'SELECT '+SSCCObjectsHelper.getAllColumnsOnObject('Eval_Request__c')+' FROM Eval_Request__c WHERE Id =: evalReqId';
                           	List<Eval_Request__c> evals = Database.query(evalReqQuery);
                            if(evals.size() > 0){
                                resp.evalRequest = new SSEvalRequestModel(evals.get(0));
                            }
                        }catch(Exception e){}
                    }
                    finalResponse = JSON.serialize(resp);
                }catch(Exception e){}                
            }
            responseString += ',"data": '+finalResponse;
        }
        responseString += '}';
        res.responseBody = Blob.valueOf(responseString);
        res.statusCode = 200;
        res.addHeader('Content-Type', 'application/json');
    }
    
    global static String getJsonObjectForResponseObjects(String respObjectIds){
        Map<String, String> dataFinal = new Map<String, String>();
        if(String.isNotBlank(respObjectIds)){
            List<String> data = respObjectIds.split(';');
            for(String dt: data){
                List<String> dataLocal = dt.split(':');
                if(dataLocal.size() > 1){
                    String dispName = SSAPIActivityHelper.objNameToDisplayName.get(dataLocal.get(0));
                    if(String.isBlank(dispName)){
                        dispName = dataLocal.get(0);
                    }
                    dataFinal.put(dispName, dataLocal.get(1));
                }
            }
        }
        if(dataFinal.keySet().size() > 0){
            return JSON.serialize(dataFinal, true);
        }
        return '';
    }
}