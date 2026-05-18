trigger VoiceCallTrigger on VoiceCall (after update) {
//Test Class - VoiceCallTaskTriggerTest
    if (Trigger.isAfter && Trigger.isUpdate){
        Map<Id, VoiceCall> oldMap = Trigger.oldMap;
        List<VoiceCall> newList = Trigger.new; 	
        
        List<Task> tasksToUpdate = new List<Task>();
        for (VoiceCall vc : newList) {
            
            VoiceCall oldVc = oldMap.get(vc.Id);
            
            if (vc.ActivityId != null && (vc.ActivityId != oldVc.ActivityId || vc.Description != oldVc.Description || vc.CallResolution != oldVc.CallResolution)) {
                tasksToUpdate.add(new Task(Id = vc.ActivityId, Description = vc.Description, CallDisposition = vc.CallResolution, Type = 'Call'));
            }
        }
        
        update tasksToUpdate;
	}

}