/*************************************************************************
Name : TaskBeforeTrigger 
Author :  Kishore Padma Raju
Date : 07/29/2011
**************************************************************************/
trigger TaskBeforeTrigger on Task (before insert, before update) {
    
    Trigger_Switch__c triggerSwitch = CustomSettings.TriggerSwitch('TaskBeforeSwitch');
    // if we have a trigger switch and it is false, exit
    if(triggerSwitch != null && triggerSwitch.Trigger_Function__c == false) {
        System.debug('TaskBeforeTrigger Trigger switch: ' + triggerSwitch);
        return; 
    }
    
    if(trigger.isBefore)
    {
        List<Task> lsttsk = new List<Task>();
        List<Id> lstWhatid = new List<Id>();
        List<Task> lsttskTitle = new List<Task>();
        
        Set<id> setUserID = new Set<Id>();
        for(User u :[select id from User where DLT__C <> '' and isactive=true])
        {
            setUserID.add(u.id);                
        }
        
//      for(Task tsk: [Select Id, Status, Status_Date__c, OwnerId, RecordType.Name, WhoId, WhatId, What.Type From Task Where Id =: Trigger.newMap.keySet()])
        for(Task tsk : Trigger.new)
        {   
            if(tsk.WhoId != null)
            {
                lsttskTitle.add(tsk);
            }
            
            if((setUserID.contains(tsk.ownerid)) && tsk.dlt__c == false && tsk.RecordTypeId =='01230000000v9sY')
            {
                tsk.dlt__c = true; //DLT
            }
            
            if(trigger.isUpdate)
            {
                if(tsk.Status != System.Trigger.oldMap.get(tsk.Id).Status)
                {
                    tsk.status_date__C = Date.today();  //  update status date
                }
            }   
            
            //Set the lead lookup if appropriate, so we can get fields for task assignment (18158 also wants contact for email/phone/company)
            if (tsk.whoId != null && tsk.whoId.getSObjectType() == Lead.SObjectType)
				tsk.lead__c = tsk.whoId;
            else if (tsk.whoId != null && tsk.whoId.getSObjectType() == Contact.SObjectType)
                tsk.contact__c = tsk.whoId;
        }
        if(lsttskTitle.size()>0)
        {
            TaskHelper.PopulateTitle(lsttskTitle);
        }
        TaskHelper.updateManager(Trigger.New);
     } 
}