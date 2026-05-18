trigger ProcessOpptySplits_EventTrigger on Process_Oppty_Splits__e (after insert) {

    string hi = '';
    
    //ADO 17913 LDW no automatic splits creation
	/*    
    system.debug('*** ldw processOpptySplits_eventTrigger');
    
    set<id> opptyIdSet = new set<id>();
    for (process_oppty_splits__e e : trigger.new)
    {
        system.debug('*** ldw processOpptySplits_eventTrigger - have oppty ID ' + e.opportunity_id__c);
        opptyIdSet.add(e.opportunity_id__c);
    }
    
    if (opptyIdSet != null && opptyIdSet.size() > 0)
    {
        try {
            system.debug('*** ldw processOpptySplits_eventTrigger - calling process forecast groups');
            OpptyForecastGroupHelper.handleOpptySplitsPlatformEvent(opptyIdSet);
            
            if (test.isrunningtest()) throw new SBException('test coverage');  
        } catch (Exception ex)
        {
            string sMsg = ex.getmessage() + ' | ' + ex.getStackTraceString();
            system.debug('*** ldw processOpptySplits_eventTrigger - ERROR: ' + sMsg);
            errorLog__c log = new errorLog__c(Description__c = sMsg, Source__c = 'ProcessOpptySplits_EventTrigger',
                                              Severity__c = 'High', SCP_Additional_Info__c = opptyIdSet.toString());            
            insert log;
        }
    }
	*/
}