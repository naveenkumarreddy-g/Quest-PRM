global class SBAutoRenewalProcessor implements Queueable, Database.AllowsCallouts {

    global List<SBQQ__Quote__c> quoteList ; 
    global Integer childBatchSize;
    global Long numberOfBatches;
    global Integer numberOfQueuedJobs;
    global Integer currentQueueStartingIndex;
    global Integer currentQueueSize;
    
    global SBAutoRenewalProcessor(List<SBQQ__Quote__c> quoteList, Integer childBatchSize, Integer numberOfQueuedJobs, Integer currentQueueStartingIndex, Integer currentQueueSize){
        this.quoteList = quoteList ;  
        this.childBatchSize = childBatchSize;
        this.numberOfBatches = SBAutoRenewalHelper.getRecordsPerBatch(currentQueueSize, childBatchSize); //SBAutoRenewalHelper.getNumberOfBatches(quoteList, childBatchSize);
        this.numberOfQueuedJobs = numberOfQueuedJobs;
        this.currentQueueStartingIndex = currentQueueStartingIndex;
        this.currentQueueSize = currentQueueSize;
    }
    
    global void execute(QueueableContext context) {
        System.debug('SBAutoRenewalProcessor: execute: enter ### ');
        System.debug('###### Auto Renewal Processing started #### ' + DateTime.now());
        
        System.debug('SBAutoRenewalProcessor: execute: number of child batches ### ' + numberOfBatches);
        List<SBQQ__Quote__c> cQuoteList = getQuotesForCurrentQueue();
        System.debug('SBAutoRenewalProcessor: execute: cQuoteList ' + cQuoteList);
        System.debug('SBAutoRenewalProcessor: execute: cQuoteList size ' + cQuoteList.size());
        System.debug('SBAutoRenewalProcessor: execute: numberOfBatches ' + numberOfBatches);
        System.debug('SBAutoRenewalProcessor: execute: childBatchSize ' + childBatchSize);
        for (Integer i=0;i<numberOfBatches;i++) {
            try {
                System.debug('###### Auto Renewal Processing child batch ' + (i+1) + ' started ' + DateTime.now());
                List<SBQQ__Quote__c> quotesToBeProcessed = SBAutoRenewalHelper.getQuotesToOrder(cQuoteList, childBatchSize, (childBatchSize * i));
                List<String> quoteIds = SBAutoRenewalHelper.getQuoteIdList(quotesToBeProcessed); 
                System.debug('SBAutoRenewalProcessor: execute: quoteIds ' + quoteIds);
                if (quoteIds.size() > 0) {
                    SSResponseModel serviceResponse = new SSResponseModel();
                    HttpResponse res = SBAutoRenewalHelper.invokeOrderService(quoteIds);
                   
                    if (res.getStatusCode() != 200) {
                        SBException.Log(null, SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE, 'Order Creation Failure', '', 'Auto Renewal REST Service', JSON.serialize(quoteIds) + ' - REST Service response status code ' + res.getStatusCode());
                    } 
                    else {
                        serviceResponse = (SSResponseModel) JSON.deserialize(res.getBody(), SSResponseModel.class);
                        if (serviceResponse.success == false) {
                            SBException.Log(null, SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE, 'Order Creation Failure', '', 'Auto Renewal REST Service',JSON.serialize(quoteIds) + ' - Service response ' + serviceResponse.message);
                        } 
                        else {
                            System.debug('SBAutoRenewalProcessor: execute: Stringify response ' + JSON.serialize(serviceResponse));                
                        }
                    }
                    System.debug('###### Response for current batch ' + JSON.serialize(serviceResponse));
                    
                }
                System.debug('###### Auto Renewal Processing child batch ' + (i+1) + ' processing completed ' + DateTime.now());
            }            
            catch (Exception ex) {
                //errors reported are captured in integration logs. continue processsing by suppressing the errrors
                System.debug('SBAutoRenewalProcessor: execute: Error in batch ' + (i+1) + ', error ' + ex.getMessage() + ex.getStackTraceString());                
                SBException.Log(ex, SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE, 'Order Creation Failure', 
                               '', 'Exception invoking REST Service',
                              JSON.serialize(quoteList) + ' - Error in batch ' + (i+1) + ', error ' + ex.getMessage() + ex.getStackTraceString());
            }        
        }
        
        System.debug('###### Auto Renewal Processing gove limits 1. SOQL Queries used / SOQL Queries allowed: ' + Limits.getQueries() + '/' + Limits.getLimitQueries());
        System.debug('###### Auto Renewal Processing gove limits 2. Number of records queried so far /  Number allowed: ' + Limits.getDmlRows() + '/' + Limits.getLimitDmlRows());
        System.debug('###### Auto Renewal Processing gove limits 3. Number of DML statements used so far / Number allowed: ' +  Limits.getDmlStatements() + '/' + Limits.getLimitDmlStatements());   
        System.debug('###### Auto Renewal Processing gove limits 4. Amount of CPU time (in ms) used so far / CPU usage time (in ms) allowed: ' + Limits.getCpuTime() + '/' + Limits.getLimitCpuTime());
        System.debug('###### Auto Renewal Processing gove limits 5. Future methods: ' + Limits.getFutureCalls() + '/' + Limits.getLimitFutureCalls());          
        System.debug('###### Auto Renewal Processing gove limits 6. Callouts methods: ' + Limits.getCallouts() + '/' + Limits.getLimitCallouts());          
        System.debug('###### Auto Renewal Processing completed ' + DateTime.now());
        
        numberOfQueuedJobs--;
        //enqueue another job to process the remaining data set
        if (numberOfQueuedJobs >= 1) {
            Id jobId = System.enqueueJob( new SBAutoRenewalProcessor(quoteList, childBatchSize, numberOfQueuedJobs, currentQueueStartingIndex + currentQueueSize, currentQueueSize));            
            System.debug('###### Auto Renewal new job initiated ' + jobId + ', numberOfQueuedJobs ' + numberOfQueuedJobs  + ' , currentQueueStartingIndex ' + (currentQueueStartingIndex + currentQueueSize) + ', currentQueueSize ' + currentQueueSize);
        }
    }    

    global List<SBQQ__Quote__c> getQuotesForCurrentQueue() {
        List<SBQQ__Quote__c> selectedQuotes = new List<SBQQ__Quote__c>();
        Integer i = currentQueueStartingIndex;
        System.debug('Retrieve Quotes from index ' + i);
        System.debug('Retrieve Quotes  ' + JSON.serialize(quoteList));
        System.debug('Retrieve Quotes from quoteList ' + quoteList.size());
        
        while ((i < (currentQueueStartingIndex + currentQueueSize)) && (i < quoteList.size())) {
            selectedQuotes.add(quoteList[i]);
            i++;
        }
        System.debug('Retrieve Quotes from index ' + JSON.serialize(selectedQuotes));
        System.debug('Quote size ' + selectedQuotes.size());
        return selectedQuotes;
    }
}