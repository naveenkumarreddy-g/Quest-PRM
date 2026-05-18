trigger SBSupportProductTrigger on Support_Product__c (before insert, before update) {
	// check to see if trigger should run
    Trigger_Switch__c triggerSwitch = SCP_Utilities.getTriggerSwitchByName('Support_Product__c');
    // if we have a trigger switch and it is false, exit
    if(triggerSwitch != null && triggerSwitch.Trigger_Function__c == false) {
        System.debug('Support_Product__c Trigger switch: ' + triggerSwitch);
        return;
    }
    
    // ADO 3249 trigger was calling handleBeforeInsert on the update (SD-81), but I had to add insert so renamed it to make sense.
    if(Trigger.isBefore) {
        if(Trigger.isInsert){
            SBSupportProductTriggerHandler.handleBeforeInsert( Trigger.new);
        }
        else if(Trigger.isUpdate){
            SBSupportProductTriggerHandler.handleBeforeUpdate(Trigger.oldMap, Trigger.new);
        }
    }
    
}