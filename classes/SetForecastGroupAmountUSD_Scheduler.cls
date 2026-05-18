global class SetForecastGroupAmountUSD_Scheduler implements Schedulable {
    
    global void execute(SchedulableContext c)
    {
        SetForecastGroupAmountUSD_batch b = new SetForecastGroupAmountUSD_batch(1);
        Database.executeBatch(b, 25);
    }
    
}