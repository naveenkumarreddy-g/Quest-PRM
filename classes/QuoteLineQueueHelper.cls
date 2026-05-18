public class QuoteLineQueueHelper {

    // Platform Events
    public static final string EVENT_CREATE_SALES_CREDIT = 'CreateSalesCredit';
    public static final string EVENT_PROCESS_SALES_CREDITS = 'ProcessSalesCredits';
    public static final string EVENT_CREATE_FORECAST_GROUPS = 'CreateForecastGroups';
    public static final string EVENT_PROCESS_FORECAST_GROUPS = 'ProcessForecastGroups';

    //Static so I'm not duplicating platform events per quote per transaction.  QLE inserts quote lines in groups based on pack / component
    //  so we can have up to 3 inserts per transaction.  We only need one queue entry and one PE per quote, not 3.
	public static map<id, set<id>> quoteToLinesMap = new map<id, set<id>>();
	public static set<id> quoteIdSet = new set<id>();
    public static map<string, Quote_Line_Queue__c> queueRecsMap = new map<string, Quote_Line_Queue__c>(); // needs to be Quote Id + SUBACTION as key
    public static set<id> qltePublished = new set<id>();
    public static set<id> sctePublished = new set<id>();
    
    //Error handling across the various triggers
    public static map<id, string> platformEventErrorMap = new map<id, string>();
    public static boolean platformEventProcessing = false;
    public static boolean throwTestPlatformEventError = false;    
    public static boolean throwTestPlatformEventDMLError = false;    
    
    // Quote Line Insert - Create new Sales Credit Records.  
    // Creates Quote_Line_Queue__c records then publishes Quote_Line_Trigger_Event__e platform events.
    // 
    public static void handleSalesCreditCreationAsync(map<id, sbqq__quoteline__c> recordsMap, string action) {
        system.debug('QLPE handleSalesCreditCreationAsync');

        map <id, set<id>> newQuoteToLinesMap = new map<id, set<id>>();
        
        //Keep track of all quotes & lines we're processing. QuoteLineQueue record will be one entry per quote for all lines.
        for (sbqq__quoteline__c rec : recordsmap.values()) {
            id quoteId = rec.SBQQ__Quote__c;
            
            //See if already processed in previous pass (static set)
            if (quoteToLinesMap.containskey(quoteId) && quoteToLinesmap.get(quoteId).contains(rec.id)) {
                system.debug('QLPE handleSalesCreditCreationAsync already processed ' + rec.id + ' for quote ' + quoteId);
            } else {
                //Add to "new lines only" map
                if (!newQuoteToLinesMap.containskey(quoteId))
                    newQuoteToLinesMap.put(quoteId, new set<id>());
                
                newQuoteToLinesMap.get(quoteId).add(rec.id);
                system.debug('QLPE handleSalesCreditCreationAsync adding line ' + rec.id + ' for quote ' + quoteId);
                
                //Add to static map for next pass
                if (!quoteToLinesMap.containskey(quoteId))
                    quoteToLinesMap.put(quoteId, new set<id>());
                
                quoteToLinesMap.get(quoteId).add(rec.id);
            }
        }
        
        //Anything new?
        if (newQuoteToLinesMap.size() == 0) {
            system.debug('QLPE handleSalesCreditCreationAsync no new quote lines, exiting');
            return;
        }

        string subAction = EVENT_CREATE_SALES_CREDIT;
        //there's no way to reliably tell if renewal creation is running since it's split into about 20 separate threads
        // so just process all and hope for the best
        if (executionflowutility.RenewalCreationIsRunning || userinfo.getName() == getRenewalCreationUser()) subAction = 'Create: Renewal Is Running....Skip'; 
		
        //Process new lines
        map<id, Quote_Line_Queue__c> toUpsert = new map<id, Quote_Line_Queue__c>();
        for (id quoteId : newQuoteToLinesMap.keyset()) {
            string quoteLines = JSON.serialize(newQuoteToLinesMap.get(quoteId));
            system.debug('QLPE handleSalesCreditCreationAsync have quote lines ' + quoteLines);
            
            //Key for queue records has to include sub type so we get the right one (create sc vs create fg)
            string key = quoteId + '|' + subaction;
            if (!queueRecsMap.containskey(key) && !toUpsert.containskey(quoteId)) {
                system.debug('QLPE handleSalesCreditCreationAsync first entry for quote ' + quoteId);
                toUpsert.put(quoteId, new Quote_Line_Queue__c(QuoteId__c = quoteId, QuoteLineIdList__c = quoteLines, Action__c = action, SubAction__c = subaction));
            } else {
                //Get existing queue record and line ids listed 
                Quote_Line_Queue__c q = (queueRecsMap.containskey(key)) ? queueRecsMap.get(key) : toUpsert.get(quoteId);
                set<id> qlListIdSet = (Set<Id>) JSON.deserialize(q.QuoteLineIdList__c, Set<Id>.class);
                
                //Add new lines to same record
                qlListIdSet.addall(newQuoteToLinesMap.get(quoteId));
                quoteLines = JSON.serialize(qlListIdSet);
                q.QuoteLineIdList__c = quoteLines;
                toUpsert.put(quoteId, q);
                
                system.debug('QLPE handleSalesCreditCreationAsync already had quote line queue for quote ' + quoteId + ' with ids ' + q.QuoteLineIdList__c + ', is updated to ' + quoteLines);
            }
        }

        // Upsert new/existing queue records
        if (toUpsert.size() == 0) {
            system.debug('QLPE handleSalesCreditCreationAsync no queue records to upsert');
        } else {
            system.debug('QLPE handleSalesCreditCreationAsync upserting: ' + toUpsert.values().size() + ' records');
            upsert toUpsert.values();
            
            //Add new/updated records to static list for next pass
            for (Quote_Line_Queue__c q : toUpsert.values())
            {
                string key = q.QuoteId__c + '|' + subaction;
                queueRecsMap.put(key, q);
            }
            
            list<Quote_Line_Trigger_Event__e> toPub = new List<Quote_Line_Trigger_Event__e>();
            for (Quote_Line_Queue__c q : toUpsert.values())
            {
                //See if PE already published.
                if (qltePublished.contains(q.id))
                {
                    system.debug('QLPE handleSalesCreditCreationAsync already published queue quote line queue record ' + q.id);
                } else
                {
                    system.debug('QLPE handleSalesCreditCreationAsync publishing queue quote line queue record ' + q.id);
                    toPub.add(new Quote_Line_Trigger_Event__e(ActivityId__c = q.id, QuoteId__c = q.QuoteId__c, QuoteLineIdList__c = q.QuoteLineIdList__c, 
                                                              Action__c = q.Action__c, SubAction__c = q.SubAction__c));
                    qltePublished.add(q.id);
                }
            }        
            
            //Publish only new records
            if (toPub.size() > 0)
            {
                system.debug('QLPE handleSalesCreditCreationAsync publishing: ' + toPub);
                List<Database.SaveResult> ret = EventBus.publish(toPub);
            } else 
            {
                system.debug('QLPE handleSalesCreditCreationAsync nothing to publish');
            }
        }

    }

	// Quote Changes that need sales credits, Quote Line update that causes new acv type thus new sales credit
	// Creates Quote_Line_Queue__c records then publishes Quote_Line_Trigger_Event__e platform events.
	// 
    public static void handleSalesCreditCreationAsync(set<id> quoteIdSet, string action) {
        system.debug('QLPE handleSalesCreditCreationAsync by quoteId');

        list<Quote_Line_Queue__c> toIns = new List<Quote_Line_Queue__c>();
        
        string subAction = EVENT_CREATE_SALES_CREDIT;
		//there's no way to reliably tell if renewal creation is running since it's split into about 20 separate threads
		// so just process all and hope for the best
        if (executionflowutility.RenewalCreationIsRunning || userinfo.getName() == getRenewalCreationUser()) subAction = 'Process by Set: Renewal Is Running....Skip';

        //Get lines
        map<id, set<id>> quoteToLinesMap = new map<id, set<id>>();
        for (sbqq__quoteline__c ql : [select id, sbqq__quote__c from sbqq__quoteline__c where sbqq__quote__c in :quoteIdSet]){
      		if (!quoteToLinesMap.containskey(ql.sbqq__quote__c))
                quoteToLinesMap.put(ql.sbqq__quote__c, new set<id>());
            quoteToLinesMap.get(ql.SBQQ__Quote__c).add(ql.id);
        }
        
        for (id q : quoteIdSet)
        {
            set<id> ids = quoteToLinesMap.get(q);
            string quoteLines = 'none';
            if (ids != null && ids.size() > 0)
            {
                quoteLines = JSON.serialize(ids);
                
                system.debug('QLPE handleSalesCreditCreationAsync: adding quote' + q);
                toIns.add(new Quote_Line_Queue__c(QuoteId__c = q, Action__c = action, SubAction__c = subAction, QuoteLineIdList__c = quoteLines));
            } else {
                //Skip if we don't have quote lines yet
            }
        }
        
        system.debug('QLPE handleSalesCreditCreationAsync by quoteId: inserting ' + toIns);
        insert toIns;
        
        list<Quote_Line_Trigger_Event__e> toPub = new List<Quote_Line_Trigger_Event__e>();
        for (Quote_Line_Queue__c q : toIns)
        {
            toPub.add(new Quote_Line_Trigger_Event__e(ActivityId__c = q.id, QuoteId__c = q.QuoteId__c, 
                                                     Action__c = q.Action__c, SubAction__c = q.SubAction__c));
        }

        system.debug('QLPE handleSalesCreditCreationAsync by quoteId: publishing ' + toPub);
        List<Database.SaveResult> ret = EventBus.publish(toPub);        
    }
    
    // Quote Line trigger events - Requires Forecst Group recalc.
    // Creates Quote_Line_Queue__c records but no platform events.  Queue records picked up by QuoteLineQueueWorker, consolidated by quote line since
    // we're going to have duplicates.  Worker then can publish just 1 for each quote to platform event.
    // 
    public static void handleForecastGroupCreationAsync(list<sbqq__quoteline__c> records, map<id, sbqq__quoteline__c> oldRecordsMap, string action) {
        system.debug('QLPE handleForecastGroupCreationAsync');
        
        map<id, sbqq__quoteline__c> recsNeedingSalesCredits = new map<id, sbqq__quoteline__c>();
        set<id> newQuoteIdSet = new set<id>();
        
        for (sbqq__quoteline__c rec : records)
        {
            sbqq__quoteline__c oldRec = null;
            if (oldRecordsMap != null && oldRecordsMap.containskey(rec.id))
                oldRec = oldRecordsMap.get(rec.id);
            
            //This has to reflect fields queried in process sales credits
            //LDW 11983 new acv field not old, 18636 credits by acv type.  For quote line delete, old rec is null
            // Fields that can make ACV $ fields populate or zero out:
            //  New:  RS_Renewal_Line_Master__c*, ACV_Sales_Type__c, ACV1__c*
            //  Cross Sell:  RS_Renewal_Line_Master__c*, ACV_Sales_Type__c, ACV1__c*
            //  Upsell: RS_Renewal_Line_Master__c*, SBQQ__Quantity__c, RS_Quantity_Master__c*, Annual_Unit_Price__c*, ACV_Sales_Type__c, ACV1__c*
            //  Renewal: RS_Renewal_Line_Master__c*, ACV1__c*, ACV_Price_Increase__c*, ACV_Upsell__c*
            //  Price Increase: RS_Renewal_Line_Master__c*, Annual_Unit_Price__c*, RS_Annual_Unit_Price_Master__c*, RS_Quantity_Master__c*, SBQQ__Quantity__c
            //  ** RS_Renewal_Line_Master__c = SBQQ__RenewedSubscription__c, RS_Renewal_Line_Override__c
            //  ** ACV1__c = ARR__c, One_Time_Fee__c, Maintenance_Amount__c
            //  ** RS_Quantity_Master__c = RS_Quantity_Override__c, SBQQ__RenewedSubscription__c
            //  ** Annual_Unit_Price__c = SBQQ__NetPrice__c, SBQQ__ProrateMultiplier__c
            //  ** RS_Annual_Unit_Price_Master__c = RS_Annual_Unit_Price_Override__c, SBQQ__RenewedSubscription__c
            //  
            // Plus these that determine how many forecast group records to create per quote line or dollars rolled up to FG:
            //  ACV_Sales_Type__c, Forecast_Group_Product_Category__c*, TCV__c, MRR__c, Renewal_Booking__c*, Sales_Booking__c* 
            //  ** Forecast_Group_Product_Category__c = Quote_Line_Type__c
            //  ** Renewal_Booking__c = sum of "renewal" acv dollar fields
            //  ** Sales_Booking__c = sum of "sales" acv dollar fields
              
            //Field changes that require additional sales credits to be created for new ACV dollar fields
            if (oldRec != null && 
                (Utils.hasChanged(oldRec.ACV_Sales_Type__c, rec.ACV_Sales_Type__c) ||
                 Utils.hasChanged(oldRec.ARR__c, rec.ARR__c) ||
                 Utils.hasChanged(oldRec.Maintenance_Amount__c, rec.Maintenance_Amount__c) ||
                 Utils.hasChanged(oldRec.MRR__c, rec.MRR__c) ||
                 Utils.hasChanged(oldRec.One_Time_Fee__c, rec.One_Time_Fee__c) ||
                 Utils.hasChanged(oldRec.Quote_Line_Type__c, rec.Quote_Line_Type__c) ||
                 Utils.hasChanged(oldRec.RS_Annual_Unit_Price_Override__c, rec.RS_Annual_Unit_Price_Override__c) ||
                 Utils.hasChanged(oldRec.RS_Quantity_Override__c, rec.RS_Quantity_Override__c) ||
                 Utils.hasChanged(oldRec.RS_Renewal_Line_Override__c, rec.RS_Renewal_Line_Override__c) ||
                 Utils.hasChanged(oldRec.SBQQ__NetPrice__c, rec.SBQQ__NetPrice__c) ||
                 Utils.hasChanged(oldRec.SBQQ__NetTotal__c, rec.SBQQ__NetTotal__c) ||
                 Utils.hasChanged(oldRec.SBQQ__ProrateMultiplier__c, rec.SBQQ__ProrateMultiplier__c) ||
                 Utils.hasChanged(oldRec.SBQQ__Quantity__c, rec.SBQQ__Quantity__c) ||
                 Utils.hasChanged(oldRec.SBQQ__RenewedSubscription__c, rec.SBQQ__RenewedSubscription__c) ||
                 Utils.hasChanged(oldRec.TCV__c, rec.TCV__c)))
            {
                system.debug('QLPE handleForecastGroupCreationAsync: adding quote line to sales credit creation ' + rec.id);
                //Send these through the other platform event
                recsNeedingSalesCredits.put(rec.id, rec);
            } else {
                system.debug('QLPE handleForecastGroupCreationAsync: ignoring quote line for sales credit creation ' + rec.id);
            }

            //Field changes that change how many forecast groups we need.  Some are above but after the above, it does a FG recalc
            if (oldRec == null ||  //deleting quote line
                Utils.hasChanged(oldRec.Quote_Line_Type__c, rec.Quote_Line_Type__c) ||
                Utils.hasChanged(oldRec.ARR_Type__c, rec.ARR_Type__c) ||
                Utils.hasChanged(oldRec.TCV__c, rec.TCV__c) ||
                Utils.hasChanged(oldRec.MRR__c, rec.MRR__c) ||
                Utils.hasChanged(oldRec.ACV_Sales_Type__c, rec.ACV_Sales_Type__c)
               )
            {
                id quoteId = rec.SBQQ__Quote__c;
                
                //See if already processed in previous pass (static set)
                if (quoteIdSet.contains(quoteId) || newQuoteIdSet.contains(quoteId)) {
                    system.debug('QLPE handleForecastGroupCreationAsync: already have quote id ' + quoteId);
                } else {
                    //Add to the "new quotes only" set
                    system.debug('QLPE handleForecastGroupCreationAsync: adding quote line to forecast group recalc ' + quoteId);
                    newQuoteIdSet.add(quoteId);
                    
                    //And to the static set for the next pass
                    quoteIdSet.add(quoteId);
                }
            } else {
                system.debug('QLPE handleForecastGroupCreationAsync: ignoring quote line for forecast group updates ' + rec.id);
            }
        }
        
        //Call PE handler to create new sales credits for these dollar field changes
        if (recsNeedingSalesCredits.values().size() > 0)
        {
            handleSalesCreditCreationAsync(recsNeedingSalesCredits, 'QL-Update');
        }

        //If nothing added, exit.  since sets are static they may still have entries from prior passes but ignore those,
        //  only do if we have more.
        if (newQuoteIdSet.size() == 0)
        {
        	system.debug('QLPE handleForecastGroupCreationAsync no new recors to process, exiting');
            return;
        }
        
       string subAction = EVENT_PROCESS_SALES_CREDITS;
		//there's no way to reliably tell if renewal creation is running since it's split into about 20 separate threads
		// so just process all and hope for the best
        if (executionflowutility.RenewalCreationIsRunning || userinfo.getName() == getRenewalCreationUser()) subAction = 'process: Renewal Is Running....Skip';
        
        // Process new lines
        map<id, Quote_Line_Queue__c> toInsert = new map<id, Quote_Line_Queue__c>();        
        for (id quoteId : newQuoteIdSet)
        {
            //See if we already have a queue table record for this quote, either from previous insert update in this same transaction
            //  has to be stored by quote ID + sub action to make sure we get the right one (create sc vs. process fg)
            string key = quoteId + '|' + subAction;
            if (!queueRecsMap.containskey(key))
            {
                system.debug('QLPE handleForecastGroupCreationAsync first entry for quote ' + quoteId);
                toInsert.put(quoteId, new Quote_Line_Queue__c(QuoteId__c = quoteId, Action__c = action, SubAction__c = subAction));
            } else
            {
                //Don't need a duplicate, and don't update becase we don't care about quote lines here
                system.debug('QLPE handleForecastGroupCreationAsync already had quote line queue for quote ' + quoteId + 'and do not need to update');
            }            
        }

        //Insert new queue records
        if (toInsert.size() == 0) {
            system.debug('QLPE handleForecastGroupCreationAsync: no queue records to insert.');
        } else {
            system.debug('QLPE handleForecastGroupCreationAsync: inserting: ' + queueRecsMap.values().size() + ' records');
            insert toInsert.values();
            
            //Add new records to static list for next pass
            for (Quote_Line_Queue__c q : toInsert.values())
            {
                string key = q.QuoteId__c + '|' + subAction;
                queueRecsMap.put(key, q);
            }
            
            /* Handling with continuous queueable job with delay
            list<Sales_Credit_Trigger_Event__e> toPub = new List<Sales_Credit_Trigger_Event__e>();
            for (Quote_Line_Queue__c q : toInsert.values())
            {
                if (sctePublished.contains(q.id)) {
                    system.debug('QLPE handleForecastGroupCreationAsync already published queue quote line queue record ' + q.id);
                } else {
                    system.debug('QLPE handleForecastGroupCreationAsync publishing queue quote line queue record ' + q.id);
                    toPub.add(new Sales_Credit_Trigger_Event__e(ActivityId__c = q.id, QuoteId__c = q.QuoteId__c, 
                                                                Action__c = q.Action__c, SubAction__c = q.SubAction__c));
                    sctePublished.add(q.id);
                }
            }        
            
            if (toPub.size() > 0) {
                system.debug('QLPE handleForecastGroupCreationAsync publishing: ' + toPub);
                List<Database.SaveResult> ret = EventBus.publish(toPub);
            } else {
                system.debug('QLPE handleForecastGroupCreationAsync nothing to publish');
            }
			*/
            
            //Enqueue job (checks to see if already running, if not set to start 1 minute later)
            //QuoteLineQueueWorker_EnqueueJob();
        }
    }
    
    // After Sales Credit platform event, Manual Sales Credit creation / edit - Requires Forecst Group recalc.
    // Creates Quote_Line_Queue__c records but no platform events.  Queue records picked up by QuoteLineQueueWorker, consolidated by quote line since
    // we're going to have duplicates.  Worker then can publish just 1 for each quote to platform event.
    // 
    public static void handleForecastGroupCreationAsync(set<id> quoteIdSet, string action) {
        system.debug('QLPE handleForecastGroupCreationAsync by quoteId');

        list<Quote_Line_Queue__c> toIns = new List<Quote_Line_Queue__c>();
        
        string subAction = EVENT_PROCESS_SALES_CREDITS;
		//there's no way to reliably tell if renewal creation is running since it's split into about 20 separate threads
		// so just process all and hope for the best
        if (executionflowutility.RenewalCreationIsRunning || userinfo.getName() == getRenewalCreationUser()) subAction = 'Process by Set: Renewal Is Running....Skip';

        //Get lines
        map<id, set<id>> quoteToLinesMap = new map<id, set<id>>();
        for (sbqq__quoteline__c ql : [select id, sbqq__quote__c from sbqq__quoteline__c where sbqq__quote__c in :quoteIdSet]){
      		if (!quoteToLinesMap.containskey(ql.sbqq__quote__c))
                quoteToLinesMap.put(ql.sbqq__quote__c, new set<id>());
            quoteToLinesMap.get(ql.SBQQ__Quote__c).add(ql.id);
        }
        
        for (id q : quoteIdSet)
        {
            set<id> ids = quoteToLinesMap.get(q);
            string quoteLines = 'none';
            if (ids != null && ids.size() > 0)
            {
                quoteLines = JSON.serialize(ids);
                
                system.debug('QLPE handleQuoteLineUpdateAsync: adding quote' + q);
                toIns.add(new Quote_Line_Queue__c(QuoteId__c = q, Action__c = action, SubAction__c = subAction, QuoteLineIdList__c = quoteLines));
            } else {
                //Skip if we don't have quote lines yet
            }
        }
        
        system.debug('QLPE handleForecastGroupCreationAsync by quoteId: inserting ' + toIns);
        insert toIns;
    }
    
    public static string getRenewalCreationUser() {
        SB_Constant__mdt b = SB_Constant__mdt.getinstance('QuoteLineQueueWorker_RenewalUser');
        return b.Value__c;
    }
    
    public static void storePlatformError(id qId, string sMsg) {    
        if (throwTestPlatformEventDMLError) sMsg = 'some test message';
        
        if (platformEventErrorMap == null) platformEventErrorMap = new map<id, string>();
        
        if (qId != null) {
            if (!platformEventErrorMap.containskey(qId)) platformEventErrorMap.put(qId, '');
            string m = platformEventErrorMap.get(qId);
            m += sMsg;
            platformEventErrorMap.put(qId, m);
        }
    }

}