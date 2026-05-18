public class OrderItemTriggerHandler {
    
    public static boolean triggerEnabled = true;
    
    private static boolean runBeforeInsertOnce = true;
    
    public static boolean runBeforeInsertOnce() {
        if (runBeforeInsertOnce) {
            runBeforeInsertOnce = false;
            return true;
        } else {
            return runBeforeInsertOnce;
        }
    }
    private static boolean runBeforeUpdateOnce = true;
    public static boolean runBeforeUpdateOnce() {
        if (runBeforeUpdateOnce) {
            runBeforeUpdateOnce = false;
            return true;
        } else {
            return runBeforeUpdateOnce;
        }
    }
    
    private static boolean runAfterInsertOnce = true;
    public static boolean runAfterInsertOnce() {
        if (runAfterInsertOnce) {
            runAfterInsertOnce = false;
            return true;
        } else {
            return runAfterInsertOnce;
        }
    }
    
    private static boolean runAfterUpdateOnce = true;
    public static boolean runAfterUpdateOnce() {
        if (runAfterUpdateOnce) {
            runAfterUpdateOnce = false;
            return true;
        } else {
            return runAfterUpdateOnce;
        }
    }
    
    public static void setLegalEntity(List<OrderItem> orderItems, Map<Id, OrderItem> oldOrderItems ){
        List<OrderItem> orderItemLst = new List<OrderItem>();
        
        String taxRule = '';
        String revenueRecognitionRule = '';
        //Order Type --> Hybrid/SAAS
        Map<String,blng__BillingTreatment__c> legalEntityMap = new Map<String,blng__BillingTreatment__c>();
        List<OrderItem> orderItemsLst = [SELECT Id,Order.OrderNumber,Order.RecordType.Name, Order.ShipToLegalEntity__c,product2.ProductCode,Order.Type__c,Product2.blng__TaxRule__c,Order.SBQQ__Quote__c,Order.SBQQ__Quote__r.MSP__c,
                                         product2.blng__RevenueRecognitionRule__c,product2.Product_Type2__c,blng__HoldBilling__c,blng__InvoiceRunProcessingStatus__c,product2.SBQQ__HasConsumptionSchedule__c,Order.Bill_To_Account__c,Order.Bill_To_Contact__c,
                                         Order.SBQQ__PaymentTerm__c,Order.Ship_To_Location__c,Order.Bill_To_Location__c,Quote_Line_Type__c, Order.EffectiveDate  
                                         
                                         FROM OrderItem WHERE OrderId =: orderItems[0].OrderId];
        system.debug('orderitem'+orderItemsLst.size() + orderItemsLst[0].Order.Type__c);
        system.debug('orderItemsLst[0].Order.RecordType.Name'+orderItemsLst.size() + orderItemsLst[0].Order.RecordType.Name);
        
        If(orderItemsLst.size() > 0 && orderItemsLst[0].Order.Type__c != null && (orderItemsLst[0].Order.RecordType.Name != GlobalConstant.ORDER_RT && orderItemsLst[0].Order.RecordType.Name != GlobalConstant.ORDER_RT_PSO)){
            
            List<blng__BillingTreatment__c> billingTreatmentLst = [SELECT Id,blng__BillingRule__c,blng__BillingLegalEntity__c,blng__BillingLegalEntity__r.ShipToLegalEntity__c 
                                                                   FROM blng__BillingTreatment__c WHERE blng__InvoicePlan__c = NULL];
            for(blng__BillingTreatment__c bl: billingTreatmentLst){
                if(bl.blng__BillingLegalEntity__r.ShipToLegalEntity__c != null){
                    legalEntityMap.put(bl.blng__BillingLegalEntity__r.ShipToLegalEntity__c,bl);
                }
            }
            System.debug('OrderItemTriggerHandler:setLegalEntity:legalEntityMap'+legalEntityMap);
            if(legalEntityMap.size() > 0){
                for (OrderItem orderItemInstance : orderItemsLst) {
                    System.debug('OrderItemTriggerHandler:setLegalEntity:orderItemInstance.product2.Product_Type2__c'+orderItemInstance.product2.Product_Type2__c);
                    
                    if(orderItemInstance.product2.Product_Type2__c != null && (orderItemInstance.product2.Product_Type2__c == GlobalConstant.PRODUCT_TYPE_SAAS || 
                                                                               orderItemInstance.product2.Product_Type2__c == GlobalConstant.PRODUCT_TYPE_LICENSESUB)){
                                                                                   System.debug('OrderItemTriggerHandler:setLegalEntity:orderItemInstance.product2.Product_Type2__c>>'+orderItemInstance.product2.blng__RevenueRecognitionRule__c);
                                                                                   taxRule = orderItemInstance.product2.blng__TaxRule__c;
                                                                                   revenueRecognitionRule = orderItemInstance.product2.blng__RevenueRecognitionRule__c;
                                                                               }
                    
                }
                System.debug('OrderItemTriggerHandler:setLegalEntity:revenueRecognitionRule'+revenueRecognitionRule);
                System.debug('OrderItemTriggerHandler:setLegalEntity:taxRule'+taxRule);
                for (OrderItem orderItemInstance : orderItemsLst) {
                    OrderItem oI = New OrderItem();
                    oI.Id = orderItemInstance.Id;
                    if(orderItemInstance.Order.ShipToLegalEntity__c != null){ 
                        if(orderItemInstance.blng__HoldBilling__c == 'No' && orderItemInstance.product2.SBQQ__HasConsumptionSchedule__c == false && !String.isBlank(revenueRecognitionRule)){                  
                            oI.blng__BillingTreatment__c = legalEntityMap.get(orderItemInstance.Order.ShipToLegalEntity__c).Id;                
                            oI.blng__BillingRule__c = legalEntityMap.get(orderItemInstance.Order.ShipToLegalEntity__c).blng__BillingRule__c;
                            oI.blng__InvoiceRunProcessingStatus__c  = GlobalConstant.INVOICE_RUN_STATUS; 
                        }
                        oI.blng__LegalEntity__c = legalEntityMap.get(orderItemInstance.Order.ShipToLegalEntity__c).blng__BillingLegalEntity__c; 
                    }
                    if(!String.isBlank(revenueRecognitionRule) || !String.isBlank(taxRule)){
                        oI.blng__RevenueRecognitionRule__c = revenueRecognitionRule;
                        oI.blng__TaxRule__c = taxRule;
                    }
                    
                    //Set Invoice Grouping One Invoice per Order
                    
                    
                    oI.blng__InvoiceGroupId__c = String.valueOf(orderItemInstance.Order.Bill_To_Account__c) + 
                                                    String.valueOf(orderItemInstance.Order.Bill_To_Contact__c) + 
                                                    String.valueOf(orderItemInstance.Order.SBQQ__PaymentTerm__c) +
                                                    String.valueOf(orderItemInstance.Order.Ship_To_Location__c) + 
                                                    String.valueOf(orderItemInstance.Order.Bill_To_Location__c);

                    oI.blng__InvoiceGrouping__c = GlobalConstant.INVOICE_GROUPING;//'Invoice Group ID';
                    
                    if(orderItemInstance.Quote_Line_Type__c != null && orderItemInstance.Quote_Line_Type__c.equalsIgnoreCase('Forward Maintenance')){
                        oI.blng__OverrideNextBillingDate__c = orderItemInstance.Order.EffectiveDate;
                    }
                    
                    orderItemLst.add(oI);                       
                }
            }
            System.debug('OrderItemTriggerHandler:setLegalEntity:orderItemLst'+orderItemLst);
            If(orderItemLst.size() > 0){
                update orderItemLst;
            }
        }
    }
    
    public static void assignValuesFromQuoteLine(List<OrderItem> orderItems, Map<Id, OrderItem> oldOrderItems ){
        
        Set<Id> quoteLineIds = new Set<Id>();
        
        for (OrderItem orderItemInstance : orderItems) {
            quoteLineIds.add(orderItemInstance.SBQQ__QuoteLine__c);
            
            //RFA-168 : Back Maintenance lines should not contract
            if(String.isNotBlank(orderItemInstance.Quote_Line_Type__c) && orderItemInstance.Quote_Line_Type__c.contains('Back Maint')){
                orderItemInstance.SBQQ__ContractingMethod__c = 'Do Not Contract';
            }
            
            if (orderItemInstance.Billing_Type__c == 'Arrears')
                orderItemInstance.Billing_Date__c = orderItemInstance.ServiceDate.addMonths(1).addDays(-1);
            else   
                orderItemInstance.Billing_Date__c = orderItemInstance.ServiceDate;
            
        }
        
        Map<Id,SBQQ__QuoteLine__c> mQuoteLineIdQuoteLine = new Map<Id,SBQQ__QuoteLine__c>([select Id,Hardware_Fulfillment_Required__c,SBQQ__OptionType__c,SBQQ__Number__c,TaxAmount__c,TotalAmount__c,SBQQ__NetTotal__c from SBQQ__QuoteLine__c where Id=:quoteLineIds]);
        
        for (OrderItem orderItemInstance : orderItems) { 
            SBQQ__QuoteLine__c quoteLine = mQuoteLineIdQuoteLine !=null ? mQuoteLineIdQuoteLine.get(orderItemInstance.SBQQ__QuoteLine__c) : null;
            if (quoteLine != null) {
                orderItemInstance.Total_Amount__c = quoteLine.TotalAmount__c;
                orderItemInstance.Line_Number__c = quoteLine.SBQQ__Number__c;
                orderItemInstance.Hardware_Fulfillment_Required__c = quoteLine.Hardware_Fulfillment_Required__c;
            }
        }
    }
    
    /**
* Collect all the unique order ids from the order items and process the order type
*/
    public static void assignOrderType(List<OrderItem> orderItems) {
        
        Set<Id> orderIds = new Set<Id>();
        
        for(OrderItem o : orderItems){
            orderIds.add(o.OrderId);
        }
        System.debug(LoggingLevel.DEBUG, 'OrderItemTriggerHandler.assignOrderType :: orderIds = ' + orderIds);
        
        if (!System.isBatch() && !System.isFuture()) {
            setOrderType(orderIds);
        }
        
        
    }
    
    @future
    public static void setOrderType(Set<Id> orderId) {
        Map<String, RecordType> orderRtMap = new Map<String,RecordType>();
        List<Order> orders = [SELECT Id, PSOProductCount__c, LicenseProductCount__c FROM Order WHERE Id IN :orderId];
        System.debug(LoggingLevel.DEBUG, 'OrderItemTriggerHandler.setOrderType :: orders = ' +orders);
        for (Order order : orders) {
            if (order.PSOProductCount__c > 0) {
                order.Type__c = GlobalConstant.ORDER_TYPE_PROF_SERVICE;
                
                orderRtMap = OrderTriggerHandler.getRecordTypesByName('Order');
                order.RecordTypeId = orderRtMap.get(GlobalConstant.ORDER_RT_PSO).Id;
                
            } 
        }
        
        System.debug(LoggingLevel.DEBUG, 'OrderItemTriggerHandler.assignOrderType :: orders (update) = ' + orders);
        update orders;
    }
    
    /**
     * Update order status to Pending Fullfilment if Serial number populated on all Hardware Order Item
     */
    public static void updateOrderStatusForHardware(List<OrderItem> orderItems, Map<Id, OrderItem> oldOrderItems ){        
        
        Set<Id> orderIdswHW = new Set<Id>();
        Set<Id> orderIdswoHW = new Set<Id>();
        List<Order> orderToUpdate = new List<Order>();
        Set<Id> orderIds = new Set<Id>();
        for(OrderItem objItem : orderItems){
            if(!String.isBlank(objItem.Hardware_Serial_Number__c) && oldOrderItems.get(objItem.Id) != null && objItem.Hardware_Serial_Number__c != oldOrderItems.get(objItem.Id).Hardware_Serial_Number__c){
                orderIds.add(objItem.OrderId);
            }
        }
        if(orderIds.size() > 0){
            System.debug('OrderItemTriggerHandler:updateOrderStatusForHardware:orderIds' + orderIds);
            List<OrderItem> hardwareItems = [SELECT ID,Hardware_Serial_Number__c,OrderId,Order.blng__InvoiceBatch__c FROM OrderItem WHERE OrderId IN:orderIds AND Hardware_Fulfillment_Required__c = true];
            Map<Id, String> orderBatchMap = new Map<Id, String>();

            for(OrderItem objItem : hardwareItems){
                if (objItem.Order!=null && objItem.Order.blng__InvoiceBatch__c!=null)
                    orderBatchMap.put(objItem.OrderId, objItem.Order.blng__InvoiceBatch__c);

                if(!String.isBlank(objItem.Hardware_Serial_Number__c) && oldOrderItems.get(objItem.Id) != null && objItem.Hardware_Serial_Number__c != oldOrderItems.get(objItem.Id).Hardware_Serial_Number__c){
                    orderIdswHW.add(objItem.OrderId);
                } else if(String.isBlank(objItem.Hardware_Serial_Number__c)){
                    orderIdswoHW.add(objItem.OrderId);
                } 
            }
            System.debug('OrderItemTriggerHandler:updateOrderStatusForHardware:orderIdswHW' + orderIdswHW.size());
            System.debug('OrderItemTriggerHandler:updateOrderStatusForHardware:orderIdswoHW' + orderIdswoHW.size());
            
            if(orderIdswHW.size() > 0 && orderIdswoHW.size() == 0){           
                for(Id ord: orderIdswHW){
                    Order od = new Order();
                    od.Id = ord; 
                    od.Hardware_Fulfillment_Completed__c = true;

                    if (orderBatchMap.containsKey(ord) && orderBatchMap.get(ord) == 'Pending Hardware Fulfillment')
                        od.blng__InvoiceBatch__c='Batch 1';

                    orderToUpdate.add(od);
                }
            }
            
            if(orderToUpdate.size() > 0){
                update orderToUpdate;
                //call Bhoomi For Hardware Order Sync
                HardwareOrderSyncAPI.callHWOrderSyncAPI(orderToUpdate[0].Id);
            }
        } 
    }

}