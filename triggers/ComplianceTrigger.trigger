//	Test Class:  ComplianceRollup_Batch_Test

trigger ComplianceTrigger on Compliance__c (after update, after insert,before insert,before update)
{
    ComplianceHelper help = new ComplianceHelper();
    
    /**************************************************************Code Added by Arun for DSG516676 starts***************************************************************************************************/
    if (trigger.isbefore && trigger.isinsert){
        help.onBeforeInsert(trigger.new);
    }
   
    /**************************************************************Code Added by Arun for DSG516676 ends***************************************************************************************************/ 
    else if (Trigger.IsAfter && Trigger.IsUpdate)
    {
        help.onAfterUpdate(trigger.oldMap, trigger.new);
    }
    else if (Trigger.IsAfter && Trigger.isInsert)
    {
        help.onAfterInsert(trigger.new);
    }
    
}