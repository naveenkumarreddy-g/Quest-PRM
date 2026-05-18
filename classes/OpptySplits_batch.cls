global class OpptySplits_batch implements Database.Batchable<sObject> {
    
	public static final String RUNTYPE_BOOKINGS = 'Bookings';
	public static final String RUNTYPE_SPLITS = 'Splits';
    public static final String RUNTYPE_FULL = 'Both';

    public static final string QUERY_BOOKINGS_BYID = 'select id, Bookings_Value__c, Bookings_Value_Copy__c from opportunityLineItem where id in :theIds';
    public static final string QUERY_BOOKINGS = 
        'SELECT id, Bookings_Value__c, Bookings_Value_Copy__c ' +
        		    'FROM OpportunityLineItem ' +
					'where opportunity.closedate >= 2023-02-01 ' +
            		'and opportunity.stagename not in (\'10 - Cancelled\', \'09 - Closed Lost\') ' +
					'and bookings_value__c != 0 and bookings_value__c != null ' +
            		'and (bookings_value_copy__c = 0 or bookings_value_copy__c = null)';
    public static final string QUERY_SPLITS_BYID = 'select id from opportunity where id in :theIds';
    public static final string QUERY_SPLITS = 
        'select id from opportunity ' +
			'where closedate >= 2023-02-01 and stagename not in (\'10 - Cancelled\', \'09 - Closed Lost\') ' +
			'and id not in (select opportunityid from opportunitysplit where splittype.masterlabel = \'Core - Bookings Value\') ' +
			'and Number_of_LineItems__c > 0';
    
	global String runType = '';
    global String Query = '';
    global Set<Id> theIds;
    global integer batchSize = 25;

    //Run modes = bookings (update oppty lines bookings fields where value is missing)
    //			  splits (update oppties where bookings amt has value but oppty has no main bookings split)
    //			  full (runs the above in sequence)
    public static void createBatch_bookingsByIds(set<id> opptyLineIds, integer batchSize) {
        system.debug('*** ldw createBatch_bookingsByIds have ' + opptyLineIds.size() + ' oppties');
        system.debug('Using query ' + QUERY_BOOKINGS_BYID); // query by set of IDs
        
        OpptySplits_batch batchable = new OpptySplits_batch(RUNTYPE_BOOKINGS, QUERY_BOOKINGS_BYID, opptyLineIds);
        Id batchInstanceId = database.executebatch(batchable, batchSize);
    }
    public static void createBatch_bookings(integer batchSize) {
        system.debug('*** ldw createBatch_bookings');
        system.debug('Using query ' + QUERY_BOOKINGS);
        
        OpptySplits_batch batchable = new OpptySplits_batch(RUNTYPE_BOOKINGS, QUERY_BOOKINGS, null);
        Id batchInstanceId = database.executebatch(batchable, batchSize);
    }
    public static void createBatch_splitsByIds(set<id> opptyIds, integer batchSize) {
        system.debug('*** ldw createBatch_splitsByIds have ' + opptyIds.size() + ' oppties');
        system.debug('Using query ' + QUERY_SPLITS_BYID); // query by set of IDs
        
        OpptySplits_batch batchable = new OpptySplits_batch(RUNTYPE_SPLITS, QUERY_SPLITS_BYID, opptyIds);
        Id batchInstanceId = database.executebatch(batchable, batchSize);
    }
    public static void createBatch_splits(integer batchSize) {
        system.debug('*** ldw createBatch_splits');
        system.debug('Using query ' + QUERY_SPLITS);
        
        OpptySplits_batch batchable = new OpptySplits_batch(RUNTYPE_SPLITS, QUERY_SPLITS, null);
        Id batchInstanceId = database.executebatch(batchable, batchSize);
    }
    public static void createBatch_full(integer batchSize) {
        system.debug('*** ldw createBatch_full');
        system.debug('Using query ' + QUERY_BOOKINGS);
        
        OpptySplits_batch batchable = new OpptySplits_batch(RUNTYPE_FULL, QUERY_BOOKINGS, null);
        Id batchInstanceId = database.executebatch(batchable, batchSize);
    }
    
    global OpptySplits_batch(string rt, String q, Set<Id> theSet) {
        system.debug('constructor: rt = ' + rt + ', q = ' + q + ', theSet = ' + theSet);
        
        runType = rt;
        Query=q;
        theIds = theSet;
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC){
        system.debug('start: rt = ' + runType + ', q = ' + Query + ', theSet = ' + theIds);

        return Database.getQueryLocator(Query);
    }   
    
    global void execute(Database.BatchableContext BC, List<SObject> objs) {
        //ADO 17913 LDW no automatic splits creation
    	/*
	   	system.debug('execute: rt = ' + runType + ', q = ' + Query + ', theSet = ' + theIds);
        
        if (objs == null) return;
        
        system.debug('*** ldw oppty splits batch (' + runType + ')- execute - ' + objs.size());
        
        List<errorlog__c> errors = new list<errorlog__c>();  
        
        if (runType == RUNTYPE_BOOKINGS || runType == RUNTYPE_FULL)
        {
            for (opportunityLineItem oli : (List<opportunityLineItem>)objs)
            {
	            system.debug('*** ldw oppty splits batch updating oppty line ' + oli.id + ' ' + oli.Bookings_Value__c + ' ' + oli.Bookings_Value_Copy__c);
                oli.Bookings_Value_Copy__c = 1;
            }
            
            //Update individually to store any errors
            Database.SaveResult [] ret = Database.update(objs, false);

            for (integer i=0; i< ret.size(); i++)
            {
                if (!ret[i].isSuccess())
                {
                    system.debug('*** ldw oppty splits batch updating oppty line - error');
                    for (Database.Error e : ret[i].getErrors())
                    { 
                        system.debug('*** ldw opptySplitsBatch update bookings error ' + e.getMessage());
                        string sMsg = 'Opp Line Id (' + objs[i].id + '): ' + e.getMessage();
                        
                        errorLog__c log = new errorLog__c(Description__c = sMsg, Source__c = 'OpptySplitsBatch (' + runType + ')',
                                                          Severity__c = 'High', Source_Record_Id__c = objs[i].id);
                        errors.add(log);                  
                    }
                }
            } 
            
            if (test.isRunningTest()) errors.add(new errorlog__c(description__c = 'this is a test'));
            
            if (errors != null && errors.size() > 0)
            {
                system.debug('*** ldw opptySplitsBatch update bookings error - errors ' + errors);
                insert errors;
            }             
        }
        else //SPLITS
        {
            List<opportunity> toUpdOppty = new List<opportunity>();
            List<Sbqq__quote__c> toUpdQuote = new list<sbqq__quote__c>();
            
            set<id> theOppties = new set<id>();
            for(opportunity o : (List<opportunity>)objs)
            {
                theOppties.add(o.id);
            }
            
            OpptyForecastGroupHelper.OpptySplitsBatchMode = true;
            OpptyForecastGroupHelper.handleOpptySplitsPlatformEvent(theOppties);
        }
		*/
    }
    
    global void finish(Database.BatchableContext BC) {
		//ADO 17913 LDW no automatic splits creation
	    /*
    
		// Get the ID of the AsyncApexJob representing this batch job from Database.BatchableContext.
		// Query the AsyncApexJob object to retrieve the current job's information.
		ID idJob = BC.getJobId();
		AsyncApexJob apexJob = [SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems, ExtendedStatus
									FROM AsyncApexJob WHERE Id = :idJob];

		// Because of test coverage issues in this class, need to create the 'failure' email message and only
		// send if there is truly a failure.
		// I can't seem to find a way to fail the job from a test.
		Messaging.SingleEmailMessage emailNotify = new Messaging.SingleEmailMessage();
		String[] toAddresses = new String[] {label.AccountRollupErrorEmail};
		emailNotify.setToAddresses(toAddresses);
		emailNotify.setSubject('Oppty Splits Batch (' + runType + ') - Completed with Errors');
		emailNotify.setPlainTextBody(
			'Your opptySplitsBatch request completed, however the job reported ' + apexJob.NumberOfErrors + 
			' errors: ' + apexJob.ExtendedStatus);
			
		// if the job did not complete successfully, then send an email to the job's submitter letting them know that there was a problem.
		if (apexJob.Status == 'Failed')
		{
			Messaging.sendEmail(new Messaging.SingleEmailMessage[] { emailNotify });
		}
        
        system.debug('finish: rt = ' + runType + ', q = ' + Query + ', theSet = ' + theIds);
        
        if (runType == RUNTYPE_FULL && !Test.isRunningTest())
		{
			// run the splits part
            OpptySplits_batch.createBatch_splits(1);
		}
		*/
    }
   
}