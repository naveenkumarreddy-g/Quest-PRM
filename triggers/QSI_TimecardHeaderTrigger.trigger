/**
 * @description       : 
 * @author            : Michael Allen
 * @group             : 
 * @last modified on  : 06-25-2021
 * @last modified by  : Michael Allen
 * Modifications Log 
 * Ver   Date         Author          Modification
 * 1.0   06-17-2021   Michael Allen   Initial Version
**/
trigger QSI_TimecardHeaderTrigger on pse__Timecard_Header__c (before insert, before update) {
    //System.debug('START QSI_TimecardHeaderTrigger');
    if(Trigger.isBefore) {
        if(Trigger.isInsert) {
            //System.debug('QSI_TimecardHeaderTrigger is Before Insert');
            QSI_TimecardHeaderTriggerHandler.beforeInsert();
        }
        
        if(Trigger.isUpdate) {
            //System.debug('QSI_TimecardHeaderTrigger is Before Update');
            QSI_TimecardHeaderTriggerHandler.beforeUpdate();
        }
    }
    //System.debug('END QSI_TimecardHeaderTrigger');
}