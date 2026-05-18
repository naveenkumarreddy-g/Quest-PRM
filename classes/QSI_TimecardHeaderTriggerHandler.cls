/**
 * @description       : 
 * @author            : Michael Allen
 * @group             : 
 * @last modified on  : 06-23-2021
 * @last modified by  : Michael Allen
 * Modifications Log 
 * Ver   Date         Author          Modification
 * 1.0   06-17-2021   Michael Allen   Initial Version
**/
public with sharing class QSI_TimecardHeaderTriggerHandler {
    public static F52_TriggerToggle__c toggles = F52_TriggerToggle__c.getOrgDefaults();

    public static void beforeInsert() {
        if (toggles != null && toggles.QSI_CheckTimecardHours__c) {
            QSI_TimecardHeaderTriggerService.checkTimecardHours((List<pse__Timecard_Header__c>) Trigger.new, 
                                                                (Map<Id, pse__Timecard_Header__c>) Trigger.oldMap);
        }
    }
    
    public static void beforeUpdate() {
        //if (toggles != null && toggles.QSI_CheckTimecardHours__c && (System.Test.isRunningTest() || QSI_CheckRecursion.runOnce())) {
        if (toggles != null && toggles.QSI_CheckTimecardHours__c) {
            QSI_TimecardHeaderTriggerService.checkTimecardHours((List<pse__Timecard_Header__c>) Trigger.new, 
                                                                (Map<Id, pse__Timecard_Header__c>) Trigger.oldMap);
        }
    }
}