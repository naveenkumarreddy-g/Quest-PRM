global class LeadUpdateEmailHandler implements Messaging.InboundEmailHandler {
    
    global Messaging.InboundEmailresult handleInboundEmail(Messaging.InboundEmail email, 
                                                           Messaging.InboundEnvelope envelope) 
    {
        Messaging.InboundEmailresult result = new Messaging.InboundEmailResult();

        DateTime dtStamp = DateTime.now();
        String subject = email.subject;
        string body = dtStamp.format('[MM/dd/yyyy HH:mm] ') + email.plainTextBody;
        body = body.left(255);
        
        system.debug('LeadUpdateEmailHandler: subject = ' + subject);
        system.debug('LeadUpdateEmailHandler: body = ' + body);
        
        Pattern idPattern = Pattern.compile('00Q[A-Za-z0-9]{12}');
        Matcher matcher = idPattern.matcher(subject);
        if (!matcher.find()) 
        {
            result.message = 'No Lead ID found in the Subject!';
        }
		else
        {
            Lead l = null;
            
            try {
                l = [select id, MDM_Service_Status__c from lead where id = :subject];
                l.MDM_Service_Status__c = body;
            
                update l;
            
	            result.message = 'You have successfully updated this lead MDM Service Status to ' + l.MDM_Service_Status__c;
            } catch(Exception ex)
            {
                //Catch the error, write it out to the ErrorLog__c object.  
                ErrorLog__c err = new ErrorLog__c();
                err.Description__c = 'Error processing lead ' + subject + '\r\n\r\n' + ex.getMessage() + '\r\n\r\n' + ex.getStackTraceString();
                err.Source__c = 'LeadUpdateEmailHandler';
                err.Severity__c = 'High';
                err.Source_Record_Id__c = subject;
                err.SCP_Additional_Info__c = 'Email Body: ' + body;
                insert err;     
                
                result.message = 'Unexpected error processing lead ' + subject + ', check the error log object.';
            }
        }
        
        system.debug('LeadUpdateEmailHandler: result = ' + result.message);
        return result;	        
    }
}