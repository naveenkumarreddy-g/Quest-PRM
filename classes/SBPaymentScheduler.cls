global with sharing class SBPaymentScheduler implements Schedulable {
    global void execute(SchedulableContext sc) {
        SBPaymentInvoiceBatch paymentInvoiceBatchObj = new SBPaymentInvoiceBatch(); 
        Database.executebatch(paymentInvoiceBatchObj, 5);
    }
}