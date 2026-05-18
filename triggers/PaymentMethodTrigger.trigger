trigger PaymentMethodTrigger on blng__PaymentMethod__c(before insert, after update, after insert, before update) {
    if (Trigger.isAfter && Trigger.isUpdate) {
        PaymentMethodTriggerHandler.uniqueDefaultPerContactnAccountCombo(Trigger.newMap);
    }else if (Trigger.isAfter && Trigger.isInsert) {
		PaymentMethodTriggerHandler.uniqueDefaultPerContactnAccountCombo(Trigger.newMap);
        PaymentMethodTriggerHandler.moveOrdersFromPMHoldToNextStatus(Trigger.new);
        PaymentMethodTriggerHandler.callContactAPIOnPMInsert(Trigger.new);
        //Call Contact API to Notify Oracle
    } else if(Trigger.isBefore && Trigger.isUpdate){
        PaymentMethodTriggerHandler.callContactAPIForPMChanges(Trigger.new, Trigger.oldMap);
    }
}