public class SBAutoRenewalHelper {
    
	public static Long getNumberOfBatches(List<SBQQ__Quote__c> quoteList, Integer batchSize) {
        Integer batchRecordsToBeProcessed = quoteList.size();
        Decimal noOfBatches = batchRecordsToBeProcessed/batchSize;
        Long iBatchSizePerQueue = noOfBatches.round(System.RoundingMode.UP);
        return iBatchSizePerQueue;
    }
    
    public static Long getNumberOfBatches(Integer totalRecords, Integer batchSize) {
		Decimal noOfBatches = 0;
        noOfBatches = totalRecords/batchSize;
        Long iBatchCount = noOfBatches.round(System.RoundingMode.UP);
        return iBatchCount;
    }

    public static Long getRecordsPerBatch(Integer totalRecords, Integer numberOfBatches) {
		Decimal recordCountPerBatch = 0;
        recordCountPerBatch = totalRecords/numberOfBatches;
        Long iRecordCountPerBatch = recordCountPerBatch.round(System.RoundingMode.UP);
        return iRecordCountPerBatch;
    }
    
    //function to determine the Quotes to be processed within a sub batch (queueable job)
    public static List<SBQQ__Quote__c> getQuotesToOrder(List<SBQQ__Quote__c> quoteList, Long batchSize, Long recordIndex) {
		System.debug('SBAutoRenewalHelper: getQuotesToOrder: quoteList ' + quoteList);
		System.debug('SBAutoRenewalHelper: getQuotesToOrder: quoteList size ' + quoteList.size());
		System.debug('SBAutoRenewalHelper: getQuotesToOrder: batchSize ' + batchSize);
		System.debug('SBAutoRenewalHelper: getQuotesToOrder: recordIndex ' + recordIndex);
        List<SBQQ__Quote__c> quotesToBeProcessed = new List<SBQQ__Quote__c>();
        Integer iRecordCount = 0;
        while ((iRecordCount < batchSize) && ((recordIndex + iRecordCount) < quoteList.size())) {
        	SBQQ__Quote__c quote = quoteList[(Integer)recordIndex + iRecordCount];    
            quotesToBeProcessed.add(quote);
            iRecordCount++;
        }
        return quotesToBeProcessed;
    }
    
    public static List<String> getQuoteIdList(List<SBQQ__Quote__c> quoteList) {
        List<String> quoteIds = new List<String>();
        for(SBQQ__Quote__c quote : quoteList){
            quoteIds.add(quote.Id);
        }
		return quoteIds;         
    }
    
    public static HttpResponse invokeOrderService(List<String> quoteIds) {
        
        //String endPoint = 'callout:SB_Process_Order/services/apexrest/api/v1/order/create';
        String endPoint = SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.AUTO_RENEWAL_SERVICE);
       	HttpRequest req = new HttpRequest();
        req.setEndpoint(endPoint);
        req.setHeader('Content-Type', 'application/json');
        req.setMethod('POST');
        req.setTimeout(120000);
        req.setBody(JSON.serialize(quoteIds));
        req.setHeader('Authorization','OAuth {!$Credential.OAuthToken}');
		System.debug('SBAutoRenewalProcessor: execute: invoking Order creation API ');
        Http http = new Http();
        HTTPResponse res = http.send(req);
        System.debug('SBAutoRenewalProcessor: execute: Status Code ' + res.getStatusCode());
        System.debug('SBAutoRenewalProcessor: execute: Body ' + res.getBody());
        return res;
    }
    
    public static Map<String, List<String>> updateQuotes(List<String> quoteIds) {
        List<SBQQ__Quote__c> quotes = new List<SBQQ__Quote__c>();
        List<Integration_Log__c> ilogs = new List<Integration_Log__c>();
        Map<String, List<String>> responseMap = new Map<String, List<String>>(); 
        List<String> processedRecordIds = new List<String>();
        List<String> failedRecordIds =  new List<String>();
        List<String> errorRecords =  new List<String>();
        System.debug(LoggingLevel.DEBUG, 'SBAutoOrderService: updateQuotes:  quoteIds ' + quoteIds);
        try {
            quotes = [SELECT ID, Initiate_Order_Creation__c, Initiate_Order_creation_time__c, Bypass_Approval_Date__c, Bypass_Approval_User__c, Bypass_Approval__c,Internal_Comment__c, PO_Number__c, SBQQ__Ordered__c  FROM SBQQ__Quote__c WHERE ID IN: quoteIds FOR UPDATE];
            for(SBQQ__Quote__c qte :quotes){  
                //SBQQ__Quote__c qte = new SBQQ__Quote__c();
                //qte.Id = quoteId;
                qte.Initiate_Order_Creation__c=true;
                qte.Initiate_Order_creation_time__c = Datetime.now().addMinutes(1);
                qte.Bypass_Approval_Date__c = System.now();
                qte.Bypass_Approval_User__c = UserInfo.getUserId();
                qte.Bypass_Approval__c = true;
        		String autoRenewalComments = SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.AUTO_RENEWAL_QUOTE_COMMENTS);
        		String poNumber = SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.AUTO_RENEWAL_QUOTE_PO);
                qte.Internal_Comment__c = autoRenewalComments;
                qte.PO_Number__c = poNumber;
                qte.SBQQ__Ordered__c = true;
                //quotes.add(qte);            
            }
            Database.SaveResult[] SaveResultList = Database.update(quotes,false);   
            Integer i = 0;
            for (Database.SaveResult sr : SaveResultList) {
                String msg = '';
                System.debug('SBAutoOrderService: updateQuotes: SaveResult ' + sr);
                if (!sr.isSuccess()) {
                    msg += quotes[i].Id + '\t' + 'Error: ';
                    for(Database.Error err : sr.getErrors()) {
                        msg += err.getmessage() + '\n\n';
                    }
                    Integration_Log__c ilog = new Integration_Log__c(CPQ_Quote__c=quotes[i].Id,Response__c=msg,Type__c='Order',Message__c='Auto Renewal Order creation Batch');
                    ilogs.add(ilog);
                    System.debug('SBAutoOrderService: updateQuotes: Error Message: '+ msg);
                    failedRecordIds.add(quotes[i].Id);
                    errorRecords.add(msg);
                }
                else {
                    processedRecordIds.add(quotes[i].Id);
                }                
            	i++;
            }
            if (ilogs.size()>0) {
                insert ilogs;
            }
        } catch(Exception ex) {
            SBException.Log(ex, 'Order', 'Auto Order', '', 'Order Creation', 'Error processing quotes ' + JSON.serialize(quoteIds) + ' - exception ' + ex.getMessage());
            throw ex;
        }
        responseMap.put('processedRecords', processedRecordIds);
        responseMap.put('failedRecords', failedRecordIds);
        responseMap.put('errorRecords', errorRecords);
        return responseMap;
    }
    

}