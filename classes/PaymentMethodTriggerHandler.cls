public class PaymentMethodTriggerHandler {
    
    public static void uniqueDefaultPerContactnAccountCombo(Map<Id, blng__PaymentMethod__c> newPaymentMethodsMap) {
        system.debug('uniqueDefaultPerContactnAccountCombo');
        Map<String, String> accAndContactIdToDefaultPmId = new Map<String, String>();
        Set<Id> accountIds = new Set<Id>();
        Set<Id> contactIds = new Set<Id>();
        
        List <blng__PaymentMethod__c> paymentMethods = [
            select id, blng__Active__c, blng__Account__c, Is_Default__c,
            Contact__c from blng__PaymentMethod__c 
            where id in :newPaymentMethodsMap.keySet()
        ];
        
        for (blng__PaymentMethod__c pm : paymentMethods) {
            if(pm.Is_Default__c){
                accAndContactIdToDefaultPmId.put(pm.blng__Account__c+':::'+pm.Contact__c, pm.Id);
                accountIds.add(pm.blng__Account__c);
                contactIds.add(pm.Contact__c);
            }
        }
        
        List<blng__PaymentMethod__c> allOldAutoPayPMs =
            [
                select id, blng__Active__c, blng__Account__c, Is_Default__c,
                Contact__c from blng__PaymentMethod__c 
                where blng__Account__c in :accountIds AND Contact__c IN :contactIds 
                AND Is_Default__c = true AND Id NOT IN :newPaymentMethodsMap.keySet()
            ];
        
        List<blng__PaymentMethod__c> pmsToUpdate = new List<blng__PaymentMethod__c>();
        
        for (blng__PaymentMethod__c pm : allOldAutoPayPMs) {
            if(accAndContactIdToDefaultPmId.containsKey(pm.blng__Account__c+':::'+pm.Contact__c)){
                pm.Is_Default__c = false;
                pmsToUpdate.add(pm);
            }
        }
        
        system.debug('pmsToUpdate ' + pmsToUpdate);
        system.debug('accountIds ' + accountIds);
        system.debug('contactIds ' + contactIds);
        if(pmsToUpdate.size() > 0){
            update pmsToUpdate;
        }
    }
    
    public static void moveOrdersFromPMHoldToNextStatus(List<blng__PaymentMethod__c> paymentMethods){
        Set<String> contactIds = new Set<String>();
        Set<String> accountIds = new Set<String>();
        for(blng__PaymentMethod__c pm: paymentMethods){
            if(String.isNotBlank(pm.Contact__c) &&
               String.isNotBlank(pm.blng__Account__c)){
                   contactIds.add(pm.Contact__c);
                   accountIds.add(pm.blng__Account__c);
               }
        }
        String paymentMethodCC = GlobalConstant.PAYMENT_METHOD_CREDIT_CARD;
        List<blng__PaymentMethod__c> allPMs = [Select id,Contact__c,blng__Account__c, Is_Default__c 
                                               from blng__PaymentMethod__c where 
                                               (Contact__c IN : contactIds AND blng__Account__c IN : accountIds) 
                                               AND blng__PaymentType__c = :paymentMethodCC AND blng__Active__c = true];
        Map<String, String> accIdAndContactIdToPM = new Map<String, String>();
        for(blng__PaymentMethod__c pm: paymentMethods){
            if(String.isNotBlank(pm.Contact__c) &&
               String.isNotBlank(pm.blng__Account__c)){
                   if(!accIdAndContactIdToPM.containsKey(pm.Contact__c+':::'+pm.blng__Account__c) || 
                      pm.Is_Default__c){
                          accIdAndContactIdToPM.put(pm.Contact__c+':::'+pm.blng__Account__c, pm.Id);
                      }
               }
        }
        String orderCCStatus = GlobalConstant.ORDER_STATUS_NO_CREDIT_CARD_ON_FILE;
        List<Order> allOrdersWaitingForCCInfo = [Select Id, Status, Bill_To_Contact__c, Bill_To_Account__c,SBQQ__Quote__c, 
                                                 Type__c, Customer_Interfaced__c, Auto_Payment__c,
                                                 Billing_Payment_Method__c,blng__InvoiceBatch__c
                                                 From Order WHERE Bill_To_Contact__c IN :contactIds AND 
                                                 Bill_To_Account__c IN :accountIds];// AND Status =: orderCCStatus];
        List<Order> toUpdateOrders = new List<Order>();
        for(Order order: allOrdersWaitingForCCInfo){
            String contactIdAccId = order.Bill_To_Contact__c+':::'+order.Bill_To_Account__c;
            if(accIdAndContactIdToPM.containsKey(contactIdAccId)){
                if(order.SBQQ__Quote__c != null && order.Status == orderCCStatus){
                    order.Status = GlobalConstant.ORDER_STATUS_COMPLIANCE_HOLD;
                    order.Billing_Payment_Method__c = accIdAndContactIdToPM.get(contactIdAccId);
                    toUpdateOrders.add(order);
                } else if(order.SBQQ__Quote__c == null){
                    order.Billing_Payment_Method__c = accIdAndContactIdToPM.get(contactIdAccId);
                    order.blng__InvoiceBatch__c = 'Batch 1'; 
                    toUpdateOrders.add(order);  
                }// CRMEHMT-582
                else if(order.Auto_Payment__c && String.isBlank(order.Billing_Payment_Method__c)){
                    order.Billing_Payment_Method__c = accIdAndContactIdToPM.get(contactIdAccId);
                    order.blng__InvoiceBatch__c = 'Batch 1'; 
                    toUpdateOrders.add(order);  
                }
            }
        }
        if(toUpdateOrders.size() > 0){
            update toUpdateOrders;
        }
    }
   
    @future(callout = true)
    public static void callContactAPIForPMChanges(Set<Id> paymentIds){
        string httpResponse = ''; 
        string httpFailresp = '';
        String  reqString = '';
        String callBoomiResp = '';
        List<blng__PaymentMethod__c> payMethods = [SELECT ID,Contact__c,blng__Account__c,Contact__r.SFDC_Contact_Id__c,blng__Account__r.SFDC_Account_ID__c FROM blng__PaymentMethod__c WHERE ID IN: paymentIds];
        for(blng__PaymentMethod__c p: payMethods){           
            reqString = AdhocAccountLocationSync.BuildContRequestString(p.Contact__r.SFDC_Contact_Id__c,p.blng__Account__r.SFDC_Account_ID__c);
            callBoomiResp = AdhocAccountLocationSync.callBoomiAccSync (reqString,'Contact');
            if(callBoomiResp != '200') {
                httpFailresp +='Invalid/Bad Request for Bill To Contact. \n';
            } else {
                httpResponse +='\n Bill To Contact - Interface initiated. \n';  
            }  
        }
    }
    
    
    
      public static void callContactAPIForPMChanges(List<blng__PaymentMethod__c> paymentMethods, Map<Id,blng__PaymentMethod__c> oldMap){
          Set<Id> paymentIds = new Set<Id>();
           for(blng__PaymentMethod__c p: paymentMethods){  
               if(p.Id != null && p.Contact__c != null && p != oldMap.get(p.Id)){
                   paymentIds.add(p.Id);
               }
           }  
          if(paymentIds.size() > 0){
              callContactAPIForPMChanges(paymentIds);
          }
      }
    
       public static void callContactAPIOnPMInsert(List<blng__PaymentMethod__c> paymentMethods){
          Set<Id> paymentIds = new Set<Id>();
           for(blng__PaymentMethod__c p: paymentMethods){  
               if(p.Id != null && p.Contact__c != null){
                   paymentIds.add(p.Id);
               }
           }  
          if(paymentIds.size() > 0){
              callContactAPIForPMChanges(paymentIds);
          }
      }
    
}