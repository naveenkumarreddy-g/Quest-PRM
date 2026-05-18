/**
 * @description       : 
 * @author            : Michael Allen
 * @group             : 
 * @last modified on  : 09-09-2021
 * @last modified by  : Michael Allen
 * Modifications Log
 * Ver   Date         Author          Modification
 * 1.0                Foundry52       Initial Version
 * 1.1   09-09-2021   Michael Allen   changed from using Billable Amount Submitted
 *                                    to Billable Amount In Financials
 *                                    Set currency code to assignment currency code on
 *                                    the draft revenue events record
**/
public with sharing class QSI_AssignmentHelper {
    public static Draft_Revenue_Events__c getPrestage(pse__Assignment__c assignment) {

        Decimal prevReleaseAmount = assignment.QSI_Previous_Rev_Rec_Amt__c == null ? 0 : assignment.QSI_Previous_Rev_Rec_Amt__c;
        //Decimal billiableAmountSubmited = assignment.pse__Billable_Amount_Submitted__c == null ? 0 : assignment.pse__Billable_Amount_Submitted__c;
        //Decimal releaseAmount = billiableAmountSubmited - prevReleaseAmount;
        Decimal billiableAmountInFinancials = assignment.pse__Billable_Amount_In_Financials__c == null ? 0 : assignment.pse__Billable_Amount_In_Financials__c;
        Decimal releaseAmount = billiableAmountInFinancials - prevReleaseAmount;

        // todo: add filter to query
        if(releaseAmount == 0){
            return null;
        }

        String externalId = String.valueOf(assignment.Id) + assignment.QSI_Previous_Rev_Rec_DateTime__c;
        //Id milestoneId = assignment.pse__Milestone__c;
        Id milestoneId = assignment.Product_Milestone__c;

        return new Draft_Revenue_Events__c (   
            QSI_Source_Object__c = QSI_Utils.SOURCE_ASSIGNMENT,  
            CurrencyIsoCode = assignment.CurrencyIsoCode,
            QSI_SourceId__c = String.valueOf(assignment.Id),
            QSI_Status__c = milestoneId == null ? QSI_Utils.ERROR_STATUS : QSI_Utils.DRAFT_STATUS,
            QSI_Error_message__c = milestoneId == null ? QSI_Utils.LABEL_QSI_ASSIGNMENT_ERROR_MESSAGE : '', 
            QSI_Milestone__c = milestoneId,
            QSI_External_Id__c = externalId,
            QSI_Release_Amount__c = releaseAmount,
            QSI_Assignment__c = assignment.Id,
            QSI_Project__c = assignment.pse__Project__c
        );
    }

    public static void updateReleaseAmount(Map<Id, Decimal> assignmentIds){ 
        if(assignmentIds == null || assignmentIds.isEmpty()) {
            return;
        }

        List<pse__Assignment__c> assignmentsToUpdate = new List<pse__Assignment__c>();

        for (Id assignmentId : assignmentIds.keySet()) {
            assignmentsToUpdate.add(new pse__Assignment__c(Id = assignmentId, QSI_Diff_from_prev_Rev_Rec_amt__c = assignmentIds.get(assignmentId)));
        }

        update assignmentsToUpdate;
    }

    public static void updatePreviousReleasedAmount(Map<Id, Decimal> assignmentIds){ 
        if(assignmentIds == null || assignmentIds.isEmpty()) {
            return;
        }

        Map<Id, pse__Assignment__c> assignmentsToUpdate =  new Map<Id, pse__Assignment__c>([SELECT Id, QSI_Previous_Rev_Rec_Amt__c FROM pse__Assignment__c WHERE Id IN :assignmentIds.keySet()]);

        for (pse__Assignment__c assignment : assignmentsToUpdate.values()) {
            assignment.QSI_Previous_Rev_Rec_Amt__c = assignment.QSI_Previous_Rev_Rec_Amt__c == null ? 0 : assignment.QSI_Previous_Rev_Rec_Amt__c;

            if(assignmentIds.get(assignment.Id) != null) {
                assignment.QSI_Previous_Rev_Rec_Amt__c += assignmentIds.get(assignment.Id);
                assignment.QSI_Previous_Rev_Rec_DateTime__c = Datetime.now();
            }
        }

        update assignmentsToUpdate.values();
    }
}