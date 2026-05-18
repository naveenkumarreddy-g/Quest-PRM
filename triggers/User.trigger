trigger User on User (after delete, after insert, after undelete, 
after update, before delete, before insert, before update) {

    // check to see if trigger should run
    Trigger_Switch__c triggerSwitch = SCP_Utilities.getTriggerSwitchByName('User');
    // if we have a trigger switch and it is false, exit
    if(triggerSwitch != null && triggerSwitch.Trigger_Function__c == false) {
        System.debug('User Trigger switch: ' + triggerSwitch);
        return;
    }


    if(trigger.isBefore)
    {
        if(trigger.isInsert)
                UserHelper.NewUser(trigger.new);
        if(trigger.isUpdate){
            UserHelper.Updateduser(Trigger.oldMap, trigger.new);
            //UserHelper.UpdateUserTerritory(Trigger.newMap);
        }
    }

}