/**
* Created by hmudunuri on 8/4/20.
*/

public without sharing class SBQuoteRenewalRevenueService {

    public static SBQQ__Quote__c calculateLostRevenue(String quoteId) {
        Double totalLostValue = 0;
        SBQQ__Quote__c quote;
        if (String.isNotBlank(quoteId)) {
            quote = queryQuote(quoteId);
            if (quote != null && quote.SBQQ__Type__c == 'Renewal') {
                List<SBQQ__QuoteLine__c> quoteLines = queryQuoteLines(quoteId);
                if (quoteLines.size() > 0 || Test.isRunningTest()) {
                    //Calculating lost revenue when quantities are downsized during renewals 
                    for (SBQQ__QuoteLine__c line : quoteLines) {
                        if (line.SBQQ__RenewedAsset__c != null && line.SBQQ__EffectiveQuantity__c != 0 && line.SBQQ__Quantity__c < line.SBQQ__PriorQuantity__c && line.SBQQ__Quantity__c != null && line.SBQQ__PriorQuantity__c != null && line.SBQQ__ListPrice__c != null) {
                                totalLostValue = (line.SBQQ__PriorQuantity__c - line.SBQQ__Quantity__c) * line.SBQQ__ListPrice__c;
                        }else if(line.SBQQ__RenewedSubscription__c != null && line.SBQQ__RenewedSubscription__r.SBQQ__ListPrice__c != null && line.SBQQ__RenewedSubscription__r.SBQQ__RenewalQuantity__c  != null && line.SBQQ__RenewedSubscription__r.SBQQ__ProrateMultiplier__c != null && line.SBQQ__Quantity__c < line.SBQQ__RenewedSubscription__r.SBQQ__RenewalQuantity__c) {
                                totalLostValue = (line.SBQQ__RenewedSubscription__r.SBQQ__RenewalQuantity__c - line.SBQQ__Quantity__c) * line.SBQQ__RenewedSubscription__r.SBQQ__ProrateMultiplier__c * line.SBQQ__RenewedSubscription__r.SBQQ__ListPrice__c;
                        }
                    }
                }
                // To calculate the deleted count and revenue
                calculateDeletedRevenue(quote,quoteLines);
                if (totalLostValue != null && totalLostValue > 0 && quote.Downgraded_Renewal_Revenue__c != totalLostValue) {
                    updateQuote(quote,totalLostValue,true);
                }else{
                    updateQuote(quote,0,false);
                }
            }
        }
        return quote;
    }

    public static void updateQuote(SBQQ__Quote__c quote,Double totalLostValue,Boolean hasDowngraded ){
        quote.Downgraded_Renewal_Revenue__c = totalLostValue;
        quote.Has_Downgraded_Renew_Lines__c = hasDowngraded;
        System.debug('SBQuoteRenewalRevenueService:updateQuote:quote Deleted Renewal Revenue'+ quote.Deleted_Renewal_Revenue__c);
        System.debug('SBQuoteRenewalRevenueService:updateQuote:quote Deleted Renewal Count'+ quote.Deleted_Renew_Lines_Count__c);
        System.debug('SBQuoteRenewalRevenueService:updateQuote:quote Downgraded Renewal Revenue'+ quote.Downgraded_Renewal_Revenue__c);
        System.debug('SBQuoteRenewalRevenueService:updateQuote:quote Lost Renewal Revenue'+ quote.Lost_Renewal_Revenue__c);
        System.debug('SBQuoteRenewalRevenueService:updateQuote:quote Lost Revenue Reason'+ quote.Lost_Revenue_Reason__c);
        update quote;
    }

    public static void calculateDeletedRevenue(SBQQ__Quote__c quote,List<SBQQ__QuoteLine__c> quoteLines){
        Set<String> assetIdSet = new Set<String>();
        Set<String> subscriptionIdSet = new Set<String>();
        Set<String> currentAssetIdSet = new Set<String>();
        Set<String> currentSubscriptionIdSet = new Set<String>();
        Map<Id,SBQQ__Subscription__c> subscriptionMap;
        Double listTotal = 0;
        Integer deletedLines = 0;
        //Original_Subscriptions__c contains list of SBQuoteRevenueModel tracked from QCP
        if(String.isNotBlank(quote.Original_Subscriptions__c)){
            List<SBQuoteRevenueModel> quoteRevenueModels = SBQuoteRevenueModel.parse(quote.Original_Subscriptions__c);
            if(quoteRevenueModels !=null && quoteRevenueModels.size()>0 ){
                // Initial loop to figure out what renewed assets and subs are available on the
                // current quote lines
                for(SBQQ__QuoteLine__c line : quoteLines){
                    if(line.SBQQ__RenewedAsset__c != null){
                        currentAssetIdSet.add(line.SBQQ__RenewedAsset__c);
                    }else if(line.SBQQ__RenewedSubscription__c != null){
                        currentSubscriptionIdSet.add(line.SBQQ__RenewedSubscription__c);
                    }
                }
                System.debug('SBQuoteRenewalRevenueService:calculateDeletedRevenue:currentAssetIdSet'+ currentAssetIdSet);
                System.debug('SBQuoteRenewalRevenueService:calculateDeletedRevenue:currentSubscriptionIdSet'+ currentSubscriptionIdSet);
                for(SBQuoteRevenueModel model : quoteRevenueModels){
                    if(model.renewedAssetId != null){
                        assetIdSet.add(model.renewedAssetId);
                    }
                    if(model.renewedSubscriptionId != null){
                        subscriptionIdSet.add(model.renewedSubscriptionId);
                    }
                }
                System.debug('SBQuoteRenewalRevenueService:calculateDeletedRevenue:assetIdSet'+ assetIdSet);
                System.debug('SBQuoteRenewalRevenueService:calculateDeletedRevenue:subscriptionIdSet'+ subscriptionIdSet);
                subscriptionMap = querySubscriptionMap(subscriptionIdSet);
                System.debug('SBQuoteRenewalRevenueService:calculateDeletedRevenue:subscriptionMap'+ subscriptionMap.keySet());
                for(SBQuoteRevenueModel model : quoteRevenueModels){
                    // Calculating price for only deleted assets 
                    if(model.renewedAssetId != null && !currentAssetIdSet.contains(model.renewedAssetId) && model.originalQuantity != null && model.assetListPrice != null){
                        listTotal += model.originalQuantity*model.assetListPrice;
                        deletedLines++;
                    }
                    // Calculating price for only deleted subscriptions
                    if(model.renewedSubscriptionId != null && !currentSubscriptionIdSet.contains(model.renewedSubscriptionId) && subscriptionMap.containsKey(model.renewedSubscriptionId) && subscriptionMap.get(model.renewedSubscriptionId).SBQQ__ListPrice__c != null &&
                            subscriptionMap.get(model.renewedSubscriptionId).SBQQ__RenewalQuantity__c  != null&&
                            subscriptionMap.get(model.renewedSubscriptionId).SBQQ__ProrateMultiplier__c != null){
                        listTotal += subscriptionMap.get(model.renewedSubscriptionId).SBQQ__ListPrice__c *
                                subscriptionMap.get(model.renewedSubscriptionId).SBQQ__RenewalQuantity__c*
                                subscriptionMap.get(model.renewedSubscriptionId).SBQQ__ProrateMultiplier__c;
                        deletedLines++;
                    }
                }
            }
            quote.Deleted_Renew_Lines_Count__c = deletedLines;
            quote.Deleted_Renewal_Revenue__c = listTotal;
            System.debug('SBQuoteRenewalRevenueService:calculateDeletedRevenue:quote Deleted Renewal Revenue'+ quote.Deleted_Renewal_Revenue__c);
            System.debug('SBQuoteRenewalRevenueService:calculateDeletedRevenue:quote Deleted Renewal Count'+ quote.Deleted_Renew_Lines_Count__c);
        }
    }

    public static Map<Id,SBQQ__Subscription__c> querySubscriptionMap(Set<String> subscriptionIdSet){

        return new Map<Id,SBQQ__Subscription__c>([SELECT Id,
        SBQQ__ProrateMultiplier__c,
        SBQQ__ListPrice__c,
        SBQQ__RenewalQuantity__c
        FROM SBQQ__Subscription__c WHERE Id =:subscriptionIdSet]);
    }

    public static SBQQ__Quote__c queryQuote(String quoteId) {

        return [
                SELECT Id,
                        Name,
                        SBQQ__Type__c,
                        Deleted_Renewal_Revenue__c,
                        Downgraded_Renewal_Revenue__c,
                        Deleted_Renew_Lines_Count__c,
                        Has_Downgraded_Renew_Lines__c,
                        Original_Subscriptions__c,
                        Lost_Renewal_Revenue__c,
                        Lost_Revenue_Reason__c
                FROM SBQQ__Quote__c
                WHERE Id = :quoteId
        ];
    }

    public static List<SBQQ__QuoteLine__c> queryQuoteLines(String quoteId) {

        return [
                SELECT Id,
                        SBQQ__RenewedAsset__c,
                        SBQQ__RenewedSubscription__c,
                        SBQQ__ListTotal__c,
                        SBQQ__ListPrice__c,
                        SBQQ__Quantity__c,
                        SBQQ__PriorQuantity__c,
                        SBQQ__EffectiveQuantity__c,
                        SBQQ__RenewedSubscription__r.SBQQ__ListPrice__c,
                        SBQQ__RenewedSubscription__r.SBQQ__RenewalQuantity__c,
                        SBQQ__RenewedSubscription__r.SBQQ__ProrateMultiplier__c
                FROM SBQQ__QuoteLine__c
                WHERE SBQQ__Quote__c = :quoteId
        ];
    }
}