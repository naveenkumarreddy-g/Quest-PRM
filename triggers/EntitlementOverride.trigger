trigger EntitlementOverride on Entitlement_Override__c (before insert, before update) {

	if(Trigger.isBefore && Trigger.isInsert) {
		if (EntitlementOverrideHandler.runApplyOverrideOnce())
			EntitlementOverrideHandler.applyOverride(Trigger.new, null);
	} else if(Trigger.isBefore && Trigger.isUpdate) {
		if (EntitlementOverrideHandler.runApplyOverrideOnce())
			EntitlementOverrideHandler.applyOverride(Trigger.new, Trigger.oldMap);
	}
}