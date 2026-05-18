public class ULead{

   /* public static void setTerritory(List <Lead> records, Map <id, Lead> oldMap)
     {
       TerritoryForCustomObject.setTerritory('Lead', records, 'territory__c', 'territory_id__c'); 
    } */
    
    private static string   CM_BREeze_RULE = 'SalesRepAssignment_LeadLine';

    private static boolean alreadyRunRules = false;

    public static void runRules(List <Lead> records, Map <id, Lead> oldMap)
    {
        boolean isInsert = (oldMap == null);
        
        if(alreadyRunRules == true)
        {
            return;
        }
        
        alreadyRunRules = true;
        
        list<Lead> LeadsToUpdate = new list<Lead>();
        Map<id,Lead> OldLeadMap = new map<id,Lead>();
        map<id,Deal_Reg_Line_Items__c> oldDealRegLItemMap = new map<id,Deal_Reg_Line_Items__c>();
        List <Deal_Reg_Line_Items__c > newDealRegRecords = new List <Deal_Reg_Line_Items__c >();
        set<id> LeadIds = new set<id>();
        
        for(Lead l : records)
        {
            if((isInsert == true) 
            || (isInsert == false && l.Run_Assignment__c != oldMap.get(l.id).Run_Assignment__c && l.Run_Assignment__c == true))
           {
                Lead ll = l.clone(true, true, true);
               
                if(ll.run_assignment__c == true)
                   ll.run_assignment__c = false;
                   
                LeadsToUpdate.add(ll);
                LeadIds.add(ll.id);
                
                if(isInsert == false)
                {
                    oldLeadMap.put(ll.id,oldMap.get(ll.id));
                }
                
           }
        }
        
       /* if(LeadIds.size() > 0) 
        {
            for(Deal_Reg_Line_Items__c drl : [select id,Product_Group__c,product_interest__r.name,PostalCode__c,Country__c,State__c,City__c,
                                             recordTypeId,domain__c, territory__c,company__c from Deal_Reg_Line_Items__c where Lead_Product_group__c in :LeadIds])
            {
                newDealRegRecords.add(drl);
            }
        }
        
        system.debug('______newDealRegRecords.size____' + newDealRegRecords.size());
        system.debug('______newDealRegRecords____' + newDealRegRecords);
        
        for(Deal_Reg_Line_Items__c drl : [select id from Deal_Reg_Line_Items__c where Lead_Product_group__c in : oldLeadMap.keyset()])
        {
            oldDealRegLItemMap.put(drl.id,oldDealRegLItemMap.get(drl.id));
        }

        if(newDealRegRecords.size() > 0)
        { 
            BREeze.processRules.ruleDataSet rds = new BREeze.processRules.ruleDataSet();
            rds.records = newDealRegRecords;
            rds.oldMap = oldDealRegLItemMap;
            rds = BREeze.ProcessRules.processRuleLogic(CM_BREeze_RULE, false, rds);  
            
            update rds.records;
            
            BREeze.ProcessRules.executePostProcesses(rds.postProcessExecutes);
        }
        */
         
         if(LeadsToUpdate.size() > 0)
         {
             update LeadsToUpdate;
         }
    }
}