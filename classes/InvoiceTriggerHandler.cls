public class InvoiceTriggerHandler {
    
    public static boolean runAfterInsertOnce = true;
    public static boolean runAfterInsertOnce() {
        if (runAfterInsertOnce) {
            runAfterInsertOnce = false;
            return true;
        } else {
            return runAfterInsertOnce;
        }
    }
    public static boolean runAfterUpdateOnce = true;
    public static boolean runAfterUpdateOnce() {
        if (runAfterUpdateOnce) {
            runAfterUpdateOnce = false;
            return true;
        } else {
            return runAfterUpdateOnce;
        }
    }

    public static boolean runBeforeUpdateOnce = true;
    public static boolean runBeforeUpdateOnce() {
        if (runBeforeUpdateOnce) {
            runBeforeUpdateOnce = false;
            return true;
        } else {
            return runBeforeUpdateOnce;
        }
    }
    
    public static String INVOICE_STATUS_POSTED = 'Posted';
    
    public static void onAfterInsert(List<blng__Invoice__c> newInvoices){
        Set<String> invoiceIds = new Set<String>();
        for(blng__Invoice__c invoice: newInvoices){
            
            if(String.isBlank(invoice.SB_Order__c)){
                invoiceIds.add(invoice.Id);
            }
        }
        updateInvoiceWithOrderId(invoiceIds);
        
    }

    // @Rishu populate flag if invoice is consolidated
    public static void onBeforeUpdate(List<blng__Invoice__c> newInvoices, Map<Id, blng__Invoice__c> oldMap){
        Set<String> invoiceIds = new Set<String>();

        for (blng__Invoice__c invoiceObj : newInvoices) {
            blng__Invoice__c oldInvoiceObj = oldMap.get(invoiceObj.Id);
            String oldInvoiceStatus = oldInvoiceObj.blng__InvoiceStatus__c;
            String newInvoiceStatus = invoiceObj.blng__InvoiceStatus__c;
            //if(oldInvoiceStatus != newInvoiceStatus && newInvoiceStatus == INVOICE_STATUS_POSTED){
            //if(oldInvoiceStatus != newInvoiceStatus && newInvoiceStatus == 'Draft'){
                invoiceIds.add(invoiceObj.Id);
            //}
            if(Test.isRunningTest()){
                invoiceIds.add(invoiceObj.Id);
            }
        }

        if(!invoiceIds.isEmpty()){
            AggregateResult[] aggInvoiceOrder = [
                SELECT 
                    blng__Invoice__c invoiceId, 
                    blng__OrderProduct__r.OrderId orderId
                FROM blng__InvoiceLine__c 
                WHERE blng__Invoice__c IN:invoiceIds 
                GROUP BY blng__Invoice__c, blng__OrderProduct__r.OrderId
            ];
            if(!aggInvoiceOrder.isEmpty()){
                Map<String, Boolean> invoiceIdMap = new Map<String, Boolean>();
                List<String> consolidatedInvoiceIds = new List<String>();
                for(AggregateResult aggInvoiceObj : aggInvoiceOrder){
                    String invoiceId = String.valueOf(aggInvoiceObj.get('invoiceId'));
                    if(invoiceIdMap.containsKey(invoiceId)){
                        consolidatedInvoiceIds.add(invoiceId);
                    }
                    invoiceIdMap.put(invoiceId, true);
                }
                for(blng__Invoice__c invoice: newInvoices){
                    for(String consolidatedInvoiceId : consolidatedInvoiceIds){
                        if(consolidatedInvoiceId == invoice.Id){
                            invoice.Consolidated_Invoice__c = true; 
                            break;
                        }
                    } 
                }
            }
        }
    }
    
    public static void onAfterUpdate(List<blng__Invoice__c> newInvoices, Map<Id, blng__Invoice__c> oldMap){
        Set<String> invoiceIds = new Set<String>();
        Set<String> invoiceIdsForLineNumberUpdate = new Set<String>();
        for(blng__Invoice__c invoice: newInvoices){
            
            if(String.isBlank(invoice.SB_Order__c)){
                invoiceIds.add(invoice.Id);
            }
            invoiceIdsForLineNumberUpdate.add(invoice.Id);
        }
        updateInvoiceWithOrderId(invoiceIds);
        updateInvoiceLineNumbers(invoiceIdsForLineNumberUpdate);
    }
    // @Rishu Update Invoice Line Number On Invoice Line if any of the line has Line number not populated
    public static void updateInvoiceLineNumbers(Set<String> invoiceIds){
        System.debug('updateInvoiceLineNumbers: '+ invoiceIds);
        List<blng__InvoiceLine__c> invLines = [
            SELECT 
                Id 
            FROM blng__InvoiceLine__c 
            WHERE blng__Invoice__c IN :invoiceIds AND blng__OrderProduct__r.OrderId != null 
            AND blng__OrderProduct__r.OrderId != '' 
            AND ( Invoice_Line_Number__c = null OR Invoice_Line_Number__c = '') ];
        
        if(!invLines.isEmpty()){
            invLines = [
                SELECT  
                    Id, 
                    blng__Invoice__c, 
                    Invoice_Line_Number__c 
                FROM blng__InvoiceLine__c 
                WHERE blng__Invoice__c IN :invoiceIds AND blng__OrderProduct__r.OrderId != null 
                AND blng__OrderProduct__r.OrderId != '' ORDER by createddate asc];

            Map<String,List<blng__InvoiceLine__c>> invoiceLineMap = new Map<String,List<blng__InvoiceLine__c>>();
            for(blng__InvoiceLine__c il: invLines){
                if (null == invoiceLineMap.get(il.blng__Invoice__c)) {
                    invoiceLineMap.put(il.blng__Invoice__c, new List<blng__InvoiceLine__c>());
                }
                invoiceLineMap.get(il.blng__Invoice__c).add(il);  
            }

            for(String invoiceId: invoiceLineMap.keySet()){
                List<blng__InvoiceLine__c> invLn = invoiceLineMap.get(invoiceId);
                Integer count = 1;
                for(blng__InvoiceLine__c il: invLn){
                    System.debug('count: '+ count);
                    il.Invoice_Line_Number__c = String.valueOf(count);
                    count++;  
                }
                System.debug('invLn:'+invLn);
            }
            
            if(invLines.size() > 0){
                update invLines;
            }
        }
    }
    
    public static void updateInvoiceWithOrderId(Set<String> invoiceIds){
        
        List<blng__InvoiceLine__c> invLnLst = new List<blng__InvoiceLine__c>();
        List<blng__InvoiceLine__c> invLines = [SELECT Id, blng__Invoice__c, blng__OrderProduct__r.OrderId,Invoice_Line_Number__c FROM blng__InvoiceLine__c 
                                               WHERE blng__Invoice__c IN :invoiceIds AND blng__OrderProduct__r.OrderId != null 
                                               AND blng__OrderProduct__r.OrderId != '' AND 
                                               (blng__Invoice__r.SB_Order__c = '' OR blng__Invoice__r.SB_Order__c = null)];
        Map<String, String> invoiceIdToOrderId = new Map<String, String>();
        Map<String,List<blng__InvoiceLine__c>> invoiceLineMap = new Map<String,List<blng__InvoiceLine__c>>();
        for(blng__InvoiceLine__c il: invLines){
            if(!invoiceIdToOrderId.containsKey(il.blng__OrderProduct__r.OrderId) && 
               String.isNotBlank(il.blng__OrderProduct__r.OrderId)){
                   invoiceIdToOrderId.put(il.blng__Invoice__c, il.blng__OrderProduct__r.OrderId);
                   if (null == invoiceLineMap.get(il.blng__Invoice__c)) {
                       invoiceLineMap.put(il.blng__Invoice__c, new List<blng__InvoiceLine__c>());
                   }
                   invoiceLineMap.get(il.blng__Invoice__c).add(il);  
               }
        }
        System.debug('invoiceIdToOrderId: '+ invoiceIdToOrderId);
        System.debug('invoiceLineMap:'+ invoiceLineMap);
        List<blng__Invoice__c> invoicesToBeUpdated = new List<blng__Invoice__c>();
        for(String invoiceId: invoiceIdToOrderId.keySet()){
            invoicesToBeUpdated.add(new blng__Invoice__c(
                Id = invoiceId,
                SB_Order__c = invoiceIdToOrderId.get(invoiceId)
            ));
        }
        /*

        for(String invoiceId: invoiceLineMap.keySet()){
            List<blng__InvoiceLine__c> invLn = invoiceLineMap.get(invoiceId);
            Integer count = 1;
            for(blng__InvoiceLine__c il: invLn){
                if(String.isBlank(il.Invoice_Line_Number__c)){
                    il.Invoice_Line_Number__c = String.valueOf(count);
                    invLnLst.add(il);
                    count++;  
                }
            }
            System.debug('invLnLst:'+invLnLst);
        }
        */
        if(invoicesToBeUpdated.size() > 0){
            update invoicesToBeUpdated;
        }
        /*
        if(invLnLst.size() > 0){
            update invLnLst;
        }
        */
    }
    
    public static void setOverrideBillingPaymentMethod(List<blng__Invoice__c> newInvoices){
        /*   String paymentMethod = '';
Set<String> invoiceIds = new Set<String>();
Map<String,String> invoicePaymentMethodMap = new Map<String,String>();
for(blng__Invoice__c b: newInvoices){
if(b.id != null){
invoiceIds.add(b.Id);
}            
}
System.debug('InvoiceTriggerHandler:setOverrideBillingPaymentMethod:invoiceIds'+invoiceIds);  
If(invoiceIds.size() > 0){   
List<blng__InvoiceLine__c> invoiceLineLst = [SELECT Id,blng__OrderProduct__c,blng__OrderProduct__r.Order.Billing_Payment_Method__c,blng__Invoice__c FROM blng__InvoiceLine__c 
WHERE blng__Invoice__c IN: invoiceIds];
if(invoiceLineLst.size()>0){
for(blng__InvoiceLine__c bl: invoiceLineLst){
paymentMethod = bl.blng__OrderProduct__r.Order.Billing_Payment_Method__c;
if(!String.isBlank(paymentMethod)){
invoicePaymentMethodMap.put(bl.blng__Invoice__c,paymentMethod);
}
}
System.debug('InvoiceTriggerHandler:setOverrideBillingPaymentMethod:paymentMethod'+paymentMethod);  
for(blng__Invoice__c b: newInvoices){
if(invoicePaymentMethodMap.size() > 0 && invoicePaymentMethodMap.get(b.Id) != null){
b.blng__PaymentMethod__c = invoicePaymentMethodMap.get(b.Id);
}
}
}
}*/
    }
    
    
    
}