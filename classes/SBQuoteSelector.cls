global class SBQuoteSelector {
    
    //method to retrieve quote lines and quote info based on a quote id
    global static List<SBQQ__QuoteLine__c> getQuoteLines(String quoteId) {
        List<SBQQ__QuoteLine__c> quoteLineList = new List<SBQQ__QuoteLine__c>();
        quoteLineList = [SELECT Id, Name, CreatedDate, End_User_Account__c, 
                         SBQQ__Description__c, SBQQ__DiscountSchedule__c, SBQQ__DiscountTier__c, 
                         SBQQ__EffectiveStartDate__c, SBQQ__EffectiveEndDate__c, SBQQ__EffectiveSubscriptionTerm__c,
                         SBQQ__EndDate__c, SBQQ__Group__c, SBQQ__ListPrice__c, SBQQ__ListTotal__c, 
                         SBQQ__NetPrice__c, SBQQ__NetTotal__c, SBQQ__EffectiveQuantity__c, SBQQ__PricingMethod__c, 
                         SBQQ__PriorQuantity__c, SBQQ__Product__c, SBQQ__ProductCode__c, SBQQ__ProductFamily__c, 
                         SBQQ__ProductName__c, SBQQ__ProrateMultiplier__c, SBQQ__Quantity__c, SBQQ__Quote__c, 
                         SBQQ__StartDate__c, SBQQ__SubscriptionTerm__c, SBQQ__SubscriptionType__c,  
                         SBQQ__RenewedSubscription__c, 
                         SBQQ__RenewedSubscription__r.Entitlement_ID__c,
                         SBQQ__UpgradedSubscription__c, 
                         SBQQ__UpgradedSubscription__r.Entitlement_ID__c,
                         SBQQ__UpgradedAsset__c,
                         SBQQ__UpgradedAsset__r.Entitlement_ID__c,                                         
                         SBQQ__RenewedAsset__c, SBQQ__OptionType__c,
                         SBQQ__RenewedAsset__r.Entitlement_ID__c,                                         
                         Adjusted_From__c,
                         Adjusted_To__c,
                         Line_Adjustment__c,
                         SBQQ__RenewedSubscription__r.SBQQ__Contract__c, 
                         SBQQ__Product__r.Id, SBQQ__Product__r.Name, SBQQ__Product__r.ProductCode,                          
                         SBQQ__Product__r.Family, SBQQ__Product__r.Entitlement_Product_Code__c,    
                         SBQQ__Product__r.Eval_Product_Code__c, SBQQ__Product__r.Tenant_Group__c,
                         SBQQ__Product__r.Entitlement_Service__c, SBQQ__Product__r.Provisioning_Service__c,  
                         SBQQ__Product__r.Entitlement_Type__c,   
                         SBQQ__Product__r.SBQQ__SortOrder__c, SBQQ__Product__r.QuantityUnitOfMeasure, 
                         SBQQ__Product__r.Exclude_From__c, SBQQ__Product__r.Type__c,
                          SBQQ__Product__r.SBQQ__SubscriptionType__c, 
                         SBQQ__Product__r.Default_Delivery_Method__c, 
                         SBQQ__Product__r.Product_Business_Unit__c, 
                         SBQQ__Product__r.Support_Level__c,
                         SBQQ__Product__r.Support_Type__c,
                         SBQQ__Product__r.Support_SKU__c,
                         SBQQ__Product__r.Track_as_Asset__c,
                         SBQQ__Product__r.SBQQ__AssetConversion__c,       
                         SBQQ__Quote__r.SBQQ__Account__c, SBQQ__Quote__r.SBQQ__Distributor__c, SBQQ__Quote__r.SBQQ__Partner__c,                         
                         SBQQ__Quote__r.SBQQ__EndDate__c, SBQQ__Quote__r.SBQQ__Opportunity2__c, SBQQ__Quote__r.SBQQ__MasterContract__c, SBQQ__Quote__r.SBQQ__SalesRep__c,
                         SBQQ__Quote__r.SBQQ__StartDate__c, SBQQ__Quote__r.SBQQ__Type__c,SBQQ__SegmentIndex__c, SBQQ__SegmentKey__c,SBQQ__Uplift__c,SBQQ__Quote__r.SBQQ__Status__c,SBQQ__SegmentLabel__c,
                         QuoteDoc_Line_Number__c,QuoteDoc_LineType__c,Parent_Part_Number__c,Term_Prod_Description__c,SaaS_Sub_Prod_Description__c,QuoteDoc_Quantity__c,
                         QuoteDoc_ListPrice__c,QuoteDoc_NetPrice__c,QuoteDoc_NetTotal__c,QuoteDoc_MaintDuration__c,Product_Type2__c,SBQQ__RequiredBy__c,Quote_Line_Type__c 
                         FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c =: quoteId];
        
        return quoteLineList;
    }
    
    global static List<SBQQ__QuoteLine__c> getQuoteLines(String quoteId, List<OrderItem> orderItemList) {
        List<SBQQ__QuoteLine__c> quoteLineList = new List<SBQQ__QuoteLine__c>();
        Set<string> sLines= new Set<string>();
        if(orderItemList.size()>0){
            for(OrderItem Ord: orderItemList)  {
               if(!sLines.contains(Ord.SBQQ__QuoteLine__c)) 
                   sLines.add(Ord.SBQQ__QuoteLine__c);
            }  
        }
        quoteLineList = [SELECT Id, Name, CreatedDate, End_User_Account__c, 
                         SBQQ__Description__c, SBQQ__DiscountSchedule__c, SBQQ__DiscountTier__c, 
                         SBQQ__EffectiveStartDate__c, SBQQ__EffectiveEndDate__c, SBQQ__EffectiveSubscriptionTerm__c,
                         SBQQ__EndDate__c, SBQQ__Group__c, SBQQ__ListPrice__c, SBQQ__ListTotal__c, 
                         SBQQ__NetPrice__c, SBQQ__NetTotal__c, SBQQ__EffectiveQuantity__c, SBQQ__PricingMethod__c, 
                         SBQQ__PriorQuantity__c, SBQQ__Product__c, SBQQ__ProductCode__c, SBQQ__ProductFamily__c, 
                         SBQQ__ProductName__c, SBQQ__ProrateMultiplier__c, SBQQ__Quantity__c, SBQQ__Quote__c, 
                         SBQQ__StartDate__c, SBQQ__SubscriptionTerm__c, SBQQ__SubscriptionType__c,  
                         SBQQ__RenewedSubscription__c, 
                         SBQQ__RenewedSubscription__r.Entitlement_ID__c,
                         SBQQ__UpgradedSubscription__c, 
                         SBQQ__UpgradedSubscription__r.Entitlement_ID__c,
                         SBQQ__UpgradedAsset__c, SBQQ__OptionType__c,
                         SBQQ__UpgradedAsset__r.Entitlement_ID__c,                                         
                         SBQQ__RenewedAsset__c,
                         SBQQ__RenewedAsset__r.Entitlement_ID__c,                                         
                         Adjusted_From__c,
                         Adjusted_To__c,
                         Line_Adjustment__c,
                         SBQQ__RenewedSubscription__r.SBQQ__Contract__c, 
                         SBQQ__Product__r.Id, SBQQ__Product__r.Name, SBQQ__Product__r.ProductCode,                          
                         SBQQ__Product__r.Family, SBQQ__Product__r.Entitlement_Product_Code__c,    
                         SBQQ__Product__r.Eval_Product_Code__c, SBQQ__Product__r.Tenant_Group__c,
                         SBQQ__Product__r.Entitlement_Service__c, SBQQ__Product__r.Provisioning_Service__c,  
                         SBQQ__Product__r.Entitlement_Type__c,   
                         SBQQ__Product__r.SBQQ__SortOrder__c, SBQQ__Product__r.QuantityUnitOfMeasure, 
                         SBQQ__Product__r.Exclude_From__c, SBQQ__Product__r.Type__c,
                          SBQQ__Product__r.SBQQ__SubscriptionType__c, 
                         SBQQ__Product__r.Default_Delivery_Method__c, 
                         SBQQ__Product__r.Product_Business_Unit__c, 
                         SBQQ__Product__r.Support_Level__c,
                         SBQQ__Product__r.Support_Type__c,
                         SBQQ__Product__r.Support_SKU__c,
                         SBQQ__Product__r.Track_as_Asset__c,
                         SBQQ__Product__r.SBQQ__AssetConversion__c,  SBQQ__SegmentIndex__c, SBQQ__SegmentKey__c, SBQQ__SegmentLabel__c,     
                         SBQQ__Quote__r.SBQQ__Account__c, SBQQ__Quote__r.SBQQ__Distributor__c, SBQQ__Quote__r.SBQQ__Partner__c,                         
                         SBQQ__Quote__r.SBQQ__EndDate__c, SBQQ__Quote__r.SBQQ__Opportunity2__c, SBQQ__Quote__r.SBQQ__MasterContract__c, SBQQ__Quote__r.SBQQ__SalesRep__c,
                         SBQQ__Quote__r.SBQQ__StartDate__c, SBQQ__Quote__r.SBQQ__Type__c
                         FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c =: quoteId and Id =: sLines];
        
        return quoteLineList;
    }
}