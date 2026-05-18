/*======================================================================================================= 
* Author : Hareesh Vennam
* Description: This Apex trigger is used for SRC to assign the responses to SF DAPI
* Created Date: 03/01/2017
* Change History: -N/A 
========================================================================================================*/
trigger TransferSRCResponseTrigger on Sales_Rep_Configuration__c (before insert,before update,after insert,after update,before delete) {

    
    if(CustomSettings.TriggerSwitch('TransferSRCResponseTrigger').Trigger_Function__c == false){
        return;
    }
    if(Trigger.isDelete){
        
        for(Sales_Rep_Configuration__c sr: trigger.old){
            if(trigger.old.size() !=1)
                sr.adderror('Batch Size must be set to  1');
        }
        List<User_Mapping_Product__c> ump = [SELECT Id FROM User_Mapping_Product__c WHERE Sales_Rep_Configuration__c in :trigger.old];
        delete ump;
    }  
    if(trigger.isInsert&&trigger.isAfter&&Trigger.isExecuting){
        SalesRep_Config_TriggerHandler.ProcessSRC_Conflict_Records('from SRC InsertTrigger',Trigger.newMap);
        SalesRep_Config_TriggerHandler.srctriggerflag=true;
    }
    if(trigger.isUpdate&&trigger.isAfter&&!SalesRep_Config_TriggerHandler.srctriggerflag){
        SalesRep_Config_TriggerHandler.srctriggerflag=true;
        SalesRep_Config_TriggerHandler.ProcessSRC_Conflict_Records('from SRC UpdateTrigger',Trigger.oldMap);
        
    }

    //LDW 1/27/23 cannot do this via flow - auto add the user's territories as territory related records.  can only
    //access base fields on UserTerritory2Association but i need to join to territory model and only add records for
    //the active territory model.  Shortcoming of flow conditions.
    if (trigger.isAfter && trigger.isInsert)
    {
        SalesRep_Config_TriggerHandler.addTerritories(Trigger.new);
    }

}