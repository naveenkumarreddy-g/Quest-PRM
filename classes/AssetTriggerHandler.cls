public class AssetTriggerHandler {
	
	public static void setEntitlementOnAsset(List<Asset> newAssetLst){
		System.debug('AssetTriggerHandler:setEntitlementOnAsset'+newAssetLst);
		List<String>quoteLineLst = new List<String>();
		Map<Id,Id> quoteLineEntitlementMap = new Map<Id,Id>();
		Map<Id,Id> quoteLineOrderMap = new Map<Id,Id>();
		List<Entitlement> entitlementLst = new List<Entitlement>();
		for(Asset a: newAssetLst){
			if(a.SBQQ__QuoteLine__c != null){
				quoteLineLst.add(a.SBQQ__QuoteLine__c);
			}
		} 
		if(quoteLineLst.size() > 0){
			entitlementLst = [SELECT Id,Quote_Line__c,Sales_Order__c FROM Entitlement WHERE Quote_Line__c IN:quoteLineLst];
			if(entitlementLst.size() > 0){
				for(Entitlement ent: entitlementLst){
					quoteLineEntitlementMap.put(ent.Quote_Line__c,ent.Id);
					quoteLineOrderMap.put(ent.Quote_Line__c,ent.Sales_Order__c);
				}
				for(Asset a: newAssetLst){
					a.Entitlement_ID__c = quoteLineEntitlementMap.get(a.SBQQ__QuoteLine__c);
					a.Original_License_Order__c = quoteLineOrderMap.get(a.SBQQ__QuoteLine__c);
				}
			}
		}
		System.debug('AssetTriggerHandler:setEntitlementOnAsset'+newAssetLst);
	}
	
	public static void updateAssetOnEntitlement(List<Asset> newAssetLst) {

		System.debug('AssetTriggerHandler:updateAssetOnEntitlement - newAssetLst ' + newAssetLst);
		Map<String, String> orderItemAssetMap = new Map<String, String>();

		for (Asset ast : newAssetLst)
			if (ast.SBQQ__OrderProduct__c != null)
				orderItemAssetMap.put(ast.SBQQ__OrderProduct__c, ast.Id);

		if (orderItemAssetMap.size() > 0 ) {

			System.debug('AssetTriggerHandler:updateAssetOnEntitlement - orderItemAssetMap ' + orderItemAssetMap);
			List<Entitlement> entitlementLst = [SELECT Id, AssetId, Sales_Order_Item__c FROM Entitlement WHERE Sales_Order_Item__c =: orderItemAssetMap.keySet()]; 
			System.debug('AssetTriggerHandler:updateAssetOnEntitlement - entitlementLst ' + entitlementLst);

			if (!entitlementLst.isEmpty()) {
				for (Entitlement ent: entitlementLst) {
					ent.AssetId = orderItemAssetMap.get(ent.Sales_Order_Item__c);
				}
				update entitlementLst;
			}
		}
	}
	
	public static void renewPriceOverride(Map<Id, Asset> assets) {
		AssetTriggerHandler.renewPriceOverrideFuture(assets.keyset());    
	}

	@future
	public static void renewPriceOverrideFuture(Set<Id> assetIds) {

		List<Asset> assets = [SELECT Id, SBQQ__ListPrice__c, Price, SBQQ__QuoteLine__c, SBQQ__QuoteLine__r.Renew_Price__c FROM Asset WHERE Id IN :assetIds];
		System.debug('AssetTriggerHandler.renewPriceOverrideFuture :: assets = ' + assets);

		if (assets.size() > 0) {
			for (Asset a: assets) {
				if (a.Price == 0 && a.SBQQ__ListPrice__c == 0 && a.SBQQ__QuoteLine__c != null && a.SBQQ__QuoteLine__r.Renew_Price__c != null && a.SBQQ__QuoteLine__r.Renew_Price__c > 0) {
					a.SBQQ__ListPrice__c = a.SBQQ__QuoteLine__r.Renew_Price__c;
					a.Price = a.SBQQ__QuoteLine__r.Renew_Price__c;
				}
			}

			System.debug('AssetTriggerHandler.renewPriceOverrideFuture :: assets (before update) = ' + assets);
			update assets;
		}
	}

	public static void updateAssetOnOrderItem(List<Asset> newAssets, Map<Id, Asset> oldAssetMap) {
	/*	Moved the code to AssetService
		List<OrderItem> oiUpdates = new List<OrderItem>();

		for (Asset a :newAssets) {
			if (String.isNotBlank(a.SBQQ__OrderProduct__c) 
				&& (oldAssetMap == null
					|| (oldAssetMap != null && a.SBQQ__OrderProduct__c != oldAssetMap.get(a.Id).SBQQ__OrderProduct__c) 
				)
			) {
				oiUpdates.add(new OrderItem(Id = a.SBQQ__OrderProduct__c, SBQQ__Asset__c = a.Id));
			}
		}

		if (oiUpdates.size() > 0) {
			// bypass triggers
			OrderTriggerHandler.triggerEnabled = false;
			OrderItemTriggerHandler.triggerEnabled = false;	
			update oiUpdates;
		}*/
	}
}