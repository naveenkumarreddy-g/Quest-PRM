global class SBOrderSelector {

   	//method to retrieve order items and order info based on a order id
    global static List<Order> getOrderDetails(String orderId) {
        List<Order> orderList = new List<Order>();
        orderList = [SELECT Id, Name, AccountId, ContractId, OpportunityId, 
                      SBQQ__Quote__c, Status 
                     FROM Order WHERE Id =: orderId];
        
        return orderList;
    }
    
    
    global static List<OrderItem> getOrderItems(String orderId) {        
		List<OrderItem> orderItemList = [SELECT ID, OrderItemNumber, OrderId, SBQQ__RequiredBy__c,EndDate, Order.Id, Order.Name, Order.AccountId, SBQQ__ContractAction__c,
                                         Order.ContractId, Order.OpportunityId, Order.OrderNumber, Order.CreatedDate,Order.Type__c, Product2.Family, Order.PO_Number__c,
                                         Order.Type, Order.PSOProductCount__c, Order.SBQQ__Quote__r.SBQQ__MasterContract__c, SBQQ__QuoteLine__c, ServiceDate, 
                                         SBQQ__RequiredBy__r.OrderItemNumber,Quantity,
                                         SBQQ__QuoteLine__r.Id, SBQQ__QuoteLine__r.Name, SBQQ__QuoteLine__r.CreatedDate,SBQQ__QuoteLine__r.End_User_Account__c,SBQQ__QuoteLine__r.End_User_Contact__c,
                                         SBQQ__QuoteLine__r.SBQQ__Description__c, SBQQ__QuoteLine__r.SBQQ__DiscountSchedule__c, 
                                         SBQQ__QuoteLine__r.SBQQ__DiscountTier__c, SBQQ__QuoteLine__r.SBQQ__EffectiveStartDate__c, 
                                         SBQQ__QuoteLine__r.SBQQ__EffectiveEndDate__c, SBQQ__QuoteLine__r.SBQQ__EffectiveSubscriptionTerm__c, 
                                         SBQQ__QuoteLine__r.SBQQ__EndDate__c, SBQQ__QuoteLine__r.SBQQ__Group__c, 
                                         SBQQ__QuoteLine__r.SBQQ__ListPrice__c, SBQQ__QuoteLine__r.SBQQ__ListTotal__c,
                                         SBQQ__QuoteLine__r.SBQQ__NetPrice__c, SBQQ__QuoteLine__r.SBQQ__NetTotal__c,
                                         SBQQ__QuoteLine__r.SBQQ__EffectiveQuantity__c, SBQQ__QuoteLine__r.SBQQ__PricingMethod__c,
                                         SBQQ__QuoteLine__r.SBQQ__PriorQuantity__c, SBQQ__QuoteLine__r.SBQQ__Product__c,
                                         SBQQ__QuoteLine__r.SBQQ__ProductCode__c, SBQQ__QuoteLine__r.SBQQ__ProductFamily__c,
                                         SBQQ__QuoteLine__r.SBQQ__ProductName__c, SBQQ__QuoteLine__r.SBQQ__ProrateMultiplier__c,
                                         SBQQ__QuoteLine__r.SBQQ__Quantity__c, SBQQ__QuoteLine__r.SBQQ__StartDate__c,
                                         SBQQ__QuoteLine__r.SBQQ__SubscriptionTerm__c, SBQQ__QuoteLine__r.SBQQ__SubscriptionType__c,
                                         SBQQ__QuoteLine__r.SBQQ__RenewedSubscription__c, 
                                         SBQQ__QuoteLine__r.SBQQ__RenewedSubscription__r.Entitlement_ID__c,
                                         SBQQ__QuoteLine__r.SBQQ__UpgradedSubscription__c,
                                         SBQQ__QuoteLine__r.SBQQ__UpgradedSubscription__r.Entitlement_ID__c,
                                         SBQQ__QuoteLine__r.SBQQ__UpgradedAsset__c,
                                         SBQQ__QuoteLine__r.SBQQ__UpgradedAsset__r.Entitlement_ID__c,                                         
                                         SBQQ__QuoteLine__r.SBQQ__RenewedAsset__c,
                                         SBQQ__QuoteLine__r.SBQQ__RenewedAsset__r.Entitlement_ID__c,                                         
                                         SBQQ__QuoteLine__r.SBQQ__RenewedSubscription__r.SBQQ__Contract__c, 
                                         SBQQ__QuoteLine__r.SBQQ__Product__r.Id, SBQQ__QuoteLine__r.SBQQ__Product__r.Name,
                                         SBQQ__QuoteLine__r.SBQQ__Product__r.Exclude_From__c, SBQQ__QuoteLine__r.SBQQ__Product__r.Type__c,
                                         SBQQ__QuoteLine__r.SBQQ__Product__r.ProductCode, SBQQ__QuoteLine__r.SBQQ__Product__r.Family,
                                         SBQQ__QuoteLine__r.SBQQ__Product__r.Entitlement_Product_Code__c, SBQQ__QuoteLine__r.SBQQ__Product__r.Eval_Product_Code__c,
                                         SBQQ__QuoteLine__r.SBQQ__Product__r.Tenant_Group__c, SBQQ__QuoteLine__r.SBQQ__Product__r.Entitlement_Service__c,
                                         SBQQ__QuoteLine__r.SBQQ__Product__r.Provisioning_Service__c, SBQQ__QuoteLine__r.SBQQ__Product__r.Entitlement_Type__c,
                                         SBQQ__QuoteLine__r.SBQQ__Product__r.SBQQ__SortOrder__c, SBQQ__QuoteLine__r.SBQQ__Product__r.QuantityUnitOfMeasure,
                                         SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Account__c, SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Distributor__c,
                                         SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Partner__c, SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__EndDate__c,
                                         SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__MasterContract__c, SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__SalesRep__c,
										 SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__StartDate__c, SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Type__c,
                                         SBQQ__QuoteLine__r.SBQQ__Quote__c, SBQQ__QuoteLine__r.SBQQ__Product__r.SBQQ__SubscriptionType__c, 
                                         SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Opportunity2__r.SBQQ__RenewedContract__c, 
                                         SBQQ__QuoteLine__r.SBQQ__Product__r.Default_Delivery_Method__c, 
                                         SBQQ__QuoteLine__r.SBQQ__Product__r.Product_Business_Unit__c, 
                                         SBQQ__QuoteLine__r.SBQQ__Product__r.Support_Level__c,
                                         SBQQ__QuoteLine__r.SBQQ__Product__r.Support_Type__c,
                                         SBQQ__QuoteLine__r.SBQQ__Product__r.Support_SKU__c,
                                         SBQQ__QuoteLine__r.SBQQ__Product__r.Track_as_Asset__c,
                                         SBQQ__QuoteLine__r.SBQQ__Product__r.Product_Type__c,
                                         SBQQ__QuoteLine__r.SBQQ__Product__r.SBQQ__AssetConversion__c,
                                         SBQQ__QuoteLine__r.SBQQ__RequiredBy__c,
                                         SBQQ__QuoteLine__r.SBQQ__RequiredBy__r.SBQQ__Product__c,
                                         SBQQ__QuoteLine__r.Adjusted_From__c,
                                         SBQQ__QuoteLine__r.Adjusted_To__c,
                                         SBQQ__QuoteLine__r.Line_Adjustment__c,
                                         SBQQ__QuoteLine__r.SBQQ__Number__c,
                                         SBQQ__QuoteLine__r.Asset__c,
                                         SBQQ__QuoteLine__r.SBQQ__ProductOption__c,
                                         SBQQ__QuoteLine__r.SBQQ__Product__r.Asset_Creation__c,
                                         SBQQ__QuoteLine__r.SBQQ__Product__r.SBQQ__ChargeType__c,
                                         SBQQ__QuoteLine__r.SBQQ__OptionLevel__c,
                                         SBQQ__QuoteLine__r.SBQQ__OptionType__c,
                                         SBQQ__QuoteLine__r.SBQQ__PartnerDiscount__c,
                                         SBQQ__QuoteLine__r.SBQQ__DistributorDiscount__c,
                                         SBQQ__QuoteLine__r.SBQQ__RegularPrice__c,
                                         SBQQ__QuoteLine__r.SBQQ__AdditionalDiscountAmount__c,
                                         SBQQ__QuoteLine__r.SBQQ__Discount__c,
                                         SBQQ__QuoteLine__r.SBQQ__Bundled__c,
                                         SBQQ__QuoteLine__r.SBQQ__Bundle__c,
                                         SBQQ__QuoteLine__r.SBQQ__Quote__r.End_User_Account__c,
                                         SBQQ__QuoteLine__r.SBQQ__Quote__r.End_User_Contact__c,
                                         SBQQ__QuoteLine__r.Quote_Line_Type__c, SBQQ__QuoteLine__r.SBQQ__SegmentIndex__c,
                                         Hardware_Serial_Number__c,
                                         SBQQ__SegmentKey__c, SB_SegmentKey__c,
                                         SBQQ__SegmentIndex__c, SB_SegmentIndex__c 
                                         FROM OrderItem 
                                         WHERE OrderId =: orderId 
										 ORDER BY CreatedDate desc];
        return orderItemList;
    }

}