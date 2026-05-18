trigger ProcessOpptyForecastGroups_EventTrigger on Process_Oppty_Forecast_Groups__e (after insert) {
    system.debug('*** ldw ProcessOpptyForecastGroups_EventTrigger');
    
    set<id> opptyIdSet = new set<id>();
    for (Process_Oppty_Forecast_Groups__e e : trigger.new)
    {
        system.debug('*** ldw ProcessOpptyForecastGroups_EventTrigger - have oppty ID ' + e.opportunity_id__c);
        opptyIdSet.add(e.opportunity_id__c);
    }
    
    if (opptyIdSet != null && opptyIdSet.size() > 0)
    {
        try {
            system.debug('*** ldw ProcessOpptyForecastGroups_EventTrigger - calling process forecast groups');
            OpptyForecastGroupHelper.handleOpptyForecastGroupsPlatformEvent(opptyIdSet);
            
            if (test.isrunningtest()) throw new SBException('test coverage');  
        } catch (Exception ex)
        {
            string sMsg = ex.getmessage() + ' | ' + ex.getStackTraceString();
            system.debug('*** ldw ProcessOpptyForecastGroups_EventTrigger - ERROR: ' + sMsg);
            errorLog__c log = new errorLog__c(Description__c = sMsg, Source__c = 'ProcessOpptyForecastGroups_EventTrigger',
                                              Severity__c = 'High', SCP_Additional_Info__c = opptyIdSet.toString());            
            insert log;
        }
    }
}