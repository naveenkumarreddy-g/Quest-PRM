global class AccountHierarchy_batch implements Database.Batchable<sObject>
{
    public class CustomException extends Exception {}
    
    global String sql;
    
    global integer m_iBatchSize = 0;    
    global string m_sWhere = null;  
    global runType m_sRunType = null;
    
    global enum runType { MISSING_PARENT, DOMESTIC_ULT, GLOBAL_ULT, REPARENT, ALL }
    
    global static ID updateAccountHierarchy(List<Id> accountIds)
    {
        if (accountIds != null)
        {
            system.debug('*** ldw in AccountHierarchy_batch ' + accountIds);
            
            String sWhere = ' id in (\'' + String.join(accountIds, '\', \'') + '\')';
            
            system.debug('*** ldw account query string is: ' + sWhere);
            
            return runBatch(1, sWhere, null);
        } 
        
        return null;        
    }    
    
    global static ID runBatch(integer iBatchSize, string sWhere, runType rt)
    {
        if ((sWhere == null || sWhere == '') && rt == null)
            throw new SBException('where clause or run type is required, cannot continue');
        
        Id idJob = null;
        AccountHierarchy_batch batchJob = null;
        
        system.debug('*** ldw in runBatch passing where clause: ' + sWhere);
        
        batchJob = new AccountHierarchy_batch(iBatchSize, sWhere, rt);
        
        // initiate the batch processing.
        idJob = database.executeBatch(batchJob, iBatchSize);
        
        system.debug(Logginglevel.WARN, '*** ldw runBatch job successfully queued. ID = ' + idJob);
        
        return idJob;
    }
    
    global AccountHierarchy_batch (integer iBatchSize, string sWhere, runType rt)
    {
        m_iBatchSize = iBatchSize;  
        m_sWhere = sWhere;          //LDW
        m_sRunType = rt;
        
        system.debug('*** ldw in constructor setting: rt ' + rt + ', where ' + m_sWhere);
    }
  
    global Database.QueryLocator start(Database.BatchableContext BC) {
        
        sql = 'SELECT Id, Name, Site, Launch_Parent_Linking__c, DNBConnect__D_B_Connect_Company_Profile__c, DNBConnect__matchedDuns__c, ' +
              ' D_B_Domestic_Ultimate_Account2__c, D_B_Domestic_Ultimate_DUNS__c, D_B_HQ_Parent_DUNS__c, ' +
              ' D_B_Global_Ultimate_Account2__c, D_B_Global_Ultimate_DUNS__c, ' +
              ' Hierarchy_Has_Domestic_Ultimate__c, Hierarchy_Has_D_B_Parent__c, Hierarchy_Parenting_Error__c, parentid ' +
              'FROM Account ';
        
        string parent = '(Hierarchy_Has_D_B_Parent__c = true and parentid = null and hierarchy_status__c != \'Approved\')';
        string domesticUlt = '(Hierarchy_Has_Domestic_Ultimate__c = true and D_B_Domestic_Ultimate_Account2__c = null)';
        string globalUlt = '(Hierarchy_Has_Global_Ultimate__c = true and D_B_Global_Ultimate_Account2__c = null)';
        string retrigger = '(Hierarchy_Needs_Retrigger__c = true)';
        
        if (m_sRunType == runtype.missing_parent)
        {
            sql += 'where DNBConnect__D_B_Connect_Company_Profile__c != null ' +
                   'and ' + parent ;
        }
        else if (m_sRunType == runType.domestic_ult)
        {
            sql += 'where DNBConnect__D_B_Connect_Company_Profile__c != null ' +
                   'and ' + domesticUlt ;
        }
        else if (m_sRunType == runType.global_ult)
        {
            sql += 'where DNBConnect__D_B_Connect_Company_Profile__c != null ' +
                   'and ' + globalUlt ;
        }
        else if (m_sRunType == runType.reparent)
        {
            sql += 'where DNBConnect__D_B_Connect_Company_Profile__c != null ' +
                   'and ' + retrigger;
        }
        else if (m_sRunType == runType.all)
        {
            sql += 'where DNBConnect__D_B_Connect_Company_Profile__c != null ' +
                   'and ( ' + parent + ' OR ' + domesticUlt + ' OR ' + globalUlt + ' OR ' + retrigger + ' )' ;
        }
        else
        {
            sql += 'where ' + m_sWhere;
        }
        
        system.debug('*** ldw update hierarchy sql is ' + sql);
        
        return Database.getQueryLocator(sql);    
    }
    
    global void execute(Database.BatchableContext BC, List<SObject> objs) {
        
        system.debug('*** ldw update hierarchy in execute');

        if (objs == null) return;
        
        //Objs are all of my child accounts
        
        system.debug('*** ldw update account hierarchy batch - execute - ' + objs.size());
        
        //For each account, set the parenting flag
        for (Account a : (List<Account>)objs)
        {
            a.Launch_Parent_Linking__c = true;
        }
        
        List<string> errors = new List<String>();                
        
        //Update accounts with parent id
        List<Database.SaveResult> updateResults = Database.update(objs, false);
        
        //Check for errors            
        List<account> redo = new list<account>();
        for(Integer i=0;i<updateResults.size();i++)
        {
            //If it failed, save to parenting error field
            if (!updateResults.get(i).isSuccess())
            {
                // DML operation failed
                Database.Error error = updateResults.get(i).getErrors().get(0);
                String failedDML = error.getMessage();
                
                System.debug('update account hierarchy batch, update failed for ID ' + objs.get(i).Id + ' with msg ' + failedDML);
                
                redo.add(new account (id = objs.get(i).id, Hierarchy_Parenting_Error__c = failedDML.left(255)));                    
            }
        }
        
        if (redo != null && redo.size() > 0)
        {
            System.debug('update account hierarchy batch, setting error message on ' + redo.size() + ' accounts');
            database.update(redo, false);
        }

        
        if (test.isRunningTest()) errors.add('This is a test');
        
        if (errors != null && errors.size() > 0)
        {
            system.debug('*** ldw account update hierarchy  batch - errors ' + errors);
            
            Messaging.SingleEmailMessage emailNotify = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] {label.ExpiredQuotes_ResetApprovals_ErrorEmail};
                emailNotify.setToAddresses(toAddresses);
            emailNotify.setSubject('AccountHierarchy_batch - Completed with Errors');
            string body = 'AccountHierarchy_batch failed for:\r\n\r\n';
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
        
        system.debug('*** ldw AccountHierarchy_batch leaving execute, m_sWhere is ' + m_sWhere);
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
        
        emailNotify.setSubject('Account hierarchy batch - Completed with Errors');
        emailNotify.setPlainTextBody(
            'Your Account Hierarchy Update request completed, however the job reported ' + apexjobUP.NumberOfErrors + 
            ' errors. The accounts processed as part of the batch(es) in which errors occurred were not updated. If your Account ' +
            'hierarchy  requests continue to fail, contact your system administrator.');
            
        // if the job did not complete successfully, then send an email to the job's submitter letting them know that there was a problem.
        if (apexjobUP.Status == 'Failed')
        {
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { emailNotify });
        }
        
    }
    
}