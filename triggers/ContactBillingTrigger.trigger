trigger ContactBillingTrigger on Contact (before insert, before update) {
	if (Trigger.isBefore && (Trigger.isInsert || Trigger.isUpdate)){
		ContactBillingTriggerHandler.handlePrimaryBillingContact(Trigger.new, Trigger.oldMap); 
	}
}