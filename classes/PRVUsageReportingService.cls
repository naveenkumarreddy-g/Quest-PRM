@RestResource(urlMapping='/api/v1/usagereporting/*')
global class PRVUsageReportingService {
    
    global class BlngUsageMainRequestModel extends SSBaseModel{
        global String xRefId {set; get;}
        global List<PRVBlngUsageModel> usageData {set; get;}
       // global String UsageResult {set; get;}
    }
    
	/**
 *  Method Name: addUsageReports
 *  Description: Insert usage records for SaaS products
 *  Param: List of PRVUsageReportingServiceModels.RequestModel
 *  Return: PRVUsageReportingServiceModels.ResponseModel
 */
    @HttpPost
    global static void addUsageReports() {
        RestResponse res = RestContext.response;
        if (res == null)
            res = new RestResponse();
        RestRequest req = RestContext.request;
        String requestBody = RestContext.request.requestBody.toString();
        System.debug('SSGetEntitlementService: updateEntitlementService: requestBody ....... ' + requestBody);
        BlngUsageMainRequestModel request = (BlngUsageMainRequestModel)JSON.deserialize(requestBody, BlngUsageMainRequestModel.class);
        String xRefId = request.xRefId;
        if(String.isBlank(xRefId)){
            xRefId = SSGuidUtils.getGUID();
        }
        SSBaseModel apiXRefIdcheck = SSAPIRequestHelper.checkIfxRefIdExists(xRefId);
        BlngUsageMainRequestModel response = new BlngUsageMainRequestModel();
        if(apiXRefIdcheck.status){
            SSAPIRequestHelper.insertAPIRequest(xRefId, req.requestURI, SSAPIRequestHelper.USAGE_REPORTING , JSON.serialize(request, true));
          /*  res.statusCode = 200;
            List<PRVBlngUsageModel> usageData = request.usageData;
            System.debug('SSGetEntitlementService: updateEntitlementService: requestBody ' + request);
            response.xRefId = xRefId;
            response.usageData = new List<PRVBlngUsageModel>();
            if(request != null){
                for(PRVBlngUsageModel model: usageData){
                    response.usageData.add(PRVUsageReportingHelper.insertUsageReport(model));
                    if(response.message!=''){
                     SSAPIRequestHelper.UpdateSSAPIRequestRecord(xRefId, response.usageData[0]);   
                    }
                }
            }*/
          //  SSAPIRequestHelper.insertAPIRequest(xRefId, req.requestURI, SSAPIRequestHelper.USAGE_REPORTING , JSON.serialize(request, true));
            //res.statusCode = 200;
        }else{
            response.status = true;
            response.message = '';
            res.statusCode = null;
        }
         res.statusCode = 200;
            List<PRVBlngUsageModel> usageData = request.usageData;
            System.debug('SSGetEntitlementService: updateEntitlementService: requestBody ' + request);
            response.xRefId = xRefId;
        	//response.UsageResult= UsageResult;
            response.usageData = new List<PRVBlngUsageModel>();
            if(request != null){
                for(PRVBlngUsageModel model: usageData){
                    response.usageData.add(PRVUsageReportingHelper.insertUsageReport(xRefId, model));
                    if(response.message!='' || response.UsageResult!=''){
                     SSAPIRequestHelper.UpdateSSAPIRequestRecord(xRefId, response.usageData[0]);   
                    }
                }
            }
        
        res.addHeader('Content-Type', 'application/json');
        res.responseBody = Blob.valueOf(JSON.serialize(response, true));
    }
}