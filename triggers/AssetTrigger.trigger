trigger AssetTrigger on Asset (before insert, after insert, after update) {
	
if (!CustomSettings.TriggerSwitch('Asset').Trigger_Function__c) return;
	
	if (Trigger.IsInsert && Trigger.isAfter) {
		AssetTriggerHandler.updateAssetOnEntitlement(Trigger.New);
		AssetTriggerHandler.renewPriceOverride(Trigger.newMap);
		AssetTriggerHandler.updateAssetOnOrderItem(Trigger.new, null);
	} else if (Trigger.IsInsert && Trigger.isBefore) {
		AssetTriggerHandler.setEntitlementOnAsset(Trigger.New);
	} else if (Trigger.IsUpdate && Trigger.isAfter) {
		AssetTriggerHandler.updateAssetOnOrderItem(Trigger.new, Trigger.OldMap);
	}
	
}