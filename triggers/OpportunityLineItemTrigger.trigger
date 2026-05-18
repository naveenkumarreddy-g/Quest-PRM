trigger OpportunityLineItemTrigger on OpportunityLineItem (before insert, before update, after insert, after update, before delete) { 
    
    //public boolean lineitemtrigger=CustomSettings.TriggerSwitch('OpportunityHandlerLineItem').Trigger_Function__c;
  
    if (OpportunityLineItemTriggerHandler.lineitemtrigger) 
        return; 
            
    system.debug('*** ldw OpportunityLineItemTrigger before = ' + trigger.isBefore + ', after = ' + trigger.isafter + ', insert = ' + trigger.isInsert + ', update = ' + trigger.isUpdate + ', delete = ' + trigger.isdelete);
    
    OpportunityLineItemTriggerHandler handler = OpportunityLineItemTriggerHandler.getHandler();
   
    if (Trigger.isInsert && Trigger.isBefore) { 
        handler.onBeforeInsert(Trigger.new);
    }
    else if (Trigger.isInsert && Trigger.isAfter) {
        handler.onAfterInsert(Trigger.newMap, Trigger.oldMap);
    }
    else if (Trigger.isUpdate && Trigger.isBefore) {
        handler.onBeforeUpdate(Trigger.newMap, Trigger.oldMap);
    }
    else if (Trigger.isUpdate && Trigger.isAfter) {     
        handler.onAfterUpdate(Trigger.newMap, Trigger.oldMap);
    }
    else if (Trigger.isDelete && Trigger.isBefore) {
        handler.onBeforeDelete(Trigger.oldMap);
    }
    
}