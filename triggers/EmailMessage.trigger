trigger EmailMessage on EmailMessage (before insert, before delete) {

	// check to see if trigger should run
	Trigger_Switch__c triggerSwitch = SCP_Utilities.getTriggerSwitchByName('EmailMessage');
	// if we have a trigger switch and it is false, exit
	if(triggerSwitch != null && triggerSwitch.Trigger_Function__c == false) {
		System.debug('EmailMessage Trigger switch: ' + triggerSwitch);
		return;
	}

	if(Trigger.isInsert) {
		if(Trigger.isBefore) {
			EmailMessageTriggerHandler.handleBeforeInsert(Trigger.New);
		}
	}

	if(Trigger.isDelete) {
		if(Trigger.isBefore) {
			EmailMessageTriggerHandler.handleBeforeDelete(Trigger.Old);
		}
	}
}