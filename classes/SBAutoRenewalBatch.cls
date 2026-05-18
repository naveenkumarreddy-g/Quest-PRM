global class SBAutoRenewalBatch implements Database.Batchable<sObject>, Database.AllowsCallouts, Database.Stateful {
    
    //fetch all the Quotes to be Ordered
	global Database.QueryLocator start(Database.BatchableContext BC) {
    	String qSql = 'SELECT Id FROM SBQQ__Quote__c WHERE ';
        String defaultCrieria = SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.AUTO_RENEWAL_CRITERIA_DEFAULT);
        String dateRange = SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.AUTO_RENEWAL_CRITERIA_DATE_RANGE);
        String quoteStatus = SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.AUTO_RENEWAL_CRITERIA_QUOTE_STATUS);
        String optionalCriteria = SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.AUTO_RENEWAL_CRITERIA_OPTIONAL);
        String limitRows = SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.AUTO_RENEWAL_BATCH_JOB_LIMIT_RECORDS);
        
        qSql += defaultCrieria;
        if (!String.isBlank(dateRange))
            qSql += ' AND ' + dateRange;
        if (!String.isBlank(quoteStatus))
            qSql += ' AND ' + quoteStatus;
        if (!String.isBlank(optionalCriteria))
            qSql += ' AND ' + optionalCriteria;
        
        qSql += ' ORDER BY SBQQ__Account__c ';
        if (!String.isBlank(limitRows))
            qSql += limitRows;
        
		System.debug('SBAutoRenewalBatch: start: query to fetch records ' + qSql);
        return Database.getQueryLocator(qSql); 
	}

    //for each Batch Size (typically 500), a separate transactional context is created
    //within each transactional context, fire up 10 Queueuable Jobs or the Available Jobs
    //if < 10 are available based on current flex queue size
    //divide up the per batch quotes to be processed for each Queueable Job and execute them 
    //in parallel
	global void execute(Database.BatchableContext BC, List<SBQQ__Quote__c> quotesToOrderList) {
		System.debug('SBAutoRenewalBatch: execute: batch size ' + quotesToOrderList.size());

        Integer maxQueueableJobCount = Integer.valueOf(SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.AUTO_RENEWAL_MAX_QUEUEABLE_JOB_COUNT));
        Integer maxBatchSizePerQueuedJob = Integer.valueOf(SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.AUTO_RENEWAL_BATCH_SIZE_PER_QUEUED_JOB));
        Integer maxRecordCountPerChildBatch = Integer.valueOf(SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.AUTO_RENEWAL_MAX_COUNT_PER_CHILD_BATCH));
        
        //check total number of quotes to be processed in batch
        Integer batchRecordsToBeProcessed = quotesToOrderList.size();
        //check the number of queueable jobs available
        Integer availableJobs = SBLimits.getAvailableQueueableLimit();
        Integer queueableBatchSize = 0;
        
        Integer noOfQueueableJobs = (Integer)SBAutoRenewalHelper.getNumberOfBatches(batchRecordsToBeProcessed, maxBatchSizePerQueuedJob);
                
		//use the minimum of available queueable jobs or the minimum job size defined
        System.debug('SBAutoRenewalBatch: execute: batch size ' + quotesToOrderList.size());
        System.debug('SBAutoRenewalBatch: execute: availableJobs ' + availableJobs + ' - total limit ' + Limits.getLimitQueueableJobs());
        System.debug('SBAutoRenewalBatch: execute: noOfQueueableJobs' + noOfQueueableJobs);
        //if (availableJobs > maxQueueableJobCount)
        //    availableJobs = maxQueueableJobCount;
        
        if (noOfQueueableJobs > availableJobs)
            noOfQueueableJobs = availableJobs;
        
		System.debug('SBAutoRenewalBatch: execute: noOfQueueableJobs ' + noOfQueueableJobs);
        //once the number of queueable jobs is established, fire up the individual job
        //by passing the appropriate data set
        if ((batchRecordsToBeProcessed > 0) && (noOfQueueableJobs > 0)) {
            //divide up the records to be processed into multiple queueable job
            Long iBatchSizePerQueueableJob = maxBatchSizePerQueuedJob; 
	        System.debug('SBAutoRenewalBatch: execute: final list of noOfQueueableJobs' + noOfQueueableJobs);
            /*
            for (Integer i=0;i<noOfQueueableJobs;i++) {
            	List<SBQQ__Quote__c> quotesToBeProcessed = SBAutoRenewalHelper.getQuotesToOrder(quotesToOrderList, iBatchSizePerQueueableJob, (iBatchSizePerQueueableJob * i));
				System.debug('SBAutoRenewalBatch: execute: processing sub batch ' + (i + 1) + ' of ' + noOfQueueableJobs + ' with records ' + quotesToBeProcessed.size());
                if (quotesToBeProcessed.size() > 0) {
					SBAutoRenewalProcessor autoRenewJob = new SBAutoRenewalProcessor(quotesToBeProcessed, maxRecordCountPerChildBatch);   
                    ID jobId = System.enqueueJob(autoRenewJob);
                    System.debug('SBAutoRenewalBatch: execute: queued job ' + jobId + ' to process batch ' + (i+1));
                }
            }
			*/
            SBAutoRenewalProcessor autoRenewJob = new SBAutoRenewalProcessor(quotesToOrderList, maxRecordCountPerChildBatch, noOfQueueableJobs, 0, Integer.valueOf(iBatchSizePerQueueableJob));   
            ID jobId = System.enqueueJob(autoRenewJob);
            System.debug('SBAutoRenewalBatch: execute: queued job ' + jobId + ', noOfQueueableJobs ' + noOfQueueableJobs + ', iBatchSizePerQueueableJob ' + iBatchSizePerQueueableJob);
        }
	}
    
	global void finish(Database.BatchableContext BC) {
    	//AsyncApexJob a = [SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems, CreatedBy.Email FROM AsyncApexJob WHERE Id = :BC.getJobId()]; 
        //System.debug('Auto Renewal Order creation Batch:: The batch Apex job processed  @ '+ system.now()  +', Total: ' + a.TotalJobItems +); 
    }

}