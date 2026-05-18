global class RenewalAutomationBatch implements Database.Batchable<sObject>,Database.AllowsCallouts,  Database.Stateful {
    
    global final String Query;
	global Id jobId;
	global String jobType = RenewalAutomation.BATCH_TYPE_RENEWAL;
	global Boolean thresholdCheckDisabled;
	global Renewal_Batch_Job__c job;

    
	global RenewalAutomationBatch(String q, Boolean thresholdDisabled) {

		Query=q;
		this.thresholdCheckDisabled = thresholdDisabled;

		if (this.jobId == null) {
			// create a job record
			this.job = new Renewal_Batch_Job__c();
			this.job.Job_Date__c = DateTime.now();
			this.job.Type__c = this.jobType;
			insert this.job;
			this.jobId = job.Id;
		}

	}

	global RenewalAutomationBatch(String q) {
		this(q, false);
	}
	 

	global Database.QueryLocator start(Database.BatchableContext BC) {

		System.debug(LoggingLevel.DEBUG, 'RenewalAutomationBatch.start');


		// Reload Job
		Renewal_Batch_Job__c[] jobs = [SELECT Id, Started__c, Type__c, Completed__c, Status__c FROM Renewal_Batch_Job__c WHERE Id = :this.jobId LIMIT 1];
		if (jobs.size() ==1 ) {
			this.job = jobs[0];
			// update started if date if blank
			if (this.job.Started__c == null) {
				this.job.Started__c = DateTime.now();
				this.job.Status__c = 'Running';
			}
			
			update this.job;
		}


		return Database.getQueryLocator(query);
	}

	global void execute(Database.BatchableContext BC, List<sObject> scope) {
        if (scope.size() > 0) {
            RenewalAutomation auto = new RenewalAutomation();
            auto.prepare(scope, this.jobId, this.jobType, this.thresholdCheckDisabled);
        }
	}

	global void finish(Database.BatchableContext BC) {

		// atempt to start the queue batch if it is not already running
		RenewalAutomation re = new RenewalAutomation();
		
		re.closeJobs();
		re.startQueueBatch();
		

	}

}