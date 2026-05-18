/***
 * @author(s): Rick Baker, Treeh ouse Interactive.
 * Description:
 *
 * This class that handles sending off a debug log Email.
 */
public with sharing class RVEmailDebug extends RVEmail {
    private static Integer EmailNumber = 0;
    
    // Called by super class asking to provide the Email subject
    override public String getSubject() {
        return
            String.format(
                System.Label.RVMaskEmailSubjectForDebugLog, new String[] {
                    RVCache.SFDCOrganization.Name
                }
            );
    }
    
    // Called by super class asking to provide one or more Email recipients
    override public List<String> getRecipients() {
        // The getLoggingEmailRecipient() method returns the address for debug log reporting Emails
        return
            new List<String> {   // Only one recipient
                RVLog.LogEmailRecipient
            };
    }
    
    public static Boolean send(String senderDisplayName, String messageBody) {
        return
            new RVEmailDebug().send(
                String.format(System.Label.RVMaskDebugEmailSubject, new String[] {
                    String.valueOf(++EmailNumber), senderDisplayName
                }),
                messageBody);
    }
}