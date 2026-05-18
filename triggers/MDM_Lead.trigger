trigger MDM_Lead on Lead (after update) {

	if (!CustomSettings.TriggerSwitch('LeadTrigger').Trigger_Function__c)
		return;

	if (Trigger.isAfter && Trigger.isUpdate) {
		
	} 

}