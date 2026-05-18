trigger QuoteLineTrigger on SBQQ__QuoteLine__c (before insert , before update , after update, after delete, after insert, before delete ) {

    //Quote line delete will not flow directly to forecast groups.  Will rely on CPQ auto-sync to oppty and drive off oppty line update / delete.
  
    if (!CustomSettings.TriggerSwitch('QuoteLineTrigger').Trigger_Function__c) return;
    
    //19263 Move sales credits to platform event, need to be processed after DLRS rollups
    // ** Quote Line Insert causes quote line queue and quote line trigger event (platform event) to be created
    // Quote Line Trigger: QuoteLineQueueHelper.handleSalesCreditCreationAsync(trigger.newMap, 'QL-Insert');
    // QuoteLineQueueHelper:  toUpsert.put(quoteId, new Quote_Line_Queue__c(QuoteId__c = quoteId, QuoteLineIdList__c = quoteLines, Action__c = 'QL-Insert', SubAction__c = EVENT_CREATE_SALES_CREDIT));
    //						  toPub.add(new Quote_Line_Trigger_Event__e(ActivityId__c = q.id, QuoteId__c = q.QuoteId__c, QuoteLineIdList__c = q.QuoteLineIdList__c, 
    //                                                                  Action__c = q.Action__c, SubAction__c = q.SubAction__c));
    // 
    // ** Quote Line platform event causes sales credits to be created                                                                  
    // Quote Line - Platform Event Listener (Flow): Lightning Flow helper - "CreateSalesCredit" with Quote_Line_Queue__c details
    // Lightning Flow Helper:  QuoteLineTriggerHandler.createProductSalesCredits(quoteLines);
    // 
    // ** Sales Credit Creation causes another Quote Line Queue entry to process those sales credits into forecast groups
    // ProductSalesCreditTrigger: QuoteLineQueueHelper.handleForecastGroupCreationAsync(quoteIdSet, 'PE-Trigger');
    // 		toInsert.put(quoteId, new Quote_Line_Queue__c(QuoteId__c = quoteId, Action__c = action, SubAction__c = EVENT_PROCESS_SALES_CREDITS));
    // 
    // ** Cannot directly use another platform event because we end up with several "process sales credits" lines that will fire too quickly.
    // ** so QuoteLineQueueWorker runs every 5 minutes to consolidate the ProcessSalesCredits queue entries into one CreateForecastGroups queue entry per quote
    // ** we need a delay before updating forecast groups because that triggers oppty, DLRS, account, etc. and blocks renewal creation due to record locking
    // 
    // QuoteLineQueueWorker:  toInsert.add(new quote_line_queue__c(QuoteId__c = q, SubAction__c = QuoteLineQueueHelper.EVENT_CREATE_FORECAST_GROUPS));
    // 						  toPub.add(new Sales_Credit_Trigger_Event__e(ActivityId__c = q.id, QuoteId__c = q.QuoteId__c, QuoteLineIdList__c = q.QuoteLineIdList__c, 
    //                                            Action__c = q.Action__c, SubAction__c = q.SubAction__c));
    // Sales_Credit_Event_Trigger - platform event listener trigger - 
    // 		ProductSalesCreditTriggerHelper.handleSalesCreditPlatformEvent(new list<id>(quoteIdSet));			
    // 			processSalesCredits(quoteIdList);
    if (trigger.isbefore && trigger.isinsert)
    {   
        SBQuoteLineSegmentAllController.fixAmendSegmentDatesForQLBeforeInsert(Trigger.new);
    }
    
    if (trigger.isbefore && trigger.isupdate)
    {   
        SBQuoteHelper.validateQuotelineUpliftSave(Trigger.new);
    }
        
    if (trigger.isafter && trigger.isupdate)
    {   
        system.debug('QLPE QuoteLineTrigger after Update');
        QuoteLineQueueHelper.handleForecastGroupCreationAsync(trigger.new, trigger.oldMap, 'QL-Update');
    }
    else if (trigger.isafter && trigger.isinsert)
    {   
        system.debug('QLPE QuoteLineTrigger after Insert');
        QuoteLineQueueHelper.handleSalesCreditCreationAsync(trigger.newMap, 'QL-Insert');
    } 
    else if (trigger.isafter && trigger.isDelete)
    {   
        system.debug('QLPE QuoteLineTrigger after Delete');
        QuoteLineQueueHelper.handleForecastGroupCreationAsync(trigger.old, null, 'QL-Delete');	//Switch order on delete
    }    
}