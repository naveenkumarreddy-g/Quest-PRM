/**
 * Experimental trigger
 * Renewal generation process is stored in the Record Job table and is not linked through a lookup
 * The contract never knows when the contract renewal generation completes
 */

trigger RecordJob on SBQQ__RecordJob__c (after insert, after update) {
    
    if ((Trigger.IsUpdate || Trigger.IsInsert) && Trigger.isAfter) {	
        
        RecordJobHandler.captureChanges(Trigger.newMap, Trigger.oldMap);
        
    }

}