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
public with sharing class QSI_MilestoneTriggerHandler {
    public static F52_TriggerToggle__c toggles = F52_TriggerToggle__c.getOrgDefaults();
    
    public static void beforeInsert() {
        if (toggles != null && toggles.QSI_CheckMilestonePlannedHours__c) {
            QSI_MilestoneTriggerService.checkMilestonePlannedHours((List<pse__Milestone__c>) Trigger.new);
        }
    }
    
    public static void beforeUpdate() {
        if (toggles != null && toggles.QSI_CheckMilestonePlannedHours__c) {
            system.debug('QSI_MilestoneTriggerHandler.beforeUpdate - Call QSI_MilestoneTriggerService.checkMilestonePlannedHours');
            QSI_MilestoneTriggerService.checkMilestonePlannedHours((List<pse__Milestone__c>)    Trigger.new, 
                                                                   (Map<Id, pse__Milestone__c>) Trigger.oldMap);
        }
    }
    
    public static void afterUpdate() {
        if (toggles != null && toggles.QSI_UpdateBillRateMilestone__c) {
            QSI_MilestoneTriggerService.updateBillRate((List<pse__Milestone__c>)    Trigger.new, 
                                                       (Map<Id, pse__Milestone__c>) Trigger.oldMap);
        }
    }
}