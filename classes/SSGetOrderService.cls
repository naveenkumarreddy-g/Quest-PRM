@RestResource(urlMapping='/api/v1/order/fulfilment/*')
global class SSGetOrderService {
    
    global static String ORDER_Id = 'Order_Id';
    
	@HttpGet
    global static void getOrderDetails() {
        RestResponse res = RestContext.response;
        if (res == null)
            res = new RestResponse();

        SSGetOrderServiceModel response = new SSGetOrderServiceModel();
        RestRequest req = RestContext.request;
        
        String xRefId = req.params.get('xRefId');
        if(String.isBlank(xRefId)){
            xRefId = SSGuidUtils.getGUID();
        }
        
        Boolean timsOnly = null;
        try{
            if(req.params.containsKey('tims')){
                timsOnly = Boolean.valueOf(req.params.get('tims'));
            }
        }catch(Exception e){}
        
        List<String> notExcludedFrom = new List<String>();
        try{
            if(req.params.containsKey('notExcludedFrom')){
                String notExcludedFromAll = String.valueOf(req.params.get('notExcludedFrom'));
                List<String> splitted = notExcludedFromAll.split(',');
                for(String str: splitted){
                    if(String.isNotBlank(str)){
                        notExcludedFrom.add(str.trim());
                    }
                }
            }
        }catch(Exception e){}
        
        Map<String, String> requestUriPathParams = getRequestUriPathParams(req.requestURI);
        String orderId = requestUriPathParams.get(ORDER_Id);
        System.debug('SSGetEntitlementService : getOrderDetails : orderId: '+orderId);
        
        if (String.isBlank(orderId)) {
            response.success = false;
            response.message = 'Invalid Order Id';
            setResponse(res, response, SSConstants.BAD_REQUEST);
        } else {
            response = SSOrderHelper.getOrderDetails(orderId, timsOnly, notExcludedFrom);
            response.xRefId = xRefId;
            if(response.items == null || response.items.size() <= 0){
                setResponse(res, response, SSConstants.NOT_FOUND);
            }else{
                setResponse(res, response, SSConstants.SUCCESS);
            }
        }
    }
    
    @TestVisible
    private static void setResponse(RestResponse res, SSGetOrderServiceModel response, Integer statusCode) {
        res.responseBody = Blob.valueOf(JSON.serialize(response, true));
        res.statusCode = statusCode;
        res.addHeader('Content-Type', 'application/json');
    }
    
    @TestVisible
    private static Map<String, String> getRequestUriPathParams(String uri){
        List<String> queryStrings = uri.split('fulfilment/');
        String queryString = '';
        if(queryStrings.size() > 0){
            queryString = queryStrings.get(1);
        }
        String orderId = '';
        if (String.isNotBlank(queryString)) {
            List<String> queryParams = queryString.split('/');
            if (queryParams != null) {
                if (queryParams.size() > 0) {
                    orderId = queryParams.get(0);
                }
            }
        }
        Map<String, String> response = new Map<String, String>();
        response.put(ORDER_ID, orderId);
        return response;
    }
}