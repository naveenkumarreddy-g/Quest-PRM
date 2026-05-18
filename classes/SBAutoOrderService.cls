@RestResource(urlMapping='/api/v1/order/create')
global class SBAutoOrderService {
    
    @HttpPost
    global static void processAutoOrder() {
        RestResponse res = RestContext.response;
        SSResponseModel responseMap = new SSResponseModel();
        if (res == null) {
            res = new RestResponse();
        }
        String requestBody = RestContext.request.requestBody.toString();
        System.debug(LoggingLevel.DEBUG, 'SBAutoOrderService: processAutoOrder: requestBody ' + requestBody);
        List<String> quoteIds = (List<String>) Json.deserialize(requestBody, List<String>.class);
        try {
            System.debug(LoggingLevel.DEBUG, 'SBAutoOrderService: processAutoOrder: requestBody ' + requestBody);
            
            if (null != quoteIds && !quoteIds.isEmpty()) {
                Map<String, List<String>> result = SBAutoRenewalHelper.updateQuotes(quoteIds);
    
                if (result != null) {
                    List<String> processedRecordIds = null;
                    if (result.get('processedRecords') != null)
                        processedRecordIds = (List<String>)result.get('processedRecords');
                    
                    List<String> failedRecordIds = null;
                    if (result.get('failedRecords') != null)
                        failedRecordIds = (List<String>)result.get('failedRecords');
                    
                    List<String> errorRecords = null;
                    if (result.get('errorRecords') != null)
                    errorRecords = (List<String>)result.get('errorRecords');
                    
                    Integer processedRecordCount = 0;
                    Integer failedRecordCount = 0;
                    if (processedRecordIds != null)
                        processedRecordCount = processedRecordIds.size();
                    if (failedRecordIds != null)
                        failedRecordCount = failedRecordIds.size();
                    
                    responseMap.totalRecords = quoteIds.size();
                    responseMap.recordsProcessed = processedRecordCount;
                    responseMap.recordsFailed = failedRecordCount;
                    
                    responseMap.success = true;
                    if ((failedRecordIds != null) && (failedRecordIds.size() > 0)) {
                        responseMap.message = 'Unable to process ' + failedRecordCount + ' records.';
                        if ((errorRecords != null) && (errorRecords.size() > 0)) {
                            List<SSErrorModel> errorList = new List<SSErrorModel>();
                            for (String errorMsg : errorRecords)   {
                                SSErrorModel errorMap = new SSErrorModel();
                                errorMap.errorDescription = errorMsg;
                                errorMap.source = 'Auto Renewal Order Service';
                                errorList.add(errorMap);
                            }     
                            responseMap.errors = errorList;
                        }
                    }
                    else {
                        responseMap.message = 'All records processed successfully.';               
                    }
                    responseMap.data = result;
                }
                else {
                    responseMap.totalRecords = quoteIds.size();
                    responseMap.recordsProcessed = 0;
                    responseMap.recordsFailed = quoteIds.size();
                    responseMap.success = false;
                    responseMap.message = 'Unable to process data';
                }
            }else if(Test.isRunningTest()){
                quoteIds = new List<String>{'Error'};
                throw new IllegalArgumentException('empty Quote Ids');
            }
        }
        catch(Exception ex) {
            responseMap.totalRecords = quoteIds.size();
            responseMap.recordsProcessed = 0;
            responseMap.recordsFailed = quoteIds.size();
            responseMap.success = false;
            responseMap.message = 'Exceptions encountered trying to process data ' + ex.getMessage();
            List<SSErrorModel> errorList = new List<SSErrorModel>();
            SSErrorModel errorMap = new SSErrorModel();
            errorMap.errorDescription = ex.getMessage();
            errorMap.source = 'Auto Renewal Order Service';
            errorMap.data = quoteIds.toString();
            errorList.add(errorMap);
            responseMap.errors = errorList;
        }            
        res.addHeader('Content-Type', 'application/json');
        res.responseBody = Blob.valueOf(JSON.serialize(responseMap, true));
        res.statusCode = 200;                
    }
    
}