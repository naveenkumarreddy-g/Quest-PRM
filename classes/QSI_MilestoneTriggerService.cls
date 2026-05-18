/**
 * @description       : 
 * @author            : Michael Allen - Diabsolut
 * @group             : 
 * @last modified on  : 02-25-2022
 * @last modified by  : Michael Allen - Diabsolut
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-02-2022   Michael Allen - Diabsolut   Initial Version
**/
public with sharing class QSI_MilestoneTriggerService {
    private static Id productTrackingRecordTypeId = Schema.SObjectType.pse__Milestone__c.getRecordTypeInfosByName().get('Product Tracking').getRecordTypeId();
    
    /**
    * @description Need to update the bill rate, if the milestone is a product tracking
    *              milestone and the adjusted planned hours are not null and
    *              the adjusted planned hours were changed, on open resource requests,
    *              assignments, and timecards that are in saved or submitted status
    * @author Michael Allen - Diabsolut | 02-02-2022 
    * @param List<pse__Milestone__c> newList 
    * @param Map<Id pse__Milestone__c> oldMap 
    **/
    public static void updateBillRate(List<pse__Milestone__c> newList, Map<Id, pse__Milestone__c> oldMap) {

        Set <Id> productMilestoneIdSet = new Set <Id>();
        Map <Id, Decimal> productMilestoneIdToNewBillRateMap = new Map <Id,Decimal>();

        // ======================================================================
        // = Read thru the new milestone records. Get the old milestone record
        // = and if the old and new adjusted planned hours are different 
        // = and the product on the milestone is a Fixed Fee product then
        // = add the milestone id and the newly calculated bill rate into a map
        // = variable for use later in getting and updating the assignment,
        // = resource request and timecard records which are still open.
        // ======================================================================

        for (pse__Milestone__c newRec : newList) {
            if (newRec.RecordTypeId == productTrackingRecordTypeId) {
                pse__Milestone__c oldRec = new pse__Milestone__c();
                oldRec = oldMap.get(newRec.Id);
                if (newRec.QSI_AdjustedPlannedHours__c != null && (oldRec.QSI_AdjustedPlannedHours__c == null || 
                                                                   newRec.QSI_AdjustedPlannedHours__c != oldRec.QSI_AdjustedPlannedHours__c)) {
                    productMilestoneIdSet.add(newRec.Id);
                }
                if (!productMilestoneIdSet.isEmpty()) {
                    for (pse__Milestone__c milestoneRec : [SELECT Id,
                                                                  Name,
                                                                  QSI_AdjustedPlannedHours__c,
                                                                  pse__Milestone_Amount__c,
                                                                  pse__Billable_Amount_In_Financials__c,
                                                                  pse__Billable_Hours_In_Financials__c,
                                                                  QSI_Order_Product__r.Product2.QuantityUnitOfMeasure
                                                             FROM pse__Milestone__c
                                                            WHERE Id in :productMilestoneIdSet]) {
                        if (milestoneRec.QSI_Order_Product__r.Product2.QuantityUnitOfMeasure != null &&
                            milestoneRec.QSI_Order_Product__r.Product2.QuantityUnitOfMeasure == 'Fixed Fee') {
                            Decimal newBillRate = (milestoneRec.pse__Milestone_Amount__c - milestoneRec.pse__Billable_Amount_In_Financials__c) / 
                                                  (milestoneRec.QSI_AdjustedPlannedHours__c - milestoneRec.pse__Billable_Hours_In_Financials__c);
                            productMilestoneIdToNewBillRateMap.put(milestoneRec.Id,newBillRate);
                        }                          
                    }
                }
            }
        }

        if (!productMilestoneIdToNewBillRateMap.isEmpty()) {

            // =========================================================================
            // = Get a list of open assignments for the product milestones, create a
            // = map of asignment Ids to milestone ids and set the bill rate on the
            // = assignments to the calculated bill rate from the milestone.
            // = Update the assignment records and then get a list of saved/submitted
            // = nillable timecards for those asignments and set the original bill rate
            // = to the calculated bill rate and then calculate the bill rate on the
            // = timecard based on the rate type and the original bill rate. Once done
            // = update the timecard records.
            // =========================================================================

            Map <Id,Id> assignmentIdToMilestoneIdMap = new Map<Id,Id>();
            List <pse__Assignment__c> assignmentList  = [SELECT Id,
                                                                Name,
                                                                pse__Bill_Rate__c,
                                                                Product_Milestone__c
                                                        FROM pse__Assignment__c
                                                        WHERE Product_Milestone__c in :productMilestoneIdToNewBillRateMap.keySet()
                                                            AND pse__Closed_for_Time_Entry__c = false
                                                            AND QSI_Remaining_Planned_Hours_To_Bill__c > 0
                                                        ];
            for (pse__Assignment__c assignmentRec : assignmentList) {
                assignmentIdToMilestoneIdMap.put(assignmentRec.Id,assignmentRec.Product_Milestone__c);
                assignmentRec.pse__Bill_Rate__c = productMilestoneIdToNewBillRateMap.get(assignmentRec.Product_Milestone__c);
            }
            if (!assignmentList.isEmpty()) {
                update assignmentList;

                List <pse__Timecard_Header__c> timecardList = [SELECT Id,
                                                                      Name,
                                                                      pse__Assignment__c,
                                                                      pse__Bill_Rate__c,
                                                                      QSI_Original_Bill_Rate__c,
                                                                      QSI_Rate_Type__c
                                                                 FROM pse__Timecard_Header__c
                                                                WHERE pse__Assignment__c in :assignmentIdToMilestoneIdMap.keySet()
                                                                  AND pse__Billable__c = true
                                                                  AND pse__Status__c in ('Saved','Submitted')
                                                              ];
                for (pse__Timecard_Header__c timecardRec : timecardList) {
                    timecardRec.QSI_Original_Bill_Rate__c = null;
                    timecardRec.pse__Bill_Rate__c = productMilestoneIdToNewBillRateMap.get(assignmentIdToMilestoneIdMap.get(timecardRec.pse__Assignment__c));
                    //timecardRec.QSI_Original_Bill_Rate__c = productMilestoneIdToNewBillRateMap.get(assignmentIdToMilestoneIdMap.get(timecardRec.pse__Assignment__c));
                    //switch on timecardRec.QSI_Rate_Type__c {
                    //    when 'Regular' { timecardRec.pse__Bill_Rate__c = timecardRec.QSI_Original_Bill_Rate__c; }
                    //    when 'Time & Half' { timecardRec.pse__Bill_Rate__c = timecardRec.QSI_Original_Bill_Rate__c * 1.5; }	
                    //    when 'Double Time' { timecardRec.pse__Bill_Rate__c = timecardRec.QSI_Original_Bill_Rate__c * 2; }
                    //}
                }
                if (!timecardList.isEmpty()) {
                    update timecardList;
                }
            }

            // =========================================================================
            // = Get the open resource requests for the product milestone and set the
            // = requested bill rate on the records and then update the records
            // =========================================================================

            List <pse__Resource_Request__c> resourceRequestList = [SELECT Id,
                                                                        Name,
                                                                        pse__Requested_Bill_Rate__c,
                                                                        QSI_Product_Milestone__c
                                                                    FROM pse__Resource_Request__c
                                                                    WHERE QSI_Product_Milestone__c in :productMilestoneIdToNewBillRateMap.keySet()
                                                                    AND pse__Staffer_Resource__c = null
                                                                    AND pse__Assignment__c = null
                                                                    AND pse__Resource_Held__c = false 
                                                                    AND pse__Status__c != 'Cancelled'
                                                                ];
            for (pse__Resource_Request__c resourceRequestRec : resourceRequestList) {
                resourceRequestRec.pse__Requested_Bill_Rate__c = productMilestoneIdToNewBillRateMap.get(resourceRequestRec.QSI_Product_Milestone__c);
            }
            if (!resourceRequestList.isEmpty()) {
                update resourceRequestList;
            }
                                                    
        }
    } 

    /**
    * @description 
    * @author Michael Allen - Diabsolut | 02-14-2022 
    * @param List<pse__Milestone__c> newList 
    * @param Map<Id pse__Milestone__c> oldMap 
    **/
    public static void checkMilestonePlannedHours(List<pse__Milestone__c> newList, Map<Id, pse__Milestone__c> oldMap) {

        Set <Id> orderProductIdSet = new Set <Id>();
        Set <Id> projectIdSet = new Set <Id>();
        Map <Id,OrderItem> orderProductMap = new Map<Id,OrderItem>();
        Map <Id,pse__Proj__c> projectMap = new Map<Id,pse__Proj__c>();

        for (pse__Milestone__c newRec : newList) {
            system.debug('QSI_MilestoneTriggerService.checkMilestonePlannedHours - productTrackingRecordTypeId: '+productTrackingRecordTypeId);
            system.debug('QSI_MilestoneTriggerService.checkMilestonePlannedHours - newRec.RecordTypeId        : '+newRec.RecordTypeId);
            system.debug('QSI_MilestoneTriggerService.checkMilestonePlannedHours - newRec.QSI_Order_Product__c: '+newRec.QSI_Order_Product__c);
            if (newRec.RecordTypeId == productTrackingRecordTypeId && newRec.QSI_Order_Product__c != null) {
                pse__Milestone__c oldRec = new pse__Milestone__c();
                oldRec = oldMap.get(newRec.Id);
                system.debug('QSI_MilestoneTriggerService.checkMilestonePlannedHours - newRec.pse__Planned_Hours__c: '+newRec.pse__Planned_Hours__c);
                system.debug('QSI_MilestoneTriggerService.checkMilestonePlannedHours - oldRec.pse__Planned_Hours__c: '+oldRec.pse__Planned_Hours__c);
                if ((newRec.pse__Planned_Hours__c != null && oldRec.pse__Planned_Hours__c == null) ||
                    (newRec.pse__Planned_Hours__c != null && oldRec.pse__Planned_Hours__c != null && newRec.pse__Planned_Hours__c != oldRec.pse__Planned_Hours__c)) {
                        orderProductIdSet.add(newRec.QSI_Order_Product__c);
                        projectIdSet.add(newRec.pse__Project__c);        
                }
            }
        }

        if (!orderProductIdSet.isEmpty() && !projectIdSet.isEmpty()) {
            orderProductMap = getOrderProductMap(orderProductIdSet);
            projectMap = getProjectMap(projectIdSet);
            if (orderProductMap != null && !orderProductMap.isEmpty()) {
                for (pse__Milestone__c newRec : newList) {
                    system.debug('QSI_MilestoneTriggerService.checkMilestonePlannedHours - orderProductMap.get(newRec.QSI_Order_Product__c).Product2.QuantityUnitOfMeasure: '+orderProductMap.get(newRec.QSI_Order_Product__c).Product2.QuantityUnitOfMeasure);
                    if (orderProductMap.containsKey(newRec.QSI_Order_Product__c) && 
                        orderProductMap.get(newRec.QSI_Order_Product__c).Product2.QuantityUnitOfMeasure != 'Fixed Fee') {
                            Decimal soldHours = orderProductMap.get(newRec.QSI_Order_Product__c).Product2.QuantityUnitOfMeasure == 'Hourly' ?
                                                orderProductMap.get(newRec.QSI_Order_Product__c).Quantity : 
                                                orderProductMap.get(newRec.QSI_Order_Product__c).Quantity * projectMap.get(newRec.pse__Project__c).pse__Work_Calendar__r.pse__Standard_Hours_Per_Day__c;
                            system.debug('QSI_MilestoneTriggerService.checkMilestonePlannedHours - orderProductMap.get(newRec.QSI_Order_Product__c).Quantity: '+orderProductMap.get(newRec.QSI_Order_Product__c).Quantity);
                            system.debug('QSI_MilestoneTriggerService.checkMilestonePlannedHours - projectMap.get(newRec.pse__Project__c).pse__Work_Calendar__r.pse__Standard_Hours_Per_Day__c: '+projectMap.get(newRec.pse__Project__c).pse__Work_Calendar__r.pse__Standard_Hours_Per_Day__c);
                            system.debug('QSI_MilestoneTriggerService.checkMilestonePlannedHours - soldHours: '+soldHours);
                            if (newRec.pse__Planned_Hours__c > soldHours) {
                                system.debug('QSI_MilestoneTriggerService.checkMilestonePlannedHours - addError to newRec');
                                newRec.addError(Label.QSI_Planned_Hours_Cannot_Exceed_Sold_Hours);
                            }
                    } 
                }
            }
        }

    } 

    /**
    * @description 
    * @author Michael Allen - Diabsolut | 02-14-2022 
    * @param List<pse__Milestone__c> newList 
    **/
    public static void checkMilestonePlannedHours(List<pse__Milestone__c> newList) {

        Set <Id> orderProductIdSet = new Set <Id>();
        Set <Id> projectIdSet = new Set <Id>();
        Map <Id,OrderItem> orderProductMap = new Map<Id,OrderItem>();
        Map <Id,pse__Proj__c> projectMap = new Map<Id,pse__Proj__c>();

        for (pse__Milestone__c newRec : newList) {
            if (newRec.RecordTypeId == productTrackingRecordTypeId && newRec.QSI_Order_Product__c != null) {
                orderProductIdSet.add(newRec.QSI_Order_Product__c);
                projectIdSet.add(newRec.pse__Project__c);
            }
        }

        if (!orderProductIdSet.isEmpty() && !projectIdSet.isEmpty()) {
            orderProductMap = getOrderProductMap(orderProductIdSet);
            projectMap = getProjectMap(projectIdSet);
            if (orderProductMap != null && !orderProductMap.isEmpty()) {
                for (pse__Milestone__c newRec : newList) {
                    if (orderProductMap.containsKey(newRec.QSI_Order_Product__c) && 
                        orderProductMap.get(newRec.QSI_Order_Product__c).Product2.QuantityUnitOfMeasure != 'Fixed Fee') {
                            Decimal soldHours = orderProductMap.get(newRec.QSI_Order_Product__c).Product2.QuantityUnitOfMeasure == 'Hourly' ?
                                                orderProductMap.get(newRec.QSI_Order_Product__c).Quantity : 
                                                orderProductMap.get(newRec.QSI_Order_Product__c).Quantity * projectMap.get(newRec.pse__Project__c).pse__Work_Calendar__r.pse__Standard_Hours_Per_Day__c;
                            if (newRec.pse__Planned_Hours__c > soldHours) {
                                newRec.addError(Label.QSI_Planned_Hours_Cannot_Exceed_Sold_Hours);
                            }
                    } 
                }
            }
        }
    } 

    /**
    * @description 
    * @author Michael Allen - Diabsolut | 02-14-2022 
    * @param Set<Id> orderProductIdSet 
    * @return Map<Id, OrderItem> 
    **/
    public static Map<Id,OrderItem> getOrderProductMap(Set<Id> orderProductIdSet) {
        Map <Id,OrderItem> orderProductMap = new Map <Id,OrderItem>([SELECT Id,
                                                                            OrderItemNumber,
                                                                            Quantity,
                                                                            Product2.QuantityUnitOfMeasure
                                                                       FROM OrderItem
                                                                      WHERE Id in :orderProductIdSet
                                                                    ]);
        return orderProductMap != null && !orderProductMap.isEmpty() ? orderProductMap : new Map<Id,OrderItem>();
    }

    /**
    * @description 
    * @author Michael Allen - Diabsolut | 02-14-2022 
    * @param Set<Id> projectIdSet 
    * @return Map<Id, pse__Proj__c> 
    **/
    public static Map<Id,pse__Proj__c> getProjectMap(Set<Id> projectIdSet) {
        Map <Id,pse__Proj__c> projectMap = new Map <Id,pse__Proj__c>([SELECT Id,
                                                                             Name,
                                                                             pse__Work_Calendar__r.pse__Standard_Hours_Per_Day__c
                                                                        FROM pse__Proj__c
                                                                       WHERE Id in :projectIdSet
                                                                     ]);
        return projectMap != null && !projectMap.isEmpty() ? projectMap : new Map<Id,pse__Proj__c>();        
    }
}