trigger Usage on Usage__c (before insert, after insert, after delete) {
	if (MaintenanceMode.checkCPQ()) return;

	if (Trigger.isBefore && Trigger.isInsert) {
		UsageHandler.findMatches(Trigger.new);
	}

	if (Trigger.isAfter && Trigger.isInsert) {
		UsageHandler.updateAggregatedBillingPlanQty(Trigger.New);
	}
    
    if(Trigger.isAfter && Trigger.isDelete){
        UsageHandler.adjustBillingPlanQty(Trigger.old);
    }
    
}