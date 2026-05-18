global class SCP_SendEmailForConvertedCases_batch implements Database.Batchable<sObject>
{
    public class CustomException extends Exception {}
    
    global String sql;
    global integer batchSize = 0;    
    global string sqlWhere = null;  
    global boolean debugOnlyFlag = true;
    global id toTestContactId = null;
    global id fromOrgWideId = null;
    global id templateId = null;
    
    public static Id getFromEmailAddress(string name)
    {
        List<OrgWideEmailAddress> e = [select id, DisplayName from OrgWideEmailAddress where Address = :name limit 1];
        
        if (e == null || e.size() == 0)
            throw new applicationException('EmailToOpenCases - getFromEmailAddress - cannot find org wide email address with the name "' + name + '"');
        
        system.debug('*** ldw found email address ' + e);
        
        return e[0].id;
    }

    public static id getTemplateId(string templateName)
    {
        List<emailTemplate> e = [select id, lastmodifiedby.name, lastmodifieddate, name, developername, subject
                                 from emailtemplate
                                 where name =: templateName];
        
        if (e == null || e.size() == 0)
            throw new applicationException('EmailToOpenCases - getTemplateId - cannot find email template with the name "' + templateName + '"');
        
        system.debug('*** ldw found email template ' + e);
        
        return e[0].id;
    }
    
	//Send to a list of cases by id    
    global static ID sendFirstEmail_byId(List<Id> caseIds, id fromOrgWideId, id templateId, boolean debugOnly, id toTestContactId)
    {
        system.debug('*** ldw in sendFirstEmail_byId ' + caseIds + ' ' + fromOrgWideId + ' ' + templateId + ' ' + debugOnly + ' ' + toTestContactId);
        
        if (fromOrgWideId == null)
            throw new CustomException('Org Wide Email Id is required.');
        
        if (templateId == null)
            throw new CustomException('Template Id is required.');
        
        if (caseIds == null)
            throw new CustomException('List of Case Ids is required.');
        
        //Continue
        String sWhere = ' id in (\'' + String.join(caseIds, '\', \'') + '\')';
        
        system.debug('*** ldw case query string is: ' + sWhere);
        
        return runBatch(1, sWhere, fromOrgWideId, templateId, debugOnly, toTestContactId);
    }    
    
	//Send to a list of cases by where clause
    global static ID sendFirstEmail_byWhere(string sWhere, id fromOrgWideId, id templateId, boolean debugOnly, id toTestContactId)
    {
        system.debug('*** ldw in sendFirstEmail_byWhere ' + sWhere + ' ' + fromOrgWideId + ' ' + templateId + ' ' + debugOnly + ' ' + toTestContactId);
            
        if (fromOrgWideId == null)
            throw new CustomException('Org Wide Email Id is required.');
        
        if (templateId == null)
            throw new CustomException('Template Id is required.');
        
        if (sWhere == null)
            throw new CustomException('Where clause is required.');

        //Continue
        return runBatch(1, sWhere, fromOrgWideId, templateId, debugOnly, toTestContactId);
    }    
    
	//Send to a list of cases by default criteria
    global static ID sendFirstEmail(id fromOrgWideId, id templateId, boolean debugOnly, id toTestContactId)
    {
        system.debug('*** ldw in sendFirstEmail ' + fromOrgWideId + ' ' + templateId + ' ' + debugOnly + ' ' + toTestContactId);
            
        if (fromOrgWideId == null)
            throw new CustomException('Org Wide Email Id is required.');
        
        if (templateId == null)
            throw new CustomException('Template Id is required.');
        
        //Continue
        return runBatch(1, null, fromOrgWideId, templateId, debugOnly, toTestContactId);
    }    
    
    global static ID runBatch(integer iBatchSize, string sWhere, id fromOrgWideId, id templateId, boolean debugOnly, id toTestContactId)
    {
        Id idJob = null;
        SCP_SendEmailForConvertedCases_batch batchJob = null;
        
        system.debug('*** ldw SCP_SendEmailForConvertedCases_batch in runBatch passing where clause: ' + sWhere);
        system.debug('*** ldw in runBatch : ' + fromOrgWideId + ' ' + templateId + ' ' + debugOnly + ' ' + toTestContactId);
        
        batchJob = new SCP_SendEmailForConvertedCases_batch(iBatchSize, sWhere, fromOrgWideId, templateId, debugOnly, toTestContactId);
        
        // initiate the batch processing.
        idJob = database.executeBatch(batchJob, iBatchSize);
        
        system.debug(Logginglevel.WARN, '*** ldw runBatch job successfully queued. ID = ' + idJob);
        
        return idJob;
    }
    
    global SCP_SendEmailForConvertedCases_batch (integer batchSize, string sqlWhere, id fromOrgWideId, id templateId, boolean debugOnly, id toTestContactId)
    {
        this.batchSize = batchSize;  
        this.sqlWhere = sqlWhere;          //LDW
        this.debugOnlyFlag = debugOnly;
        this.toTestContactId = toTestContactId;
        this.fromOrgWideId = fromOrgWideId;
        this.templateId = templateId;
    }
  
    global Database.QueryLocator start(Database.BatchableContext BC) 
    {
		system.debug('*** ldw SCP_SendEmailForConvertedCases_batch start');
        
        sql = 'select id, status, Legacy_Case_Number__c, recordtype.name, SuppliedEmail, contactid, contact.email from case ';

		if (this.sqlWhere != null && this.sqlWhere != '')        
            sql += 'where ' + this.sqlWhere;
        else
            sql += 'where recordtype.name = \'Technical Support\' and status != \'Closed\' and legacy_case_number__c != null';
        
        system.debug('*** ldw sql is ' + sql);
        
        return Database.getQueryLocator(sql);    
    }
    
    global void execute(Database.BatchableContext BC, List<SObject> objs) 
    {
        system.debug('*** ldw SCP_SendEmailForConvertedCases_batch in execute');

        if (objs == null) return;
        
        //Objs are all of my child accounts
        
        system.debug('*** ldw objs size: ' + objs.size());
        
        List<string> errors = new List<String>();                
        
        //For each account, send the email
        for (Case c : (List<Case>)objs)
        {
            if (c.contactid == null || string.isBlank(c.contact.email))
            {
                errors.add('Case ' + c.id + ' has no contact, or contact email is blank.');
                LogError(null, 'SCP_SendFirstEmail: ' + c.id, 'Contact is missing or has no email address for case ' + c.id);
            }
            else
            {
                SendEmail(c.contactid, c.contact.email, templateId, c.id, fromOrgWideId);
            }
        }
        
        if (test.isRunningTest()) errors.add('This is a test');
        
        if (errors != null && errors.size() > 0)
        {
            system.debug('*** ldw SCP_SendEmailForConvertedCases_batch - errors ' + errors);
            
            Messaging.SingleEmailMessage emailNotify = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] {label.ExpiredQuotes_ResetApprovals_ErrorEmail};
                emailNotify.setToAddresses(toAddresses);
            emailNotify.setSubject('SCP_SendEmailForConvertedCases_batch - Completed with Errors');
            string body = 'SCP_SendEmailForConvertedCases_batch failed for:\r\n\r\n';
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
        
        system.debug('*** ldw SCP_SendEmailForConvertedCases_batch leaving execute, sqlWhere is ' + sqlWhere);
    }

    global Messaging.SingleEmailMessage SendEmail(Id contactId, string contactEmail, Id templateId, Id caseId, Id fromId)
    {
        Try 
        {
            Messaging.reserveSingleEmailCapacity(1);
            Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
            
            //Can test email deliverability / format by sending to a known contact
            if (this.toTestContactId != null)
                message.setTargetObjectId(this.toTestContactId);
            else
                message.setTargetObjectId(contactId);			//Different than e2cp auto replies, in this case we want the email going to the contact
            
            message.setTreatTargetObjectAsRecipient(true);	//DO!! send to the target
            message.setTemplateId(templateId);				//Email template
            message.setWhatId(caseId);						//The case ID for merge fields
            message.setOrgWideEmailAddressId(fromId);		//The "from"
            
            system.debug('*** ldw message is ' + message);

            system.debug('*** ldw SendEmail debug mode - contactId: ' + contactId + ' (' + contactEmail + '), treatTargetObjectAsRecipient = true');
            system.debug('*** ldw SendEmail debug mode - templateId: ' + templateId);
            system.debug('*** ldw SendEmail debug mode - caseId: ' + caseId);
            system.debug('*** ldw SendEmail debug mode - fromId: ' + fromId);
            
            if (!this.debugOnlyFlag)
            {
                system.debug('*** ldw SendEmail debug mode is FALSE, sending email');
                
                Messaging.sendEmail(new Messaging.SingleEmailMessage[] { message });     
            }
            
            return message;
            
        } catch (Exception ex)
        {
            system.debug('*** ldw SendEmail unexpected error: ' + ex.getMessage());
            system.debug('*** ldw SendEmail unexpected error (stack trace): ' + ex.getStackTraceString());
            
            //Catch the error, write it out to the ErrorLog__c object.  A new workflow will email developers
            LogError(ex, 'SCP_SendFirstEmail', 'Error procssing case ' + caseId);
        }
        
        return null;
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
        
        emailNotify.setSubject('SCP_SendEmailForConvertedCases_batch - Completed with Errors');
        emailNotify.setPlainTextBody(
            'Your SCP_SendEmailForConvertedCases_batch request completed, however the job reported ' + apexjobUP.NumberOfErrors + 
            ' errors.');
            
        // if the job did not complete successfully, then send an email to the job's submitter letting them know that there was a problem.
        if (apexjobUP.Status == 'Failed')
        {
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { emailNotify });
        }
        
    }
    
    public static void LogError(Exception ex, string source, string msg)
    {
        ErrorLog__c err = new ErrorLog__c();
        if (ex == null) 
            err.Description__c = msg;
        else
            err.Description__c = msg + '\r\n\r\n' + ex.getMessage() + '\r\n\r\n' + ex.getStackTraceString();
        err.Source__c = source;
        err.Severity__c = 'High';
        insert err;   
    }    
}