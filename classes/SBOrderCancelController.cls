global with sharing class SBOrderCancelController {

    global static Set<String> ORDER_ACTIVATED_STATUS_CODES = new Set<String>{'Activated'};
    
    global SBOrderCancelController(){}
    
    @AuraEnabled
    global static Boolean userHasPermissionForOrderCancellation(){
        return true;
    }
    



    @AuraEnabled
    global static Boolean hasCancelOrderPermission(){
        return FeatureManagement.checkPermission('Create_Order');
    }
    
    @AuraEnabled
    global static Boolean cancelOrder(String orderId, String reason, String oldOrderStatusCode){


        Date cancellationDate = Date.today();
        cancelOrder(orderId, cancellationDate, oldOrderStatusCode);
        
        List<Entitlement> entitlementList = [SELECT Id, StartDate, EndDate, Sales_Order__c, Sales_Order__r.Status,
                                             Subscription__c, AssetId FROM Entitlement WHERE Sales_Order__c  = :orderId];
        cancelEntitlements(entitlementList, cancellationDate);
        
        Set<Id> assetIds = new Set<Id>();
        Set<String> subscriptionIds = new Set<String>();
        for(Entitlement ent: entitlementList){
            if(String.isNotBlank(ent.AssetId)){
                assetIds.add(ent.AssetId);
            }
            if(String.isNotBlank(ent.Subscription__c)){
                subscriptionIds.add(ent.Subscription__c);
            }
        }      
        if(subscriptionIds.size() > 0){
            List<SBQQ__Subscription__c> subscriptions = [SELECT Id,SBQQ__SubscriptionEndDate__c,SBQQ__SubscriptionStartDate__c,SBQQ__StartDate__c,SBQQ__EndDate__c FROM SBQQ__Subscription__c WHERE Id IN:subscriptionIds];
        	SBRebillHelper.cancelSubscriptions(subscriptions, cancellationDate);
        }
        if(assetIds.size() > 0){
            SBRebillHelper.cancelAssets(assetIds);
        }
        //cancelInvoicesIfAny(orderId, cancellationDate, reason);
        cancelContractIfAny(orderId, cancellationDate);


        cancelOpptyIfAny(orderId, cancellationDate, reason, oldOrderStatusCode);
        cancelQuoteIfAny(orderId, cancellationDate, oldOrderStatusCode);
        sendOutCancelEvents(orderId);
        cancelRenewalsIfAny(orderId, cancellationDate, reason, oldOrderStatusCode);
		OpportunityTriggerHandler.CreateRebillInProgress=false;

        return true;
    }
    
    public static void cancelOrder(String orderId, Date endDate, String oldOrderStatusCode) {
        if (String.isNotBlank(orderId)) {
            Order mainOrder = [SELECT Id, EndDate, EffectiveDate FROM Order WHERE Id =: orderId];
            MaintenanceMode.BYPASS = true;
            SBQQ.TriggerControl.disable();
            try {
                if(mainOrder.EffectiveDate == null || mainOrder.EffectiveDate > endDate){
                    endDate = mainOrder.EffectiveDate;
                }    
                List<OrderItem> ois = [SELECT Id, ServiceDate, EndDate, SBQQ__QuoteLine__c, blng__InvoiceRunProcessingStatus__c, SBQQ__Activated__c,
                                       SBQQ__Status__c FROM OrderItem WHERE OrderId =: orderId];
                for(OrderItem oi: ois){
                    if(oi.ServiceDate == null || oi.ServiceDate > endDate){
                        oi.ServiceDate = endDate;
                    }
                    oi.Original_End_Date__c = oi.EndDate;
                    if(oi.EndDate != null && oi.EndDate > endDate){
                    	oi.EndDate = endDate;
                	}
                    if(!(String.isNotBlank(oldOrderStatusCode) && ORDER_ACTIVATED_STATUS_CODES.contains(oldOrderStatusCode))){
                        oi.SBQQ__QuoteLine__c = null;
                    }
                    oi.SBQQ__Activated__c = false;
                    oi.SBQQ__Status__c = 'Draft';
                }
                update ois;
                String orderStatus = SBSettingsHelper.fetchSBConstantValue(GlobalConstant.ORDER_CANCELLATION, GlobalConstant.ORDER_CANCELLED_STATUS);
                if(String.isBlank(orderStatus)){
                    orderStatus = 'Returned';
                }
                Order od = new Order();
                od.Id = orderId;
                od.Status = orderStatus;
                //od.blng__InvoiceBatch__c ='';
                if(mainOrder.EndDate == null || mainOrder.EndDate > endDate){
                	od.EndDate = endDate;
                }
                od.OrderCancelDate__c = endDate;
                update od;
            } finally {
                SBQQ.TriggerControl.enable();
                MaintenanceMode.BYPASS = false;
            }
        }
    }
    
    global static void cancelEntitlements(List<Entitlement> entitlements, Date cancellationDate){
        for (Entitlement ent : entitlements) {
            if (ent.StartDate < cancellationDate) {
                ent.EndDate = cancellationDate.addDays(-1);
            } else {
                ent.EndDate = ent.StartDate;
            }
            if (ent.EndDate < ent.StartDate) {
                ent.EndDate = ent.StartDate;
            }
            ent.Welcome_Email_Sent__c = true; //To make sure we don't send welcome email after cancellation in case they are not sent already
        }
        update entitlements;
    }
    
    global static void cancelInvoicesIfAny(String orderId, Date endDate, String reason){
        List<blng__Invoice__c> invoices = [SELECT Id, blng__PaymentStatus__c, blng__InvoiceStatus__c FROM blng__Invoice__c 
                                           WHERE SB_Order__c = :orderId AND blng__InvoiceStatus__c != 'Cancelled'];
        for(blng__Invoice__c invoice: invoices){
            invoice.blng__InvoiceStatus__c = 'Cancelled';
        }
        update invoices;
    }

    global static void cancelContractIfAny(String orderId, Date endDate){
        List<Contract> contracts = [SELECT Id FROM Contract WHERE SBQQ__Order__c =: orderId];
        for(Contract contract: contracts){
            contract.EndDate = endDate;
           	update contract;
        }
    }
    


    global static void cancelOpptyIfAny(String orderId, Date endDate, String reason, String oldOrderStatusCode){
        Order ord = [SELECT Id, OpportunityId FROM Order WHERE Id =: orderId];
        if(String.isNotBlank(ord.OpportunityId) && !OpportunityTriggerHandler.CreateRebillInProgress){
            cancelOppty(ord.OpportunityId, reason, oldOrderStatusCode);
        }
    }
    
    global static void cancelOppty(String opptyId, String reason, String oldOrderStatusCode){
        //Deactivate oppty only if order's activated, else leave it as is
        if(String.isNotBlank(oldOrderStatusCode) && ORDER_ACTIVATED_STATUS_CODES.contains(oldOrderStatusCode)){


        Opportunity opportunity = new Opportunity(
            Id = opptyId,
            stageName = 'Closed Lost',
            Lost_Reason__c = reason,
            Win_Lost_Comment__c = reason
        );
        MaintenanceMode.BYPASS = true;
        SBQQ.TriggerControl.disable();
        update opportunity;
        SBQQ.TriggerControl.enable();
        MaintenanceMode.BYPASS = false;


        }
    }
    
    global static void cancelQuoteIfAny(String orderId, Date endDate, String oldOrderStatusCode){
        Order ord = [SELECT Id, SBQQ__Quote__c FROM Order WHERE Id =: orderId];
        if(String.isNotBlank(ord.SBQQ__Quote__c)){
            cancelQuote(ord.SBQQ__Quote__c, orderId, oldOrderStatusCode);
        }
    }
    
    global static void cancelQuote(String quoteId, String orderId, String oldOrderStatusCode){
        if(String.isNotBlank(quoteId)){
            List<SBQQ__Quote__c> quotes = [SELECT Id, SBQQ__Status__c FROM SBQQ__Quote__c WHERE Id = :quoteId];
            if(quotes.size() > 0 && !OpportunityTriggerHandler.CreateRebillInProgress){
                SBQQ__Quote__c quote = quotes.get(0);
                //Cancel Order only if order's activated else leave it for order creation
                if(String.isNotBlank(oldOrderStatusCode) && ORDER_ACTIVATED_STATUS_CODES.contains(oldOrderStatusCode)){
                    quote.SBQQ__Status__c = '7 - Cancelled';
                }else{
                	quote.SBQQ__Status__c = '5 - Pending Order Creation';
                    quote.SBQQ__Ordered__c = false;
                }


        MaintenanceMode.BYPASS = true;
        SBQQ.TriggerControl.disable();
        update quote;
        SBQQ.TriggerControl.enable();
        MaintenanceMode.BYPASS = false;


            }
        }
    }
    
    global static void cancelRenewalsIfAny(String orderId, Date cancelledDate, String reason, String oldOrderStatusCode){
        Order ord = [SELECT Id, Contract.SBQQ__RenewalOpportunity__c FROM Order WHERE Id = :orderId];
        if(String.isNotBlank(ord.Contract.SBQQ__RenewalOpportunity__c)){
            cancelOppty(ord.Contract.SBQQ__RenewalOpportunity__c, reason, oldOrderStatusCode);
            String oppId = ord.Contract.SBQQ__RenewalOpportunity__c;
            List<Order> orders = [SELECT Id, SBQQ__Quote__c FROM Order WHERE OpportunityId = :oppId];
            Set<String> quotesCancelled = new Set<String>();
            Map<String, String> quoteCancelledToOrderId = new Map<String, String>();
            for(Order order: orders){
                cancelOrder(order.Id, reason, oldOrderStatusCode);
                if(String.isNotBlank(order.SBQQ__Quote__c)){
                    quotesCancelled.add(order.SBQQ__Quote__c);
                    quoteCancelledToOrderId.put(order.SBQQ__Quote__c, order.Id);


                }
            }
            List<SBQQ__Quote__c> quotesToCancel = [SELECT Id FROM SBQQ__Quote__c WHERE SBQQ__Opportunity2__c = :oppId AND Id NOT IN :quotesCancelled];
            for(SBQQ__Quote__c quote: quotesToCancel){
                cancelQuote(quote.Id, quoteCancelledToOrderId.get(quote.Id), oldOrderStatusCode);
            }
        }
    }
    
    global static void sendOutCancelEvents(String orderId){
        String saasCriteria = PRVEntitlementHelper.getSAASEntCriteria(); 
        String timsCriteria = PRVEntitlementHelper.getTIMSEntCriteria(); 
        String extraQuery = '';
        if(String.isNotBlank(saasCriteria)){
            extraQuery += '('+saasCriteria+')';
        }
        if(String.isNotBlank(timsCriteria)){
            if(String.isNotBlank(extraQuery)){
                extraQuery += ' OR ';
            }
            extraQuery += '('+timsCriteria+')';
        }
        if(String.isNotBlank(extraQuery)){
            extraQuery = '('+extraQuery+')';
        }
        Date todayDate = Date.today();
        String totalQuery = 'SELECT Id FROM Entitlement WHERE Sales_Order__c  = :orderId AND (Status = \'Expired\' OR EndDate <= :todayDate) AND Product__r.Exclude_From__c excludes (\'Provisioning\')';
        if(String.isNotBlank(extraQuery)){
            totalQuery += ' AND '+extraQuery;
        }
        List<Entitlement> entitlementList = Database.query(totalQuery);
        Set<String> entIds= new Set<String>();
        for(Entitlement ent: entitlementList){
            entIds.add(ent.Id);
        }
        List<Entitlement> entitlements = Database.query(PRVEntitlementHelper.getEntSearchQueryForEntitlementIds(entIds));
        SBEntitlementService.publishProvisioningRequestForTrials(entitlements, SBEntitlementConstants.ENTITLEMENT_EVENT_TYPE_CANCEL,
                                                                '', '');
    }
}