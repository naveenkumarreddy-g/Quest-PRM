trigger Invoice on blng__Invoice__c (after insert, before update, after update) {

    if(Trigger.isInsert && Trigger.isAfter){
        if (InvoiceTriggerHandler.runAfterInsertOnce()) {
            InvoiceTriggerHandler.onAfterInsert(Trigger.new);
        }
    }else if(Trigger.isUpdate && Trigger.isAfter){
        if (InvoiceTriggerHandler.runAfterUpdateOnce()) {
            InvoiceTriggerHandler.onAfterUpdate(Trigger.new, Trigger.oldMap);
        }

    }else if(Trigger.isUpdate && Trigger.isBefore){
        //if (InvoiceTriggerHandler.runBeforeUpdateOnce()) {
            InvoiceTriggerHandler.onBeforeUpdate(Trigger.new, Trigger.oldMap);
        //}
    } 

}