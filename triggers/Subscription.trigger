trigger Subscription on SBQQ__Subscription__c (before insert, after insert, after update) {
		
	if (!CustomSettings.TriggerSwitch('Subscription').Trigger_Function__c) return;
	if (!SubscriptionHandler.enabled) return;

	if(Trigger.IsInsert && Trigger.isBefore){
		SubscriptionHandler.updateRenewedSubscriptions(Trigger.New);
		SubscriptionHandler.linkEntitlement(Trigger.New);
        SBSubscriptionHandler.updateRenewalUpliftRateFromContract(Trigger.New);
	} else if(Trigger.IsInsert && Trigger.isAfter){
		SubscriptionHandler.handleConsolidatedAssets(Trigger.New);
		SubscriptionHandler.linkSubscriptionOnEntitlement(Trigger.New);
		SubscriptionHandler.contractValue(Trigger.new);

	} else if(Trigger.IsUpdate && Trigger.isAfter) {
		SubscriptionHandler.contractValue(Trigger.new);
		
		SubscriptionHandler.contractChange(Trigger.new, Trigger.OldMap);
		SubscriptionHandler.handleStatus(Trigger.New, Trigger.OldMap);
		SubscriptionHandler.applyContractTags(Trigger.New);
		SubscriptionHandler.validate(Trigger.New);
		
		// Handle subscription and assets that have been consolidated to a single quote line. 
		SubscriptionHandler.splitConsolidatedSubs(Trigger.New); 
	}
}