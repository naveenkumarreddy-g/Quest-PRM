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
public with sharing class QSI_RevProStagingTriggerHandler {
    public static F52_TriggerToggle__c toggles = F52_TriggerToggle__c.getOrgDefaults();
    
    public static void afterUpdate() {
        system.debug('START QSI_RevProStagingTriggerHandler.afterUpdate');
        if (toggles != null && toggles.QSI_UpdateRevenueToRevProOnProject__c) {
            system.debug(' QSI_RevProStagingTriggerHandler.afterUpdate - Trigger.newMap: '+Trigger.newMap);
            system.debug(' QSI_RevProStagingTriggerHandler.afterUpdate - Trigger.oldMap: '+Trigger.oldMap);
            QSI_RevProStagingTriggerService.updateRevenueToRevPro((Map<Id, RevPro_Staging__c>) Trigger.newMap, (Map<Id, RevPro_Staging__c>) Trigger.oldMap);
        }
        system.debug('END QSI_RevProStagingTriggerHandler.afterUpdate');
    }
}