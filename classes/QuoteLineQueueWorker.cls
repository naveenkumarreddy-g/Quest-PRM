public with sharing class QuoteLineQueueWorker implements System.Queueable {

    private final Integer chunkSize;

    public QuoteLineQueueWorker(Integer chunkSize) {
        SB_Constant__mdt b = SB_Constant__mdt.getinstance('QuoteLineQueueWorker_BatchSize');
		
        this.chunkSize = (chunkSize == null || chunkSize <= 0) ? Integer.valueof(b.Value__c) : chunkSize;
        
        system.debug('QuoteLineQueueWorker: chunk = ' + this.chunkSize);
    }

    public void execute(System.QueueableContext qc) {
		System.attachFinalizer(new RescheduleFinalizer(this.chunkSize));
        
        system.debug('QuoteLineQueueWorker: processing');

        List<Quote_Line_Queue__c> toUpdate = new List<Quote_Line_Queue__c>();
       	set<id> uniqueQuoteIds = new set<id>();
        
        // Consolidate to one entry per quote 
        for (Quote_Line_Queue__c row :  [SELECT Id, QuoteId__c, Message__c, Status__c
                                         FROM Quote_Line_Queue__c
                                         WHERE SubAction__c =: QuoteLineQueueHelper.EVENT_PROCESS_SALES_CREDITS
                                         and Status__c not in ('Processing', 'Processed')
                                         ORDER BY CreatedDate ASC limit 10000]) 
        {
            row.Status__c = 'Processed';
            row.Message__c = 'Processed Successfully (worker)';
            toUpdate.add(row);
            
            if (!uniqueQuoteIds.contains(row.QuoteId__c)) {
                uniqueQuoteIds.add(row.QuoteId__c);
                
                system.debug('QuoteLineQueueWorker: added ' + row.QuoteId__c);
            }

            if (uniqueQuoteIds.size() == this.chunkSize) 
                break;
        }

        system.debug('QuoteLineQueueWorker: have ' + uniqueQuoteIds.size() + ' quote ids');

        //Insert new queue rows 
        List<Quote_Line_Queue__c> toInsert = new List<Quote_Line_Queue__c>();
        for (id q : uniqueQuoteIds)
            toInsert.add(new quote_line_queue__c(QuoteId__c = q, status__c = 'New', SubAction__c = QuoteLineQueueHelper.EVENT_CREATE_FORECAST_GROUPS));

        system.debug('QuoteLineQueueWorker: inserting ' + toInsert);
        insert toInsert;
        
		//Do platform events
        system.debug('QuoteLineQueueWorker: adding platform events');
        addPlatformEvents_FG(toinsert);
        
        //Update existing records
        system.debug('QuoteLineQueueWorker: updating queue records');
        update toUpdate;
        
        system.debug('QuoteLineQueueWorker: done');
    }

    public static void addPlatformEvents_FG(List<Quote_Line_Queue__c> recs)
    {
        system.debug('QuoteLineQueueWorker addPlatformEvents_FG');
        
        //Add platform events
        list<Sales_Credit_Trigger_Event__e> toPub = new List<Sales_Credit_Trigger_Event__e>();
        for (Quote_Line_Queue__c q : recs)
        {
            system.debug('QuoteLineQueueWorker addPlatformEvents_FG: publishing queue sales credit record ' + q.id);
            toPub.add(new Sales_Credit_Trigger_Event__e(ActivityId__c = q.id, QuoteId__c = q.QuoteId__c, QuoteLineIdList__c = q.QuoteLineIdList__c, 
                                                      Action__c = q.Action__c, SubAction__c = q.SubAction__c));
        }        
        
        //Publish only new records
        if (toPub.size() > 0)
        {
            system.debug('QuoteLineQueueWorker addPlatformEvents_FG: publishing ' + toPub);
            List<Database.SaveResult> ret = EventBus.publish(toPub);
        } else 
        {
            system.debug('QuoteLineQueueWorker addPlatformEvents_FG: nothing to publish');
        }
    }
    public static void addPlatformEvents_QL(List<Quote_Line_Queue__c> recs)
    {
        system.debug('QuoteLineQueueWorker addPlatformEvents_QL');
        
        //Add platform events
        list<Quote_Line_Trigger_Event__e> toPub = new List<Quote_Line_Trigger_Event__e>();
        for (Quote_Line_Queue__c q : recs)
        {
            system.debug('QuoteLineQueueWorker addPlatformEvents_QL: publishing queue quote line queue record ' + q.id);
            toPub.add(new Quote_Line_Trigger_Event__e(ActivityId__c = q.id, QuoteId__c = q.QuoteId__c, QuoteLineIdList__c = q.QuoteLineIdList__c, 
                                                      Action__c = q.Action__c, SubAction__c = q.SubAction__c));
        }        
        
        //Publish only new records
        if (toPub.size() > 0)
        {
            system.debug('QuoteLineQueueWorker addPlatformEvents_QL: publishing ' + toPub);
            List<Database.SaveResult> ret = EventBus.publish(toPub);
        } else 
        {
            system.debug('QuoteLineQueueWorker addPlatformEvents_QL: nothing to publish');
        }
    }
    
    /**
    * Finalizer runs after the Queueable completes in a separate transaction. [1](https://developer.salesforce.com/docs/atlas.en-us.apexcode.meta.%20%20/apexcode/apex_transaction_finalizers.htm)
    * We use it to schedule the next run 5 minutes later.
    */
    public class RescheduleFinalizer implements System.Finalizer {
        private final Integer chunkSize;
        
        public RescheduleFinalizer(Integer chunkSize) {
            this.chunkSize = chunkSize;
        }
        
        public void execute(System.FinalizerContext ctx) {
            set<string> codeSet = new set<string>();
            
            //Get error types to reprocess
            for (sb_constant__mdt mdt : [select value__c from sb_constant__mdt 
                                         where module_name__c = 'Quote Line Queue Worker - Retrigger'
                                         order by DeveloperName])
            {
                system.debug('QuoteLineQueueWorker finalizer: adding ' +  mdt.value__c + ' for reprocessing');
                codeSet.add(mdt.value__c);
            }
            
            if (codeSet != null && codeSet.size() > 0)
            {
                //Reprocess temporary errors
                list<quote_Line_Queue__c> qlEvents = new list<quote_line_queue__c>();
                list<quote_Line_Queue__c> fgEvents = new list<quote_line_queue__c>();
                for (quote_line_queue__c q : [SELECT Id, QuoteId__c, QuoteLineIdList__c, Action__c, SubAction__c, Status__c, Message__c
                                              FROM Quote_Line_Queue__c
                                              WHERE Status__c in :codeSet
                                              and action__c != 'W-Retrigger'
                                              ORDER BY CreatedDate ASC limit 10000]) 
                {
                    system.debug('QuoteLineQueueWorker finalizer: retrigging ' + q);
                    q.action__c = 'W-Retrigger';
                    q.Status__c = 'Retriggering';
                    q.Message__c = 'Retriggering...';
                    
                    if (q.subaction__c == QuoteLineQueueHelper.EVENT_CREATE_FORECAST_GROUPS)
                        fgEvents.add(q);
                    else if (q.subaction__c == QuoteLineQueueHelper.EVENT_CREATE_SALES_CREDIT)
                        qlEvents.add(q);
                }

                if (fgEvents.size() > 0)
                {
                    system.debug('QuoteLineQueueWorker finalizer: updating ' + fgEvents.size() + ' FG errors');

                    update fgEvents;
                    
                    system.debug('QuoteLineQueueWorker finalizer: adding platform events SC');
                    QuoteLineQueueWorker.addPlatformEvents_FG(fgEvents);
                }
                
                if (qlEvents.size() > 0)
                {
                    system.debug('QuoteLineQueueWorker finalizer: updating ' + qlEvents.size() + ' QL errors');

                    update qlEvents;
                    
                    system.debug('QuoteLineQueueWorker finalizer: adding platform events QL');
                    QuoteLineQueueWorker.addPlatformEvents_QL(qlEvents);
                }                
            }
            
            if (Test.isRunningTest()) return;
            
            //Reschedule
            system.debug('QuoteLineQueueWorker: rescheduling in finalizer');

            SB_Constant__mdt d = SB_Constant__mdt.getinstance('QuoteLineQueueWorker_Delay');
            System.enqueueJob(new QuoteLineQueueWorker(null), Integer.valueOf(d.value__c));
        }
    }

}