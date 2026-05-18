/**
 * @description       : 
 * @author            : Michael Allen
 * @group             : 
 * @last modified on  : 07-01-2021
 * @last modified by  : Michael Allen
 * Modifications Log 
 * Ver   Date         Author          Modification
 * 1.0   07-01-2021   Michael Allen   Initial Version
**/
trigger QSI_RevProStagingTrigger on RevPro_Staging__c (After update) {
    if(Trigger.isAfter) {        
        if(Trigger.isUpdate) {
            QSI_RevProStagingTriggerHandler.afterUpdate();
        }
    }

}