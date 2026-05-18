trigger Contract on Contract (before insert, before update, before delete, after update, after insert) {
    
    if (MaintenanceMode.checkCPQ()) return;

    if (!CustomSettings.TriggerSwitch('Contract').Trigger_Function__c) return;

    if (ContractTriggerHandler.enabled) {
        if(Trigger.isBefore && Trigger.isInsert)
            ContractTriggerHandler.beforeInsert(Trigger.new);
        if(Trigger.isBefore && Trigger.isUpdate)
            ContractTriggerHandler.beforeUpdate(Trigger.newMap, Trigger.oldMap);
        if(Trigger.isAfter && Trigger.isUpdate) {
            ContractTriggerHandler.afterUpdate(Trigger.New, Trigger.OldMap);
            ContractTriggerHandler.updateContractAmendmentStartDate(Trigger.New);
        }
        if(Trigger.isAfter && Trigger.isInsert) {
            ContractTriggerHandler.updateContractAmendmentStartDate(Trigger.New);
        }
    }
    
    if (trigger.isbefore && trigger.isupdate) {
        for (Contract c : trigger.new) {

            if ((c.SBQQ__RenewalForecast__c == true && trigger.oldmap.get(c.id).SBQQ__RenewalForecast__c == false) ||
                (c.SBQQ__RenewalQuoted__c == true && trigger.oldmap.get(c.id).sbqq__renewalquoted__c == false)) {
                system.debug('*** ldw contract trigger changing renewal forecast flag setting RenewalCreationIsRunning = true');
                executionflowutility.RenewalCreationIsRunning = true;
            }
        }
    }
    
    if (trigger.isbefore && trigger.isdelete) {
        for (Contract con: Trigger.old) {
            if(con.RecordTypeId == Schema.SObjectType.Contract.getRecordTypeInfosByName().get('Agreement').getRecordTypeId()) {
                con.addError('You are not allowed to delete Contract for Agreement Record Type');
            }
        }
    }

}