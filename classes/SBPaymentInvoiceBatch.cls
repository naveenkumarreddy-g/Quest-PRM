global with sharing class SBPaymentInvoiceBatch implements Database.Batchable<sObject>,Database.AllowsCallouts {
    String query = 'SELECT Id,Name'+
        ' FROM blng__Invoice__c'+
        ' WHERE ( blng__DueDate__c = TODAY OR blng__DueDate__c < TODAY)';
        //' AND blng__Order__r.SBQQ__Quote__r.Auto_Payment__c = TRUE';
    public Database.QueryLocator start(Database.BatchableContext BC){
        System.debug('SBPaymentInvoiceBatch:start:query: '+ query);
        return Database.getQueryLocator(query);
    }
   
    public void execute(Database.BatchableContext BC, List<sObject> scope){
        System.debug('SBPaymentInvoiceBatch:execute:scope: '+ scope);
        List<String> invoiceIds = new List<String>();
        for(blng__Invoice__c s : (List<blng__Invoice__c>) scope){
            invoiceIds.add(s.Id); 
        }
        new SBPaymentSchedulerService().paidTodaysPendingInvoices(invoiceIds);
    }
   
    public void finish(Database.BatchableContext BC){
    
    }
}