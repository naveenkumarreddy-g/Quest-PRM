global class RenewalAutomationQueueBatch implements Database.Batchable<sObject>, Database.Stateful {
    
    global final String Query;
	
    global RenewalAutomationQueueBatch(String q) {
		Query=q;
 	}

	global Database.QueryLocator start(Database.BatchableContext BC) {
		return Database.getQueryLocator(query);
	}

	global void execute(Database.BatchableContext BC, List<sObject> scope) {

        if (scope.size() > 0) {
            RenewalAutomation auto = new RenewalAutomation();
            auto.process(scope);
		}	
	}


	global void finish(Database.BatchableContext BC) {
		
		// Attempt to restart the batch if there are remaining items in the queue
		RenewalAutomation re = new RenewalAutomation();
		System.debug('RenewalAutomationQueueBatch.finnish :: Attemping Restart...');

		re.closeJobs();
		
		if (re.queueQueuePendingCount(RenewalAutomation.BATCH_TYPE_RENEWAL) > 0) {
			System.debug('RenewalAutomationQueueBatch.finnish :: New Queue items found, restarting');
			re.startQueueBatch();
		} else {
			System.debug('RenewalAutomationQueueBatch.finnish :: All Queue items processed');
		} 
		
	}

}