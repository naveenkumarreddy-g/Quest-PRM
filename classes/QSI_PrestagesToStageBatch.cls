/**
 * @description       : 
 * @author            : Foundry52 a Diabsolut Company
 * @group             : 
 * @last modified on  : 01-10-2022
 * @last modified by  : Michael Allen - Diabsolut
 * Modifications Log 
 * Ver   Date         Author          Modification
 * 1.0   06-01-2021   Foundry52       Initial Version
 * 1.1   07-07-2021   Michael Allen   Added logic for handling miscellaneous adjustments
 *                                    and allow manually entered Draft Revenue Events
 *                                    to process without error
 * 1.2   09-13-2021   Michael Allen   Added CurrencyIsoCode to query from Draft Revenue Events
 * 1.3   09-24-2021   Yurii Pinchuk   1. Added Database.setSavepoint() 
 *                                    2. Simple prestage update was replaced by Database.update with support method handlePrestageUpdateResults
 * 1.4   01-10-2022   Michael Allen   Made the batch class stateful, changed the construction of the query string,
 *                                    added a call to another batch class in the finish method
**/
public with sharing class  QSI_PrestagesToStageBatch implements Database.Batchable<sObject>, Database.Stateful {
    public class QSI_PrestagesToStageBatchException extends Exception {}

    String query; 
    Set<Id> prestageIds;
    String draftStatus = String.valueOf(QSI_Utils.DRAFT_STATUS);
    Set<Id> draftRevenueEventIdSet = new Set <Id>();
    
    @TestVisible 
    static Boolean throwError = false;

    public QSI_PrestagesToStageBatch(Set<Id> prestageIds) {
        String selectClause = 'SELECT Id,'
                            + ' CurrencyIsoCode,'
                            + ' QSI_Release_Amount__c,'
                            + ' QSI_Assignment__c,'
                            + ' QSI_Milestone__c,'
                            + ' QSI_Project__c,'
                            + ' QSI_SourceId__c,'
                            + ' QSI_Source_Object__c,'
                            + ' QSI_Status__c,'
                            + ' QSI_External_Id__c '
                            + 'FROM Draft_Revenue_Events__c ';
        String whereClause = 'WHERE QSI_Status__c = :draftStatus';
		if(prestageIds != null && !prestageIds.isEmpty()){ 
            this.prestageIds = prestageIds;
            whereClause = whereClause + ' AND Id IN :prestageIds';
        }
        query = selectClause + whereClause;

        System.debug('QSI_PrestagesToStageBatch.QSI_PrestagesToStageBatch - Create Stage Batch: ' + query);
	}
    
    public Database.QueryLocator start(Database.BatchableContext bc) {       
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext bc, List<Draft_Revenue_Events__c> scope) {
        system.debug ('START QSI_PrestagesToStageBatch.execute');
        system.debug ('QSI_PrestagesToStageBatch.execute - scope: '+scope);
        List<Draft_Revenue_Events__c> prestagesToUpdate = new List<Draft_Revenue_Events__c>();

        Savepoint sp = Database.setSavepoint();

        try {
            Map<Id, Decimal> assignmentIds = new Map<Id, Decimal> ();
            Map<Id, Decimal> milestoneIds = new Map<Id, Decimal> ();
            Map<Id, Decimal> miscellaneousAdjustmentIds = new Map<Id, Decimal> ();
            Map<Id, Id> assignmentIdToRevProId = new Map<Id, Id>();
            Map<Id, Id> milestoneIdToRevProId = new Map<Id, Id>();

            Map <String, List<Draft_Revenue_Events__c>> prestagesMilestoneIds = QSI_Utils.aggregatePrestagesByMilestoneId(scope);                      
            system.debug ('QSI_PrestagesToStageBatch.execute - prestagesMilestoneIds: '+prestagesMilestoneIds);
            List<RevPro_Staging__c> stagesToInsert = QSI_Utils.convertToRevProStaging(prestagesMilestoneIds);
            system.debug ('QSI_PrestagesToStageBatch.execute - stagesToInsert: '+stagesToInsert);

            List<Database.SaveResult> stagingsUpsertResults = Database.insert(stagesToInsert, false);
            system.debug('stagesToInsert.size()'+stagesToInsert.size());

            for(Integer i = 0; i < stagesToInsert.size(); i++){
                Database.SaveResult sr = stagingsUpsertResults[i];
                system.debug('sr'+sr);
                system.debug('sr.isSuccess()'+sr.isSuccess());
                for (Draft_Revenue_Events__c dre : prestagesMilestoneIds.get(stagesToInsert.get(i).QSI_Milestone__c + '-' + stagesToInsert.get(i).CurrencyIsoCode)) {
                    draftRevenueEventIdSet.add(dre.Id);
                    if(sr.isSuccess()){
                        dre.QSI_Status__c = QSI_Utils.FINAL_STATUS; 
                        dre.QSI_Error_message__c = '';
                        system.debug ('QSI_PrestagesToStageBatch.execute - dre.QSI_Source_Object__c: '+dre.QSI_Source_Object__c);

                        system.debug('dre'+dre);

                        if(!String.isBlank(dre.QSI_Source_Object__c) && dre.QSI_Source_Object__c.equals(QSI_Utils.SOURCE_ASSIGNMENT)) {
                            assignmentIds.put(dre.QSI_SourceId__c, dre.QSI_Release_Amount__c);
                            system.debug('dre1'+dre);
                        } else if(!String.isBlank(dre.QSI_Source_Object__c) && dre.QSI_Source_Object__c.equals(QSI_Utils.SOURCE_MILESTONE)) {
                            milestoneIds.put(dre.QSI_SourceId__c, dre.QSI_Release_Amount__c);
                            system.debug('dre2'+dre);
                        } else if(!String.isBlank(dre.QSI_Source_Object__c) && dre.QSI_Source_Object__c.equals(QSI_Utils.SOURCE_MISC_ADJUSTMENT)) {
                            miscellaneousAdjustmentIds.put(dre.QSI_SourceId__c, dre.QSI_Release_Amount__c);
                            system.debug('dre3'+dre);
                        //} else if(!String.isBlank(dre.QSI_Source_Object__c) && dre.QSI_Source_Object__c.equals(QSI_Utils.SOURCE_MANUAL)) {
                        //    null;
                        }
                    } else {
                        dre.QSI_Status__c = QSI_Utils.ERROR_STATUS; 
                        dre.QSI_Error_message__c = QSI_Utils.getErrorMessages(sr.getErrors(), 255);
                        system.debug('dre4'+dre);
                    }                  
                    prestagesToUpdate.add(dre);
                }
            }
            system.debug('prestagesToUpdate.size()'+prestagesToUpdate.size());
            system.debug('assignmentIds.size() before remove'+assignmentIds.size());

            List<Database.SaveResult> prestageUpdateResults = Database.update(prestagesToUpdate, false);
            // Remove records from maps to update, if related prestage update was failed
            QSI_Utils.handlePrestageUpdateResults(prestagesToUpdate, prestageUpdateResults, assignmentIds, milestoneIds, miscellaneousAdjustmentIds);
            
            system.debug('assignmentIds.size() after remove'+assignmentIds.size());

            if(!assignmentIds.isEmpty()){
                QSI_AssignmentHelper.updatePreviousReleasedAmount(assignmentIds);
                system.debug('assignmentIds.size()'+assignmentIds.size());
            }
            if(!milestoneIds.isEmpty()) {
                QSI_MilestoneHelper.updatePreviousReleasedAmount(milestoneIds);
                system.debug('milestoneIds.size()'+milestoneIds.size());
            }

            if(!miscellaneousAdjustmentIds.isEmpty()) {
                system.debug ('QSI_PrestagesToStageBatch.execute - miscellaneousAdjustmentIds: '+miscellaneousAdjustmentIds);
                QSI_MiscellaneousAdjustmentHelper.updatePreviousReleasedAmount(miscellaneousAdjustmentIds);
                system.debug('miscellaneousAdjustmentIds.size()'+miscellaneousAdjustmentIds.size());
            }

            if(throwError) {
                throw new QSI_PrestagesToStageBatchException('Test error message.');
            }

        } catch (Exception ex) {
            System.debug('Exception ' + ex);
            Database.rollback(sp);

            for (Draft_Revenue_Events__c dre : scope) {
                dre.QSI_RevPro_Staging__r = null;
                dre.QSI_Status__c = QSI_Utils.ERROR_STATUS;
                dre.QSI_Error_message__c = QSI_Utils.getErrorMessages(new List<String> {
                    'Error: ' + ex.getMessage(), 
                    'StackTrace: ' + ex.getStackTraceString()
                } , 255);
            }

            Database.update(scope, false);
        }    
        system.debug ('END QSI_PrestagesToStageBatch.execute');
    }    
    
    public void finish(Database.BatchableContext bc) {
        Database.executeBatch(new QSI_RevProToTimecardBatch(draftRevenueEventIdSet));
        System.debug('QSI_PrestagesToStageBatch.finish - RevPro: Prestage to Staging batch finished.');
    }
}