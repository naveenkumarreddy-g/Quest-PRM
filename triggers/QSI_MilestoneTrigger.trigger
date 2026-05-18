/**
 * @description       : 
 * @author            : Michael Allen - Diabsolut
 * @group             : 
 * @last modified on  : 02-14-2022
 * @last modified by  : Michael Allen - Diabsolut
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-02-2022   Michael Allen - Diabsolut   Initial Version
**/
trigger QSI_MilestoneTrigger on pse__Milestone__c (before insert, before update, after update) {
    if(Trigger.isBefore) {
        if(Trigger.isInsert) {
            QSI_MilestoneTriggerHandler.beforeInsert();
        }
        if(Trigger.isUpdate) {
            QSI_MilestoneTriggerHandler.beforeUpdate();
        }
    }
    if(Trigger.isAfter) {
        if(Trigger.isUpdate) {
            QSI_MilestoneTriggerHandler.afterUpdate();
        }
    }
}