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
public with sharing class QSI_MilestoneHelper {
    public static Draft_Revenue_Events__c getPrestage(pse__Milestone__c milestone) {
    
        Decimal prevReleaseAmount = milestone.QSI_Previous_Rev_Rec_Amt__c == null ? 0 : milestone.QSI_Previous_Rev_Rec_Amt__c;
        //Decimal billiableAmountSubmited = milestone.pse__Billable_Amount_Submitted__c == null ? 0 : milestone.pse__Billable_Amount_Submitted__c;
        //Decimal releaseAmount = billiableAmountSubmited - prevReleaseAmount;
        Decimal billiableAmountInFinancials = milestone.pse__Billable_Amount_In_Financials__c == null ? 0 : milestone.pse__Billable_Amount_In_Financials__c;
        Decimal releaseAmount = billiableAmountInFinancials - prevReleaseAmount;

        // todo: add filter to query
        if(releaseAmount == 0){
            return null;
        }

        String externalId = String.valueOf(milestone.Id) + milestone.QSI_Previous_Rev_Rec_DateTime__c;

        return new Draft_Revenue_Events__c (           
            QSI_Source_Object__c = QSI_Utils.SOURCE_MILESTONE,  
            CurrencyIsoCode = milestone.CurrencyIsoCode,
            QSI_SourceId__c = String.valueOf(milestone.Id),
            QSI_Status__c = QSI_Utils.DRAFT_STATUS,
            QSI_External_Id__c = externalId,
            QSI_Release_Amount__c = releaseAmount,
            QSI_Milestone__c = milestone.Id,
            QSI_Project__c = milestone.pse__Project__c
        );
    }

    public static void updateReleaseAmount(Map<Id, Decimal> milestoneIds){ 
        if(milestoneIds == null || milestoneIds.isEmpty()) {
            return;
        }

        List<pse__Milestone__c> milestonesToUpdate = new List<pse__Milestone__c>();

        for (Id milestoneId : milestoneIds.keySet()) {
            milestonesToUpdate.add(new pse__Milestone__c(Id = milestoneId, QSI_Diff_from_prev_Rev_Rec_amt__c = milestoneIds.get(milestoneId)));
        }

        update milestonesToUpdate;
    }

    public static void updatePreviousReleasedAmount(Map<Id, Decimal> milestoneIds){ 
        if(milestoneIds == null || milestoneIds.isEmpty()) {
            return;
        }

        Map<Id, pse__Milestone__c> milestonesToUpdate =  new Map<Id, pse__Milestone__c>([SELECT Id, QSI_Previous_Rev_Rec_Amt__c FROM pse__Milestone__c WHERE Id IN :milestoneIds.keySet()]);

        for (pse__Milestone__c milestone : milestonesToUpdate.values()) {
            milestone.QSI_Previous_Rev_Rec_Amt__c = milestone.QSI_Previous_Rev_Rec_Amt__c == null ? 0 : milestone.QSI_Previous_Rev_Rec_Amt__c;

            if(milestoneIds.get(milestone.Id) != null) {
                milestone.QSI_Previous_Rev_Rec_Amt__c += milestoneIds.get(milestone.Id);
                milestone.QSI_Previous_Rev_Rec_DateTime__c = Datetime.now();
            }
        }

        update milestonesToUpdate.values();
    }
}