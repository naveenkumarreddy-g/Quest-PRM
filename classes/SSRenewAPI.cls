@RestResource(urlMapping='/api/v1/renew')
global without sharing class SSRenewAPI {
	@HttpPost
    global static void renew() {
        RestResponse res = RestContext.response;
        if (res == null)
            res = new RestResponse();
        RestRequest req = RestContext.request;
        res.statusCode = SSConstants.ACCEPTED;
        String requestBody = RestContext.request.requestBody.toString();
        System.debug('SSRenewAPI: renew: RequestBody: '+requestBody);
        SSRenewAPIModels.RequestModel request = (SSRenewAPIModels.RequestModel)JSON.deserialize(requestBody, SSRenewAPIModels.RequestModel.class);
        if(String.isBlank(request.xRefId)){
            request.xRefId = SSGuidUtils.getGUID();
        }
        SSAPIActivityModel jobModel = new SSAPIActivityModel();
        if(String.isNotBlank(request.contractId)){
            request.apiActivityId = SSGuidUtils.getGUID();
            jobModel = new SSAPIActivityModel(
                request.apiActivityId, SSAPIActivityHelper.JOB_TYPE_RENEW, SSAPIActivityHelper.JOB_STATUS_CREATED, request.xRefId, true
            );
            jobModel.maxProcessingTime = 120000;
            SSAPIActivityHelper.createActivitySync(request.apiActivityId, SSAPIActivityHelper.JOB_TYPE_RENEW, 
                                                   request.xRefId, JSON.serialize(request, true), req.requestURI,
                                                  request.maxRetriesAllowed);
            
            
        }else{
            jobModel.status = false;
            jobModel.message = 'Invalid Contract ID';
            res.statusCode = SSConstants.INTERNAL_SERVER_ERROR;
        }
        res.responseBody = Blob.valueOf(JSON.serialize(jobModel, true));
        res.addHeader('Content-Type', 'application/json');
    }
}