global class ExpiredQuotes_ResetApprovals_Scheduler implements Schedulable {
    
    global void execute(SchedulableContext c)
    {
        ExpiredQuotes_ResetApprovals_Batch b = new ExpiredQuotes_ResetApprovals_Batch();
        Database.executeBatch(b, 1);
    }
    
}