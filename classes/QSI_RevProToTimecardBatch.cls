/**
 * @description       : 
 * @author            : Michael Allen - Diabsolut
 * @group             : 
 * @last modified on  : 01-20-2022
 * @last modified by  : Michael Allen - Diabsolut
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   01-10-2022   Michael Allen - Diabsolut   Initial Version
 * 2.0   22-12-2022   Jizhong Ma   JMA round at TC level and set RevPro_Staging__c.QSI_TimecardLookupUpdateError__c to NULL (nothing) when update is successful
**/
public with sharing class QSI_RevProToTimecardBatch implements Database.Batchable<sObject>, Database.Stateful {

    public Boolean FORCE_ERROR = false;

    Set<Id> draftRevenueEventIdSet = new Set<Id>();
    String query = null;
    String finalStatus = String.valueOf(QSI_Utils.FINAL_STATUS);
    Set<String> sourceObjectSet = new Set<String>{'Assignment','Milestone'};
    Set<Id> revProStagingIdSet  = new Set<Id>();
    Map <Id,List<String>> revProToErrorMessageListMap = new Map <Id,List<String>>();
    QSI_RevProIntegrationSetting__mdt globalRevProSettings = QSI_RevProIntegrationSetting__mdt.getInstance('QSI_GlobalRevProSettings');

    /**
    * @description Creates a SOQL query that will get specific draft revenue events records
    *              records that will be queried in the start method
    * @author Michael Allen - Diabsolut | 01-10-2022 
    * @param Set<Id> draftRevenueEventIdSet 
    **/
    public QSI_RevProToTimecardBatch(Set<Id> draftRevenueEventIdSet) {
        system.debug ('START QSI_RevProToTimecardBatch.QSI_RevProToTimecardBatch');
        this.draftRevenueEventIdSet = draftRevenueEventIdSet;
        query = 'SELECT Id,'
              + ' QSI_RevPro_Staging__c,'
              + ' QSI_SourceId__c,'
              + ' QSI_Source_Object__c,'
              + ' QSI_Release_Amount__c,'
              + ' QSI_Status__c '
              + 'FROM Draft_Revenue_Events__c '
              + 'WHERE Id in :draftRevenueEventIdSet '
              + 'AND QSI_Source_Object__c in :sourceObjectSet '
              + 'AND QSI_RevPro_Staging__c != null '
              + 'AND QSI_Status__c = :finalStatus';
              system.debug ('QSI_RevProToTimecardBatch.QSI_RevProToTimecardBatch - draftRevenueEventIdSet: '+draftRevenueEventIdSet);
              system.debug ('QSI_RevProToTimecardBatch.QSI_RevProToTimecardBatch - query: '+query);
        system.debug ('END QSI_RevProToTimecardBatch.QSI_RevProToTimecardBatch');
    }
    
    /**
    * @description Executes the query built in the contructor and passes the results as the
    *              scope to the execute method
    * @author Michael Allen - Diabsolut | 01-10-2022 
    * @param Database.BatchableContext bc 
    * @return Database.QueryLocator 
    **/
    public Database.QueryLocator start(Database.BatchableContext bc) {       
        return Database.getQueryLocator(query);
    }

    /**
    * @description Finds and updates timecard records with the RevPro Staging record id.
    *              builds SET and MAP variables that will be used in the finish method
    *              primarily for error handling.
    * @author Michael Allen - Diabsolut | 01-10-2022 
    * @param Database.BatchableContext bc 
    * @param List<Draft_Revenue_Events__c> scope 
    **/
    public void execute(Database.BatchableContext bc, List<Draft_Revenue_Events__c> scope) {
        system.debug ('START QSI_RevProToTimecardBatch.execute - scope.size: '+scope.size());
        Set <Id> assignmentIdSet    = new Set <Id>();
        Set <Id> milestoneIdSet     = new Set <Id>();

        Map <Id,List<Draft_Revenue_Events__c>> assignmentIdToDreListMap = new Map <Id,List<Draft_Revenue_Events__c>>();
        Map <Id,List<Draft_Revenue_Events__c>> milestoneIdToDreListMap  = new Map <Id,List<Draft_Revenue_Events__c>>();
        Map <Id,Decimal> assignmentToTimecardTotalMap = new Map <Id,Decimal>();
        Map <Id,Decimal> milestoneToTimecardTotalMap  = new Map <Id,Decimal>();

        List <pse__Timecard_Header__c> timecardUpdateList = new List <pse__Timecard_Header__c>();

        // ===================================================================
        // = Do some houskeeping, loading various list and map variables to be
        // = used later on....
        // ===================================================================

        for (Draft_Revenue_Events__c draftRevenueEventRec : scope) {
            List <Draft_Revenue_Events__c> dreList = new List <Draft_Revenue_Events__c>();
            system.debug ('QSI_RevProToTimecardBatch.execute - draftRevenueEventRec.QSI_RevPro_Staging__c: '+draftRevenueEventRec.QSI_RevPro_Staging__c);
            system.debug ('QSI_RevProToTimecardBatch.execute - draftRevenueEventRec.QSI_Source_Object__c: '+draftRevenueEventRec.QSI_Source_Object__c);
            system.debug ('QSI_RevProToTimecardBatch.execute - draftRevenueEventRec.QSI_SourceId__c: '+draftRevenueEventRec.QSI_SourceId__c);
            revProStagingIdSet.add(draftRevenueEventRec.QSI_RevPro_Staging__c);
            if (draftRevenueEventRec.QSI_Source_Object__c == 'Assignment') {
                assignmentIdSet.add(draftRevenueEventRec.QSI_SourceId__c);
                if (assignmentIdToDreListMap.containsKey(draftRevenueEventRec.QSI_SourceId__c)){
                    dreList = assignmentIdToDreListMap.get(draftRevenueEventRec.QSI_SourceId__c);
                }
                dreList.add(draftRevenueEventRec);
                assignmentIdToDreListMap.put(draftRevenueEventRec.QSI_SourceId__c,dreList);
            } else {
                milestoneIdSet.add(draftRevenueEventRec.QSI_SourceId__c);
                if (milestoneIdToDreListMap.containsKey(draftRevenueEventRec.QSI_SourceId__c)){
                    dreList = milestoneIdToDreListMap.get(draftRevenueEventRec.QSI_SourceId__c);
                }
                dreList.add(draftRevenueEventRec);
                milestoneIdToDreListMap.put(draftRevenueEventRec.QSI_SourceId__c,dreList);
            }
        }

        // ===================================================================
        // = Get the timecards that have not been updated for the assignments.
        // ===================================================================

        if (!assignmentIdSet.isEmpty()) {
            List <pse__Timecard_Header__c> timecardList = [SELECT Id,
                                                                  pse__Total_Billable_Amount__c,
                                                                  pse__Bill_Rate__c,
                                                                  pse__Total_Hours__c,
                                                                  QSI_RevProStaging__c,
                                                                  pse__Assignment__c,
                                                                  pse__Milestone__c
                                                             FROM pse__Timecard_Header__c
                                                            WHERE pse__Assignment__c in :assignmentIdSet
                                                              AND pse__Total_Billable_Amount__c != 0
                                                              AND QSI_RevProStaging__c = null
                                                              AND pse__Approved__c = true
                                                              AND QSI_Approved_Date__c >= :globalRevProSettings.QSI_RevProTimecardLookupGoLive__c];

            system.debug ('QSI_RevProToTimecardBatch.execute - assignment timecardList.size: '+timecardList.size());
            
            for (pse__Timecard_Header__c timecardRec : timecardList) {
                Decimal totalAssignmentAmount = 0;
                //totalAssignmentAmount = totalAssignmentAmount.setScale(5);
                if (assignmentToTimecardTotalMap.containsKey(timecardRec.pse__Assignment__c)) {
                    totalAssignmentAmount = assignmentToTimecardTotalMap.get(timecardRec.pse__Assignment__c);
                }
                system.debug ('QSI_RevProToTimecardBatch.execute - timecard amount: '+(timecardRec.pse__Bill_Rate__c * timecardRec.pse__Total_Hours__c));
                //totalAssignmentAmount = totalAssignmentAmount + timecardRec.pse__Total_Billable_Amount__c;
                totalAssignmentAmount = totalAssignmentAmount + (timecardRec.pse__Bill_Rate__c * timecardRec.pse__Total_Hours__c).setScale(2);  //JMA
                assignmentToTimecardTotalMap.put(timecardRec.pse__Assignment__c,totalAssignmentAmount);
                system.debug ('QSI_RevProToTimecardBatch.execute - assignmentToTimecardTotalMap: '+assignmentToTimecardTotalMap);
            }
            for (pse__Timecard_Header__c timecardRec : timecardList) {
                List <Draft_Revenue_Events__c> draftRevenueEventList = assignmentIdToDreListMap.get(timecardRec.pse__Assignment__c);
                Decimal totalAssignmentAmount = assignmentToTimecardTotalMap.get(timecardRec.pse__Assignment__c);
                system.debug ('QSI_RevProToTimecardBatch.execute - assignmentToTimecardTotalMap: '+assignmentToTimecardTotalMap);
                system.debug ('QSI_RevProToTimecardBatch.execute - timecardRec: '+timecardRec);
                for (Draft_Revenue_Events__c draftRevenueEventRec : draftRevenueEventList) {
                    system.debug ('QSI_RevProToTimecardBatch.execute - draftRevenueEventRec: '+draftRevenueEventRec);
                    system.debug ('QSI_RevProToTimecardBatch.execute - totalAssignmentAmount: '+totalAssignmentAmount);
                    system.debug ('QSI_RevProToTimecardBatch.execute - draftRevenueEventRec: '+draftRevenueEventRec.QSI_Release_Amount__c.setScale(2));
                    system.debug ('QSI_RevProToTimecardBatch.execute - totalAssignmentAmount: '+totalAssignmentAmount.setScale(2));
                    //if (totalAssignmentAmount == draftRevenueEventRec.QSI_Release_Amount__c) {
                    //if (totalAssignmentAmount.setScale(2) == draftRevenueEventRec.QSI_Release_Amount__c.setScale(2)) {
                    if (math.ABS(totalAssignmentAmount.setScale(2) - draftRevenueEventRec.QSI_Release_Amount__c.setScale(2)) < 0.03) {
                        timecardRec.QSI_RevProStaging__c = draftRevenueEventRec.QSI_RevPro_Staging__c;
                        timecardUpdateList.add(timecardRec);
                    }
                }                
            }
        }
        system.debug ('QSI_RevProToTimecardBatch.execute - timecardUpdateList.size(): '+timecardUpdateList.size());

        // ===================================================================
        // = Get the timecards that have not been updated for the product
        // = milestones.
        // ===================================================================

        system.debug ('QSI_RevProToTimecardBatch.execute - milestoneIdSet.size(): '+milestoneIdSet.size());

        if (!milestoneIdSet.isEmpty()) {
            List <pse__Timecard_Header__c> timecardList = [SELECT Id,
                                                                  pse__Total_Billable_Amount__c,
                                                                  pse__Bill_Rate__c,
                                                                  pse__Total_Hours__c,
                                                                  QSI_RevProStaging__c,
                                                                  pse__Assignment__c,
                                                                  pse__Milestone__c
                                                             FROM pse__Timecard_Header__c
                                                            WHERE pse__Milestone__c in :milestoneIdSet
                                                              AND pse__Total_Billable_Amount__c != 0
                                                              AND QSI_RevProStaging__c = null
                                                              AND pse__Approved__c = true
                                                              AND QSI_Approved_Date__c >= :globalRevProSettings.QSI_RevProTimecardLookupGoLive__c];
            
            system.debug ('QSI_RevProToTimecardBatch.execute - milestone timecardList.size: '+timecardList.size());
            
            for (pse__Timecard_Header__c timecardRec : timecardList) {
                Decimal totalMilestoneAmount = 0;
                if (milestoneToTimecardTotalMap.containsKey(timecardRec.pse__Milestone__c)) {
                    totalMilestoneAmount = milestoneToTimecardTotalMap.get(timecardRec.pse__Milestone__c);
                }
                totalMilestoneAmount = totalMilestoneAmount + (timecardRec.pse__Bill_Rate__c * timecardRec.pse__Total_Hours__c).setScale(2);  //JMA
                milestoneToTimecardTotalMap.put(timecardRec.pse__Milestone__c,totalMilestoneAmount);
            }
                                                            
            for (pse__Timecard_Header__c timecardRec : timecardList) {
                List <Draft_Revenue_Events__c> draftRevenueEventList = milestoneIdToDreListMap.get(timecardRec.pse__Milestone__c);
                Decimal totalMilestoneAmount = milestoneToTimecardTotalMap.get(timecardRec.pse__Milestone__c);
                for (Draft_Revenue_Events__c draftRevenueEventRec : draftRevenueEventList) {
                    system.debug ('QSI_RevProToTimecardBatch.execute - draftRevenueEventRec: '+draftRevenueEventRec);
                    system.debug ('QSI_RevProToTimecardBatch.execute - totalMilestoneAmount: '+totalMilestoneAmount);
                    system.debug ('QSI_RevProToTimecardBatch.execute - draftRevenueEventRec: '+draftRevenueEventRec.QSI_Release_Amount__c.setScale(2));
                    system.debug ('QSI_RevProToTimecardBatch.execute - totalMilestoneAmount: '+totalMilestoneAmount.setScale(2));
                    //if (totalMilestoneAmount == draftRevenueEventRec.QSI_Release_Amount__c) {
                    //if (totalMilestoneAmount.setScale(2) == draftRevenueEventRec.QSI_Release_Amount__c.setScale(2)) {
                    if (math.ABS(totalMilestoneAmount.setScale(2) - draftRevenueEventRec.QSI_Release_Amount__c.setScale(2)) < 0.03) {
                        timecardRec.QSI_RevProStaging__c = draftRevenueEventRec.QSI_RevPro_Staging__c;
                        timecardUpdateList.add(timecardRec);
                    }
                }                
            }
        }

        // ===================================================================
        // = Time to update the timecards we found. If an error occurs on one
        // = or more of the timecard updates, write the errors to a map
        // = variable for use in the finish method. Allow all updates that do
        // = succeed to be saved in the database. 
        // ===================================================================

        if (!timecardUpdateList.isEmpty()) {
            system.debug ('QSI_RevProToTimecardBatch.execute - update timecardUpdateList');
            List<Database.SaveResult> timecardUpdateResults = Database.update(timecardUpdateList, false);
            system.debug ('QSI_RevProToTimecardBatch.execute - FORCE_ERROR: '+FORCE_ERROR);

            for(Integer i = 0; i < timecardUpdateList.size(); i++){
                Database.SaveResult sr = timecardUpdateResults[i];

                if(!sr.isSuccess() || (FORCE_ERROR && System.Test.isRunningTest())) {
                    system.debug ('QSI_RevProToTimecardBatch.execute - error updating timecardUpdateList');
                    List <String> errorMessageList = new List <String>();
                    String errorMessage = null;
                    if (revProToErrorMessageListMap.containsKey(timecardUpdateList[i].QSI_RevProStaging__c)) {
                        errorMessageList = RevProToErrorMessageListMap.get(timecardUpdateList[i].QSI_RevProStaging__c);
                    }
                    errorMessage = FORCE_ERROR && System.Test.isRunningTest() ? 'Test Error Message' : QSI_Utils.getErrorMessages(sr.getErrors(), 255);
                    errorMessageList.add(errorMessage);
                    revProToErrorMessageListMap.put(timecardUpdateList[i].QSI_RevProStaging__c,errorMessageList);
                }                  
            }
        }
        system.debug ('END QSI_RevProToTimecardBatch.execute - revProStagingIdSet: '+revProStagingIdSet);
        system.debug ('END QSI_RevProToTimecardBatch.execute - revProToErrorMessageListMap: '+revProToErrorMessageListMap);
        system.debug ('END QSI_RevProToTimecardBatch.execute');
    }

    public void finish(Database.BatchableContext bc) {
        system.debug ('START QSI_RevProToTimecardBatch.finish');
        Set <Id> revProUpdateIdSet = new Set <Id>();
        Set <Id> revProStagingTimecardIdSet = new Set <Id>();

        system.debug ('END QSI_RevProToTimecardBatch.finish - revProStagingIdSet: '+revProStagingIdSet);
        system.debug ('END QSI_RevProToTimecardBatch.finish - revProToErrorMessageListMap: '+revProToErrorMessageListMap);
 
        // ================================================================
        // = First, let's check all the RevPro Staging records processed in
        // = this run to see if any the lookup on the timecard was updated
        // = with it. If not then add that RevPro Id to a set that will
        // = get updated with an error
        // ================================================================

        List <pse__Timecard_Header__c> timecardList = [SELECT Id,
                                                              QSI_RevProStaging__c
                                                        FROM pse__Timecard_Header__c
                                                       WHERE QSI_RevProStaging__c in :revProStagingIdSet];
        if (!timecardList.isEmpty()) {
            for (pse__Timecard_Header__c timecardRec : timecardList) {
                revProStagingTimecardIdSet.add(timecardRec.QSI_RevProStaging__c);
            }
            for (Id revProId : revProStagingIdSet) {
                if (!revProStagingTimecardIdSet.contains(revProId)) {
                    revProUpdateIdSet.add(revProId);
                }
            }       
        } else {
            revProUpdateIdSet.addAll(revProStagingIdSet);
        }

        // =================================================================
        // = Now add all the RevPro Ids that were going to be updated on
        // = a timecard but threw an error during the update to the
        // = RevPro Id set that will be updated with an error message
        // =================================================================

        if (!revProToErrorMessageListMap.isEmpty()) {
            revProUpdateIdSet.addAll(revProToErrorMessageListMap.keySet());
        }

        // ===================================================================
        // = if the revProUpdateIdSet has any values then those RevPro records
        // = need to have their timecard lookup update error field updated
        // = with an error message.
        // = 
        // = First we just load the error message field with a genric message
        // = saying we can't find a timecard to update. Then we check to see
        // = if that RevPro record did actuially find a timecard record but
        // = there was an error when updating the lookup field. If that is the
        // = case then we overwrite the generic message with the more specific
        // = message.
        // ===================================================================

//start of added by Jizhong Ma on 12/22/2022
        if (!revProStagingIdSet.isEmpty()) {
            List <RevPro_Staging__c> revProStagingIdSetList = [SELECT Id,
                                                                       QSI_TimecardLookupUpdateError__c
                                                                  FROM RevPro_Staging__c
                                                                 WHERE ID in :revProStagingIdSet];
            if (!revProStagingIdSetList.isempty()) {
                for (RevPro_Staging__c revProStagingIdSetRec : revProStagingIdSetList) {
                    revProStagingIdSetRec.QSI_TimecardLookupUpdateError__c = null;
                }

            }
            update revProStagingIdSetList;
        }
//end of added by Jizhong Ma on 12/22/2022
        
        if (!revProUpdateIdSet.isEmpty()) {
            List <RevPro_Staging__c> revProStagingUpdateList = [SELECT Id,
                                                                       QSI_TimecardLookupUpdateError__c
                                                                  FROM RevPro_Staging__c
                                                                 WHERE ID in :revProUpdateIdSet];
            if (!revProStagingUpdateList.isempty()) {
                for (RevPro_Staging__c revProStagingUpdateRec : revProStagingUpdateList) {
                    revProStagingUpdateRec.QSI_TimecardLookupUpdateError__c = 'Could not find timecards to update.';
                    if (revProToErrorMessageListMap.containsKey(revProStagingUpdateRec.Id)) {
                        String errorMessage = 'The following Timecards failed to be updated: ';
                        List <String> errorMessageList = revProToErrorMessageListMap.get(revProStagingUpdateRec.Id);
                        for (String errorMessageRec : errorMessageList) {
                            errorMessage = (errorMessage + errorMessageRec).Left(255);
                        }
                        if (errorMessage.Length() == 255) {
                            errorMessage = errorMessage.Left(252) + '...';
                        }
                        revProStagingUpdateRec.QSI_TimecardLookupUpdateError__c = errorMessage;
                    } 
                }

            }
            update revProStagingUpdateList;
        }
        system.debug ('END QSI_RevProToTimecardBatch.finish');
    }

}