trigger Quote_Line_Event_Trigger on Quote_Line_Trigger_Event__e (after insert) {

    // TEST CLASS:  QuoteLineQueue_Test
    
    system.debug('Quote_Line_Event_Trigger: entering');
    
    set<id> queueIdSet = new Set<id>();
    for (Quote_Line_Trigger_Event__e e : trigger.new)
    {
        system.debug('Quote_Line_Event_Trigger: have activity id ' + e.activityId__c);
        queueIdSet.add(e.ActivityId__c);
    }
    
    if (queueIdSet.size() > 0) {
        map<id, set<id>> quoteLineIdMap = new map<id, set<id>>();
        list<quote_Line_queue__c> toUpd = [select id, subaction__c, quoteid__c, message__c, QuoteLineIdList__c from quote_line_queue__c
                                           where id in :queueIdSet];

        //22854 don't process it if it was a renewal and we changed the subaction so it's skipped
        
        for (quote_line_queue__c q : toUpd)
        {
            if (!string.isblank(q.QuoteLineIdList__c) && q.subaction__c == QuoteLineQueueHelper.EVENT_CREATE_SALES_CREDIT)
            {
                if (!quoteLineIdMap.containskey(q.quoteId__c))
                    quoteLineIdMap.put(q.quoteId__c, new set<id>());

                system.debug('Quote_Line_Event_Trigger: have quote ' + q.QuoteId__c + ' with quote line list ' + q.QuoteLineIdList__c);
                
                quoteLineIdMap.get(q.quoteId__c).addall((Set<Id>) JSON.deserialize(q.QuoteLineIdList__c, Set<Id>.class));
            }
		}
        
        try {
            if (quotelineIdMap.keyset() != null && quotelineidmap.keyset().size() > 0)
            {
                system.debug('Quote_Line_Event_Trigger: going to process ' + quoteLineIdMap);
            
                QuoteLineTriggerHandler.handleQuoteLinePlatformEvent(quoteLineIdMap);
            } else {
                system.debug('Quote_Line_Event_Trigger: nothing to process');
            }
            
        } catch (Exception ex)
        {
            //Update records with error
            system.debug('Quote_Line_Event_Trigger: exception ' + ex.getmessage() + ' ' + ex.getstacktracestring());
            
            for (quote_line_queue__c q : toUpd)
            {
                q.Message__c = 'Quote_Line_Event_Trigger error: ' + ex.getmessage() + ' ' + ex.getstacktracestring();
            }
            update toUpd;
            return;
        }
        
        //Get error codes to translate
        map<string, string> mdtMap = new map<string, string>();
        for (sb_constant__mdt mdt : [select value__c from sb_constant__mdt 
                                     where module_name__c = 'Quote Line Queue Worker - Error Translate'
                                     order by DeveloperName]) {
            string v = mdt.value__c;
            if (v != null && v.contains('==>'))
            {
                List<String> parts = v.split('==>');
            	if (parts != null && parts.size() == 2)    
                    mdtmap.put(parts[0], parts[1]);
            }
        }
        
        //Mark errors fo reasier retriggering since can't query in message field
        system.debug('sales_credit_event_trigger: successful');
        for (quote_line_queue__c q : toUpd)
        {
            q.Message__c = QuoteLineQueueHelper.platformEventErrorMap.containskey(q.QuoteId__c) ? QuoteLineQueueHelper.platformEventErrorMap.get(q.QuoteId__c) : 'Unknown Status';
			string sMsg = q.message__c + '';
            q.status__c = '';
            
            if (sMsg == 'Processed Successfully (QLPE)') q.status__c = 'Successful';
            else if (q.subaction__c != QuoteLineQueueHelper.EVENT_CREATE_SALES_CREDIT) {
                q.status__c = 'Skipping Renewal';
                q.message__c = 'Skipping Renewal';
            } 
            else {
                for (string lookFor : mdtMap.keyset())
                {
                    if(sMsg.contains(lookFor)) {
                        q.status__c = mdtMap.get(lookFor);
                        break;
                    }
                }
                if (q.status__c == '') q.status__c = 'Other';
            }
        }
        update toUpd;
    }
    
}