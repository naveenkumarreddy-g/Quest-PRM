// Test class is ComplianceRollup_Batch_Test.  

public class ComplianceHelper {
    
    
/**************************************************************Code Added by Arun for DSG516676 starts***************************************************************************************************/  
    public void onBeforeInsert(List<Compliance__c> triggerNew){
        
        for(Compliance__c cm : triggerNew){
        if(cm.Nominating_Rep__c == null || cm.Nominating_Rep__c != null ){
            cm.Nominating_Rep__c = UserInfo.getUserId();    
        
           }
        }
    }
/**************************************************************Code Added by Arun for DSG516676 ends***************************************************************************************************/        
    public void onAfterInsert(List<Compliance__c> triggerNew)
    {
        If (!Trigger_Switch__c.getInstance('ComplianceTrigger').Trigger_Function__c) return;        

        List<Id> processRollup = new List<Id>();

        for (Compliance__C c : triggerNew)
        {
            // LDW 3/1/21 CRMEHMT-223 replacing list of active phases with a formula field
            if (c.Project_Phase_Active__c == true)
            {
                processRollup.add(c.Account__c);            
            }
        }

        //Q2C2-4574 LDW 10/29/20 make this batch job always.  large hierarchies can't process and if it's real time then the status cann't be changed, timeout error.
        //if (processRollup.size() == 1)
        //{
        //    system.debug('*** ldw calling rollup logic real-time');
        //    ComplianceRollup_Batch.runComplianceRelatedObjRollup(processRollup[0]);
        //    ComplianceRollup_Batch.runComplianceRollup(processRollup[0]);
        //}        
        //else if (processRollup.size() > 1)
        //{
        //    //If we have more than one, do batch mode
            system.debug('*** ldw calling rollup logic batch mode');
            ComplianceRollup_Batch.runComplianceRollupBatchSelect(0, processRollup);
        //}
    }
    
    public void onAfterUpdate(Map<Id, Compliance__c> triggerOldMap, List<Compliance__c> triggerNew)
    {
        If (!Trigger_Switch__c.getInstance('ComplianceTrigger').Trigger_Function__c) return;        

        List<Id> processRollup = new List<Id>();
        
        for (Compliance__C c : triggerNew)
        {
            //Get the previous values
            Compliance__c oldC = triggerOldMap.get(c.id);
            
            //If the account changed, process both the old and new accounts
            if (oldC.Account__c != c.Account__c)
            {
                processRollup.add(c.Account__c);
                processRollup.add(oldC.Account__c);
            }
            //If the record changed to/from one of the status values we care about, process the account
            // LDW 3/1/21 CRMEHMT-223 replacing list of active phases with a formula field
            else if (oldC.Project_Phase_Active__c != c.project_phase_active__c)
            {
                processRollup.add(c.Account__c);
            }
        }    
    
        //Q2C2-4574 LDW 10/29/20 make this batch job always.  large hierarchies can't process and if it's real time then the status cann't be changed, timeout error.
        //if (processRollup.size() == 1)
        //{
        //    system.debug('*** ldw calling rollup logic real-time 2');
        //    ComplianceRollup_Batch.runComplianceRelatedObjRollup(processRollup[0]);
        //    ComplianceRollup_Batch.runComplianceRollup(processRollup[0]);
        //}        
        //else
        //{
        //    //If we have more than one, do batch mode
            system.debug('*** ldw calling rollup logic batch mode 2');
            ComplianceRollup_Batch.runComplianceRollupBatchSelect(0, processRollup);
        //}
    }
}