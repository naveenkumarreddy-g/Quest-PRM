global class SBInvoiceGenerateAndEmailPB {
    @InvocableMethod
    public static void method(blng__Invoice__c[] invoices){
        Set<String> invoiceIds = new Set<String>();

        for(blng__Invoice__c invoice: invoices){
            invoiceIds.add(invoice.Id);
        }
        List<blng__Invoice__c> invoicesLocal = [SELECT Id FROM blng__Invoice__c WHERE Id IN :invoiceIds];
        List<blng__InvoiceLine__c> invoiceLines = [SELECT Id, blng__Invoice__c 
                                                 FROM blng__InvoiceLine__c WHERE blng__Invoice__c IN :invoiceIds 
                                                AND blng__OrderProduct__r.Order.Auto_Payment__c = true 
                                                AND blng__OrderProduct__r.Order.Billing_Payment_Method__c != null 
                                                AND blng__OrderProduct__r.Order.Billing_Payment_Method__c != ''];
        Set<String> invoiceForAutoPay = new Set<String>();
        for(blng__InvoiceLine__c invLine: invoiceLines){
            invoiceForAutoPay.add(invLine.blng__Invoice__c);
            invoiceIds.remove(invLine.blng__Invoice__c);
        }
        // logic to send only single email
        if(invoiceIds.size() > 0){
            SBCongaPDFAttachment.generateAndEmailInvoicesFuture(new List<String>(invoiceIds));
        }
        if(invoiceForAutoPay.size() > 0){
            callPaymentCaptureMethod(new List<String>(invoiceForAutoPay));
        }
    }
    
    @future(callout=true)
    public static void callPaymentCaptureMethod(List<String> paymentProcessInvoiceIds){
        SBPaymentSchedulerService paymentService = new SBPaymentSchedulerService();
        if(paymentProcessInvoiceIds.size() > 0){
            paymentService.paidTodaysPendingInvoices(paymentProcessInvoiceIds);
        }
    }
}