/**
 * @description       : 
 * @author            : Foundry52
 * @group             : 
 * @last modified on  : 03-31-2022
 * @last modified by  : Michael Allen - Diabsolut
 * Modifications Log 
 * Ver   Date         Author          Modification
 * 1.0   04-06-2021   Foundry52       Initial Version
 * 1.1   05-14-2021   Michael Allen   Added before delete
 * 1.2   06-16-2021   Michael Allen   Removed before delete
 * 1.3   03-31-2022   Michael Allen   added the after insert and after update logic
**/
trigger AssignmentTrigger on pse__Assignment__c (before insert, before update, after insert, after update) {
    if(Trigger.isBefore) {
        if(Trigger.isInsert) {
            system.debug('AssignmentTrigger - Before Insert');
            AssignmentTriggerHandler.beforeInsert();
        }
        
        if(Trigger.isUpdate) {
            system.debug('AssignmentTrigger - Before Update');
            AssignmentTriggerHandler.beforeUpdate();
        }
    }
    if(Trigger.isAfter) {
        if(Trigger.isInsert) {
            system.debug('AssignmentTrigger - After Insert');
            AssignmentTriggerHandler.afterInsert();
        }
        
        if(Trigger.isUpdate) {
            system.debug('AssignmentTrigger - After Update');
            AssignmentTriggerHandler.afterUpdate();
        }
    }

}