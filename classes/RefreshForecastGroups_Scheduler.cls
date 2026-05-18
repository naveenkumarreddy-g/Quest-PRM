global class RefreshForecastGroups_Scheduler implements Schedulable {
    
    global void execute(SchedulableContext c)
    {
        RefreshForecastGroups_batch.createbatch();
    }
    
}