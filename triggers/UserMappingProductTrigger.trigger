/* 
####################################
Developer Name : Linnae Wright
Description: Trigger for user mapping products, rollup product fields to SRC header
ITSM#/Project Name: Territory Management enhancements.
Test Class Name: UserMappingProductTriggerHelper_Test
Reviewed By:
####################################
*/

trigger UserMappingProductTrigger on User_Mapping_Product__c (after insert, after update, after delete) {
    if(CustomSettings.TriggerSwitch('UserMappingProductTrigger') != null && 
       CustomSettings.TriggerSwitch('UserMappingProductTrigger').Trigger_Function__c == false){
    return;}    
    
    UserMappingProductTriggerHelper hlp = new UserMappingProductTriggerHelper();
    
    if (trigger.isdelete)
    {
        system.debug('*** ldw doing delete');
        hlp.doProductRollup(trigger.old);
    }
    else if (trigger.isinsert)
    {
        system.debug('*** ldw doing insert');
        hlp.doProductRollup(trigger.new);
    }
    else
    {
        system.debug('*** ldw doing update');
        List<User_Mapping_Product__c> keep = new List<User_Mapping_Product__c>();
        
        //Only care if it was the product group or primary field that changed since those are the concatenated fields.  If they change interests 
        //we don't care since it won't change our rollup fields.   And there's no need to run this for each & every product change.
        for (User_Mapping_Product__c ump : Trigger.new) 
        {
            User_Mapping_Product__c oldUMP = Trigger.oldMap.get(ump.ID);
            
            system.debug('*** ldw old = ' + oldUMP.Product_Group__c);
            system.debug('*** ldw new = ' + ump.Product_Group__c);
            
            //LDW 5/1/2018 DSG493264 - on transfer they're only changing the SRC ID on existing product records so this never fires.  Adding that check so that the rollup fields get updated.
            if ((ump.Product_Group__c != oldUmp.Product_Group__c) || (ump.PI_Primary__c != oldUmp.PI_Primary__c) || ump.Sales_Rep_Configuration__c != oldUmp.Sales_Rep_Configuration__c)
                keep.add(ump);
        }        
        
        //Did we get any to process?
        if (keep.size() > 0)        
            hlp.doProductRollup(trigger.new);
    }
    
}