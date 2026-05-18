global with sharing class AccountHierarchy_scheduler implements Schedulable
{
    global void execute(SchedulableContext SC) 
    {
        //Does the parenting of any accounts that show a parent based on D&B company record, 
        //  not yet parented, not in hierarchy status "approved"
        Id idJob = AccountHierarchy_batch.runBatch(1, null, AccountHierarchy_batch.runType.all);
        //Id idJob = AccountHierarchy_batch.runBatch(1, null, AccountHierarchy_batch.runType.reparent);        
    }
}