/**
 * @description       : 
 * @author            : Michael Allen
 * @group             : 
 * @last modified on  : 09-09-2021
 * @last modified by  : Michael Allen
 * Modifications Log 
 * Ver   Date         Author          Modification
 * 1.0   07-07-2021   Michael Allen   Initial Version
**/
public with sharing class QSI_MiscellaneousAdjustmentHelper {
    public static Draft_Revenue_Events__c getPrestage(pse__Miscellaneous_Adjustment__c miscellaneousAdjustment) {
        system.debug('START QSI_MiscellaneousAdjustmentHelper.getPrestage');
    
        Decimal prevReleaseAmount = miscellaneousAdjustment.QSI_Previous_Rev_Rec_Amt__c == null ? 0 : miscellaneousAdjustment.QSI_Previous_Rev_Rec_Amt__c;
        Decimal amountBilled = miscellaneousAdjustment.pse__Amount__c == null ? 0 : miscellaneousAdjustment.pse__Amount__c;
        Decimal releaseAmount = amountBilled - prevReleaseAmount;

        if(releaseAmount == 0){
            system.debug('END QSI_MiscellaneousAdjustmentHelper.getPrestage - releaseAmount == 0');
            return null;
        }

        String externalId = String.valueOf(miscellaneousAdjustment.Id) + miscellaneousAdjustment.QSI_Previous_Rev_Rec_DateTime__c;
        system.debug('END QSI_MiscellaneousAdjustmentHelper.getPrestage');

        return new Draft_Revenue_Events__c (           
            QSI_Source_Object__c            = QSI_Utils.SOURCE_MISC_ADJUSTMENT,  
            CurrencyIsoCode                 = miscellaneousAdjustment.CurrencyIsoCode,
            QSI_SourceId__c                 = String.valueOf(miscellaneousAdjustment.Id),
            QSI_Status__c                   = QSI_Utils.DRAFT_STATUS,
            QSI_External_Id__c              = externalId,
            QSI_Release_Amount__c           = releaseAmount,
            QSI_MiscellaneousAdjustment__c  = miscellaneousAdjustment.Id,
            QSI_Milestone__c                = miscellaneousAdjustment.QSI_Product_Milestone__c,
            QSI_Project__c                  = miscellaneousAdjustment.pse__Project__c
        );
    }

    public static void updateReleaseAmount(Map<Id, Decimal> miscellaneousAdjustmentIds){ 
        system.debug('START QSI_MiscellaneousAdjustmentHelper.updateReleaseAmount');
        system.debug('QSI_MiscellaneousAdjustmentHelper.updateReleaseAmount - miscellaneousAdjustmentIds: '+miscellaneousAdjustmentIds);
        if(miscellaneousAdjustmentIds == null || miscellaneousAdjustmentIds.isEmpty()) {
            return;
        }

        List<pse__Miscellaneous_Adjustment__c> miscellaneousAdjustmentsToUpdate = new List<pse__Miscellaneous_Adjustment__c>();

        for (Id miscellaneousAdjustmentId : miscellaneousAdjustmentIds.keySet()) {
            miscellaneousAdjustmentsToUpdate.add(new pse__Miscellaneous_Adjustment__c(Id = miscellaneousAdjustmentId, QSI_Diff_from_prev_Rev_Rec_amt__c = miscellaneousAdjustmentIds.get(miscellaneousAdjustmentId)));
        }

        update miscellaneousAdjustmentsToUpdate;
        system.debug('END QSI_MiscellaneousAdjustmentHelper.updateReleaseAmount');
    }

    public static void updatePreviousReleasedAmount(Map<Id, Decimal> miscellaneousAdjustmentIds){ 
        system.debug('START QSI_MiscellaneousAdjustmentHelper.updatePreviousReleasedAmount');
        system.debug('QSI_MiscellaneousAdjustmentHelper.updatePreviousReleasedAmount - miscellaneousAdjustmentIds: '+miscellaneousAdjustmentIds);
        if(miscellaneousAdjustmentIds == null || miscellaneousAdjustmentIds.isEmpty()) {
            return;
        }

        Map<Id, pse__Miscellaneous_Adjustment__c> miscellaneousAdjustmentsToUpdate =  new Map<Id, pse__Miscellaneous_Adjustment__c>([SELECT Id, QSI_Previous_Rev_Rec_Amt__c FROM pse__Miscellaneous_Adjustment__c WHERE Id IN :miscellaneousAdjustmentIds.keySet()]);

        for (pse__Miscellaneous_Adjustment__c miscellaneousAdjustment : miscellaneousAdjustmentsToUpdate.values()) {
            miscellaneousAdjustment.QSI_Previous_Rev_Rec_Amt__c = miscellaneousAdjustment.QSI_Previous_Rev_Rec_Amt__c == null ? 0 : miscellaneousAdjustment.QSI_Previous_Rev_Rec_Amt__c;

            if(miscellaneousAdjustmentIds.get(miscellaneousAdjustment.Id) != null) {
                miscellaneousAdjustment.QSI_Previous_Rev_Rec_Amt__c += miscellaneousAdjustmentIds.get(miscellaneousAdjustment.Id);
                miscellaneousAdjustment.QSI_Previous_Rev_Rec_DateTime__c = Datetime.now();
            }
        }

        update miscellaneousAdjustmentsToUpdate.values();
        system.debug('END QSI_MiscellaneousAdjustmentHelper.updatePreviousReleasedAmount');
    }
}