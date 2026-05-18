global class ExpiredQuotes_Renewals_Batch implements Database.Batchable<sObject>
{
    global String sql;
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        
        //LDW 8/5/21 don't want to reprocess cancelled quotes
        sql = 'select id, name, sbqq__opportunity2__c, sbqq__opportunity2__r.name, sbqq__primary__c ' +
              'from sbqq__quote__c ' +
              'where SBQQ__Type__c = \'Renewal\' and effective_through_end_Date__c < LAST_N_DAYS:180 ' +
              'and sbqq__opportunity2__r.isclosed = false ' +
              'and sbqq__status__c != \'7 - Cancelled\'';	// as of now, this is still a valid quote status
        
        return Database.getQueryLocator(sql);    
    }
    
    global void execute(Database.BatchableContext BC, List<SObject> objs) {

        if (objs == null) return;

        List<opportunity> toUpdOppty = new List<opportunity>();
        List<Sbqq__quote__c> toUpdQuote = new list<sbqq__quote__c>();
        
        system.debug('*** ldw renewal quotes batch - execute - ' + objs.size());
        
        for(sbqq__quote__c q : (List<sbqq__quote__c>)objs)
        {
          system.debug('*** ldw renewal quotes batch - working on quote ' + q.name);    
            
            //LDW 9/23/20 q2c2 warranty - if the quote is 90 days past expiration, only cancel the quote.  
            //    if the quote is the primary, then cancel the oppty which fires the oppty trigger handler to close out all quotes. 
            //LDW 8/5/2021 if quote has no oppty - which is unusual - just cancel the quote.
            if (q.sbqq__primary__c && q.sbqq__opportunity2__c != null)
            {
                toUpdOppty.add(new opportunity(id = q.sbqq__opportunity2__c, Lost_Reason__c = 'Other', StageName = 'Closed Lost', Win_Lost_Comment__c = 'System Automated Loss - Expired Renewal Quotes batch process.' ));
            }
            else
            {
                toUpdQuote.add(new sbqq__quote__c(id = q.id, Lost_Revenue_Reason__c = 'System Automated Loss', sbqq__status__c = '7 - Cancelled' ));
            }
            
        }
        
        List<string> errors = new List<String>();
        if (toUpdOppty.size() > 0)
        {
            system.debug('*** ldw expired renewal batch - toUpdOppty size ' + toUpdOppty.size());
            
            executionFlowUtility.ExpiredQuotes_BatchJob_isRunning = true;
          
            Database.SaveResult [] updateResult = Database.update(toUpdOppty, false);
            
            for (integer i=0; i< updateResult.size(); i++)
            {
                if (!updateResult[i].isSuccess())
                {
                    for (Database.Error e : updateResult[i].getErrors())
                    { 
                        system.debug('*** ldw expired renewal batch error ' + e.getMessage());
                        errors.add(toUpdOppty[i].name + ' (' + toUpdOppty[i].id + '): ' + e.getMessage());
                    }
                }
            }  
            
            executionFlowUtility.ExpiredQuotes_BatchJob_isRunning = false;
        }   
        
        if (toUpdQuote.size() > 0)
        {
            system.debug('*** ldw expired renewal batch - toUpdQuote size ' + toUpdQuote.size());
            
            executionFlowUtility.ExpiredQuotes_BatchJob_isRunning = true;
          
            Database.SaveResult [] updateResult = Database.update(toUpdQuote, false);
            
            for (integer i=0; i< updateResult.size(); i++)
            {
                if (!updateResult[i].isSuccess())
                {
                    for (Database.Error e : updateResult[i].getErrors())
                    { 
                        system.debug('*** ldw expired renewal batch error ' + e.getMessage());
                        errors.add(toUpdQuote[i].name + ' (' + toUpdQuote[i].id + '): ' + e.getMessage());
                    }
                }
            }  
            
            executionFlowUtility.ExpiredQuotes_BatchJob_isRunning = false;
        } 
        
        if (test.isRunningTest()) errors.add('This is a test');
        
        if (errors != null && errors.size() > 0)
        {
            system.debug('*** ldw expired renewal batch - errors ' + errors);
            
            Messaging.SingleEmailMessage emailNotify = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] {label.ExpiredQuotes_ResetApprovals_ErrorEmail};
                emailNotify.setToAddresses(toAddresses);
            emailNotify.setSubject('ExpiredQuotes_Renewals_Batch - Completed with Errors');
            string body = 'ExpiredQuotes_Renewals_Batch failed for:\r\n\r\n';
            for (string s : errors)
            {
                body += s + '\r\n';
            }
            emailNotify.setPlainTextBody(body);     
            
            if(!Test.isRunningTest())
            {
                Messaging.sendEmail(new Messaging.SingleEmailMessage[] { emailNotify });        
            }
            
        }
    }
    
    global void finish(Database.BatchableContext BC) {
        
    }
}