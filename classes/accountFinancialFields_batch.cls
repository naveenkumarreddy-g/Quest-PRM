global class accountFinancialFields_batch implements Database.Batchable<sObject>
{
    public class CustomException extends Exception {}
    
    global String sql;
    
    global integer m_iBatchSize = 0;    
    global string m_sWhere = null;  
    
    global static ID updateAccountFinancialFields(List<Id> accountIds)
    {
        if (accountIds != null)
        {
            system.debug('*** ldw in updateAccountFinancialFields ' + accountIds);
            
            String sWhere = '';
            for(Id i:accountIds) {
                if (sWhere != '') sWhere += ',';
                sWhere += '\'' + i + '\'';
            }
            
            system.debug('*** ldw account query string is: ' + sWhere);
            
            return runBatch(1, sWhere);
        } 
        
        return null;        
    }    
    
    global static ID runBatch(integer iBatchSize, string sWhere)
    {
        Id idJob = null;
        accountFinancialFields_batch batchJob = null;
        
        system.debug('*** ldw in runBatch passing where clause: ' + sWhere);
        
        batchJob = new accountFinancialFields_batch(iBatchSize, sWhere);
        
        // initiate the batch processing.
        idJob = database.executeBatch(batchJob, iBatchSize);
        
        system.debug(Logginglevel.WARN, '*** ldw runBatch job successfully queued. ID = ' + idJob);
        
        return idJob;
    }
    
    global accountFinancialFields_batch (integer iBatchSize, string sWhere)
    {
        m_iBatchSize = iBatchSize;  
        m_sWhere = sWhere;          //LDW
        system.debug('*** ldw in constructor setting where ' + m_sWhere);
    }
  
    global Database.QueryLocator start(Database.BatchableContext BC) {
        
        sql = 'select id, name, credit_profile__c, po_required__c from account where id in (' + m_sWhere + ') ';
        
        system.debug('*** ldw update financial fields sql is ' + sql);
        
        return Database.getQueryLocator(sql);    
    }
    
    global void execute(Database.BatchableContext BC, List<SObject> objs) {
        
        if (objs == null) return;
        
        //Objs are all of my child accounts
        
        system.debug('*** ldw update account financial fields batch - execute - ' + objs.size());
        
        map<Id, Account> toUpd = new map<Id, Account>();
        
        //For each account, copy the financial fields down to the children - Batch is 1 so list only has 1 account.
        map<id, Account> acctMap = new map<id, account>();
        for (Account a : (List<Account>)objs)
        {
            acctMap.put(a.id, a);
        }
        
        system.debug('*** ldw copyFinancialFields, account is = ' + acctMap);
        
        Boolean allDone;

        //First time through we're looking just for the account passed in
        Set<ID> AllParents = new Set<ID>();
        set<id> searchSet = new set<id>();
        searchSet.addall(acctMap.keyset());
        
        //Get a list of accounts with IDs or Parent IDs in the AllParents Set
        //This will produce 1 SOQL for each level in the Hierachy 
        //Max is then 99 levels deep which I believe no one will  have
        //You could add a check though
        
        system.debug('*** ldw copyFinancialFields looking for accounts where parent id in ' + searchSet);
        system.debug('*** ldw copyFinancialFields searchSet size is ' + searchSet.size());
        
        for(Account a : [Select ID, name, ParentID From Account Where ParentID IN :searchSet order by name])
        {
            system.debug('*** ldw copyFinancialFields working on account ' + a.name + ' ' + a.id + ' ' + a.parentid);
            
            if(!toUpd.containskey(a.ID))
            {
                system.debug('*** ldw copyFinancialFields updating ' + a.name + ' ' + a.id);
                
                Account acct = acctMap.get(a.parentid);
                
                system.debug('*** ldw parent account "acct" is ' + acct);
                
                a.credit_Profile__c = acct.credit_profile__c;
                a.po_required__c = acct.po_required__c;
                toUpd.put(a.id, a);
            }
            else
            {
                system.debug('*** ldw copyFinancialFields set already contains ' + a.id);
            }
        }
        
        //Set a new "where"
        m_sWhere = '';
        for(Id i : toUpd.keyset()) {
            if (m_sWhere != '') m_sWhere += ',';
            m_sWhere += '\'' + i + '\'';
        }
        
        system.debug('*** ldw copyFinancialFields where is ' + m_sWhere);

        List<string> errors = new List<String>();                
        
        if (toUpd != null && toUpd.size() > 0)
        {
            AccountTAHelper.financialFieldsBatchJobRunning = true;
            
            system.debug('*** ldw copyFinancialFields calling update');
            Database.SaveResult [] updateResult = Database.update(toUpd.values(), false);
            
            for (integer i=0; i< updateResult.size(); i++)
            {
                if (!updateResult[i].isSuccess())
                {
                    for (Database.Error e : updateResult[i].getErrors())
                    { 
                        errors.add(toUpd.values()[i].name + ' (' + toUpd.values()[i].id + '): ' + e.getMessage());
                    }
                }
            }
            
            AccountTAHelper.financialFieldsBatchJobRunning = false;
            
        }
        
        if (test.isRunningTest()) errors.add('This is a test');
        
        if (errors != null && errors.size() > 0)
        {
            system.debug('*** ldw account update financial fields batch - errors ' + errors);
            
            Messaging.SingleEmailMessage emailNotify = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] {label.ExpiredQuotes_ResetApprovals_ErrorEmail};
                emailNotify.setToAddresses(toAddresses);
            emailNotify.setSubject('accountFinancialFields_batch - Completed with Errors');
            string body = 'accountFinancialFields_batch failed for:\r\n\r\n';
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
        
        system.debug('*** ldw copyFinancialFields leaving execute, m_sWhere is ' + m_sWhere);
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
        
        emailNotify.setSubject('Account Financial Fields - Completed with Errors');
        emailNotify.setPlainTextBody(
            'Your Account Financial Fields Calculation request completed, however the job reported ' + apexjobUP.NumberOfErrors + 
            ' errors. The accounts processed as part of the batch(es) in which errors occurred were not updated. If your Account ' +
            'Financial Fields requests continue to fail, contact your system administrator.');
            
        // if the job did not complete successfully, then send an email to the job's submitter letting them know that there was a problem.
        if (apexjobUP.Status == 'Failed')
        {
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { emailNotify });
        }
        
        system.debug('*** ldw in finish, where is ' + m_swhere);
        
        if (m_swhere != null && m_swhere.length() > 0)
        {
            m_sWhere = m_sWhere.remove('\'');
            List<string> ids = new List<string>();
            if (m_sWhere.contains(',')) ids = m_sWhere.split(',');
            else ids.add(m_sWhere);

            system.debug('*** ldw ids is ' + ids);
            
            string newWhere = '';
            
            for (Account a : [select id, name, credit_profile__c, po_required__c from account where parentid in :ids])
            {
                system.debug('*** ldw found child ' + a.name);

                if (newWhere != '') newWhere += ',';
                newWhere += '\'' + a.id + '\'';
            }
            
            system.debug('*** ldw in finish newWhere is ' + newWhere);
            
            if (newWhere != null && newWhere.length() > 0)
                accountFinancialFields_batch.runBatch(1, newWhere);
                
        }
        
    }
    
}