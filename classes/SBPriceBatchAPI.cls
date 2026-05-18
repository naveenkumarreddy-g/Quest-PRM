@RestResource(urlMapping='/api/v1/priceBatch')
global without sharing class SBPriceBatchAPI {
    
    global class SBPriceBatchAPIResponse extends SSBaseModel{
        global Double price {set; get;}
        public Boolean isExcluded {set; get;}
        global String xRefId {set; get;}
        global String pricingStackTrace {set; get;}
    }
	
    @HttpGet
    global static void getPricing() {
        RestResponse restReponse = RestContext.response;
        if (restReponse == null)
            restReponse = new RestResponse();
        
        RestRequest req = RestContext.request;
        String xRefId = req.params.get('xRefId');
        String sourcePriceBookId = req.params.get('sourcePriceBookId');
        String targetPriceBookId = req.params.get('targetPriceBookId');
        String productId = req.params.get('productId');
        String startDate = req.params.get('startDate');
        
        if(String.isBlank(xRefId)){
            xRefId = SSGuidUtils.getGUID();
        }
        
        SBPriceBatchAPIResponse response = new SBPriceBatchAPIResponse();
        
        response.xRefId = xRefId;
        
        if(sourcePriceBookId == null){
            response.success = false;
            response.message = 'Source Price Book missing';
        }else if(targetPriceBookId == null){
            response.success = false;
            response.message = 'Target Price Book missing';
        }else if(productId == null){
            response.success = false;
            response.message = 'Product Id missing';
        }else{
            response.success = true;
            SBPAPricingService.SBPAPricingServiceGetPriceModel resp = SBPAPricingService.getPriceInfo(sourcePriceBookId, targetPriceBookId, productId, startDate);
            response.price = resp.price;
            response.isExcluded = resp.isExcluded;
            response.pricingStackTrace = resp.pricingStackTrace;
        }
        restReponse.addHeader('Content-Type', 'application/json');
        restReponse.responseBody = Blob.valueOf(JSON.serialize(response, true));
        RestContext.response = restReponse;
    }
}