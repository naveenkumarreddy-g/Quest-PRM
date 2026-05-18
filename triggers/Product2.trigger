trigger Product2 on Product2 (after insert, after update) {
	if (MaintenanceMode.checkCPQ()) return;

    if (!Product2TriggerHandler.triggerEnabled) 
        return; 
    
    if (Trigger.IsUpdate && Trigger.isAfter) {
        if (Product2TriggerHandler.runAfterUpdateOnce()) {
            Product2TriggerHandler.updateEvalProductCodeOnCCSKU(Trigger.new, Trigger.oldMap);
        }
    } else if (Trigger.IsInsert && Trigger.isAfter) {
        if (Product2TriggerHandler.runAfterInsertOnce()) {
            Product2TriggerHandler.updateEvalProductCodeOnCCSKU(Trigger.new, Trigger.oldMap);
        }
    }
}