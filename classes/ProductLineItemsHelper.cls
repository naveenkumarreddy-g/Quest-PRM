public with sharing class ProductLineItemsHelper
{

    static Id unassignedQId;
    static String CLASSNAME = 'ProductLineItemsHelper';
    static String sourceOfError = 'Class : ' + CLASSNAME ;

    
    public static void assignProdInterestProdGroups(List < Deal_Reg_Line_Items__c > plis)
    {
        Set<String> d40value_set = new Set<String>();
        for(Deal_Reg_Line_Items__c pli:plis)
        {
            if(String.isNotBlank(pli.D40_Value__c))
            {
                d40value_set.add(pli.D40_Value__c);
            }
        }   
        
        List<D40_PH_Mapping__c> D40_PH_Mapping_list = [select id, name, Product_Hierarchy__c, Def_Product_Interest__c, Def_Product_Group_del__c from D40_PH_Mapping__c where name in :d40value_set and Def_Product_Interest__c != null];
        
        system.debug('assignProdInterestProdGroups-1.0: ' + D40_PH_Mapping_list.size());
        
        
        if(D40_PH_Mapping_list.size() > 0)      
        {       
            Map<String, id> d40_to_pi_map = new Map<String, id>();
            Map<String, id> d40_to_pg_map = new Map<String, id>();
            Map<String, id> d40_to_phg_map = new Map<String, id>();
            
            for(D40_PH_Mapping__c d40e: D40_PH_Mapping_list)
            {
                d40_to_pi_map.put(d40e.name, d40e.Def_Product_Interest__c);
                d40_to_pg_map.put(d40e.name, d40e.Def_Product_Group_del__c);
                d40_to_phg_map.put(d40e.name, d40e.Product_Hierarchy__c);
            }
            
            for(Deal_Reg_Line_Items__c pli: plis)
            {
                pli.Product_Group__c = d40_to_pg_map.get(pli.D40_Value__c);
                pli.Product_Interest__c = d40_to_pi_map.get(pli.D40_Value__c);
                pli.Product_Name__c = d40_to_phg_map.get(pli.D40_Value__c);
                system.debug('assignProdInterestProdGroups-2.0: ' +  pli.Product_Interest__c);
            }
        }
    }    
    
  /*  public static void assignAccountGroupToPlis(List < Deal_Reg_Line_Items__c > plis)
    {

        system.debug('assignAccountGroupToPlis-8.0');
        
        List < Deal_Reg_Line_Items__c > plisForAccountGroupAssignment = new List < Deal_Reg_Line_Items__c > ();
        for (Deal_Reg_Line_Items__c pli: plis)
        {

            system.debug('pli.Run_Territory_Assignment__c:' + pli.Run_Territory_Assignment__c);
            if (pli.Run_Territory_Assignment__c)
            {
                plisForAccountGroupAssignment.add(pli);
            }
        }
        
        system.debug('assignAccountGroupToPlis-9.0');
        if (!plisForAccountGroupAssignment.isEmpty()) 
        {
            system.debug('assignAccountGroupToPlis-1.0');
            TAEngine.genericAssignAccountGroupToSObject(plisForAccountGroupAssignment, 'ProductLineItem', 'ProductLineItem');
            system.debug('assignAccountGroupToPlis-1.1');  
        }

    }

    // Territory Assignment to PLI
    public static void assignTerritoriesToPlis(List < Deal_Reg_Line_Items__c > plis)
    {

        Map < Id, Deal_Reg_Line_Items__c > plisForAssignmentMap = new Map < Id, Deal_Reg_Line_Items__c > ();

        Map < Id, Id > plisToUpdateThruDML = new Map < Id, Id > ();
        //Map < Id, Id > pliId2LeadId = new Map < Id, Id > ();
        Set < String > userIdForLeadId = new Set < String > ();

        system.debug('assignTerritoriesToResponses-1.0');

        //Fill the two maps
        for (Deal_Reg_Line_Items__c pli: plis)
        {
            if (pli.Run_Territory_Assignment__c)
            {
                plisForAssignmentMap.put(pli.Id, pli);
                
            }
        }

        if (plisForAssignmentMap.size() > 0)
        {
            system.debug('assignTerritoriesToPlis-1.0');
            
            TAEngine.genericAssignTerritoriesToSObject(plisForAssignmentMap, 'ProductLineItem', 'ProductLineItem');

            system.debug('assignTerritoriesToPlis-2.0');

            unassignedQId = Queues_Ref__c.getInstance('Unassigned Queue').Queue_Id__c;
            Map < Id, Set < Id >> plisToUserMapsPrimary = TAEngine.sObjectsToUserMapsPrimary;
            
            system.debug('Primary Users: ' + plisToUserMapsPrimary.size());
            
            for (Id pliId: plisForAssignmentMap.keySet())
            {
                if (plisToUserMapsPrimary.containsKey(pliId) && plisToUserMapsPrimary.get(pliId).size() == 1)
                {
                    for (Id userId: plisToUserMapsPrimary.get(pliId))
                    {
                        //rep for pli
                        system.debug('assignTerritoriesToResponses-2.0: ' + userId);
                        
                        plisToUpdateThruDML.put(pliId, userId);
                    }
                    
                }
                else
                {
                    if (plisToUserMapsPrimary.containsKey(pliId) && plisToUserMapsPrimary.get(pliId).size() > 1)
                    {
                        String errStringForDupMatch = 'Duplicate match found for : PLI Primary Assignment \n';
                        String url = Utils.getServerURL();
                        for (Id userId: plisToUserMapsPrimary.get(pliId))
                        {
                            errStringForDupMatch += ' PLI Id -- ' + url + '/' + pliId + '  User Id -- ' + userId + '\n';
                        }
                        TAEngine.errorLogs.add(Utils.getErrorLogObj(sourceOfError, errStringForDupMatch, 'Very High'));
                        List<ErrorLog__c> errLogs = new List<ErrorLog__c>();
                        errLogs.add(Utils.getErrorLogObj(sourceOfError, 'Error in PLI assignment because of multiple primary were found for lead.', 'Very High'));
                    }
                    plisToUpdateThruDML.put(pliId, unassignedQId);
                    
                }
            }
        }
        
        if (TAEngine.errorLogs.size() > 0)
        {
            insert TAEngine.errorLogs;
            TAEngine.errorLogs.clear();
        }
        updateRunTerritoryAssignmentAndOwners(plisForAssignmentMap, plisToUpdateThruDML);

    }
    
    public static void updateRunTerritoryAssignmentAndOwners(Map < Id, Deal_Reg_Line_Items__c > plisToUpdate, Map < Id, Id > plisToAssignOwners)
    {
        List < Deal_Reg_Line_Items__c > plis = new List < Deal_Reg_Line_Items__c > ();
        Map < Id, Deal_Reg_Line_Items__c > plisMap = new Map < Id, Deal_Reg_Line_Items__c > ([select Id, Run_Territory_Assignment__c from Deal_Reg_Line_Items__c where id in : plisToUpdate.keySet() for update]);
        for (Deal_Reg_Line_Items__c pli: plisMap.values())
        {
            pli.Run_Territory_Assignment__c = false;
            if (plisToAssignOwners.containsKey(pli.Id))
            {               
                system.debug('updateRunTerritoryAssignmentAndOwners-1.0: ' + plisToAssignOwners.get(pli.Id));
                
                String uid = plisToAssignOwners.get(pli.Id);
                
                String user_prefix = User.sObjectType.getDescribe().getKeyPrefix();
                
                if(uid.startsWith(user_prefix))
                {               
                    pli.Sales_Owner__c = plisToAssignOwners.get(pli.Id);
                    plis.add(pli);
                }
            }
            
        }
        
        executionFlowUtility.doNotFireTrigger = true;
        Database.SaveResult[] upPlis = Database.update(plis);
        // Check for successful PLI updates, else add error here.
        for (Database.SaveResult sr: upPlis)
        {
            if (!sr.isSuccess())
            {
                plisMap.get(sr.getId()).addError(sr.getErrors()[0].getMessage());
            }
        }
        executionFlowUtility.doNotFireTrigger = false;
    }*/
}