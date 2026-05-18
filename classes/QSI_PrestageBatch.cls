/**
 * @description       : 
 * @author            : Foundry52 a Diabsolut Company
 * @group             : 
 * @last modified on  : 11-30-2021
 * @last modified by  : Michael Allen - Diabsolut
 * Modifications Log 
 * Ver   Date         Author          Modification
 * 1.0   06-01-2021   Foundry52       Initial Version
 * 1.1   07-07-2021   Michael Allen   Added logic for handling miscellaneous adjustments
 *                                    and allow manually entered Draft Revenue Events
 *                                    to process without error
 * 1.2  09-09-2021    Michael Allen   Changed sub queries to pull CurrencyIsoCode and
 *                                    pse__Billable_Amount_In_Financials__c
**/
public with sharing class QSI_PrestageBatch implements Database.Batchable<sObject> { 
    // todo: check limit on query
    String milestoneRecordType = String.valueOf(QSI_Utils.PRODUCT_TRACKING_RECORD_TYPE_ID);
    String psaConversionUser = QSI_Utils.PSA_CONVERSION_USER_NAME;

    String assighnmentsSubQuery = '(SELECT CurrencyIsoCode, Product_Milestone__c, pse__Milestone__c, QSI_Previous_Rev_Rec_DateTime__c, pse__Billable_Amount_In_Financials__c, QSI_Previous_Rev_Rec_Amt__c, pse__Project__c FROM pse__Assignments__r )';
    String milestonesSubQuery = '(SELECT CurrencyIsoCode, QSI_Previous_Rev_Rec_DateTime__c, pse__Billable_Amount_In_Financials__c, QSI_Previous_Rev_Rec_Amt__c, pse__Project__c FROM pse__Milestones__r WHERE RecordTypeId = :milestoneRecordType )';
    String miscellaneousAdjustmentsSubQuery = '(SELECT CurrencyIsoCode, QSI_Previous_Rev_Rec_DateTime__c, pse__Amount__c, QSI_Previous_Rev_Rec_Amt__c, pse__Project__c, QSI_Product_Milestone__c FROM pse__Miscellaneous_Adjustments__r WHERE CreatedBy.Name != :psaConversionUser AND (pse__Billed__c = true or QSI_Credit_Note__c = true))';
    String queryCondition;
    
    String query = 'SELECT Id,pse__Billing_Type__c, ' 
                 + assighnmentsSubQuery +  ', ' 
                 + milestonesSubQuery +  ', ' 
                 + miscellaneousAdjustmentsSubQuery 
                 + ' FROM pse__Proj__c ';
                 //+ 'WHERE pse__Billing_Type__c in (:QSI_Utils.FIXED_PRICE_TYPE,:QSI_Utils.TIME_AND_MATERIALS_TYPE)'; // WHERE LastModifiedDate = TODAY AND HOUR_IN_DAY(LastModifiedDate) > 1';  
    // todo : filter for Project Stage ???!

    public QSI_PrestageBatch(String subFilter){
        queryCondition = subFilter == '' ? null : subFilter;
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        system.debug('Query Condition: ');
        system.debug(queryCondition != null);
        system.debug(queryCondition);
        if(queryCondition != null){
            query += ' WHERE ' + queryCondition;
            system.debug('Query with condition - queryCondition: '+queryCondition);
        }
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext bc, List<pse__Proj__c> scope) {
        system.debug ('START QSI_PrestageBatch.execute');
        List <Draft_Revenue_Events__c> prestagesToUpsert = new List<Draft_Revenue_Events__c>();

        if(!scope.isEmpty()) {
            for( pse__Proj__c project : scope ){
                if( project.pse__Billing_Type__c == QSI_Utils.FIXED_PRICE_TYPE ){
                    for( pse__Milestone__c milestone : project.pse__Milestones__r ) {
                        Draft_Revenue_Events__c dre = QSI_MilestoneHelper.getPrestage(milestone);
                        
                        if(dre != null) {
                            prestagesToUpsert.add(dre);
                        }
                    }
                } else if(project.pse__Billing_Type__c == QSI_Utils.TIME_AND_MATERIALS_TYPE){
                    for(pse__Assignment__c assignment : project.pse__Assignments__r){    
                        Draft_Revenue_Events__c dre = QSI_AssignmentHelper.getPrestage(assignment);
                        
                        if(dre != null) {
                            prestagesToUpsert.add(dre);
                        }
                    }
                }
                system.debug ('QSI_PrestageBatch.execute - project.pse__Miscellaneous_Adjustments__r: '+project.pse__Miscellaneous_Adjustments__r);
                for(pse__Miscellaneous_Adjustment__c miscellaneousAdjustment : project.pse__Miscellaneous_Adjustments__r){    
                    Draft_Revenue_Events__c dre = QSI_MiscellaneousAdjustmentHelper.getPrestage(miscellaneousAdjustment);
                    
                    if(dre != null) {
                        prestagesToUpsert.add(dre);
                    }
                }
            }
            
            try { 
                List<Database.UpsertResult> prestageUpsertResult = Database.upsert(prestagesToUpsert, Draft_Revenue_Events__c.Fields.QSI_External_Id__c, true);
                
                Map<Id, Decimal> assignmentIds = new Map<Id, Decimal> ();
                Map<Id, Decimal> milestoneIds = new Map<Id, Decimal> ();
                Map<Id, Decimal> miscellaneousAdjustmentIds = new Map<Id, Decimal> ();
                
                for(Integer i = 0; i < prestagesToUpsert.size(); i++){
                    Database.UpsertResult ur = prestageUpsertResult[i];
                    
                    if(ur.isSuccess()){
                        if(prestagesToUpsert.get(i).QSI_Source_Object__c != null && prestagesToUpsert.get(i).QSI_Source_Object__c.equals(QSI_Utils.SOURCE_MILESTONE)) {
                            milestoneIds.put(prestagesToUpsert.get(i).QSI_SourceId__c, prestagesToUpsert.get(i).QSI_Release_Amount__c);
                        } else if(prestagesToUpsert.get(i).QSI_Source_Object__c != null &&  prestagesToUpsert.get(i).QSI_Source_Object__c.equals(QSI_Utils.SOURCE_ASSIGNMENT)) {
                            assignmentIds.put(prestagesToUpsert.get(i).QSI_SourceId__c, prestagesToUpsert.get(i).QSI_Release_Amount__c);
                        } else if(prestagesToUpsert.get(i).QSI_Source_Object__c != null &&  prestagesToUpsert.get(i).QSI_Source_Object__c.equals(QSI_Utils.SOURCE_MISC_ADJUSTMENT)) {
                            miscellaneousAdjustmentIds.put(prestagesToUpsert.get(i).QSI_SourceId__c, prestagesToUpsert.get(i).QSI_Release_Amount__c);
                        }
                    } else {
                        System.debug('Prestage Upsert result errors: ' + ur.getErrors());
                    }                                    
                }

                if(!assignmentIds.isEmpty()){
                    QSI_AssignmentHelper.updateReleaseAmount(assignmentIds);
                }
    
                if(!milestoneIds.isEmpty()) {
                    QSI_MilestoneHelper.updateReleaseAmount(milestoneIds);
                }
    
                if(!miscellaneousAdjustmentIds.isEmpty()) {
                    QSI_MiscellaneousAdjustmentHelper.updateReleaseAmount(miscellaneousAdjustmentIds);
                }

            } catch (Exception ex) {
                System.debug( 'Exception ' + ex );
            }
        }
        system.debug ('END QSI_PrestageBatch.execute');
        
    }    
    
    public void finish(Database.BatchableContext bc) {
        System.debug('RevPro: Prestage batch finished.');
    } 
}