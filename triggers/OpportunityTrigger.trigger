trigger OpportunityTrigger on Opportunity (before update, after update, before insert,before delete, after insert, after undelete) {

    if (OpportunityTriggerHandler.skipTriggerProcessing) 
        return; 
    
    system.debug('*** ldw opptyTrigger before = ' + trigger.isBefore + ', after = ' + trigger.isafter + ', insert = ' + trigger.isInsert + ', update = ' + trigger.isUpdate + ', delete = ' + trigger.isdelete);
       
    OpportunityTriggerHandler handler = OpportunityTriggerHandler.getHandler();
    
    //End of Q2C changes
    if (Trigger.isInsert && Trigger.isBefore) {

        handler.onBeforeInsert(trigger.new);
        handler.calcUSDAmount(trigger.new, null);

    } else if (Trigger.isInsert && Trigger.isAfter) {
        
        handler.onAfterInsert(trigger.newMap, trigger.oldMap);

    } else if (Trigger.isUpdate && Trigger.isBefore) {
        //LDW BKFX-7144 8/22/23 I can't move this outside of the run once when the owner change happens since all it does
        //  basically is handle owner stuff - territory & account share for the new owner.
        if (OpportunityTriggerHandler.runBeforeUpdateOnce() || executionFlowUtility.RenewalOpptyOwnerIsRunning) {
            handler.onBeforeUpdate(trigger.newmap,trigger.oldmap);	// LDW 9/9/2020 q2c2 warranty - need to update even if it's a deal reg according to the comments above
        }
        handler.calcUSDAmount(trigger.new, trigger.oldMap);
        
    } else if (Trigger.isUpdate && Trigger.isAfter) {

        System.debug('trigger.new ' + trigger.new[0].closeDate);
        System.debug('trigger.old ' + trigger.oldmap.get(trigger.new[0].Id).closeDate);
        System.debug('trigger.new ' + trigger.new);
        System.debug('trigger.old ' + trigger.oldmap);
        //System.debug('OpportunityTriggerHandler.runAfterUpdateOnce ' + OpportunityTriggerHandler.runAfterUpdateOnce);

        if (OpportunityTriggerHandler.runAfterUpdateOnce()) {
        System.debug('In After update trigger');
            handler.onAfterUpdate(trigger.newMap,trigger.oldmap);
            handler.updateQuoteStatus(trigger.new, trigger.oldMap);	

        } else if (executionFlowUtility.RenewalOpptyOwnerIsRunning) {
            //LDW BKFX-7144 8/22/23 moving this outside of the "run once" because the process of refreshing forecast groups
            //  on oppty/quote owner change updates the amounts on the oppty header, then when the oppty owner changes later
            //  it's not calling the logic to update the quote sales credits & owner.  
            OwnerChangeUtility.handleOwnerChangeOpportunity(trigger.newMap, trigger.oldMap);
        }
        
    } else if (Trigger.isDelete && Trigger.isBefore) {

        handler.onBeforeDelete(Trigger.oldMap);

    } else if (Trigger.isUnDelete && Trigger.isafter) {   //LDW 9/11/17 this said before but the trigger was "after undelet".  Raj said to go ahead and change.

        handler.onUndelete(Trigger.new);
    }
}