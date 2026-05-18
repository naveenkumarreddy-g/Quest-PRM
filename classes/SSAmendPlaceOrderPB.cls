global class SSAmendPlaceOrderPB {
	@InvocableMethod
    public static void method(List<Id> quoteId )
    {
        System.debug('SSAmendPlaceOrderPB: quoteIds: '+quoteId);
        List<SBQQ__Quote__c> quotes = [select Id, SS_API_Activity_Id__c, SBQQ__Ordered__c, CC_Cart__c, SBQQ__Status__c from SBQQ__Quote__c where Id IN :quoteId];
        for(SBQQ__Quote__c quote: quotes){
            continueWithOrderPlacement(quote.Id);
        }
    }
    
    public static void continueWithOrderPlacement(String quoteId){
        System.debug('SSAmendPlaceOrderPB: activity: '+quoteId);
        SBQQ__Quote__c quote= [select Id, SS_API_Activity_Id__c, SBQQ__Ordered__c, CC_Cart__c, SBQQ__Status__c from SBQQ__Quote__c where Id =:quoteId LIMIT 1];
        System.debug('SSAmendPlaceOrderPB: quote: '+quote.SS_API_Activity_Id__c);
        SS_API_Activity__c activity = null;
        if(String.isNotBlank(quote.SS_API_Activity_Id__c)){
            activity = [SELECT Id, Activity_Id__c , Job_Type__c, Request_Payload__c, Request_URL__c, Error_Message__c, 
                         Error_Stack_Trace__c, Response_Object_Ids__c, Response_Payload__c, Name, Status__c, X_Ref_Id__c 
                         FROM SS_API_Activity__c WHERE Activity_Id__c =: quote.SS_API_Activity_Id__c LIMIT 1];
        }
        System.debug('SSAmendPlaceOrderPB: activity: '+activity.Activity_Id__c);
        System.debug('SSAmendPlaceOrderPB: activity request: '+activity.Request_Payload__c);
        try{
            quote.SBQQ__Ordered__c = true;
            //quote.SBQQ__Status__c = SSConstants.CPQ_QUOTE_PENDING_ORDER;
            update quote;
            System.debug('SSAmendPlaceOrderPB: Ordered: true');
            List<Order> orders = [SELECT Id FROM Order WHERE SBQQ__Quote__c =: quote.Id ORDER BY CreatedDate DESC];
            System.debug('SSAmendPlaceOrderPB: Orders Created: '+orders);
            String finalResponse = '';
            if(activity != null && activity.Job_Type__c == SSAPIActivityHelper.JOB_TYPE_CART_CHECKOUT){
                SSCartCheckoutAPIModels.ResponseModel response = (SSCartCheckoutAPIModels.ResponseModel)JSON.deserialize(activity.Response_Payload__c, SSCartCheckoutAPIModels.ResponseModel.class);
                if(orders.size() > 0){
                    response.orderId = orders.get(0).Id;
                    response.order = SSUtil.getSObjectUrl(orders.get(0).Id);
                    SSAPIActivityHelper.updateSSJobWithNewObjectId(activity, SSAPIActivityHelper.ORDER_ID, orders.get(0).Id);
                    publishAzureEvents(response.orderId, activity.Activity_Id__c, activity.X_Ref_Id__c);
                }
                finalResponse = JSON.serialize(response, true);
            }else if(activity != null && activity.Job_Type__c == SSAPIActivityHelper.JOB_TYPE_RENEW){
                SSRenewAPIModels.ResponseModel response = (SSRenewAPIModels.ResponseModel)JSON.deserialize(activity.Response_Payload__c, SSRenewAPIModels.ResponseModel.class);
                if(orders.size() > 0){
                    response.message = 'Order Placed';
                    response.orderId = orders.get(0).Id;
                    response.order = SSUtil.getSObjectUrl(orders.get(0).Id);
                    SSAPIActivityHelper.updateSSJobWithNewObjectId(activity, SSAPIActivityHelper.ORDER_ID, orders.get(0).Id);
                    publishAzureEvents(response.orderId, activity.Activity_Id__c, activity.X_Ref_Id__c);
                }
                finalResponse = JSON.serialize(response, true);
            }else if(activity != null){
                SSAmendAPIModels.ResponseModel response = (SSAmendAPIModels.ResponseModel)JSON.deserialize(activity.Response_Payload__c, SSAmendAPIModels.ResponseModel.class);
                if(orders.size() > 0){
                    response.message = 'Order Placed';
                    response.orderId = orders.get(0).Id;
                    response.order = SSUtil.getSObjectUrl(orders.get(0).Id);
                    SSAPIActivityHelper.updateSSJobWithNewObjectId(activity, SSAPIActivityHelper.ORDER_ID, orders.get(0).Id);
                    publishAzureEvents(response.orderId, activity.Activity_Id__c, activity.X_Ref_Id__c);
                }
                finalResponse = JSON.serialize(response, true);
            }
            System.debug('SSAmendPlaceOrderPB: Final Activity Response: '+finalResponse);
            if(String.isNotBlank(finalResponse) && activity != null){
                SSAPIActivityHelper.updateSSJobWithSuccessAndPayload(activity, finalResponse); 
            }
            System.debug('SSAmendPlaceOrderPB: Activity Response Updated: '+activity);           
        }catch(Exception e){
            System.debug('SSAmendPlaceOrderPB: placeOrderError: '+e.getMessage());
            System.debug('SSAmendPlaceOrderPB: placeOrderError: '+e.getStackTraceString());
            if(activity != null){
                SSAPIActivityHelper.updateSSJobWithError(activity, e.getMessage(), e.getStackTraceString());
            }
        }
    }
    
    public static void publishAzureEvents(String orderId, String activityId, String xRefId){
        List<SBProvisioningService.ProvisioningEventModel> azureProvisioningEvents = new List<SBProvisioningService.ProvisioningEventModel>();
        List<Entitlement> entitlements = [SELECT Id, Product__r.Tenant_Group__c, Business_Unit__c FROM Entitlement WHERE Sales_Order__c =: orderId];
        Set<String> tenantGroups = new Set<String>();
        for(Entitlement ent: entitlements){
            if(String.isNotBlank(ent.Product__r.Tenant_Group__c) && !tenantGroups.contains(ent.Product__r.Tenant_Group__c)){
                azureProvisioningEvents.add(new SBProvisioningService.ProvisioningEventModel(ent.Product__r.Tenant_Group__c, ent.Business_Unit__c, SSAPIActivityHelper.RESPONSE_PROVISIONING_EVENT, activityId, SSUtil.getActivityAPI(activityId),
                                                                                                        xRefId));
            }
        }
        if(!azureProvisioningEvents.isEmpty()){
            SBProvisioningHelper.publishAzureServiceBusEventViaQueue(azureProvisioningEvents);
        }      
    }
}