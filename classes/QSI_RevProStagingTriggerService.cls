/**
 * @description       : 
 * @author            : Michael Allen
 * @group             : 
 * @last modified on  : 07-01-2021
 * @last modified by  : Michael Allen
 * Modifications Log 
 * Ver   Date         Author          Modification
 * 1.0   07-01-2021   Michael Allen   Initial Version
**/
public with sharing class QSI_RevProStagingTriggerService {
      
    public static void updateRevenueToRevPro(Map<Id, RevPro_Staging__c> newRevProStagingMap, Map<Id, RevPro_Staging__c> oldRevProStagingMap) {
        system.debug('START QSI_RevProStagingTriggerService.updateRevenueToRevPro');
        system.debug('QSI_RevProStagingTriggerService.updateRevenueToRevPro - newRevProStagingMap: '+newRevProStagingMap);
        system.debug('QSI_RevProStagingTriggerService.updateRevenueToRevPro - oldRevProStagingMap: '+oldRevProStagingMap);

        Map <Id,pse__Proj__c> projectMap = new Map <Id,pse__Proj__c>();
        Map <Id,List<Id>> projectIdToRevProStagingIdListMap = new Map <Id,List<Id>>();
        List <RevPro_Staging__c> updateRevProStagingList = new List <RevPro_Staging__c>();
        F52_TriggerToggle__c triggerToggle = F52_TriggerToggle__c.getOrgDefaults();


        // ==============================================================================
        // = First let's only get data for further processing if the Processed to RevPro
        // = chekbox was changed from uncheked (false) to checked (true). If so, then
        // = build out various variables to use later in processing.
        // ==============================================================================

        for (RevPro_Staging__c newRevProStagingRec : newRevProStagingMap.values()) {
            RevPro_Staging__c oldRevProStagingRec = new RevPro_Staging__c();
            oldRevProStagingRec = oldRevProStagingMap.get(newRevProStagingRec.Id);
            system.debug('QSI_RevProStagingTriggerService.updateRevenueToRevPro - newRevProStagingRec.QSI_ProcessedToRevPro__c: '+newRevProStagingRec.QSI_ProcessedToRevPro__c);
            system.debug('QSI_RevProStagingTriggerService.updateRevenueToRevPro - oldRevProStagingRec.QSI_ProcessedToRevPro__c: '+oldRevProStagingRec.QSI_ProcessedToRevPro__c);
            if (newRevProStagingRec.QSI_ProcessedToRevPro__c && !oldRevProStagingRec.QSI_ProcessedToRevPro__c) {
                List <Id> revProStagingIdList = new List <Id>();
                if (projectIdToRevProStagingIdListMap.containsKey(newRevProStagingRec.QSI_Project__c)) {
                    revProStagingIdList = projectIdToRevProStagingIdListMap.get(newRevProStagingRec.QSI_Project__c);
                }
                revProStagingIdList.add(newRevProStagingRec.Id);
                projectIdToRevProStagingIdListMap.put(newRevProStagingRec.QSI_Project__c,revProStagingIdList);
            }
        }

        // ==============================================================================
        // = If nothing was added to the projectIdToRevProStagingIdListMap then we have
        // = nothing more to do so just return to the invoking process
        // ==============================================================================

        if (projectIdToRevProStagingIdListMap == null || projectIdToRevProStagingIdListMap.isEmpty()) {
            return;
        }

        // ==============================================================================
        // = Just building a map of Project Ids to Project Records of only those
        // = projects we want to update.
        // ==============================================================================

        projectMap = getProjectMap(projectIdToRevProStagingIdListMap.keySet());

        // ==============================================================================
        // = Loop through all the RevPro Staging records. If the project on the record
        // = exists in the projectMap then it is one we need to work with. In this
        // = case get the project record from the map, add the relaes amount from the
        // = RevPro Staging and then put the updated record back into the map
        // ==============================================================================

        for (RevPro_Staging__c newRevProStagingRec : newRevProStagingMap.values()) {
            pse__Proj__c projectRec = new pse__Proj__c();
            if (projectMap.containsKey(newRevProStagingRec.QSI_Project__c)) {
                projectRec = projectMap.get(newRevProStagingRec.QSI_Project__c);
                projectRec.QSI_RevenueToRevPro__c = projectRec.QSI_RevenueToRevPro__c != null ? 
                                                    projectRec.QSI_RevenueToRevPro__c + newRevProStagingRec.QSI_ReleaseAmount__c : newRevProStagingRec.QSI_ReleaseAmount__c;
                projectMap.put(newRevProStagingRec.QSI_Project__c,projectRec);
            }
        }

        // ==============================================================================
        // = At this point we have a map, projectMap, that has the project records that
        // = have the Revenue to RevPro field changed. We need to update these records
        // = in a manner that will capture any error for a specific project record and
        // = let any other project records to successfully be updated.
        // = For those records that fail, we need to get the error message and load it
        // = into the Revenue to RevPro Update Error field on each of the RevPro Staging
        // = records associated with that Project in this transaction
        // ==============================================================================
 
        Database.SaveResult[] projectSaveResultList = Database.update(projectMap.values(), false);
        for (Integer sr = 0; sr < projectSaveResultList.size(); sr++) {
            if (!projectSaveResultList[sr].isSuccess() || (System.Test.isRunningTest() && triggerToggle.QSI_ForcedErrorInTestClass__c)) {
                String errorMessage = null;
                List <Id> revProStagingIdList = new List <Id>();
                List <RevPro_Staging__c> revProStagingList = new List <RevPro_Staging__c>();
                for (Database.Error srError : projectSaveResultList[sr].getErrors()) {
                    String errormsg = srError.getMessage()+'; Fields: '+srError.getFields();
                    errorMessage = errorMessage == null ? errormsg : errorMessage.length() + errormsg.length() > 1998 ? errorMessage : errorMessage + '; ' + errormsg;
                }
                revProStagingIdList = projectIdToRevProStagingIdListMap.get(projectSaveResultList[sr].getId());
                revProStagingList = [Select id, name, QSI_RevenueToRevProUpdateErrorMessage__c, QSI_RevenueToRevProUpdateError__c From RevPro_Staging__c where Id in :revProStagingIdList];
                for (RevPro_Staging__c revProStagingRec : revProStagingList) {
                    revProStagingRec.QSI_RevenueToRevProUpdateErrorMessage__c = errorMessage != null ? errorMessage : 'Unknown error, manually update Revenue to RevPro amount on the Project';
                    revProStagingRec.QSI_RevenueToRevProUpdateError__c = true;
                    updateRevProStagingList.add(revProStagingRec);
                }
            }
        }

        // ==============================================================================
        // = If we have anything in the updateRevProStagingList it means we had an error
        // = updating at least one project. So, we need to update the records in the
        // = updateRevProStagingList since we loaded the error message on those records
        // ==============================================================================

        if (!updateRevProStagingList.isEmpty()) {
            update updateRevProStagingList;
        }
        system.debug('END QSI_RevProStagingTriggerService.updateRevenueToRevPro');
    } 

    // ============================================================================
    // = getProjectMap
    // ============================================================================

    public static Map<Id,pse__Proj__c> getProjectMap(Set<Id> projectIdSet) {

        Map <ID,pse__Proj__c> projectMap = new Map <ID,pse__Proj__c>([SELECT Id, 
                                                                             Name, 
                                                                             QSI_RevenueToRevPro__c 
                                                                        FROM pse__Proj__c 
                                                                       WHERE ID in :projectIdSet]);

        return projectMap.isEmpty() ? new Map <ID,pse__Proj__c>() : projectMap;
    }

}