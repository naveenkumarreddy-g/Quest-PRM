/**
 * @description       : 
 * @author            : Foundry52
 * @group             : 
 * @last modified on  : 02-23-2022
 * @last modified by  : Michael Allen - Diabsolut
 * Modifications Log 
 * Ver   Date         Author          Modification
 * 1.0   04-06-2021   Foundry52       Initial Version
 * 1.1   06-02-2021   Michael Allen   Added check of trigger toggle
**/
public with sharing class ResourceRequestTriggerHandler {
    public static F52_TriggerToggle__c toggles = F52_TriggerToggle__c.getOrgDefaults();

    public static void beforeInsert() {
        system.debug('START ResourceRequestTriggerHandler.beforeInsert');
        if (toggles != null && toggles.QSI_PopulateBillRateOnResourceRequest__c) {
            ResourceRequestTriggerService.populatePlannedBillRate((Boolean) Trigger.isUpdate, (List<pse__Resource_Request__c>) Trigger.new, 
                                                                  (Map<Id, pse__Resource_Request__c>) Trigger.oldMap);
        }
        system.debug('END ResourceRequestTriggerHandler.beforeInsert');
    }
    
    public static void beforeUpdate() {
        system.debug('START ResourceRequestTriggerHandler.beforeUpdate');
/*
        ResourceRequestTriggerService.setTriggerVariables((Boolean) Trigger.isUpdate,
                                                         (Map<Id,pse__Resource_Request__c>) Trigger.newMap, 
                                                         (Map<Id, pse__Resource_Request__c>) Trigger.oldMap);
*/
        if (toggles != null && toggles.QSI_PopulateBillRateOnResourceRequest__c) {
            ResourceRequestTriggerService.populatePlannedBillRate((Boolean) Trigger.isUpdate, (List<pse__Resource_Request__c>) Trigger.new, 
                                                                  (Map<Id, pse__Resource_Request__c>) Trigger.oldMap);
        }
        system.debug('END ResourceRequestTriggerHandler.beforeUpdate');
    }
}