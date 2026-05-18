/**
 * @description       : 
 * @author            : Michael Allen - Diabsolut
 * @group             : 
 * @last modified on  : 02-25-2022
 * @last modified by  : Michael Allen - Diabsolut
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-25-2022   Michael Allen - Diabsolut   Initial Version
**/
trigger QSI_ProjectTrigger on pse__Proj__c (after update) {

    if(Trigger.isAfter) {
        if(Trigger.isUpdate) {
            QSI_ProjectTriggerHandler.afterUpdate();
        }
    }

}