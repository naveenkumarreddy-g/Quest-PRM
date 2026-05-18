/**
 * @description       : 
 * @author            : Michael Allen - Diabsolut
 * @group             : 
 * @last modified on  : 03-11-2022
 * @last modified by  : Michael Allen - Diabsolut
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-25-2022   Michael Allen - Diabsolut   Initial Version
**/
public with sharing class QSI_ProjectTriggerHandler {
    public static F52_TriggerToggle__c toggles = F52_TriggerToggle__c.getOrgDefaults();
    
    public static void afterUpdate() {
        system.debug('START QSI_ProjectTriggerHandler.afterUpdate');
        if (toggles == null) {
          system.debug('QSI_ProjectTriggerHandler.afterUpdate - toggles is null');
        }
        system.debug('QSI_ProjectTriggerHandler.afterUpdate - toggles.QSI_AheadOfPaperBillRateUpdates__c: '+toggles.QSI_AheadOfPaperBillRateUpdates__c);
        if (toggles != null && toggles.QSI_AheadOfPaperBillRateUpdates__c) {
            QSI_ProjectTriggerService.aheadOfPaperBillRateUpdates((Map<Id, pse__Proj__c>) Trigger.newMap, (Map<Id, pse__Proj__c>) Trigger.oldMap);
        }
        system.debug('END QSI_ProjectTriggerHandler.afterUpdate');
    }
}