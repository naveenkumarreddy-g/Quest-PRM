trigger EvalExtnRequestTrigger on Eval_Extn_Request__c (before insert, before update) {
    
    EvalExtnRequestTriggerHandler handler = new EvalExtnRequestTriggerHandler();
    
	//BEFORE INSERT
    if(Trigger.isInsert && Trigger.isBefore){
        handler.OnBeforeInsert(Trigger.new);
    }
    //BEFORE UPDATE
    else if(Trigger.isUpdate && Trigger.isBefore){
        handler.OnBeforeUpdate(Trigger.new,Trigger.oldMap);
    }
}