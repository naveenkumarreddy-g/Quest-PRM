@RestResource(urlMapping='/api/v1/subscriptions')
global without sharing class SSGetSubscriptionsService {
	
    @HttpGet
    global static void getSubscriptions() {
        RestResponse restReponse = RestContext.response;
        if (restReponse == null)
            restReponse = new RestResponse();
        
        SSGetSubscriptionServiceModels.ResponseModel response = new SSGetSubscriptionServiceModels.ResponseModel();
        
        RestRequest req = RestContext.request;
        String xRefId = req.params.get('xRefId');
        String accountId = req.params.get('accountId');
        String productSKU = req.params.get('productSKU');
        String subscriptionId = req.params.get('id');
        
        if(String.isBlank(xRefId)){
            xRefId = SSGuidUtils.getGUID();
        }
        
        response.xRefId = xRefId;
        
        if(accountId == null && subscriptionId == null){
            response.status = false;
            response.message = 'Account ID / Subscription ID missing';
        }else{
            response.status = true;
            SSSubscriptionHelper.SubscriptionFilterModel filterModel = new SSSubscriptionHelper.SubscriptionFilterModel();
            filterModel.subscriptionId = subscriptionId;
            filterModel.productSKU = productSKU;
            filterModel.accountId = accountId;
            response.subscriptions = SSSubscriptionHelper.getAllSubscriptionsByFilterModel(filterModel);
        }
        restReponse.addHeader('Content-Type', 'application/json');
        restReponse.responseBody = Blob.valueOf(JSON.serialize(response, true));
        RestContext.response = restReponse;
        System.debug('response sent .....' + response);
    }
}