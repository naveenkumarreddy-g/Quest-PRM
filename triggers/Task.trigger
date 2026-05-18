/*************************************************************************
Name : Task 
Author : Abhishek Pareek (Appirio Offshore)
Date : Jan 19, 2011
Usage : 
**************************************************************************/
trigger Task on Task (after insert, after update, after undelete) {
    Set<Id> taskIds = new Set<Id>();
    Set<Id> whoIds = new Set<Id>();
    Set<Id> whatIds = new Set<Id>();
    
	// check to see if trigger should run
    Trigger_Switch__c triggerSwitch = SCP_Utilities.getTriggerSwitchByName('Task');
    // if we have a trigger switch and it is false, exit
    if(triggerSwitch != null && triggerSwitch.Trigger_Function__c == false) {
        System.debug('Task Trigger switch: ' + triggerSwitch);
        return;
    }


    System.debug('Task Trigger');

    if(Utils.isActivityTerritoryAssignmentOn()) {
        set<id> taskIdSet = new set<id>();

        //Lead tasks flagged to assign, of the correct record type
	    for(Task tsk: Trigger.new){
            System.debug('Task Trigger looking at task ' + tsk.id + ' ' + tsk.whoId + ' ' + tsk.whoId?.getSObjectType().getDescribe().getName() + ' ' + tsk.run_activity_assignment__c + ' ' + tsk.recordtypeId);

            if(tsk.whoId != null && tsk.WhoId.getSObjectType().getDescribe().getName() == 'Lead' && tsk.Run_Activity_Assignment__c && 
                tsk.recordtypeId == Schema.SObjectType.Task.getRecordTypeInfosByName().get('Quest Lead Response Task').getRecordTypeId())
            {
                system.debug('Task Trigger, adding task');

	            taskIdSet.add(tsk.Id);
	        }
	    }
	    if(taskIdSet != null && taskIdSet.size() > 0 ){
            system.debug('Task Trigger, assignment');
	        TaskHelper.doActivityAssignment(taskIdSet);
	    }
    }
	
}