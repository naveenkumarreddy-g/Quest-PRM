trigger Sales_Credit_Event_Trigger on Sales_Credit_Trigger_Event__e (after insert) {

    // TEST CLASS:  QuoteLineQueue_Test
    
    system.debug('sales_credit_event_trigger: entering');
    
    set<id> queueIdSet = new Set<id>();
    for (Sales_Credit_Trigger_Event__e e : trigger.new)
    {
        system.debug('sales_credit_event_trigger: have activity id ' + e.activityId__c);
        queueIdSet.add(e.ActivityId__c);
    }
    
    if (queueIdSet.size() > 0) {
        set<id> quoteIdSet = new set<id>();
        list<quote_Line_queue__c> toUpd = [select id, quoteid__c, message__c from quote_line_queue__c
                                     where id in :queueIdSet];
        
        for (quote_line_queue__c q : toUpd)
        {
            system.debug('sales_credit_event_trigger: have quote id ' + q.QuoteId__c);
            quoteIdSet.add(q.quoteId__c);
		}
        
        try {
            system.debug('sales_credit_event_trigger: going to process ' + quoteIdSet);
            
            ProductSalesCreditTriggerHelper.handleSalesCreditPlatformEvent(new list<id>(quoteIdSet));
        } catch (Exception ex)
        {
            //Update records with error
            system.debug('sales_credit_event_trigger: exception ' + ex.getmessage() + ' ' + ex.getstacktracestring());
            
            for (quote_line_queue__c q : toUpd)
            {
                q.Message__c = 'Sales_Credit_Event_Trigger error: ' + ex.getmessage() + ' ' + ex.getstacktracestring();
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
            
            if (sMsg == 'Processed Successfully (SCPE)') 
                q.status__c = 'Successful';
            else {
                for (string lookFor : mdtMap.keyset())
                {
                    if(sMsg.contains(lookFor)) {
                        q.status__c = mdtMap.get(lookFor);
                        break;
                    }
                }
            }
            if (q.status__c == '') q.status__c = 'Other';
        }
        update toUpd;
    }
}