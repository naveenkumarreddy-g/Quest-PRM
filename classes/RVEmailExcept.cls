/***
 * @author(s): Rick Baker, Treeh ouse Interactive.
 * Description:
 *
 * This class that handles sending off an exception notification Email.
 */
public with sharing class RVEmailExcept extends RVEmail {
    // Called by super class asking to provide the Email subject
    override public String getSubject() {
        return System.Label.RVMaskEmailSubjectForExceptionNotification;
    }

    // Called by super class asking to provide one or more Email recipients
    override public String[] getRecipients() {
        // Send an Email both to the recipient for exception Emails and the recipient for debug log Emails.
        // If both addresses are the same then send to only one address. The Set will disallow duplicates.
        Set<String> recipients = new Set<String> ();
        if (RVCustomSettingUtil.getEmailRecipientForExceptionNotification() != null) {
            recipients.add(RVCustomSettingUtil.getEmailRecipientForExceptionNotification());
        }

        recipients.add(RVLog.LogEmailRecipient);

        return new List<String> (recipients);
    }

    public static Boolean send(String senderDisplayName, String messageBody) {
        return new RVEmailExcept().send(senderDisplayName, messageBody);
    }
}