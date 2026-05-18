@isTest(seeAllData=false)
public class ProcessOpptyFG_EventTriggerTest {

    private static testmethod void test1()
    {
        Process_Oppty_Forecast_Groups__e evt = new Process_Oppty_Forecast_Groups__e(Opportunity_Id__c = '006000000000000000');
        List<Process_Oppty_Forecast_Groups__e> eventsToInsert = new list<Process_Oppty_Forecast_Groups__e>();
        eventsToInsert.add(evt);
        
        test.starttest();
        
        List<Database.SaveResult> ret = EventBus.publish(eventsToInsert);
            
        test.stoptest();
    }
    
}