trigger TaskAfterTrigger on Task (after insert,after update) {   
    
    Trigger_Switch__c triggerSwitch = CustomSettings.TriggerSwitch('TaskAfterSwitch');
    // if we have a trigger switch and it is false, exit
    if(triggerSwitch != null && triggerSwitch.Trigger_Function__c == false) {
        System.debug('TaskAfterTrigger Trigger switch: ' + triggerSwitch);
        return; 
    }
    
    List<Task> lstTask = new List<Task>();
    List<Task> lstTaskforDueDateUpdate = new List<Task>();
    List<Id> lstWhatresponseid = new List<Id>();

    List<Task>tasks=new List<Task>();
    List<Task>leadTasks=new List<Task>();
    public static Id LoggedInUserID=UserInfo.getUserId();

    Public static integer j=0;
    public string WhoIdone=null;
    public Map<String,String> pdailvals = new Map<String,String> {'Click To Call'=>'Click To Call', 'Inbound'=>'Inbound','dialer_tab'=>'dialer_tab','Power Dialer'=>'Power Dialer','Inbound Rep Queue'=>'Inbound Rep Queue','Inbound ACD'=>'Inbound ACD','Monitor'=>'Monitor','DID Transfer'=>'DID Transfer'};
        
        Task t,tlead,tt;
       
    if(trigger.isInsert || trigger.isUpdate)
    {
        
        for(Task tsk: [Select Id, Status, Status_Date__c, OwnerId, RecordType.Name, WhoId, WhatId, What.Type From Task Where Id =: Trigger.new])
        {
            String whoid = tsk.whoid;
            //  if(trigger.isInsert && (tsk.RecordTypeId == '01230000000v9sY' || tsk.RecordTypeId == '01230000000v9sYAAQ'))
            if(trigger.isInsert && (tsk.RecordType.Name == 'Quest Lead Response Task'))
            {
                tt=TaskHelper.getInstance(tsk.id);
                tt.ActivityDate = Date.today()+45;
                // Task tt = new Task (Id = tsk.Id,ActivityDate = Date.today()+45);
                lstTaskforDueDateUpdate.add(tt);
            } 
            
            if(whoid <> '' && whoid <> NULL)
            {
                //  if((whatid.startsWith('a0x')) && (tsk.RecordTypeId=='01230000000v9sY') && ((Trigger.isInsert) || ((tsk.OwnerId != trigger.oldMap.get(tsk.id).ownerid))))
                //  a0x was response, changed to 00Q for lead. lead is who not what, these have no what.
                if((whoid.startsWith('00Q')) && (tsk.RecordType.Name == 'Quest Lead Response Task') && ((Trigger.isInsert) || ((tsk.OwnerId != trigger.oldMap.get(tsk.id).ownerid))))
                {
                    lstTask.add(tsk);
                    lstWhatresponseid.add(tsk.whoid);
                }
            }
        }
        
        if(lstTaskforDueDateUpdate.size()>0)
            update lstTaskforDueDateUpdate;
        
        if(lstTask.size()>0)
        {
            TaskHelper.SendEmailToTaskOwner(lstTask, lstWhatresponseid);
        }
        
        //  Case Trigger Send Email to Task Owner
        List<Task> lsttsk = new List<Task>();
        List<Id> lstWhatid = new List<Id>();
        
        //  Create Map of WhatTypes and RecordTypes  -- DEV NOTE: Drill sub objects cannot be accessed directly from Trigger.new on 'insert' operations.
        Set<Id> RecordTypeSet = new Set<Id>();
        Set<Id> WhatIdSet = new Set<Id>();
        Map<Id, String> TypeNameMap = new Map<Id, String>();
        for(Task tsk: Trigger.new){
            RecordTypeSet.add(tsk.RecordTypeId);
            WhatIdSet.add(tsk.WhatId);
        }
        
        //  Add RecordType Ids to NameMap
        for(Recordtype rectype : [Select Id, Name From Recordtype Where Id in : RecordTypeSet]){
            TypeNameMap.put(rectype.Id, rectype.Name);
        }
        
        //  Add WhatType Ids to NameMap
        for(sObject whattype : [Select Id From Case Where Id in : WhatIdSet]){
            TypeNameMap.put(whattype.Id, 'Case');
        }
        
        //  for(Task tsk: [Select Id, Status, Status_Date__c, OwnerId, RecordType.Name, WhoId, WhatId, What.Type From Task Where Id =: Trigger.newMap.keySet()])
        for(Task tsk : Trigger.new)
        {
            String RecordType_Name = TypeNameMap.get(tsk.RecordTypeId);
            String What_Type = TypeNameMap.get(tsk.WhatId);
            
            //********Case    
            //if(tsk.WhatId!=null)
            if(What_Type != null)
            {   
                if(trigger.isUpdate || trigger.isInsert)
                {
                    String whatid = tsk.WhatId;
                    
                    //  if(whatid.startsWith('5003') && tsk.Status == 'Completed' &&(System.Trigger.isInsert || tsk.Status != System.Trigger.oldMap.get(tsk.Id).Status) && tsk.RecordTypeId =='01230000000v9sX')
                    if(What_Type.equals('Case') && tsk.Status == 'Completed' && (System.Trigger.isInsert || tsk.Status != System.Trigger.oldMap.get(tsk.Id).Status) 
                       && RecordType_Name =='Default Task Record Type')
                    {
                        if(!tsk.Subject.contains('Email:')){
                            lsttsk.add(tsk);
                            lstWhatid.add(tsk.whatid);
                        }
                    }
                }
            }//********Case
        }
        if(lstWhatid.size()>0)
        {
            TaskHelper.SendEmailToCaseOwner(lsttsk, lstWhatid);
        }
    }
    
}