//Test Class :: RevisionSBQController_Test
global without sharing class cpqUtilities {
    // Class method for CPQ utility funcitons.
    
    
    // Lock CPQ quotes for given quote ID's
    // Returns a string indicating success or failure.
    webservice static String lockQuote(string quoteId) {
        try {
            if (Test.isRunningTest() && RevisionSBQController_Test.throwExceptionforcpqUtilities) {
            // Simulate an exception during test execution
            throw new DmlException('Simulated exception for test coverage');
            }
            
            //Query the target Quote object
            SBQQ__Quote__c[] quote = [SELECT q.Id,q.Siebel_Sync_Status__c,Siebel_Sync_Result__c FROM SBQQ__Quote__c q WHERE q.Id = :quoteId LIMIT 1];
            quote[0].Siebel_Sync_Status__c='In Progress';
            quote[0].Siebel_Sub_Status__c='Sent to Siebel';
            quote[0].Siebel_Sync_Result__c ='';
                        
            Update quote;
            // Lock the Quote
            Approval.LockResult[] lrList = Approval.lock(quote, false);
    
            // Iterate through each returned result
            for(Approval.LockResult lr : lrList) {
                if (lr.isSuccess()) {
                    // Operation was successful, so get the ID of the record that was processed
                    System.debug('Successfully locked CPQ Quote with ID: ' + lr.getId());
                }
                else {
                    // Operation failed, so get all errors                
                    for(Database.Error err : lr.getErrors()) {
                        System.debug('The following error has occurred.');                    
                        System.debug(err.getStatusCode() + ': ' + err.getMessage());
                        System.debug('CPQ Quote fields that affected this error: ' + err.getFields());
                    }
                }
            }
            
			return Approval.isLocked(quote[0].id)? 'Quote has been submitted to Siebel successfully, no changes can be made' : 'Quote not locked successfully.';
           /* if (Approval.isLocked(quote[0].id)) { 
            return 'Quote has been submitted to Siebel successfully, no changes can be made'; }
            else {
            return 'Quote not locked successfully.'; }*/
         } catch(DmlException e) {
            /* Boolean result=e.getMessage().contains('FIELD_FILTER_VALIDATION_EXCEPTION');
             if(result) { return ('Quote not locked successfully. Error: Quote validation rule encountered'); } // FIELD_FILTER_VALIDATION_EXCEPTION
             else { return ('Error: ' + e.getMessage()); */
			 return e.getMessage().contains('FIELD_FILTER_VALIDATION_EXCEPTION')? 'Quote not locked successfully. Error: Quote validation rule encountered' : 'Error: ' + e?.getMessage();
         }
     }
     
    // Unlock CPQ quotes for given quote ID's
    // Returns a string indicating success or failure.
    webservice static String unlockQuote(string quoteId) {
        try {
            
            if (Test.isRunningTest() && RevisionSBQController_Test.throwExceptionforcpqUtilities) {
            // Simulate an exception during test execution
            throw new DmlException('Simulated exception for test coverage');
            }

            //Query the target Quote object
            SBQQ__Quote__c[] quote = [SELECT q.Id,q.Siebel_Sync_Status__c,Siebel_Sync_Result__c FROM SBQQ__Quote__c q WHERE q.Id = :quoteId LIMIT 1];
            //quote[0].Siebel_Sync_Status__c='In Progress';
            //quote[0].Siebel_Sub_Status__c='Sent to Siebel';
            //quote[0].Siebel_Sync_Result__c ='';
            //Update quote;
            // Unlock the Quote
            Approval.UnlockResult[] lrList = Approval.unlock(quote, false);
    
            // Iterate through each returned result
            for(Approval.UnlockResult lr : lrList) {
                if (lr.isSuccess()) {
                    // Operation was successful, so get the ID of the record that was processed
                    System.debug('Successfully unlocked CPQ Quote with ID: ' + lr.getId());
                }
                else {
                    // Operation failed, so get all errors                
                    for(Database.Error err : lr.getErrors()) {
                        //System.debug('The following error has occurred.');                    
                        //System.debug(err.getStatusCode() + ': ' + err.getMessage());
                        //System.debug('CPQ Quote fields that affected this error: ' + err.getFields());
                        System.debug('Error: ' + err.getStatusCode() + ' - ' + err.getMessage() + 
                                     ' | Affected Fields: ' + err.getFields());
                    }
                }
            }
            
            return !Approval.isLocked(quote[0].id)? 'Quote unlocked successfully.' : 'Quote not unlocked. Please try again';
           /* if (!Approval.isLocked(quote[0].id)) {
            return 'Quote unlocked successfully.'; }
            else {
            return 'Quote not unlocked. Please try again'; }*/
         } catch(DmlException e) {
             /*Boolean result=e.getMessage().contains('FIELD_FILTER_VALIDATION_EXCEPTION');
             if(result) { return ('Quote not locked successfully. Error: Quote validation rule encountered'); } // FIELD_FILTER_VALIDATION_EXCEPTION 
             else { return ('Error: ' + e.getMessage()); }*/
             return e.getMessage().contains('FIELD_FILTER_VALIDATION_EXCEPTION')? 'Quote not locked successfully. Error: Quote validation rule encountered' : 'Error: ' + e.getMessage();
         }
     }
    
    // Test lock on CPQ quotes for given quote ID's
    // Returns a boolean indicating locked (true) or unlocked (false).
    webservice static Boolean islockedQuote(string quoteId) {               
        /*if (Approval.isLocked(quoteId)) {
        return true; }
        else {
        return false; }*/
        return (Approval.isLocked(quoteId))? true : false ;
     }
    /* ETG Admin - UT: 8867 - this code has been commented out because of apex best practise*/
    
    /*  public static void invalidMethod1(){
      
       Integer j = 0;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
         j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
         j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
         j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
         j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
         j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
         j++;
  } */
     
}