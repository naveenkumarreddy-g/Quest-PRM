/*
*********************************************************
Trigger Name       : Lead
Created Date       : December 20, 2023
@description       : This trigger will handle all the trigger event of Lead object
@author            : Upendra Kumar
*********************************************************
*/
trigger Lead on Lead (before insert, before update, before delete, 
                      after insert, after update, after delete, after undelete) {
    
    //****************Check the value of Lead trigger switch from custom setting****************//
    Boolean leadTriggerSwitch = CustomSettings.TriggerSwitch('LeadTrigger').Trigger_Function__c;
    
    //********Call trigger handler methods only if Lead trigger switch is ON********//
    if(leadTriggerSwitch){
        if(Trigger.isBefore && Trigger.isInsert){ //Before Lead Insert
            LeadTriggerHandler.handleBeforeInsert(Trigger.New);
        } 
        else if(Trigger.isAfter && Trigger.isInsert){ //After Lead Insert
            LeadTriggerHandler.handleAfterInsert(Trigger.New);
        } 
        else if(Trigger.isBefore && Trigger.isUpdate){ //Before Lead Update
            LeadTriggerHandler.handleBeforeUpdate(Trigger.New, Trigger.OldMap);
        } 
        else if(Trigger.isAfter && Trigger.isUpdate){ //After Lead Update
            LeadTriggerHandler.handleAfterUpdate(Trigger.New, Trigger.OldMap);
        } 
        else if(Trigger.isBefore && Trigger.isDelete){ //Before Lead Delete
            LeadTriggerHandler.handleBeforeDelete(Trigger.Old);
        } 
        else if(Trigger.isAfter && Trigger.isDelete){ //After Lead Delete
            LeadTriggerHandler.handleAfterDelete(Trigger.Old);
        } 
        else if(Trigger.isAfter && Trigger.isUndelete){ //After Lead Undelete
            LeadTriggerHandler.handleAfterUndelete(Trigger.New);
        }
    }
}