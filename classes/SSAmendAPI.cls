@RestResource(urlMapping='/api/v1/amend')
global without sharing class SSAmendAPI {
	@HttpPost
    global static void amend() {
        RestResponse res = RestContext.response;
        if (res == null)
            res = new RestResponse();
        RestRequest req = RestContext.request;
        res.statusCode = SSConstants.ACCEPTED;
        String requestBody = RestContext.request.requestBody.toString();
        System.debug('SSAmendAPI: amend: RequestBody: '+requestBody);
        SSAmendAPIModels.RequestModel request = (SSAmendAPIModels.RequestModel)JSON.deserialize(requestBody, SSAmendAPIModels.RequestModel.class);
        if(String.isBlank(request.xRefId)){
            request.xRefId = SSGuidUtils.getGUID();
        }
        /*Map<String, SSCCProductModel> skuOrIdToCCProdModel = new Map<String, SSCCProductModel>();
        Set<String> productSKUs = new Set<String>();
        Set<String> productIds = new Set<String>();
        List<SSCCProductModel> ssCCproductModels = new List<SSCCProductModel>();
        
        //Querying for CC Products using SKUs and Product Ids from request payload
        if(request.add != null){
            ssCCproductModels = SSCartHelper.getAllCartItemsFromRequest(request.add, ssCCproductModels, null, null);
        }
        for(SSCCProductModel prodModel: ssCCproductModels){
            productSKUs.add(prodModel.sku);
        }
        System.debug('productSKUs: '+productSKUs);
        
        List<ccrz__E_Product__c> ccProducts = SSCartHelper.getCCProductsFromSkuPrIdSubs(productSKUs, productIds);
        if(ccProducts == null || ccProducts.size() == 0){
            SSAmendAPIModels.ResponseModel response = new SSAmendAPIModels.ResponseModel();
            response.xRefId = request.xRefId;
            response.status = false;
            response.message = 'No Products found for the given SKUs';
        	res.statusCode = 500;
        	res.responseBody = Blob.valueOf(JSON.serialize(response, true));
        }else{*/
            request.apiActivityId = SSGuidUtils.getGUID();
            SSAPIActivityModel response = new SSAPIActivityModel(
                request.apiActivityId, SSAPIActivityHelper.JOB_TYPE_AMEND, SSAPIActivityHelper.JOB_STATUS_CREATED, request.xRefId, true
            );
            response.maxProcessingTime = 120000;
            SSAPIActivityHelper.createActivitySync(request.apiActivityId, SSAPIActivityHelper.JOB_TYPE_AMEND, 
                                                   request.xRefId, JSON.serialize(request, true), req.requestURI,
                                                  request.maxRetriesAllowed);
        	res.responseBody = Blob.valueOf(JSON.serialize(response, true));
        //}
        res.addHeader('Content-Type', 'application/json');
    }
}