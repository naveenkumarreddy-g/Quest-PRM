global with sharing class SBFailedPaymentNotificationScheduler implements Schedulable {
    global void execute(SchedulableContext sc) {
        SBFailedPaymentNotificationBatch failedPaymentBatchObj = new SBFailedPaymentNotificationBatch(); 
        Database.executebatch(failedPaymentBatchObj, 5);
    }
}