/**
 * @description       : 
 * @author            : Foundry52
 * @group             : 
 * @last modified on  : 04-06-2022
 * @last modified by  : Michael Allen - Diabsolut
 * Modifications Log 
 * Ver   Date         Author          Modification
 * 1.0   04-06-2021   Foundry52       Initial Version
 * 1.1   05-14-2021   Michael Allen   Added beforeDelete method and calls to the new
 *                                    setMilestoneTotalPlannedHours method in the
 *                                    AssignmentTriggerService class. Added check of
 *                                    trigger toggles to see if the logic should be
 *                                    performed.
 * 1.2   06-16-2021   Michael Allen   Removed beforeDelete method.
**/
public with sharing class AssignmentTriggerHandler {
    public static F52_TriggerToggle__c toggles = F52_TriggerToggle__c.getOrgDefaults();

    /**
    * @description 
    * @author Michael Allen - Diabsolut | 03-31-2022 
    **/
    public static void beforeInsert() {
        system.debug('START AssignmentTriggerHandler.beforeInsert');
        system.debug('AssignmentTriggerHandler.beforeInsert - toggles.QSI_PopulateBillRateOnAssignment__c: '+toggles.QSI_PopulateBillRateOnAssignment__c);
        if (toggles != null && toggles.QSI_PopulateBillRateOnAssignment__c) {
            AssignmentTriggerService.populatePlannedBillRate((Boolean) Trigger.isUpdate, (List<pse__Assignment__c>) Trigger.new, 
                                                             (Map<Id, pse__Assignment__c>) Trigger.oldMap);
        }

        system.debug('AssignmentTriggerHandler.beforeInsert - toggles.QSI_CheckMilestoneTotalPlannedHours__c: '+toggles.QSI_CheckMilestoneTotalPlannedHours__c);
        if (toggles != null && toggles.QSI_CheckMilestoneTotalPlannedHours__c) {
            AssignmentTriggerService.checkMilestoneTotalPlannedHours((List<pse__Assignment__c>) Trigger.new, 
                                                                     (Map<Id, pse__Assignment__c>) Trigger.oldMap);
        }
    }
    
    /**
    * @description 
    * @author Michael Allen - Diabsolut | 03-31-2022 
    **/
    public static void beforeUpdate() {
        if (QSI_CheckRecursion.runOnce()) {
            if (toggles != null && toggles.QSI_PopulateBillRateOnAssignment__c) {
                AssignmentTriggerService.populatePlannedBillRate((Boolean) Trigger.isUpdate, (List<pse__Assignment__c>) Trigger.new, 
                                                             (Map<Id, pse__Assignment__c>) Trigger.oldMap);
            }
            if (toggles != null && toggles.QSI_CheckMilestoneTotalPlannedHours__c) {
                system.debug('AssignmentTriggerHandler.beforeUpdate - calling AssignmentTriggerService.checkMilestoneTotalPlannedHour');
                AssignmentTriggerService.checkMilestoneTotalPlannedHours((List<pse__Assignment__c>) Trigger.new, 
                                                                         (Map<Id, pse__Assignment__c>) Trigger.oldMap);
            }
        }

        system.debug('AssignmentTriggerHandler.beforeUpdate - toggles.QSI_CheckMilestoneTotalPlannedHours__c: '+toggles.QSI_CheckMilestoneTotalPlannedHours__c);

    }

    /**
    * @description 
    * @author Michael Allen - Diabsolut | 03-31-2022 
    **/
    public static void afterInsert() {
        system.debug('START AssignmentTriggerHandler.afterInsert');
        if (toggles != null && toggles.QSI_UpdateMilestoneHoursFields__c) {
            AssignmentTriggerService.updateMilestoneHoursFields((Map<Id, pse__Assignment__c>) Trigger.newMap);
        }
        system.debug('END AssignmentTriggerHandler.afterInsert');
    }
    
    /**
    * @description 
    * @author Michael Allen - Diabsolut | 03-31-2022 
    **/
    public static void afterUpdate() {
        system.debug('START AssignmentTriggerHandler.afterUpdate');
        if (toggles != null && toggles.QSI_UpdateMilestoneHoursFields__c) {
            AssignmentTriggerService.updateMilestoneHoursFields((Map<Id, pse__Assignment__c>) Trigger.newMap, 
                                                                (Map<Id, pse__Assignment__c>) Trigger.oldMap);
        }
        system.debug('END AssignmentTriggerHandler.afterUpdate');
    }

}