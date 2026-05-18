/***
 * @author(s): Rick Baker, Treeh ouse Interactive.
 * Description:
 *
 * This is a virtual base class that handles sending off a single message notification. This class is designed so that we
 * can avoid using an message template.  An message template will be one less component we have to include in the managed
 * package.
 *
 * Allow sending Emails only up to the maximum number specified in the, "Logging Emails per Execution Context" setting.
 */
public abstract with sharing class RVEmail {
    private static Integer SentEmailCount = 0;
    private static Integer MaxNumberOfEmailsAllowed = 15;
    private static Integer MaxEmailsPerExecContect = RVCustomSettingUtil.getDebugEmailsPerExecutionContext();
    
    public abstract String getSubject();            // Ask subclass to provide the message subject
    public abstract List<String> getRecipients();   // Ask subclass to provide one or more message recipients
    
    // If the Email is sent successfully then return TRUE. Otherwise, return FALSE.
    public Boolean send(String senderDisplayName, String messageBody) {
        SentEmailCount = (SentEmailCount + 1);
        Boolean result = true;
        
        if (SentEmailCount <= MaxEmailsPerExecContect && SentEmailCount <= MaxNumberOfEmailsAllowed) {
            
            try {
                // First, reserve email capacity for the current Apex transaction to ensure the Email is sent to only
                // one Email recipient.
                Messaging.reserveSingleEmailCapacity(1);
    
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
    
                // Ensure that we have at least one recipient
                List<String> recipients = getRecipients();
                if (recipients == null) {
                    recipients = new List<String>{
                        RVDefines.DEFAULT_LoggingEmailRecipient
                    };
                } else if (recipients.isEmpty()) {
                    recipients.add(RVDefines.DEFAULT_LoggingEmailRecipient);
                }
    
                mail.setSubject(senderDisplayName);
                mail.setToAddresses(recipients);
                mail.setBccSender(false);
                mail.setUseSignature(false);
                mail.setTreatBodiesAsTemplate(true);
                mail.setSenderDisplayName(getSubject());
                mail.setPlainTextBody(messageBody);
    
                List<Messaging.SingleEmailMessage> messages = new
                    List<Messaging.SingleEmailMessage>{
                    mail
                };
    
                Messaging.reserveMassEmailCapacity(1);

                // If the org overruns its maximum Email allowance we should get this exception
                List<Messaging.SendEmailResult> sendResults = Messaging.sendEmail(messages);
            } catch (System.NoAccessException ex) {
                result = false;
            }
        }
        
        return result;
    }
}