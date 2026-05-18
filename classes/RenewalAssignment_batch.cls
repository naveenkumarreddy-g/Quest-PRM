global class RenewalAssignment_batch implements Database.Batchable<sObject>
{
    
    public class CustomException extends Exception {}
    
    global String sql;
    global integer m_iBatchSize = 1;    
    global string m_stype = '';  
    
    global static ID reassignRenewalQuotes(integer batchSize)
    {
        return runBatch(batchSize, 'Quote');
    }
    
    global static ID reassignRenewalOppties(integer batchSize)
    {
        return runBatch(batchSize, 'Oppty');
    }    
    
    global static ID runBatch(integer iBatchSize, string objType)
    {
        system.debug('*** ldw in runBatch passing batch size ' + iBatchSize + ', objType ' + objType);
        
        RenewalAssignment_batch batchJob = new RenewalAssignment_batch(iBatchSize, objType);
        
        // initiate the batch processing.
        id idJob = database.executeBatch(batchJob, iBatchSize);
        
        system.debug(Logginglevel.WARN, '*** ldw runBatch job successfully queued. ID = ' + idJob);
        
        return idJob;
    }
    
    global RenewalAssignment_batch (integer iBatchSize, string objType)
    {
        m_iBatchSize = iBatchSize;  
        m_stype = objType;          //LDW
        system.debug('*** ldw in constructor setting where ' + m_sType);
    }
  
    global Database.QueryLocator start(Database.BatchableContext BC) {
        
        if (m_stype == 'Quote')
            sql = 'select id from sbqq__quote__c where run_assignment__c = true';
        else if (m_sType == 'Oppty')
            sql = 'select id from opportunity where run_assignment__c = true';
        else
            sql = '';
        
        system.debug('*** ldw renewal ' + m_sType + ' assignment sql is ' + sql);
        
        return Database.getQueryLocator(sql);    
    }
    
    global void execute(Database.BatchableContext BC, List<SObject> objs) {
        
        if (objs == null) return;
        
        executionFlowUtility.ExpiredQuotes_BatchJob_isRunning = true;
        
        List<string> errors = new List<String>();                
        
        List<id> opptyIdList = new List<id>();
        List<id> quoteIdList = new List<id>();
        List<sObject> toUpd = new List<sObject>();
        
        for (sObject so : objs)
        {
            if (m_sType == 'Quote')
            {
                quoteIdList.add(so.id);
                sbqq__quote__c q = new sbqq__quote__c(id = so.id, run_assignment__c = false);
                toUpd.add((sObject)q);
            }
            else if (m_sType == 'Oppty')
            {
                opptyIdList.add(so.id);
                opportunity o = new opportunity(id = so.id, run_assignment__c = false);
                toUpd.add((sObject)o);
            }
        }
        
        if (quoteIdList != null && quoteIdList.size() > 0)
        {
            QuoteLineTriggerHandler.doRenewalQuoteAssignments(quoteIdList, true);
        }
        
        if (opptyIdList != null && opptyIdList.size() > 0)
        {
            ProductSalesCreditTriggerHelper.doRenewalOpptyForecastGroups(opptyIdList);
        }
        
        if (toUpd != null && toUpd.size() > 0)
        {
            OpportunityTriggerHandler.skipTriggerProcessing = true;
            executionFlowUtility.doNotFireQuoteTrigger = true;
                
            system.debug('*** ldw renewalAssignment_batch calling update');
            Database.SaveResult [] updateResult = Database.update(toUpd, false);
            
            for (integer i=0; i< updateResult.size(); i++)
            {
                if (!updateResult[i].isSuccess())
                {
                    for (Database.Error e : updateResult[i].getErrors())
                    { 
                        errors.add(toUpd[i].id + ': ' + e.getMessage());
                    }
                }
            }

            OpportunityTriggerHandler.skipTriggerProcessing = false;
            executionFlowUtility.doNotFireTrigger = false;
        }

        if (test.isRunningTest()) errors.add('This is a test');
        
        if (errors != null && errors.size() > 0)
        {
            system.debug('*** ldw account update financial fields batch - errors ' + errors);
            
            Messaging.SingleEmailMessage emailNotify = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] {label.ExpiredQuotes_ResetApprovals_ErrorEmail};
                emailNotify.setToAddresses(toAddresses);
            emailNotify.setSubject('Renewal ' + m_sType + ' Assignment - Completed with Errors');
            string body = 'renewalAssignment_batch failed for:\r\n\r\n';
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
        
        system.debug('*** ldw execute leaving execute');
    }

    global void finish(Database.BatchableContext BC) {

        // Get the ID of the AsyncApexJob representing this batch job from Database.BatchableContext.
        // Query the AsyncApexJob object to retrieve the current job's information.
        ID idJob = BC.getJobId();
        AsyncApexJob apexjobUP =  [SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems, CreatedBy.Email
                                    FROM AsyncApexJob WHERE Id = :idJob];

        // Because of test coverage issues in this class, need to create the 'failure' email message and only
        // send if there is truly a failure.
        // I can't seem to find a way to fail the job from a test.
        Messaging.SingleEmailMessage emailNotify = new Messaging.SingleEmailMessage();
        String[] toAddresses = new String[] {label.ExpiredQuotes_ResetApprovals_ErrorEmail};
        emailNotify.setToAddresses(toAddresses);
        
        try {
            String[] ccAddresses = new String[] {label.AccountRollupErrorEmail};
            emailNotify.setCcAddresses(ccAddresses);
        } catch (Exception e) { }
        
        emailNotify.setSubject('Renewal ' + m_sType + ' Assignment - Completed with Errors');
        emailNotify.setPlainTextBody(
            'Your Renewal Assignment request completed, however the job reported ' + apexjobUP.NumberOfErrors + 
            ' errors. ');
            
        // if the job did not complete successfully, then send an email to the job's submitter letting them know that there was a problem.
        if (apexjobUP.Status == 'Failed')
        {
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { emailNotify });
        }
    }
}