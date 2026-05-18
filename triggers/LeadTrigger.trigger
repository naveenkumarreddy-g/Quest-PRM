trigger LeadTrigger on Lead (after insert, after update) {
    
    //This is currently inactive!  Uses Lead trigger instead.
    
    if(trigger.isAfter && trigger.isUpdate == true)
    {
        //LDW response deprecation, do lead assignment
        if(executionFlowUtility.doNotFireLeadTrigger==false)
        {
            executionFlowUtility.doNotFireLeadTrigger=true;

            set<id> leadIdSet = new set<id>();
            for (lead l : trigger.new)
            {
                if (l.run_assignment__c == true)
                    leadIDSet.add(l.id);
            }   

            if (leadIdSet?.size() > 0)
                LeadAssignmentHandler.doLeadAssignment(leadIdSet);
        }
    } 
}