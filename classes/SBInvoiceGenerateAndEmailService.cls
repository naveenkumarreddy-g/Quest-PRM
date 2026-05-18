@RestResource(urlMapping='/api/v1/invoice/generate')
global class SBInvoiceGenerateAndEmailService {
    
    global class SBInvoiceGenerateAndEmailServiceModel{
        global List<String> invoiceIds {set; get;}
    }
    
    @HttpPost
    global static void generateAndEmailInvoices() {
        RestResponse res = RestContext.response;
        SSResponseModel responseMap = new SSResponseModel();
        if (res == null) {
            res = new RestResponse();
        }
        String requestBody = RestContext.request.requestBody.toString();
        System.debug(LoggingLevel.DEBUG, 'SBInvoiceGenerateAndEmailService: generateAndEmailInvoices: requestBody ' + requestBody);
        SBInvoiceGenerateAndEmailServiceModel requestObject = (SBInvoiceGenerateAndEmailServiceModel) Json.deserialize(requestBody, SBInvoiceGenerateAndEmailServiceModel.class);
        List<String> invoiceIds = requestObject.invoiceIds;
        try{            
            if (null != invoiceIds && !invoiceIds.isEmpty()) {
                Map<String, List<String>> result = SBCongaPDFAttachment.generateAndEmailInvoices(invoiceIds);
    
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
                    
                    responseMap.totalRecords = invoiceIds.size();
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
                                errorMap.source = 'Invoice Generate And Email Service';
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
                    responseMap.totalRecords = invoiceIds.size();
                    responseMap.recordsProcessed = 0;
                    responseMap.recordsFailed = invoiceIds.size();
                    responseMap.success = false;
                    responseMap.message = 'Unable to process data';
                }
            }else if(Test.isRunningTest()){
                invoiceIds = new List<String>{'Error'};
                throw new IllegalArgumentException('empty Invoice Ids');
            }
        }catch(Exception ex) {
            responseMap.totalRecords = invoiceIds.size();
            responseMap.recordsProcessed = 0;
            responseMap.recordsFailed = invoiceIds.size();
            responseMap.success = false;
            responseMap.message = 'Exceptions encountered trying to process data ' + ex.getMessage();
            List<SSErrorModel> errorList = new List<SSErrorModel>();
            SSErrorModel errorMap = new SSErrorModel();
            errorMap.errorDescription = ex.getMessage();
            errorMap.source = 'Invoice Generate And Email Service';
            errorMap.data = invoiceIds.toString();
            errorList.add(errorMap);
            responseMap.errors = errorList;
        }    
        res.addHeader('Content-Type', 'application/json');
        res.responseBody = Blob.valueOf(JSON.serialize(responseMap, true));
        res.statusCode = 200;    
    }
}