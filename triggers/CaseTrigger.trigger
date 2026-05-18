trigger CaseTrigger on Case (before insert, before update, after insert, after update) {

    // check to see if trigger should run
    Trigger_Switch__c triggerSwitch = SCP_Utilities.getTriggerSwitchByName('CaseTrigger');
    // if we have a trigger switch and it is false, exit
    if(triggerSwitch != null && triggerSwitch.Trigger_Function__c == false) {
        System.debug('CaseTrigger Trigger switch: ' + triggerSwitch);
        return;
    }
    
    if(Trigger.isInsert) {

        if(Trigger.isBefore) {      
            CaseTriggerHandler.verifyAccountContactRelation(Trigger.new, null); 
            CaseTriggerHandler.setSupportProductBusinessUnit(Trigger.new, null);
        }

        if(Trigger.isAfter) {
            CaseTriggerHandler.checkEntitlement(Trigger.new, null);
        }
    }

    if(Trigger.isUpdate) {
        
        if(Trigger.isBefore) {
            CaseTriggerHandler.verifyAccountContactRelation(Trigger.new, Trigger.oldMap); 
            CaseTriggerHandler.setSupportProductBusinessUnit(Trigger.new, Trigger.oldMap);
           CaseTriggerHandler.autoCloseMilestone(Trigger.new, Trigger.oldMap);
        }
        
        if(Trigger.isAfter) {
            CaseTriggerHandler.checkEntitlement(Trigger.new, Trigger.oldMap); 
            CaseTriggerHandler.updateMilestoneTargetDate(Trigger.new, Trigger.oldMap); 
        }
    }
}