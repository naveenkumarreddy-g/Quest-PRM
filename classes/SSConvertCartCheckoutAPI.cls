@RestResource(urlMapping='/api/v1/cart/convert')
global without sharing class SSConvertCartCheckoutAPI {
    @HttpPost
    global static void convertCart() {
        RestResponse res = RestContext.response;
        if (res == null)
            res = new RestResponse();
        
        RestRequest req = RestContext.request;
        String requestBody = RestContext.request.requestBody.toString();
        System.debug('SSConvertCartCheckoutAPI: convertCart: RequestBody: '+requestBody);
        SSCartCheckoutAPIModels.RequestModel request = (SSCartCheckoutAPIModels.RequestModel)JSON.deserialize(requestBody, SSCartCheckoutAPIModels.RequestModel.class);
        if(String.isBlank(request.xRefId)){
            request.xRefId = SSGuidUtils.getGUID();
        }
        String xRefId = request.xRefId;
        
            SSAPIActivityModel response = new SSAPIActivityModel();
            response.status = false;
            response.xRefId = xRefId;
            if(String.isNotBlank(request.cartEncryptedId)){
                if(String.isBlank(request.entitlementGroupId)){
                    response.status = true;
                	response.message = 'Missing Entitlement Group Id';
                }else{
                    response.maxProcessingTime = 60000;
                    request.apiActivityId = SSGuidUtils.getGUID();
                    response = new SSAPIActivityModel(
                        request.apiActivityId, SSAPIActivityHelper.JOB_TYPE_CART_CHECKOUT, SSAPIActivityHelper.JOB_STATUS_CREATED, request.xRefId, true
                    );
                    response.maxProcessingTime = 60000;
                    SSAPIActivityHelper.createActivitySync(request.apiActivityId, SSAPIActivityHelper.JOB_TYPE_CART_CHECKOUT, 
                                                           request.xRefId, JSON.serialize(request, true), req.requestURI,
                                                          request.maxRetriesAllowed);
                }
            }else{
                response.status = true;
                response.message = 'Missing cart id';
            }
            if(response.status == false){
                res.statusCode = SSConstants.INTERNAL_SERVER_ERROR;
            }else{
                res.statusCode = SSConstants.ACCEPTED;
            }
        	res.responseBody = Blob.valueOf(JSON.serialize(response, true));
		
        res.addHeader('Content-Type', 'application/json');
    }
}