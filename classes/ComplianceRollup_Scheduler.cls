global class ComplianceRollup_Scheduler implements Schedulable {
    
    global void execute(SchedulableContext c)
    {
        //batch size, number of days past
        ComplianceRollup_Batch.runComplianceRollupBatchFull(0);
    }
    
}