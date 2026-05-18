global class SBQuoteDocumentGeneratorBatch implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts  {
    
    global List<String> requestIds = new List<String>();
    global Set<String> successReqIds = new Set<String>();
        
    global SBQuoteDocumentGeneratorBatch(List<String> requestIds) {
        this.requestIds = requestIds;
    }
    
    global SBQuoteDocumentGeneratorBatch() {
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC){
		String docGeneratorJobStatus = SBQuoteDocumentGeneratorHelper.JOB_STATUS_DRAFT;
        String queryString = 'SELECT Id, Quote__c, Quote__r.SBQQ__Status__c, SFDC_Language_Code__c, Language__c, Ignore_TAX_Errors__c , Quote__r.Bypass_Approval_User__c,'+
            'Ignore_VAT_Errors__c, Quote__r.Owner_Name__c, Quote__r.Owner.Name, Quote__r.Effective_Through_End_Date__c  FROM SB_Quote_Doc_Generate_Req__c WHERE ';
        if(requestIds != null && requestIds.size() > 0){
            queryString += 'Id IN :requestIds';
        }else{
            queryString += 'Doc_Generator_Job_Status__c = :docGeneratorJobStatus';
        }
        System.debug('SBQuoteDocumentGeneratorBatch: start: requestIds :'+requestIds);
        return Database.getQueryLocator(queryString);
    }
    
    global void execute(Database.BatchableContext BC, List<SB_Quote_Doc_Generate_Req__c> reqs){
        if(requestIds != null && requestIds.size() > 0){
            String quoteOutputReqIds = '';
            for(SB_Quote_Doc_Generate_Req__c req: reqs){
                if(!Test.isRunningTest()) {
                	SSUtil.makeHttpRequest(null, 'GET', 'quote/generateDocumentForRequest?quoteDocGenerateRequestId='+req.Id);
                	quoteOutputReqIds += req.Id + ',';
                }
            }
            System.debug('SBQuoteDocumentGeneratorBatch: execute: submitted Quote output generation request for '+quoteOutputReqIds);
        }else{
            Set<String> successReqIdsLocal = SBQuoteDocumentGeneratorHelper.updateTaxAndVat(reqs);
            System.debug('SBQuoteDocumentGeneratorBatch: execute: update VAT/Tax for '+successReqIdsLocal);
            successReqIds.addAll(successReqIdsLocal);
        }
    }
    
    global void finish(Database.BatchableContext BC){
        if(requestIds != null && requestIds.size() > 0){
			System.debug('SBQuoteDocumentGeneratorBatch: finish: quote output request completed :'+requestIds.size());
            SBQuoteDocGenerateReqStatusCheck batch = new SBQuoteDocGenerateReqStatusCheck(requestIds);
        	Database.executeBatch(batch, 3);
        }else if(successReqIds.size() > 0){
			System.debug('SBQuoteDocumentGeneratorBatch: finish: initiate quote output generation request :'+successReqIds);
            SBQuoteDocumentGeneratorBatch batch = new SBQuoteDocumentGeneratorBatch(new List<String>(successReqIds));
        	Database.executeBatch(batch, 3);
        }
    }
    
}