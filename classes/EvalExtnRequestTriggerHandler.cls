public class EvalExtnRequestTriggerHandler {
    
	public void OnBeforeInsert(Eval_Extn_Request__c[] newEvalExtnRequests){
        handleMaxExtensionsCheck(newEvalExtnRequests);
    }
    
    public void OnBeforeUpdate(Eval_Extn_Request__c[] newEvalExtnRequests, Map<Id,Eval_Extn_Request__c> oldEvalExtnRequestMap){
        handleMaxExtensionsCheck(newEvalExtnRequests);
    }
    
    public void handleMaxExtensionsCheck(Eval_Extn_Request__c[] newEvalExtnRequests){
        Set<String> evalReqIds = new Set<String>();
        for(Eval_Extn_Request__c extn: newEvalExtnRequests){
            evalReqIds.add(extn.Eval_Request__c);
        }
        Map<String, SSBaseModel> evalMaxExtensionsCheck = SSEvalRequestHelper.checkIfEvalExtensionAllowed(new List<String>(evalReqIds));
        for(Eval_Extn_Request__c extn: newEvalExtnRequests){
            if(evalMaxExtensionsCheck.containsKey(extn.Eval_Request__c) && 
              evalMaxExtensionsCheck.get(extn.Eval_Request__c).status == false){
                extn.addError(evalMaxExtensionsCheck.get(extn.Eval_Request__c).message);
            }
        }
    }
}