global  class AutoRenewalOrderScheduler  implements Schedulable{
    //Test class: AutoOrderSchedule_Test
 global void execute(SchedulableContext SC){   
       AutoRenewalOrderBatch batchObject = new AutoRenewalOrderBatch(); 
       Id batchId = Database.executeBatch(batchObject, 1); 
       system.debug('AutoRenewalOrderScheduler: batch job id: '+ batchId+', started @ : '+ system.now());
    }
}