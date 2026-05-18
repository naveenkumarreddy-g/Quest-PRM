global class ExpiredQuotes_Renewals_Scheduler { /*} implements Schedulable { */
    
    //
    global void execute(SchedulableContext c)
    {
        ExpiredQuotes_Renewals_Batch b = new ExpiredQuotes_Renewals_Batch();
        Database.executeBatch(b, 10);
    }
    
}