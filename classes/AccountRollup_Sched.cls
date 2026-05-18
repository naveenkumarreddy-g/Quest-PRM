// *********************************************************************************** 
//
//  AccountRollup_Sched
//
//  Desciption:
//
//  This class was created by InSitu Software for Quest Software. It implements the 
//  Schedulable interface and is provided so that the Account Rollup Calc processing 
//  can be scheduled to run on a regular basis. 
//  FOR EXCLUSIVE USE BY Quest Software ONLY
//
//  Test Class:  AccountRollup_Batch_Test (100% on 2/7/2018)
//
//  History:
//  InSitu-TSH  01/10/2018  Original version.
//
// ***********************************************************************************

global with sharing class AccountRollup_Sched implements Schedulable
{
    global void execute(SchedulableContext SC) 
    {
        // Use the static helper method to queue up the 'full' batch job - which consists of 3 separate processing passes initiated in succession.
        Id idJob = AccountRollup_Batch.runAccountRollupBatchFull(0);
    }
}