/**
 * @description       : 
 * @author            : Foundry52
 * @group             : 
 * @last modified on  : 04-04-2022
 * @last modified by  : Michael Allen - Diabsolut
 * Modifications Log 
 * Ver   Date         Author          Modification
 * 1.0   04-06-2021   Foundry52       Initial Version
 * 1.1   05-03-2021   Michael Allen   Changed the field updated in the populatePlannedBillRate
 *                                    method from pse__Planned_Bill_Rate__c to pse__Bill_Rate__c
 * 1.2   05-14-2021   Michael Allen   Added the new method setMilestoneTotalPlannedHours
 * 1.3   08-16-2021   Michael Allen   Changed logic to ignore project billing type as criteria
 *                                    and to not validate any product that has a Quantity Unit
 *                                    Of Measure equal to "Fixed Fee"
 * 1.4   08-18-2021   Michael Allen   Changed the checkMilestoneTotalPlannedHours method to
 *                                    get the hours per day from the work calendar on the project
 *                                    instead of the work calendar on the resource. Created a new
 *                                    method getProjectMap
 * 1.5   09-16-2021   Michael Allen   Changed bill rate calculation in the populatePlannedBillRate
 *                                    method for Fixed Fee products no matter the billing type on 
 *                                    the project. Changed from using the work calendar associated
 *                                    with the resource to the one on the project to get the
 *                                    standard hours per day
 * 1.6   01-29-2022   Michael Allen   Removed check for project billing type from non-fixed fee
 *                                    product milestones
 * 1.7   01-31-2022   Michael Allen   Updated the Bill Rate calculation on assignments for Fixed Fee
 *                                    product milestones.
**/
public without sharing class AssignmentTriggerService {
    public static final String TIME_AND_MATERIALS_TYPE = 'Time and Materials'; 
    public static final String FIXED_PRICE_TYPE = 'Fixed Price'; 
    public static final String FIXED_FEE = 'Fixed Fee'; 
    public static final Id productTrackingRecordTypeId = Schema.SObjectType.pse__Milestone__c.getRecordTypeInfosByName().get('Product Tracking').getRecordTypeId();
    public static final Id milestoneRecordTypeId = Schema.SObjectType.pse__Milestone__c.getRecordTypeInfosByName().get('Milestone').getRecordTypeId();

    // ============================================================================
    // = populatePlannedBillRate
    // ============================================================================
      
    public static void populatePlannedBillRate(Boolean isUpdate, List<pse__Assignment__c> newList, Map<Id, pse__Assignment__c> oldMap) {
        Set<Id> projectIds = new Set<Id>();
        Set<Id> productMilestoneIds = new Set<Id>();
        //Set<Id> resourceIdSet = new Set<Id>();
        Map <Id,pse__Work_Calendar__c> resourceIdToWorkCalendarMap = new Map <Id,pse__Work_Calendar__c>();

        
        for(pse__Assignment__c assignment : newList){
            //system.debug('AssignmentTriggerService.populatePlannedBillRate - assignment.Product_Milestone__c: '+assignment.Product_Milestone__c);
            //system.debug('AssignmentTriggerService.populatePlannedBillRate - assignment.pse__Project__c: '+assignment.pse__Project__c);
            //system.debug('AssignmentTriggerService.populatePlannedBillRate - isUpdate: '+isUpdate);
            if(assignment.Product_Milestone__c == NULL || assignment.pse__Project__c == NULL) {
                continue;
            }
            
            if(isUpdate && oldMap.get(assignment.Id).Product_Milestone__c != NULL 
                        && assignment.Product_Milestone__c == oldMap.get(assignment.Id).Product_Milestone__c){
                continue;
            }
            
            projectIds.add(assignment.pse__Project__c);
            productMilestoneIds.add(assignment.Product_Milestone__c);
            //resourceIdSet.add(assignment.pse__Resource__c);
        }
        
        if(projectIds.isEmpty() || productMilestoneIds.isEmpty()) {
            return;
        }

        //resourceIdToWorkCalendarMap = getResourceIdToWorkCalendarMap(resourceIdSet);
        
        //Map<Id, pse__Proj__c> projectMap = new Map<Id, pse__Proj__c>([SELECT pse__Billing_Type__c FROM pse__Proj__c WHERE Id = :projectIds]);

        // ==================================================================================
        // = Moved the bill rate calculation to a method so that this code can be called
        // = from other classes/methods, thus keeping the logic all in one place.
        // ==================================================================================

        calculateBillRate(newList, projectIds, productMilestoneIds);

/*
        Map<Id, pse__Proj__c> projectMap = getProjectMap(projectIds);
        
        Map<Id, pse__Milestone__c> productMilestoneMap = new Map<Id, pse__Milestone__c>([SELECT QSI_Order__c, 
                                                                                                QSI_Order_Product__c, 
                                                                                                QSI_Order_Product__r.UnitPrice, 
                                                                                                QSI_Order_Product__r.TotalPrice,
                                                                                                QSI_Order_Product__r.Product2.QuantityUnitOfMeasure,
                                                                                                RecordTypeId,
                                                                                                pse__Milestone_Amount__c,
                                                                                                pse__Billable_Amount_In_Financials__c,
                                                                                                pse__Billable_Hours_In_Financials__c,
                                                                                                QSI_AdjustedPlannedHours__c,
                                                                                                pse__Planned_Hours__c
                                                                                           FROM pse__Milestone__c 
                                                                                          WHERE Id = :productMilestoneIds]);
        
        for(pse__Assignment__c assignment : newList){
            if (productMilestoneMap.get(assignment.Product_Milestone__c).RecordTypeId == productTrackingRecordTypeId) {
                //if(projectMap.get(assignment.pse__Project__c).pse__Billing_Type__c != null 
                //   && projectMap.get(assignment.pse__Project__c).pse__Billing_Type__c.equals(TIME_AND_MATERIALS_TYPE)
                //   && productMilestoneMap.get(assignment.Product_Milestone__c).QSI_Order_Product__c != null){
                if (projectMap.get(assignment.pse__Project__c).QSI_Ahead_of_Paper__c) {
                    assignment.pse__Bill_Rate__c = 0.00;
                } else if(productMilestoneMap.get(assignment.Product_Milestone__c).QSI_Order_Product__c != null) {
                    //system.debug('AssignmentTriggerService.populatePlannedBillRate - productMilestoneMap.pse__Milestone_Amount__c: '+productMilestoneMap.get(assignment.Product_Milestone__c).pse__Milestone_Amount__c);
                    //system.debug('AssignmentTriggerService.populatePlannedBillRate - productMilestoneMap.pse__Planned_Hours__c: '+productMilestoneMap.get(assignment.Product_Milestone__c).pse__Planned_Hours__c);
                    String projectBillingType = projectMap.get(assignment.pse__Project__c).pse__Billing_Type__c != null ? projectMap.get(assignment.pse__Project__c).pse__Billing_Type__c : 'Unknown';
                    //Decimal totalPrice = productMilestoneMap.get(assignment.Product_Milestone__c).QSI_Order_Product__r.TotalPrice;

                    Decimal productMilestoneAmount = productMilestoneMap.get(assignment.Product_Milestone__c).pse__Milestone_Amount__c != null ? 
                                                    productMilestoneMap.get(assignment.Product_Milestone__c).pse__Milestone_Amount__c : 0;
                    Decimal productMilestoneplannedHours = productMilestoneMap.get(assignment.Product_Milestone__c).pse__Planned_Hours__c != null ? 
                                                        productMilestoneMap.get(assignment.Product_Milestone__c).pse__Planned_Hours__c : 0;
                    productMilestoneAmount = productMilestoneMap.get(assignment.Product_Milestone__c).QSI_AdjustedPlannedHours__c != null ?
                                            productMilestoneMap.get(assignment.Product_Milestone__c).pse__Milestone_Amount__c - productMilestoneMap.get(assignment.Product_Milestone__c).pse__Billable_Amount_In_Financials__c : 
                                            productMilestoneAmount;

                    productMilestoneplannedHours = productMilestoneMap.get(assignment.Product_Milestone__c).QSI_AdjustedPlannedHours__c != null ?
                                                productMilestoneMap.get(assignment.Product_Milestone__c).QSI_AdjustedPlannedHours__c - productMilestoneMap.get(assignment.Product_Milestone__c).pse__Billable_Hours_In_Financials__c : 
                                                productMilestoneplannedHours;
                                                
                    Decimal fixedFeeBillRate = productMilestoneplannedHours != 0 ? 
                                            productMilestoneAmount / productMilestoneplannedHours : 0;
                    Decimal unitPrice = productMilestoneMap.get(assignment.Product_Milestone__c).QSI_Order_Product__r.UnitPrice;
                    String quantityUnitOfMeasure = productMilestoneMap.get(assignment.Product_Milestone__c).QSI_Order_Product__r.Product2.QuantityUnitOfMeasure;
                    //Decimal hoursPerDay = resourceIdToWorkCalendarMap.containsKey(assignment.pse__Resource__c) && resourceIdToWorkCalendarMap.get(assignment.pse__Resource__c).pse__Standard_Hours_Per_Day__c != null ? resourceIdToWorkCalendarMap.get(assignment.pse__Resource__c).pse__Standard_Hours_Per_Day__c : 8;
                    //Decimal hoursPerDay = projectMap.get(assignment.pse__Project__c).pse__Work_Calendar__r.pse__Standard_Hours_Per_Day__c;
                    Decimal hoursPerDay = projectMap.get(assignment.pse__Project__c).pse__Work_Calendar__r.pse__Standard_Hours_Per_Day__c != null ?
                                        projectMap.get(assignment.pse__Project__c).pse__Work_Calendar__r.pse__Standard_Hours_Per_Day__c : 0;
                                        
                    switch on quantityUnitOfMeasure {
                        //when 'Hourly' { assignment.pse__Planned_Bill_Rate__c = unitPrice; }	
                        //when 'Fixed Fee' { assignment.pse__Planned_Bill_Rate__c = unitPrice; }
                        //when 'Daily' { assignment.pse__Planned_Bill_Rate__c = unitPrice; }
                        //when 'Hourly' { assignment.pse__Bill_Rate__c = unitPrice != null && projectBillingType == TIME_AND_MATERIALS_TYPE ? unitPrice : null; }	
                        when 'Hourly' { assignment.pse__Bill_Rate__c = unitPrice != null ? unitPrice : null; }	
                        //when 'Fixed Fee' { assignment.pse__Bill_Rate__c = totalPrice != null ? totalPrice : null; }
                        when 'Fixed Fee' { assignment.pse__Bill_Rate__c = fixedFeeBillRate; }
                        //when 'Daily' { assignment.pse__Bill_Rate__c = unitPrice != null && projectBillingType == TIME_AND_MATERIALS_TYPE ? unitPrice / hoursPerDay : null; }
                        when 'Daily' { assignment.pse__Bill_Rate__c = unitPrice != null && hoursPerDay != 0 ? unitPrice / hoursPerDay : null; }
                        //when else { assignment.pse__Bill_Rate__c = unitPrice != null && projectBillingType == TIME_AND_MATERIALS_TYPE ? unitPrice : null; }
                        when else { assignment.pse__Bill_Rate__c = unitPrice != null ? unitPrice : null; }
                    }
                } 
            }
        }
*/
    } 

    // ============================================================================
    // = calculateBillRate
    // ============================================================================

    public static void calculateBillRate(list<pse__Assignment__c> assignmentList, Set <Id> projectIdSet, Set <Id> productMilestoneIdSet) {
        Map<Id, pse__Proj__c> projectMap = getProjectMap(projectIdSet);
        
        Map<Id, pse__Milestone__c> productMilestoneMap = new Map<Id, pse__Milestone__c>([SELECT QSI_Order__c, 
                                                                                                QSI_Order_Product__c, 
                                                                                                QSI_Order_Product__r.UnitPrice, 
                                                                                                QSI_Order_Product__r.TotalPrice,
                                                                                                QSI_Order_Product__r.Product2.QuantityUnitOfMeasure,
                                                                                                RecordTypeId,
                                                                                                pse__Milestone_Amount__c,
                                                                                                pse__Billable_Amount_In_Financials__c,
                                                                                                pse__Billable_Hours_In_Financials__c,
                                                                                                QSI_AdjustedPlannedHours__c,
                                                                                                pse__Planned_Hours__c
                                                                                           FROM pse__Milestone__c 
                                                                                          WHERE Id = :productMilestoneIdSet]);
        
        for(pse__Assignment__c assignment : assignmentList){
            if (productMilestoneMap.get(assignment.Product_Milestone__c).RecordTypeId == productTrackingRecordTypeId) {
                //if(projectMap.get(assignment.pse__Project__c).pse__Billing_Type__c != null 
                //   && projectMap.get(assignment.pse__Project__c).pse__Billing_Type__c.equals(TIME_AND_MATERIALS_TYPE)
                //   && productMilestoneMap.get(assignment.Product_Milestone__c).QSI_Order_Product__c != null){
                if (projectMap.get(assignment.pse__Project__c).QSI_Ahead_of_Paper__c) {
                    assignment.pse__Bill_Rate__c = 0.00;
                } else if(productMilestoneMap.get(assignment.Product_Milestone__c).QSI_Order_Product__c != null) {
                    //system.debug('AssignmentTriggerService.populatePlannedBillRate - productMilestoneMap.pse__Milestone_Amount__c: '+productMilestoneMap.get(assignment.Product_Milestone__c).pse__Milestone_Amount__c);
                    //system.debug('AssignmentTriggerService.populatePlannedBillRate - productMilestoneMap.pse__Planned_Hours__c: '+productMilestoneMap.get(assignment.Product_Milestone__c).pse__Planned_Hours__c);
                    String projectBillingType = projectMap.get(assignment.pse__Project__c).pse__Billing_Type__c != null ? projectMap.get(assignment.pse__Project__c).pse__Billing_Type__c : 'Unknown';
                    //Decimal totalPrice = productMilestoneMap.get(assignment.Product_Milestone__c).QSI_Order_Product__r.TotalPrice;

                    Decimal productMilestoneAmount = productMilestoneMap.get(assignment.Product_Milestone__c).pse__Milestone_Amount__c != null ? 
                                                    productMilestoneMap.get(assignment.Product_Milestone__c).pse__Milestone_Amount__c : 0;
                    Decimal productMilestoneplannedHours = productMilestoneMap.get(assignment.Product_Milestone__c).pse__Planned_Hours__c != null ? 
                                                        productMilestoneMap.get(assignment.Product_Milestone__c).pse__Planned_Hours__c : 0;
                    productMilestoneAmount = productMilestoneMap.get(assignment.Product_Milestone__c).QSI_AdjustedPlannedHours__c != null ?
                                            productMilestoneMap.get(assignment.Product_Milestone__c).pse__Milestone_Amount__c - productMilestoneMap.get(assignment.Product_Milestone__c).pse__Billable_Amount_In_Financials__c : 
                                            productMilestoneAmount;

                    productMilestoneplannedHours = productMilestoneMap.get(assignment.Product_Milestone__c).QSI_AdjustedPlannedHours__c != null ?
                                                productMilestoneMap.get(assignment.Product_Milestone__c).QSI_AdjustedPlannedHours__c - productMilestoneMap.get(assignment.Product_Milestone__c).pse__Billable_Hours_In_Financials__c : 
                                                productMilestoneplannedHours;
                                                
                    Decimal fixedFeeBillRate = productMilestoneplannedHours != 0 ? 
                                            productMilestoneAmount / productMilestoneplannedHours : 0;
                    Decimal unitPrice = productMilestoneMap.get(assignment.Product_Milestone__c).QSI_Order_Product__r.UnitPrice;
                    String quantityUnitOfMeasure = productMilestoneMap.get(assignment.Product_Milestone__c).QSI_Order_Product__r.Product2.QuantityUnitOfMeasure;
                    //Decimal hoursPerDay = resourceIdToWorkCalendarMap.containsKey(assignment.pse__Resource__c) && resourceIdToWorkCalendarMap.get(assignment.pse__Resource__c).pse__Standard_Hours_Per_Day__c != null ? resourceIdToWorkCalendarMap.get(assignment.pse__Resource__c).pse__Standard_Hours_Per_Day__c : 8;
                    //Decimal hoursPerDay = projectMap.get(assignment.pse__Project__c).pse__Work_Calendar__r.pse__Standard_Hours_Per_Day__c;
                    Decimal hoursPerDay = projectMap.get(assignment.pse__Project__c).pse__Work_Calendar__r.pse__Standard_Hours_Per_Day__c != null ?
                                        projectMap.get(assignment.pse__Project__c).pse__Work_Calendar__r.pse__Standard_Hours_Per_Day__c : 0;
                                        
                    switch on quantityUnitOfMeasure {
                        //when 'Hourly' { assignment.pse__Planned_Bill_Rate__c = unitPrice; }	
                        //when 'Fixed Fee' { assignment.pse__Planned_Bill_Rate__c = unitPrice; }
                        //when 'Daily' { assignment.pse__Planned_Bill_Rate__c = unitPrice; }
                        //when 'Hourly' { assignment.pse__Bill_Rate__c = unitPrice != null && projectBillingType == TIME_AND_MATERIALS_TYPE ? unitPrice : null; }	
                        when 'Hourly' { assignment.pse__Bill_Rate__c = unitPrice != null ? unitPrice : null; }	
                        //when 'Fixed Fee' { assignment.pse__Bill_Rate__c = totalPrice != null ? totalPrice : null; }
                        when 'Fixed Fee' { assignment.pse__Bill_Rate__c = fixedFeeBillRate; }
                        //when 'Daily' { assignment.pse__Bill_Rate__c = unitPrice != null && projectBillingType == TIME_AND_MATERIALS_TYPE ? unitPrice / hoursPerDay : null; }
                        when 'Daily' { assignment.pse__Bill_Rate__c = unitPrice != null && hoursPerDay != 0 ? unitPrice / hoursPerDay : null; }
                        //when else { assignment.pse__Bill_Rate__c = unitPrice != null && projectBillingType == TIME_AND_MATERIALS_TYPE ? unitPrice : null; }
                        when else { assignment.pse__Bill_Rate__c = unitPrice != null ? unitPrice : null; }
                    }
                } 
            }
        }
    
    }

    // ============================================================================
    // = checkMilestoneTotalPlannedHours
    // ============================================================================

    public static void checkMilestoneTotalPlannedHours(list<pse__Assignment__c> newAssignmentList, Map<Id, pse__Assignment__c> oldAssignmentMap) {
        system.debug('START AssignmentTriggerService.checkMilestoneTotalPlannedHours');

        Set<Id> projectIdSet = new Set<Id>();
        Set<Id> resourceRequestIdSet = new Set<Id>();
        Set <id> productMilestoneIdSet = new set<id>();
        //Set<Id> resourceIdSet = new Set<Id>();
        Map <ID,Decimal> milestoneTotalPlannedHoursMap = new Map <ID,Decimal>();

        Map <ID,pse__Milestone__c> milestoneMap = new Map <ID,pse__Milestone__c>();

        Map <Id,pse__Work_Calendar__c> resourceIdToWorkCalendarMap = new Map <Id,pse__Work_Calendar__c>();
        for(pse__Assignment__c assignmentRec : newAssignmentList){
            projectIdSet.add(assignmentRec.pse__Project__c);
            if (assignmentRec.pse__Resource_Request__c != null && assignmentRec.Product_Milestone__c == null) {
                resourceRequestIdSet.add(assignmentRec.pse__Resource_Request__c);
            }
        }
        Map<Id, pse__Proj__c> projectMap = getProjectMap(projectIdSet);
        Map<Id, pse__Resource_Request__c> resourceRequestMap = getResourceRequestMap(resourceRequestIdSet);

        //for (pse__Proj__c projectRec : projectMap.values()) {
        //    system.debug('AssignmentTriggerService.checkMilestoneTotalPlannedHours - projectRec.pse__Work_Calendar__r.pse__Standard_Hours_Per_Day__c: '+projectRec.pse__Work_Calendar__r.pse__Standard_Hours_Per_Day__c);
        //}

        for(pse__Assignment__c assignmentRec : newAssignmentList){
            system.debug('AssignmentTriggerService.checkMilestoneTotalPlannedHours - assignmentRec.Product_Milestone__c: '+assignmentRec.Product_Milestone__c);
            system.debug('AssignmentTriggerService.checkMilestoneTotalPlannedHours - assignmentRec.pse__Planned_Hours__c: '+assignmentRec.pse__Planned_Hours__c);
            if (oldAssignmentMap != null) {
              system.debug('AssignmentTriggerService.checkMilestoneTotalPlannedHours - oldAssignmentMap.get(assignmentRec.Id): '+oldAssignmentMap.get(assignmentRec.Id));
              system.debug('AssignmentTriggerService.checkMilestoneTotalPlannedHours - oldAssignmentMap.get(assignmentRec.Id).pse__Planned_Hours__c: '+oldAssignmentMap.get(assignmentRec.Id).pse__Planned_Hours__c);
            }
            //pse__Proj__c projectRec = new pse__Proj__c();
            //projectRec = projectMap.get(assignmentRec.pse__Project__c);
            //if(assignmentRec.Product_Milestone__c == NULL || projectRec.pse__Billing_Type__c == FIXED_PRICE_TYPE) {
            if(assignmentRec.Product_Milestone__c == NULL && assignmentRec.pse__Resource_Request__c == NULL) {
                continue;
            } else if(oldAssignmentMap != null && 
                     !oldAssignmentMap.isEmpty() && 
                     oldAssignmentMap.get(assignmentRec.Id) != null &&
                     oldAssignmentMap.get(assignmentRec.Id).pse__Planned_Hours__c != null && 
                     assignmentRec.pse__Planned_Hours__c == oldAssignmentMap.get(assignmentRec.Id).pse__Planned_Hours__c &&
                      assignmentRec.Product_Milestone__c == oldAssignmentMap.get(assignmentRec.Id).Product_Milestone__c) {
                continue;
            }
            
            assignmentRec.Product_Milestone__c = assignmentRec.Product_Milestone__c != null ? assignmentRec.Product_Milestone__c : resourceRequestMap.get(assignmentRec.pse__Resource_Request__c).QSI_Product_Milestone__c;
            productMilestoneIdSet.add(assignmentRec.Product_Milestone__c);
            //resourceIdSet.add(assignmentRec.pse__Resource__c);
        }
        
        if(productMilestoneIdSet.isEmpty()) {
            system.debug('AssignmentTriggerService.checkMilestoneTotalPlannedHours - productMilestoneIdSet is empty, do nothing...');
            return;
        }


        //resourceIdToWorkCalendarMap = getResourceIdToWorkCalendarMap(resourceIdSet);
        milestoneMap = getMilestoneMap(productMilestoneIdSet);

        // =======================================================================================
        // = Gets the total planned hours for all existing assignments... 
        // =======================================================================================

        milestoneTotalPlannedHoursMap = getMilestoneTotalPlannedHoursMap(productMilestoneIdSet);

        // =======================================================================================
        // = Now add in new planned hours for assignments being created/updated... 
        // =======================================================================================

        for(pse__Assignment__c assignmentRec : newAssignmentList){
            Id rId = milestoneMap.get(assignmentRec.Product_Milestone__c).RecordTypeId;
            if ( rId == productTrackingRecordTypeId || rId == milestoneRecordTypeId) {
                Decimal totalPlannedHours = 0;
                //if (assignmentRec.Id == null) {
                    totalPlannedHours = milestoneTotalPlannedHoursMap.containsKey(assignmentRec.Product_Milestone__c) ? 
                                            milestoneTotalPlannedHoursMap.get(assignmentRec.Product_Milestone__c) + assignmentRec.pse__Planned_Hours__c :
                                            assignmentRec.pse__Planned_Hours__c;
                    milestoneTotalPlannedHoursMap.put(assignmentRec.Product_Milestone__c,totalPlannedHours);
                //}
            }
        }

        for (Id productMilestoneId : milestoneTotalPlannedHoursMap.keyset()) {
            system.debug('AssignmentTriggerService.checkMilestoneTotalPlannedHours - milestoneTotalPlannedHoursMap: '+productMilestoneId+'=>'+milestoneTotalPlannedHoursMap.get(productMilestoneId));
        }

        for(pse__Assignment__c assignmentRec : newAssignmentList){
            Id rId = milestoneMap.get(assignmentRec.Product_Milestone__c).RecordTypeId;
            if ( rId == productTrackingRecordTypeId || rId == milestoneRecordTypeId) {
                String quantityUnitOfMeasure = ( projectMap.get(assignmentRec.pse__Project__c).QSI_Ahead_of_Paper__c || rId == milestoneRecordTypeId) ?
                                               FIXED_FEE :
                                               milestoneMap.get(assignmentRec.Product_Milestone__c).Quantity_Unit_of_Measure__c;
                //Decimal hoursPerDay = resourceIdToWorkCalendarMap.get(assignmentRec.pse__Resource__c).pse__Standard_Hours_Per_Day__c != null ? resourceIdToWorkCalendarMap.get(assignmentRec.pse__Resource__c).pse__Standard_Hours_Per_Day__c : 8;
                //system.debug('AssignmentTriggerService.checkMilestoneTotalPlannedHours - assignmentRec.pse__Project__c: '+assignmentRec.pse__Project__c);
                //system.debug('AssignmentTriggerService.checkMilestoneTotalPlannedHours - projectMap: '+projectMap);
                //system.debug('AssignmentTriggerService.checkMilestoneTotalPlannedHours - projectMap.get(assignmentRec.pse__Project__c).pse__Work_Calendar__c: '+projectMap.get(assignmentRec.pse__Project__c).pse__Work_Calendar__c);
                //system.debug('AssignmentTriggerService.checkMilestoneTotalPlannedHours - projectMap.get(assignmentRec.pse__Project__c).pse__Work_Calendar__r.Name: '+projectMap.get(assignmentRec.pse__Project__c).pse__Work_Calendar__r.Name);
                //system.debug('AssignmentTriggerService.checkMilestoneTotalPlannedHours - projectMap.get(assignmentRec.pse__Project__c).pse__Work_Calendar__r.pse__Standard_Hours_Per_Day__c: '+projectMap.get(assignmentRec.pse__Project__c).pse__Work_Calendar__r.pse__Standard_Hours_Per_Day__c);
                if (projectMap.isEmpty() || projectMap == null || !projectMap.containsKey(assignmentRec.pse__Project__c) || projectMap.get(assignmentRec.pse__Project__c).pse__Work_Calendar__c == null || projectMap.get(assignmentRec.pse__Project__c).pse__Work_Calendar__r.pse__Standard_Hours_Per_Day__c == null) {
                    assignmentRec.addError(Label.QSI_Project_Work_Calendar_Error);
                    continue;
                }
                Decimal hoursPerDay = projectMap.get(assignmentRec.pse__Project__c).pse__Work_Calendar__r.pse__Standard_Hours_Per_Day__c;
                Decimal totalOrderHours = 0;
                Decimal totalPlannedHours = 0;
                Decimal oldQuantity = 0;
                if (assignmentRec.Id != null) {
                    oldQuantity = oldAssignmentMap.get(assignmentRec.Id).pse__Planned_Hours__c;
                }
                if (projectMap.get(assignmentRec.pse__Project__c).QSI_Ahead_of_Paper__c) {
                    totalOrderHours = milestoneMap.get(assignmentRec.Product_Milestone__c).QSI_AdjustedPlannedHours__c != null ? 
                                      milestoneMap.get(assignmentRec.Product_Milestone__c).QSI_AdjustedPlannedHours__c : 
                                      milestoneMap.get(assignmentRec.Product_Milestone__c).pse__Planned_Hours__c; 
                } else {
                    switch on quantityUnitOfMeasure {
                    when 'Daily' { 
                        totalOrderHours = milestoneMap.get(assignmentRec.Product_Milestone__c).QSI_Order_Product__r.Quantity * hoursPerDay; 
                        }
                    when 'Hourly' { 
                        totalOrderHours = milestoneMap.get(assignmentRec.Product_Milestone__c).QSI_Order_Product__r.Quantity; 
                        }
                    when 'Fixed Fee' { 
                        totalOrderHours = milestoneMap.get(assignmentRec.Product_Milestone__c).QSI_AdjustedPlannedHours__c != null ? 
                                          milestoneMap.get(assignmentRec.Product_Milestone__c).QSI_AdjustedPlannedHours__c : 
                                          milestoneMap.get(assignmentRec.Product_Milestone__c).pse__Planned_Hours__c; 
                        }
                    }
                }

                if (milestoneTotalPlannedHoursMap != null && !milestoneTotalPlannedHoursMap.isEmpty() && milestoneTotalPlannedHoursMap.containsKey(assignmentRec.Product_Milestone__c)) {
                    totalPlannedHours = milestoneTotalPlannedHoursMap.get(assignmentRec.Product_Milestone__c);
                }

                //system.debug('AssignmentTriggerService.checkMilestoneTotalPlannedHours - milestoneTotalPlannedHoursMap.get(assignmentRec.Product_Milestone__c): '+milestoneTotalPlannedHoursMap.get(assignmentRec.Product_Milestone__c));
                system.debug('AssignmentTriggerService.checkMilestoneTotalPlannedHours - quantityUnitOfMeasure: '+quantityUnitOfMeasure);
                system.debug('AssignmentTriggerService.checkMilestoneTotalPlannedHours - totalPlannedHours: '+totalPlannedHours);
                system.debug('AssignmentTriggerService.checkMilestoneTotalPlannedHours - oldQuantity: '+oldQuantity);
                system.debug('AssignmentTriggerService.checkMilestoneTotalPlannedHours - (totalPlannedHours - oldQunatity): '+(totalPlannedHours - oldQuantity));
                system.debug('AssignmentTriggerService.checkMilestoneTotalPlannedHours - totalOrderHours: '+totalOrderHours);
                //if ((totalPlannedHours - oldQuantity) + assignmentRec.pse__Planned_Hours__c > totalOrderHours) {
                //if (quantityUnitOfMeasure != FIXED_FEE && (totalPlannedHours - oldQuantity) > totalOrderHours) {
                if ((totalPlannedHours - oldQuantity) > totalOrderHours) {
                    if (quantityUnitOfMeasure == FIXED_FEE) {
                        assignmentRec.addError(Label.QSI_Planned_Hours_Cannot_Exceed_Milestone_Planned_Hours);
                    } else {
                        assignmentRec.addError(Label.QSI_Planned_Hours_Cannot_Exceed_Total_Quantity);
                    }
                }
            }
        }

        //system.debug('END AssignmentTriggerService.checkMilestoneTotalPlannedHours');

    }

    // ============================================================================
    // = getMilestoneTotalPlannedHoursMap
    // = M. Allen 2/22/2022 - Added loop thru Id set to add an initial entry in the
    // = return map that has 0.00 as the planned hours.
    // ============================================================================

    public static Map<Id,Decimal> getMilestoneTotalPlannedHoursMap(Set<Id> productMilestoneIdSet) {
        //system.debug('START AssignmentTriggerService.getMilestoneTotalPlannedHoursMap');
 
        Map <ID,Decimal> milestoneTotalPlannedHoursMap = new Map <ID,Decimal>();

        for (Id productMilestoneId : productMilestoneIdSet) {
            milestoneTotalPlannedHoursMap.put(productMilestoneId,0.00);
        }

        AggregateResult[] assignmentResults = [SELECT Product_Milestone__c, 
                                                      SUM(pse__Planned_Hours__c) totalPlannedHours
                                                 FROM pse__Assignment__c
                                                WHERE Product_Milestone__c in :productMilestoneIdSet
                                             GROUP BY Product_Milestone__c];

        for (AggregateResult assignmentResultsRec : assignmentResults)  {
            milestoneTotalPlannedHoursMap.put((Id)assignmentResultsRec.get('Product_Milestone__c'),(Decimal)assignmentResultsRec.get('totalPlannedHours'));
        }

        for (Id productMilestoneId : milestoneTotalPlannedHoursMap.keyset()) {
            system.debug('AssignmentTriggerService.getMilestoneTotalPlannedHoursMap - milestoneTotalPlannedHoursMap: '+productMilestoneId+'=>'+milestoneTotalPlannedHoursMap.get(productMilestoneId));
        }

        //system.debug('END AssignmentTriggerService.getMilestoneTotalPlannedHoursMap');
        return milestoneTotalPlannedHoursMap != null ? milestoneTotalPlannedHoursMap : new Map<Id,Decimal>();

    }

    // ============================================================================
    // = getMilestoneMap
    // ============================================================================

    public static Map<Id,pse__Milestone__c> getMilestoneMap(Set<Id> milestoneIdSet) {

        Map <ID,pse__Milestone__c> milestoneMap = new Map <ID,pse__Milestone__c>([SELECT Id, 
                                                                                         Name, 
                                                                                         RecordTypeId,
                                                                                         pse__Planned_Hours__c,
                                                                                         QSI_AdjustedPlannedHours__c,
                                                                                         QSI_Order__c, 
                                                                                         QSI_Order_Product__c, 
                                                                                         QSI_Order_Product__r.Quantity, 
                                                                                         QSI_Order_Product__r.Product2.QuantityUnitOfMeasure,
                                                                                         Quantity_Unit_of_Measure__c
                                                                                    FROM pse__Milestone__c 
                                                                                   WHERE ID in :milestoneIdSet]);

        return milestoneMap.isEmpty() ? new Map <ID,pse__Milestone__c>() : milestoneMap;
    }

    // ============================================================================
    // = getResourceIdToWorkCalendarMap
    // ============================================================================
/*
    public static map<id,pse__Work_Calendar__c> getResourceIdToWorkCalendarMap(Set<Id> resourceIdSet) {
        //system.debug ('AssignmentTriggerService.getResourceIdToWorkCalendarMap - resourceIdSet : '+resourceIdSet);

        set <Id> workCalendarIdSet = new set <Id>();
        Map <Id,pse__Work_Calendar__c> ResourceIdToWorkCalendarMap = new Map <Id,pse__Work_Calendar__c>();

        list <Contact> resourceList = [SELECT Id,
                                              Name,
                                              pse__Work_Calendar__c
                                        FROM Contact
                                        WHERE id in :resourceIdSet];

        for (Contact resourceRec : resourceList) {
            //system.debug ('AssignmentTriggerService.getResourceIdToWorkCalendarMap - resourceRec.pse__Work_Calendar__c : '+resourceRec.pse__Work_Calendar__c);
            workCalendarIdSet.add(resourceRec.pse__Work_Calendar__c);
        }

        Map <Id,pse__Work_Calendar__c> workCalendarMap = new Map <Id,pse__Work_Calendar__c>([SELECT Id,
                                                                                                     Name,
                                                                                                     pse__Standard_Hours_Per_Day__c
                                                                                                FROM pse__Work_Calendar__c
                                                                                              WHERE id in :workCalendarIdSet]);

        //system.debug ('AssignmentTriggerService.getResourceIdToWorkCalendarMap - workCalendarMap : '+workCalendarMap);

        for (Contact resourceRec : resourceList) {
            //system.debug ('AssignmentTriggerService.getResourceIdToWorkCalendarMap - resourceRec.ID) : '+resourceRec.Id);
            //system.debug ('AssignmentTriggerService.getResourceIdToWorkCalendarMap - resourceRec.pse__Work_Calendar__c) : '+resourceRec.pse__Work_Calendar__c);
            //system.debug ('AssignmentTriggerService.getResourceIdToWorkCalendarMap - workCalendarMap.get(resourceRec.pse__Work_Calendar__c) : '+workCalendarMap.get(resourceRec.pse__Work_Calendar__c));
            if (!workCalendarMap.isEmpty() && workCalendarMap.containsKey(resourceRec.pse__Work_Calendar__c)) {
                //system.debug ('AssignmentTriggerService.getResourceIdToWorkCalendarMap - loading actual calendar record to map');
                ResourceIdToWorkCalendarMap.put(resourceRec.Id,workCalendarMap.get(resourceRec.pse__Work_Calendar__c));
            } else {
                //system.debug ('AssignmentTriggerService.getResourceIdToWorkCalendarMap - loading default calendar record to map');
                pse__Work_Calendar__c workCalendarRec = new pse__Work_Calendar__c();
                workCalendarRec.Id = resourceRec.pse__Work_Calendar__c;
                workCalendarRec.pse__Standard_Hours_Per_Day__c = 8;
                ResourceIdToWorkCalendarMap.put(resourceRec.Id,workCalendarRec);
            }
        }
                                                                                            
        return ResourceIdToWorkCalendarMap.isEmpty() ? new Map <ID,pse__Work_Calendar__c>() : ResourceIdToWorkCalendarMap;
    }
*/
    // ============================================================================
    // = getProjectMap
    // ============================================================================

    public static map<id,pse__Proj__c> getProjectMap(Set<Id> projectIdSet) {
        //system.debug ('START AssignmentTriggerService.getProjectMap - projectIdSet : '+projectIdSet);

        Map <Id,pse__Proj__c> projectMap = new Map<Id,pse__Proj__c>([SELECT Id,
                                                                            Name,
                                                                            pse__Project_ID__c,
                                                                            pse__Billing_Type__c,
                                                                            QSI_Ahead_of_Paper__c,
                                                                            pse__Work_Calendar__c,
                                                                            pse__Work_Calendar__r.Name,
                                                                            pse__Work_Calendar__r.pse__Standard_Hours_Per_Day__c
                                                                       FROM pse__Proj__c
                                                                      WHERE id in :projectIdSet]);


                                                                                            
        //system.debug ('END AssignmentTriggerService.getProjectMap - projectMap : '+projectMap);
        return projectMap.isEmpty() ? new Map <ID,pse__Proj__c>() : projectMap;
    }
    // ============================================================================
    // = getResourceRequestMap
    // ============================================================================

    public static map<id,pse__Resource_Request__c> getResourceRequestMap(Set<Id> resourceRequestIdSet) {
        //system.debug ('START AssignmentTriggerService.getResourceRequestMap - resourceRequestIdSet : '+resourceRequestIdSet);

        Map <Id,pse__Resource_Request__c> resourceRequestMap = new Map<Id,pse__Resource_Request__c>([SELECT Id,
                                                                                                            Name,
                                                                                                            QSI_Product_Milestone__c
                                                                                                       FROM pse__Resource_Request__c
                                                                                                      WHERE id in :resourceRequestIdSet
                                                                                                    ]);
                                                                                            
        //system.debug ('END AssignmentTriggerService.getResourceRequestMap - resourceRequestMap : '+resourceRequestMap);
        return resourceRequestMap.isEmpty() ? new Map <ID,pse__Resource_Request__c>() : resourceRequestMap;
    }
      
    public static void updateMilestoneHoursFields(Map<Id, pse__Assignment__c> newAssignmentMap) {
        Set<Id> milestoneIdSet = new Set<Id>();

        for (pse__Assignment__c newAssignmentRec : newAssignmentMap.values()) {
            milestoneIdSet.add(newAssignmentRec.Product_Milestone__c);
        }

        Id updateMilestoneHoursFieldsBatchId = Database.executeBatch(new QSI_MilestoneUpdateHoursFieldsBatch(milestoneIdSet),2000);      

    } 
      
    public static void updateMilestoneHoursFields(Map<Id, pse__Assignment__c> newAssignmentMap, Map<Id, pse__Assignment__c> oldAssignmentMap) {
        set<Id> milestoneIdSet = new Set <Id>();

        for (pse__Assignment__c newAssignmentRec : newAssignmentMap.values()) {
            pse__Assignment__c oldAssignmentRec = new pse__Assignment__c();
            oldAssignmentRec = oldAssignmentMap.get(newAssignmentRec.Id);
            if (newAssignmentRec.pse__Planned_Hours__c != oldAssignmentRec.pse__Planned_Hours__c ||
                newAssignmentRec.QSI_Remaining_Planned_Hours_To_Bill__c != oldAssignmentRec.QSI_Remaining_Planned_Hours_To_Bill__c) {
                    milestoneIdSet.add(newAssignmentRec.Product_Milestone__c);
            }
        }

        if (!milestoneIdSet.isEmpty()) {
            Id updateMilestoneHoursFieldsBatchId = Database.executeBatch(new QSI_MilestoneUpdateHoursFieldsBatch(milestoneIdSet),2000);      
        }
    } 

}