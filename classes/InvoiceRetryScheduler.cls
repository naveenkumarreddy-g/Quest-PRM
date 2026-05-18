global without sharing class InvoiceRetryScheduler implements Schedulable{

    global void execute(SchedulableContext ctx) {
        Id batchJobId = Database.executeBatch(new InvoiceRetryPostingBatch(), 1);
    } 

}