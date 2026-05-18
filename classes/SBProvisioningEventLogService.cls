@RestResource(urlMapping='/api/v1/provisioningEventLog')
global without sharing class SBProvisioningEventLogService {
    
    global class SBProvisioningEventLogServiceModel{
        global String activityId {set; get;}
        global String eventType {set; get;}
        global String payload {set; get;}
        global String provisioningRequestId {set; get;}
        global String xRefId {set; get;}
        global String orderId {set; get;}
        global String evalReqId {set; get;}
    }
    
	@HttpPost
    global static void insertEventLog() {
        RestResponse restResponse = RestContext.response;
        SSAPIActivityModel response = new SSAPIActivityModel();
        RestRequest req = RestContext.request;
        try {
            String requestBody = RestContext.request.requestBody.toString();
            System.debug('SBProvisioningEventLogService: insertEventLog: requestBody ....... ' + requestBody);
            SBProvisioningEventLogServiceModel request = (SBProvisioningEventLogServiceModel) JSON.deserialize(requestBody, SBProvisioningEventLogServiceModel.class);
            System.debug('SBProvisioningEventLogService: insertEventLog: requestBody ' + request);
            SB_Provisioning_Event_Log__c log = new SB_Provisioning_Event_Log__c(
                Event_Type__c = request.eventType,
                Payload__c = request.payload
            );
            if(String.isNotBlank(request.activityId)){
                log.Activity_Id__c = request.activityId;
            }
            if(String.isNotBlank(request.xRefId)){
                log.X_Ref_Id__c = request.xRefId;
            }
            if(String.isNotBlank(request.provisioningRequestId)){
                log.Provisioning_Request_Id__c = request.provisioningRequestId;
            }
            if(String.isNotBlank(request.orderId)){
                log.Order__c = request.orderId;
            }
            if(String.isNotBlank(request.evalReqId)){
                log.Eval_Request__c = request.evalReqId;
            }
            insert log;
        }catch(Exception ex){
            System.debug('SBProvisioningEventLogService:insertEventLog' + ex.getMessage());
            restResponse.statusCode = SSConstants.INTERNAL_SERVER_ERROR;
            response.status = false;
            response.message = ex.getMessage();
        }    
        
        if(response.status == false){
            restResponse.statusCode = SSConstants.INTERNAL_SERVER_ERROR;
        }else{
            restResponse.statusCode = SSConstants.ACCEPTED;
        }
        restResponse.responseBody = Blob.valueOf(JSON.serialize(response, true));
        restResponse.addHeader('Content-Type', 'application/json');
        RestContext.response = restResponse;
        System.debug('response sent .....' + response);
    }
}