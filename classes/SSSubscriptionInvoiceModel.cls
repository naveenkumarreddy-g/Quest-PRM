global class SSSubscriptionInvoiceModel {

    global DateTime billingStartDate {set; get;}
    global DateTime billingEndDate {set; get;}
    global DateTime chargeDate {set; get;}
    global DateTime dueDate {set; get;}
    global String invoiceNumber {set; get;}
    global String invoiceURL {set; get;}
    global String invoiceId {set; get;}
    global Double amount {set; get;}
    global Double tax {set; get;}
    global Double total {set; get;}
    global String invoiceLineId {set; get;}
    global String invoiceLineURL {set; get;}
    
    global SSSubscriptionInvoiceModel(){
        
    }
    
    global SSSubscriptionInvoiceModel(blng__InvoiceLine__c invoiceLine){
        this.billingStartDate = SSUtil.getDateTimeValue(invoiceLine.blng__StartDate__c);
        this.billingEndDate = SSUtil.getDateTimeValue(invoiceLine.blng__EndDate__c);
        this.invoiceNumber = invoiceLine.blng__Invoice__r.Name;
        this.invoiceURL = SSUtil.getSObjectUrl(invoiceLine.blng__Invoice__c);
        this.invoiceId = invoiceLine.blng__Invoice__c;
        this.amount = invoiceLine.blng__Subtotal__c;
        if(invoiceLine.blng__TaxAmount__c != null){
            this.tax = invoiceLine.blng__TaxAmount__c;
        }else{
            this.tax = 0.0;
        }
        this.total = invoiceLine.blng__TotalAmount__c;
        this.invoiceLineId = invoiceLine.Id;
        this.invoiceLineURL = SSUtil.getSObjectUrl(invoiceLine.Id);
        this.chargeDate = SSUtil.getDateTimeValue(invoiceLine.blng__ChargeDate__c);
        this.dueDate = SSUtil.getDateTimeValue(invoiceLine.blng__DueDate__c);
    }
    
}