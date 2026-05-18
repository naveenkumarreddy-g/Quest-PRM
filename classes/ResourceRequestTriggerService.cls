/**
 * @description       : 
 * @author            : Foundry52
 * @group             : 
 * @last modified on  : 02-25-2022
 * @last modified by  : Michael Allen - Diabsolut
 * Modifications Log 
 * Ver   Date         Author          Modification
 * 1.0   04-06-2021   Foundry52       Initial Version
 * 1.1   06-02-2021   Michael Allen   Added check to see if resource has been
 *                                    included on the resource request
 * 1.2   09-16-2021   Michael Allen   Changed bill rate calculation in the populatePlannedBillRate
 *                                    method for Fixed Fee products no matter the billing type on 
 *                                    the project. Changed from using the work calendar associated
 *                                    with the resource to the one on the project to get the
 *                                    standard hours per day
 * 1.3   01-29-2022   Michael Allen   Removed check for project billing type from non-fixed fee
 *                                    product milestones
**/
public without sharing class ResourceRequestTriggerService {
    public static final String TIME_AND_MATERIALS_TYPE = 'Time and Materials'; 
    public static final String FIXED_PRICE_TYPE = 'Fixed Price'; 
    public static final String FIXED_FEE = 'Fixed Fee'; 
    public static final Id productTrackingRecordTypeId = Schema.SObjectType.pse__Milestone__c.getRecordTypeInfosByName().get('Product Tracking').getRecordTypeId();
    //public static Map <Id,pse__Resource_Request__c> newResourceRequestMap = new Map <Id,pse__Resource_Request__c>();
    //public static Map <Id,pse__Resource_Request__c> oldResourceRequestMap = new Map <Id,pse__Resource_Request__c>();
/*
    public static void setTriggerVariables(Boolean isUpdate, Map<Id,pse__Resource_Request__c> newMap, Map<Id, pse__Resource_Request__c> oldMap) {
        system.debug('START ResourceRequestTriggerService.setTriggerVariables');
        newResourceRequestMap.putAll(newMap);
        oldResourceRequestMap.putAll(oldMap);
        system.debug('END ResourceRequestTriggerService.setTriggerVariables');
    }
*/
    public static void populatePlannedBillRate(Boolean isUpdate, List<pse__Resource_Request__c> newList, Map<Id, pse__Resource_Request__c> oldMap) {
        Set<Id> projectIds = new Set<Id>();
        Set<Id> milestoneIds = new Set<Id>();
        //Set<Id> resourceIdSet = new Set<Id>();
        Map <Id,pse__Work_Calendar__c> resourceIdToWorkCalendarMap = new Map <Id,pse__Work_Calendar__c>();
        
        for(pse__Resource_Request__c resReq : newList) {
            //if(resReq.QSI_Product_Milestone__c == NULL || resReq.pse__Project__c == NULL || resReq.pse__Staffer_Resource__c == NULL) {
            if(resReq.QSI_Product_Milestone__c == NULL || resReq.pse__Project__c == NULL) {
                continue;
            }

            // ========================================================================================
            // = If the Product Milestone did not change and the resource did not change then do not
            // = update (continue) the resource request.
            // ========================================================================================

            //if(isUpdate && (oldMap.get(resReq.Id).QSI_Product_Milestone__c != NULL && resReq.QSI_Product_Milestone__c == oldMap.get(resReq.Id).QSI_Product_Milestone__c)
            //            && (oldMap.get(resReq.Id).pse__Staffer_Resource__c != NULL && resReq.pse__Staffer_Resource__c == oldMap.get(resReq.Id).pse__Staffer_Resource__c)){
            if(isUpdate && ((oldMap.get(resReq.Id).QSI_Product_Milestone__c != NULL && resReq.QSI_Product_Milestone__c == oldMap.get(resReq.Id).QSI_Product_Milestone__c) ||
                            (oldMap.get(resReq.Id).QSI_Product_Milestone__c == NULL))) {
                continue;
            }
            
            projectIds.add(resReq.pse__Project__c);
            milestoneIds.add(resReq.QSI_Product_Milestone__c);
            //if(resReq.pse__Staffer_Resource__c != NULL) {
            //    resourceIdSet.add(resReq.pse__Staffer_Resource__c);
            //}
        }
        
        //if(projectIds.isEmpty() || milestoneIds.isEmpty() || resourceIdSet.isEmpty()) {
        if(projectIds.isEmpty() || milestoneIds.isEmpty()) {
            return;
        }

        //resourceIdToWorkCalendarMap = getResourceIdToWorkCalendarMap(resourceIdSet);
        
        //Map<Id, pse__Proj__c> projectMap = new Map<Id, pse__Proj__c>([SELECT pse__Billing_Type__c FROM pse__Proj__c WHERE Id = :projectIds]);


        // ==================================================================================
        // = Moved the requested bill rate calculation to a method so that this code can be 
        // = called from other classes/methods, thus keeping the logic all in one place.
        // ==================================================================================

        calculateRequestedBillRate(newList, projectIds, milestoneIds);

/*
        Map<Id, pse__Proj__c> projectMap = AssignmentTriggerService.getProjectMap(projectIds);


        Map<Id, pse__Milestone__c> productMilestoneMap = new Map<Id, pse__Milestone__c>([SELECT QSI_Order__c, 
                                                                                       QSI_Order_Product__c, 
                                                                                       QSI_Order_Product__r.UnitPrice,  
                                                                                       QSI_Order_Product__r.TotalPrice,
                                                                                       QSI_Order_Product__r.Product2.QuantityUnitOfMeasure,  
                                                                                       pse__Milestone_Amount__c,
                                                                                       RecordTypeId,
                                                                                       pse__Billable_Amount_In_Financials__c,
                                                                                       pse__Billable_Hours_In_Financials__c,
                                                                                       pse__Planned_Hours__c,
                                                                                       QSI_AdjustedPlannedHours__c
                                                                                  FROM pse__Milestone__c 
                                                                                  WHERE Id = :milestoneIds]);
        
        for(pse__Resource_Request__c resReq : newList){
            if (productMilestoneMap.get(resReq.QSI_Product_Milestone__c).RecordTypeId == productTrackingRecordTypeId) {
                //if(projectMap.get(resReq.pse__Project__c).pse__Billing_Type__c != NULL 
                //   && projectMap.get(resReq.pse__Project__c).pse__Billing_Type__c.equals(TIME_AND_MATERIALS_TYPE)
                //   && milestones.get(resReq.QSI_Product_Milestone__c).QSI_Order_Product__c != NULL){
                if (projectMap.get(resReq.pse__Project__c).QSI_Ahead_of_Paper__c) {
                    resReq.pse__Requested_Bill_Rate__c = 0.00;
                } else if(productMilestoneMap.get(resReq.QSI_Product_Milestone__c).QSI_Order_Product__c != NULL) {
                    String projectBillingType = projectMap.get(resReq.pse__Project__c).pse__Billing_Type__c != null ? projectMap.get(resReq.pse__Project__c).pse__Billing_Type__c : 'Unknown';
                    //Decimal totalPrice = milestones.get(resReq.QSI_Product_Milestone__c).QSI_Order_Product__r.TotalPrice;
                    Decimal productMilestoneAmount = productMilestoneMap.get(resReq.QSI_Product_Milestone__c).pse__Milestone_Amount__c != null ? productMilestoneMap.get(resReq.QSI_Product_Milestone__c).pse__Milestone_Amount__c : 0;
                    Decimal productMilestoneplannedHours = productMilestoneMap.get(resReq.QSI_Product_Milestone__c).pse__Planned_Hours__c != null ? productMilestoneMap.get(resReq.QSI_Product_Milestone__c).pse__Planned_Hours__c : 0;
                    productMilestoneAmount = productMilestoneMap.get(resReq.QSI_Product_Milestone__c).QSI_AdjustedPlannedHours__c != null ?
                                            productMilestoneMap.get(resReq.QSI_Product_Milestone__c).pse__Milestone_Amount__c - productMilestoneMap.get(resReq.QSI_Product_Milestone__c).pse__Billable_Amount_In_Financials__c : 
                                            productMilestoneAmount;

                    productMilestoneplannedHours = productMilestoneMap.get(resReq.QSI_Product_Milestone__c).QSI_AdjustedPlannedHours__c != null ?
                                                productMilestoneMap.get(resReq.QSI_Product_Milestone__c).QSI_AdjustedPlannedHours__c - productMilestoneMap.get(resReq.QSI_Product_Milestone__c).pse__Billable_Hours_In_Financials__c : 
                                                productMilestoneplannedHours;
                    Decimal fixedFeeBillRate = productMilestoneplannedHours != 0 ? productMilestoneAmount / productMilestoneplannedHours : 0;
                    Decimal unitPrice = productMilestoneMap.get(resReq.QSI_Product_Milestone__c).QSI_Order_Product__r.UnitPrice;
                    String quantityUnitOfMeasure = productMilestoneMap.get(resReq.QSI_Product_Milestone__c).QSI_Order_Product__r.Product2.QuantityUnitOfMeasure;
                    //Decimal hoursPerDay = resourceIdToWorkCalendarMap != null && resourceIdToWorkCalendarMap.containsKey(resReq.pse__Staffer_Resource__c) && resourceIdToWorkCalendarMap.get(resReq.pse__Staffer_Resource__c).pse__Standard_Hours_Per_Day__c != null ? 
                    //                      resourceIdToWorkCalendarMap.get(resReq.pse__Staffer_Resource__c).pse__Standard_Hours_Per_Day__c : 8;
                    Decimal hoursPerDay = projectMap.get(resReq.pse__Project__c).pse__Work_Calendar__r.pse__Standard_Hours_Per_Day__c != null ?
                                        projectMap.get(resReq.pse__Project__c).pse__Work_Calendar__r.pse__Standard_Hours_Per_Day__c : 0;
                    
                    switch on quantityUnitOfMeasure {
                        //when 'Hourly' { resReq.pse__Planned_Bill_Rate__c = unitPrice; }   
                        //when 'Fixed Fee' { resReq.pse__Planned_Bill_Rate__c = unitPrice; }
                        //when 'Daily' { resReq.pse__Planned_Bill_Rate__c = unitPrice; }
                        //when 'Hourly' { resReq.pse__Requested_Bill_Rate__c = unitPrice != null && projectBillingType == TIME_AND_MATERIALS_TYPE ? unitPrice : null; } 
                        when 'Hourly' { resReq.pse__Requested_Bill_Rate__c = unitPrice != null ? unitPrice : null; }    
                        //when 'Fixed Fee' { resReq.pse__Requested_Bill_Rate__c = totalPrice != null ? totalPrice : null; }
                        when 'Fixed Fee' { resReq.pse__Requested_Bill_Rate__c = fixedFeeBillRate; }
                        //when 'Daily' { resReq.pse__Requested_Bill_Rate__c = unitPrice != null && projectBillingType == TIME_AND_MATERIALS_TYPE ? unitPrice / hoursPerDay : null; }
                        when 'Daily' { resReq.pse__Requested_Bill_Rate__c = unitPrice != null && hoursPerDay != 0 ? unitPrice / hoursPerDay : null; }
                        //when else { resReq.pse__Requested_Bill_Rate__c = unitPrice != null && projectBillingType == TIME_AND_MATERIALS_TYPE ? unitPrice : null; } 
                        when else { resReq.pse__Requested_Bill_Rate__c = unitPrice != null ? unitPrice : null; }    
                    }
                }
            }
        }
*/
    } 

    /**
    * @description
    * @author Michael Allen - Diabsolut | 02-25-2022 
    * @param list<pse__Resource_Request__c> resourceRequestList 
    * @param Set<Id> projectIdSet 
    * @param Set<Id> productMilestoneIdSet 
    **/
    public static void calculateRequestedBillRate(list<pse__Resource_Request__c> resourceRequestList, Set <Id> projectIdSet, Set <Id> productMilestoneIdSet) {
        Map<Id, pse__Proj__c> projectMap = AssignmentTriggerService.getProjectMap(projectIdSet);


        Map<Id, pse__Milestone__c> productMilestoneMap = new Map<Id, pse__Milestone__c>([SELECT QSI_Order__c, 
                                                                                       QSI_Order_Product__c, 
                                                                                       QSI_Order_Product__r.UnitPrice,  
                                                                                       QSI_Order_Product__r.TotalPrice,
                                                                                       QSI_Order_Product__r.Product2.QuantityUnitOfMeasure,  
                                                                                       pse__Milestone_Amount__c,
                                                                                       RecordTypeId,
                                                                                       pse__Billable_Amount_In_Financials__c,
                                                                                       pse__Billable_Hours_In_Financials__c,
                                                                                       pse__Planned_Hours__c,
                                                                                       QSI_AdjustedPlannedHours__c
                                                                                  FROM pse__Milestone__c 
                                                                                  WHERE Id = :productMilestoneIdSet]);
        
        for(pse__Resource_Request__c resReq : resourceRequestList){
            if (productMilestoneMap.get(resReq.QSI_Product_Milestone__c).RecordTypeId == productTrackingRecordTypeId) {
                //if(projectMap.get(resReq.pse__Project__c).pse__Billing_Type__c != NULL 
                //   && projectMap.get(resReq.pse__Project__c).pse__Billing_Type__c.equals(TIME_AND_MATERIALS_TYPE)
                //   && milestones.get(resReq.QSI_Product_Milestone__c).QSI_Order_Product__c != NULL){
                if (projectMap.get(resReq.pse__Project__c).QSI_Ahead_of_Paper__c) {
                    resReq.pse__Requested_Bill_Rate__c = 0.00;
                } else if(productMilestoneMap.get(resReq.QSI_Product_Milestone__c).QSI_Order_Product__c != NULL) {
                    String projectBillingType = projectMap.get(resReq.pse__Project__c).pse__Billing_Type__c != null ? projectMap.get(resReq.pse__Project__c).pse__Billing_Type__c : 'Unknown';
                    //Decimal totalPrice = milestones.get(resReq.QSI_Product_Milestone__c).QSI_Order_Product__r.TotalPrice;
                    Decimal productMilestoneAmount = productMilestoneMap.get(resReq.QSI_Product_Milestone__c).pse__Milestone_Amount__c != null ? productMilestoneMap.get(resReq.QSI_Product_Milestone__c).pse__Milestone_Amount__c : 0;
                    Decimal productMilestoneplannedHours = productMilestoneMap.get(resReq.QSI_Product_Milestone__c).pse__Planned_Hours__c != null ? productMilestoneMap.get(resReq.QSI_Product_Milestone__c).pse__Planned_Hours__c : 0;
                    productMilestoneAmount = productMilestoneMap.get(resReq.QSI_Product_Milestone__c).QSI_AdjustedPlannedHours__c != null ?
                                            productMilestoneMap.get(resReq.QSI_Product_Milestone__c).pse__Milestone_Amount__c - productMilestoneMap.get(resReq.QSI_Product_Milestone__c).pse__Billable_Amount_In_Financials__c : 
                                            productMilestoneAmount;

                    productMilestoneplannedHours = productMilestoneMap.get(resReq.QSI_Product_Milestone__c).QSI_AdjustedPlannedHours__c != null ?
                                                productMilestoneMap.get(resReq.QSI_Product_Milestone__c).QSI_AdjustedPlannedHours__c - productMilestoneMap.get(resReq.QSI_Product_Milestone__c).pse__Billable_Hours_In_Financials__c : 
                                                productMilestoneplannedHours;
                    Decimal fixedFeeBillRate = productMilestoneplannedHours != 0 ? productMilestoneAmount / productMilestoneplannedHours : 0;
                    Decimal unitPrice = productMilestoneMap.get(resReq.QSI_Product_Milestone__c).QSI_Order_Product__r.UnitPrice;
                    String quantityUnitOfMeasure = productMilestoneMap.get(resReq.QSI_Product_Milestone__c).QSI_Order_Product__r.Product2.QuantityUnitOfMeasure;
                    //Decimal hoursPerDay = resourceIdToWorkCalendarMap != null && resourceIdToWorkCalendarMap.containsKey(resReq.pse__Staffer_Resource__c) && resourceIdToWorkCalendarMap.get(resReq.pse__Staffer_Resource__c).pse__Standard_Hours_Per_Day__c != null ? 
                    //                      resourceIdToWorkCalendarMap.get(resReq.pse__Staffer_Resource__c).pse__Standard_Hours_Per_Day__c : 8;
                    Decimal hoursPerDay = projectMap.get(resReq.pse__Project__c).pse__Work_Calendar__r.pse__Standard_Hours_Per_Day__c != null ?
                                        projectMap.get(resReq.pse__Project__c).pse__Work_Calendar__r.pse__Standard_Hours_Per_Day__c : 0;
                    
                    switch on quantityUnitOfMeasure {
                        //when 'Hourly' { resReq.pse__Planned_Bill_Rate__c = unitPrice; }   
                        //when 'Fixed Fee' { resReq.pse__Planned_Bill_Rate__c = unitPrice; }
                        //when 'Daily' { resReq.pse__Planned_Bill_Rate__c = unitPrice; }
                        //when 'Hourly' { resReq.pse__Requested_Bill_Rate__c = unitPrice != null && projectBillingType == TIME_AND_MATERIALS_TYPE ? unitPrice : null; } 
                        when 'Hourly' { resReq.pse__Requested_Bill_Rate__c = unitPrice != null ? unitPrice : null; }    
                        //when 'Fixed Fee' { resReq.pse__Requested_Bill_Rate__c = totalPrice != null ? totalPrice : null; }
                        when 'Fixed Fee' { resReq.pse__Requested_Bill_Rate__c = fixedFeeBillRate; }
                        //when 'Daily' { resReq.pse__Requested_Bill_Rate__c = unitPrice != null && projectBillingType == TIME_AND_MATERIALS_TYPE ? unitPrice / hoursPerDay : null; }
                        when 'Daily' { resReq.pse__Requested_Bill_Rate__c = unitPrice != null && hoursPerDay != 0 ? unitPrice / hoursPerDay : null; }
                        //when else { resReq.pse__Requested_Bill_Rate__c = unitPrice != null && projectBillingType == TIME_AND_MATERIALS_TYPE ? unitPrice : null; } 
                        when else { resReq.pse__Requested_Bill_Rate__c = unitPrice != null ? unitPrice : null; }    
                    }
                }
            }
        }
    }

    // ============================================================================
    // = getResourceIdToWorkCalendarMap
    // ============================================================================
/*
    public static map<id,pse__Work_Calendar__c> getResourceIdToWorkCalendarMap(Set<Id> resourceIdSet) {

        if (resourceIdSet == null || resourceIdSet.isEmpty()) {return new Map <ID,pse__Work_Calendar__c>();}
        set <Id> workCalendarIdSet = new set <Id>();
        Map <Id,pse__Work_Calendar__c> ResourceIdToWorkCalendarMap = new Map <Id,pse__Work_Calendar__c>();

        list <Contact> resourceList = [SELECT Id,
                                              Name,
                                              pse__Work_Calendar__c
                                        FROM Contact
                                        WHERE id in :resourceIdSet];

        for (Contact resourceRec : resourceList) {
            workCalendarIdSet.add(resourceRec.pse__Work_Calendar__c);
        }

        Map <Id,pse__Work_Calendar__c> workCalendarMap = new Map <Id,pse__Work_Calendar__c>([SELECT Id,
                                                                                                     Name,
                                                                                                     pse__Standard_Hours_Per_Day__c
                                                                                                FROM pse__Work_Calendar__c
                                                                                              WHERE id in :workCalendarIdSet]);


        for (Contact resourceRec : resourceList) {
            ResourceIdToWorkCalendarMap.put(resourceRec.Id,workCalendarMap.get(resourceRec.pse__Work_Calendar__c));
        }
                                                                                            
        return ResourceIdToWorkCalendarMap.isEmpty() ? new Map <ID,pse__Work_Calendar__c>() : ResourceIdToWorkCalendarMap;
    }
*/
}