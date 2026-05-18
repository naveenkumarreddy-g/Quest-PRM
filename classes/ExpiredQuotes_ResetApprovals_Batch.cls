//ITQTC-4937 LDW 9/17/19 Approved quotes have a different record type which hides the preview/submit approvals buttons.  when resetting these
//  "expired" quotes we also need to reset the record type back to Quote so they can re-approve.

global class ExpiredQuotes_ResetApprovals_Batch implements Database.Batchable<sObject>
{
    global String sql;
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        
        //ITQTC-4957 LDW 9/30 - 7 day grace plus prevent approval flag excludes stage 5.  Prevent Approvals field checks for < today and the list of status values
        //which is really just applicable to the button, and anything above status 2 is irrelevant there since the buttons aren't even on the screen.  But it's a way
        //to list all status values that also apply here.  So check that plus the reset logic needs to ahve the 7 day grace period.  So date check twice but different.
        
        //ITQTC-4905 LDW 10/8 Bypass Approvals cannot change ApprovalStatus, use separate flag.  Make sure the bypass approval fields get reset too.
        
        sql = 'select id, name, SBQQ__Status__c, ApprovalStatus__c, recordtypeid, bypass_approval__c, bypass_approval_date__c, bypass_approval_user__c, ' +
              '   submittedDate__c, submittedUser__c, Quote_Approval_Date__c, ' +
              '   (select id, name, sbaa__status__c, sbaa__CommentsLong__c from approvals__r) ' +
              'from sbqq__quote__c where Prevent_Approval__c = true and ApprovalStatus__c != null and effective_through_end_Date__c < LAST_N_DAYS:7 ';
        
        return Database.getQueryLocator(sql);    
    }
    
    global void execute(Database.BatchableContext BC, List<SObject> objs) {

        if (objs == null) return;

        List<sbqq__quote__c> quoteUpdates = new List<sbqq__quote__c>();
        List<sbaa__Approval__c> approvalUpdates = new List<sbaa__Approval__c>();
        
        system.debug('*** ldw expired quotes batch - execute - ' + objs.size());
        
        for(sbqq__quote__c q : (List<sbqq__quote__c>)objs)
        {
        	system.debug('*** ldw expired quotes batch - working on quote ' + q.name);    
            
            q.ApprovalStatus__c = '';
            q.SBQQ__Status__c = 'Draft';
            q.SubmittedDate__c = null;
            q.SubmittedUser__c = null;
            q.Quote_Approval_Date__c = null;
            
            q.RecordTypeId = getQuoteRecordType();
            
            q.Bypass_Approval__c = false;
            q.Bypass_Approval_Date__c = null;
            q.Bypass_Approval_User__c = null;
            
            quoteUpdates.add(q);
            
            if (q.approvals__r != null)
            {
                system.debug('*** ldw expired quotes batch - approvals size ' + q.approvals__r.size());
                
                for (sbaa__approval__c a : q.approvals__r )
                {
                    a.sbaa__status__c = 'Rejected';
                    a.sbaa__CommentsLong__c = 'Quote Effective Through End Date has passed, approvals are automatically rejected';
                    approvalUpdates.add(a);
                }
            }
        }
        
        List<string> errors = new List<String>();
        if (quoteUpdates.size() > 0)
        {
            system.debug('*** ldw expired quotes batch - quoteUpdates size ' + quoteUpdates.size());
            
            //LDW 11/8/19 ITQTC-4935 expired quotes batch job needs to bypass certain logic - this causes the batch job to fail because it wants to set the quote
            //  to the oppty currency.  if we're expiring the quote we don't care, the batch job needs to finish without errors.  (changing this from a cpq quote 
            //  trigger handler flag to execution flow since it's used in multiple places)
            executionFlowUtility.ExpiredQuotes_BatchJob_isRunning = true;
        	
            Database.SaveResult [] updateResult = Database.update(quoteUpdates, false);
            
            for (integer i=0; i< updateResult.size(); i++)
            {
                if (!updateResult[i].isSuccess())
                {
                    for (Database.Error e : updateResult[i].getErrors())
                    { 
                        errors.add(quoteUpdates[i].name + ' (' + quoteUpdates[i].id + '): ' + e.getMessage());
                    }
                }
            }  
            
            executionFlowUtility.ExpiredQuotes_BatchJob_isRunning = false;
        }   
        if (approvalUpdates.size() > 0)
        {
            system.debug('*** ldw expired quotes batch - approvalUpdates size ' + approvalUpdates.size());

            Database.SaveResult [] updateResult = Database.update(approvalUpdates, false);
            
            for (integer i=0; i< updateResult.size(); i++)
            {
                if (!updateResult[i].isSuccess())
                {
                    for (Database.Error e : updateResult[i].getErrors())
                    { 
                        errors.add(approvalUpdates[i].name + ' (' + approvalUpdates[i].id + '): ' + e.getMessage());
                    }
                }
            }    
        }
        
        if (test.isRunningTest()) errors.add('This is a test');
        
        if (errors != null && errors.size() > 0)
        {
            system.debug('*** ldw expired quotes batch - errors ' + errors);
            
            Messaging.SingleEmailMessage emailNotify = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] {label.ExpiredQuotes_ResetApprovals_ErrorEmail};
                emailNotify.setToAddresses(toAddresses);
            emailNotify.setSubject('ExpiredQuotes_ResetApprovals_ErrorEmail - Completed with Errors');
            string body = 'ExpiredQuotes_ResetApprovals_ErrorEmail failed for:\r\n\r\n';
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
    
    private id getQuoteRecordType() 
    {
        Schema.DescribeSObjectResult d = Schema.SObjectType.SBQQ__Quote__c;
        Map<String,Schema.RecordTypeInfo> rtMapByName = d.getRecordTypeInfosByName();
        return rtMapByName.get('Quote').getRecordTypeId();
    }     
}