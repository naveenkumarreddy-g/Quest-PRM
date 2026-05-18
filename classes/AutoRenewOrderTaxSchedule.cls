global class AutoRenewOrderTaxSchedule implements Schedulable {
//Test Class: AutoOrderTaxSchedule_Test
   global void execute(SchedulableContext ctx) { 
       AutoRenewOrderTaxBatch batchObject = new AutoRenewOrderTaxBatch(); 
       Id batchId = Database.executeBatch(batchObject, 1); 
       system.debug('AutoRenewOrderTaxSchedule:: batch job id: '+ batchId+', started @ : '+ system.now());
   } 
}