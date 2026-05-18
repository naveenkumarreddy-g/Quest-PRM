trigger ResourceRequestTrigger on pse__Resource_Request__c (before insert, before update) {
    if(Trigger.isBefore) {
        if(Trigger.isInsert) {
            ResourceRequestTriggerHandler.beforeInsert();
        }
        
        if(Trigger.isUpdate) {
            ResourceRequestTriggerHandler.beforeUpdate();
        }
    }
}