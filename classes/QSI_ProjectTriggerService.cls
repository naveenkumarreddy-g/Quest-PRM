/**
 * @description       : 
 * @author            : Michael Allen - Diabsolut
 * @group             : 
 * @last modified on  : 03-11-2022
 * @last modified by  : Michael Allen - Diabsolut
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-25-2022   Michael Allen - Diabsolut   Initial Version
**/
public with sharing class QSI_ProjectTriggerService {

    public static final Id productTrackingRecordTypeId = Schema.SObjectType.pse__Milestone__c.getRecordTypeInfosByName().get('Product Tracking').getRecordTypeId();

    /**
    * @description When a project goes from being "Ahead of Paper" to having paper :), we
    *              need to calculate the bill rate for all open assignments, resource requests 
    *              and unapproved timecards. This only occurs for those objects that are
    *              associated with product milestones that are on the project that has gotten
    *              its paper (Ahead of Paper field is false, null)
    * @author Michael Allen - Diabsolut | 02-25-2022 
    * @param Map<Id pse__Proj__c> newProjectMap 
    * @param Map<Id pse__Proj__c> oldProjectMap 
    **/
    public static void aheadOfPaperBillRateUpdates(Map<Id,pse__Proj__c> newProjectMap, Map<Id, pse__Proj__c> oldProjectMap) {

        Map <Id,pse__Proj__c> projectMap = new Map <Id,pse__Proj__c>();

        // =============================================================================
        // = Let's get a map of projects that were changed from not having paper to
        // = having paper...
        // =============================================================================

        for (pse__Proj__c newProjectRec : newProjectMap.values()) {
            pse__Proj__c oldProjectRec = new pse__Proj__c();
            oldProjectRec = oldProjectMap.get(newProjectRec.Id);
            if (!newProjectRec.QSI_Ahead_of_Paper__c && oldProjectRec.QSI_Ahead_of_Paper__c) {
                projectMap.put(newProjectRec.Id,newProjectRec);
            }
        }

        // ==============================================================================
        // = If we have any projects that just got paper then we can start the bill rate
        // = calculations for the assignments, timecards, and resource requests
        // ==============================================================================

        if (!projectMap.isEmpty()) {

            // ==============================================================================
            // = First get a map of product milestones from all of the projects
            // ==============================================================================

            Map <Id,pse__Milestone__c> productMilestoneMap = getProductMilestoneMap(projectMap.keySet());

            // ==============================================================================
            // = If we found some product milestones start the calculation process
            // ==============================================================================

            if (!productMilestoneMap.isEmpty()) {

                // ==============================================================================
                // = Let's do the assignments...
                // ==============================================================================

                Map <Id,pse__Assignment__c> assignmentMap            = getAssignmentMap(projectMap.keySet(),productMilestoneMap.keySet());
                if (!assignmentMap.isEmpty()) {
                    AssignmentTriggerService.calculateBillRate(assignmentMap.values(), projectMap.keySet(),productMilestoneMap.keySet());
                    update assignmentMap.values();

                    // ==============================================================================
                    // = Now let's do the timecards related to those assignments
                    // ==============================================================================

                    Map <Id, pse__Timecard_Header__c> timecardMap = getTimecardMap(assignmentMap);

                    if (!timecardMap.isEmpty()) {
                        for (pse__Timecard_Header__c timecardRec : timecardMap.values()) {
                            timecardRec.QSI_Original_Bill_Rate__c = null;
                            timecardRec.pse__Bill_Rate__c = assignmentMap.get(timecardRec.pse__Assignment__c).pse__Bill_Rate__c;
                            if (timecardRec.pse__Status__c == 'Approved') {
                                timecardRec.pse__Admin_Global_Edit__c = true;
                                timecardRec.pse__Audit_Notes__c = 'Ahead of Paper Bill Rate re-calculation';
                            }
                        }
                        update timecardMap.values();
                    }
    

                }

                // ==============================================================================
                // = Finally, let's do the resource request
                // ==============================================================================

                Map <Id,pse__Resource_Request__c> resourceRequestMap = getResourceRequestMap(productMilestoneMap.keySet());
                if (!resourceRequestMap.isEmpty()) {
                    ResourceRequestTriggerService.calculateRequestedBillRate(resourceRequestMap.values(), projectMap.keySet(),productMilestoneMap.keySet());
                    update resourceRequestMap.values();
                }
            }
        }

    }

    /**
    * @description 
    * @author Michael Allen - Diabsolut | 02-25-2022 
    * @param Set<Id> projectIdSet 
    * @return Map<Id, pse__Milestone__c> 
    **/
    public static Map <Id,pse__Milestone__c> getProductMilestoneMap(Set <Id> projectIdSet) {

        Map <Id,pse__Milestone__c> productMilestoneMap = new Map <id,pse__Milestone__c>([SELECT Id,
                                                                                                Name,
                                                                                                QSI_AdjustedPlannedHours__c,
                                                                                                pse__Project__c,
                                                                                                pse__Planned_Hours__c,
                                                                                                pse__Milestone_Amount__c,
                                                                                                pse__Billable_Amount_In_Financials__c,
                                                                                                pse__Billable_Hours_In_Financials__c,
                                                                                                QSI_Order_Product__r.Product2.QuantityUnitOfMeasure
                                                                                           FROM pse__Milestone__c
                                                                                          WHERE pse__Project__c in :projectIdSet
                                                                                            AND RecordTypeId = :productTrackingRecordTypeId
                                                                                        ]);
        return productMilestoneMap != null && !productMilestoneMap.isEmpty() ? productMilestoneMap : new Map <Id,pse__Milestone__c>();    

    }
    
    /**
    * @description 
    * @author Michael Allen - Diabsolut | 02-25-2022 
    * @param Set<Id> projectIdSet 
    * @param Set<Id> productMilestoneIdSet 
    * @return Map<Id, pse__Assignment__c> 
    **/
    public static Map <Id,pse__Assignment__c> getAssignmentMap(Set <Id> projectIdSet, Set <Id> productMilestoneIdSet) {
        Map <Id,pse__Assignment__c> assignmentMap = new Map <id,pse__Assignment__c>([SELECT Id,
                                                                                            Name,
                                                                                            pse__Bill_Rate__c,
                                                                                            pse__Project__c,
                                                                                            Product_Milestone__c
                                                                                        FROM pse__Assignment__c
                                                                                        WHERE pse__Project__c in :projectIdSet
                                                                                        AND Product_Milestone__c in :productMilestoneIdSet
                                                                                        AND pse__Closed_for_Time_Entry__c = false 
                                                                                        AND QSI_Remaining_Planned_Hours_To_Bill__c > 0
                                                                                    ]);
        return assignmentMap != null && !assignmentMap.isEmpty() ? assignmentMap : new Map <Id,pse__Assignment__c>();    
    }

    /**
    * @description 
    * @author Michael Allen - Diabsolut | 02-25-2022 
    * @param Set<Id> projectIdSet 
    * @param Set<Id> productMilestoneIdSet 
    * @return Map<Id, pse__Resource_Request__c> 
    **/
    public static Map <Id,pse__Resource_Request__c> getResourceRequestMap(Set <Id> productMilestoneIdSet) {
        Map <id,pse__Resource_Request__c> resourceRequestMap = new Map <Id,pse__Resource_Request__c>([SELECT Id,
                                                                                                             Name,
                                                                                                             pse__Project__c,
                                                                                                             pse__Requested_Bill_Rate__c,
                                                                                                             QSI_Product_Milestone__c
                                                                                                        FROM pse__Resource_Request__c
                                                                                                       WHERE QSI_Product_Milestone__c in :productMilestoneIdSet
                                                                                                         AND pse__Staffer_Resource__c = null
                                                                                                         AND pse__Assignment__c = null
                                                                                                         AND pse__Resource_Held__c = false 
                                                                                                         AND pse__Status__c != 'Cancelled'
                                                                                                     ]);
        return resourceRequestMap != null && !resourceRequestMap.isEmpty() ? resourceRequestMap : new Map <Id,pse__Resource_Request__c>();
    }

    /**
    * @description 
    * @author Michael Allen - Diabsolut | 02-25-2022 
    * @param Map<Id pse__Assignment__c> assignmentMap 
    * @return Map<Id, pse__Timecard_Header__c> 
    **/
    public static Map <Id,pse__Timecard_Header__c> getTimecardMap(Map <Id,pse__Assignment__c> assignmentMap) {
        Map <Id, pse__Timecard_Header__c> timecardMap = new Map <Id,pse__Timecard_Header__c> ([SELECT Id,
                                                                                                      Name,
                                                                                                      pse__Assignment__c,
                                                                                                      pse__Bill_Rate__c,
                                                                                                      pse__Audit_Notes__c,
                                                                                                      pse__Admin_Global_Edit__c,
                                                                                                      QSI_Original_Bill_Rate__c,
                                                                                                      pse__Status__c,
                                                                                                      QSI_Rate_Type__c
                                                                                                 FROM pse__Timecard_Header__c
                                                                                                WHERE pse__Assignment__c in :assignmentMap.keySet()
                                                                                                  AND pse__Billable__c = true
                                                                                                  AND pse__Status__c != 'Rejected'
                                                                                                  AND pse__Bill_Rate__c = 0.00
                                                                                                  //AND pse__Status__c in ('Saved','Submitted')
                                                                                              ]);
        return timecardMap != null && !timecardMap.isEmpty() ? timecardMap : new Map <Id,pse__Timecard_Header__c>();
    }


}