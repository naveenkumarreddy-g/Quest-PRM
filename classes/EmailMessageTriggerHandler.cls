/**
 *  @description Trigger handler class for EmailMessage object
 */
public with sharing class EmailMessageTriggerHandler {

	/**
	 *  @description before insert method for Trigger
	 * 
	 *  @params List<EmailMessage>: Trigger.New
	 */
	public static void handleBeforeInsert(List<EmailMessage> newEmailMessages) {
		SCP_EmailMessageHelper.reParentEmailMessage(newEmailMessages);
		SCP_EmailMessageHelper.determineEmailMessageCase(newEmailMessages);
	}

	public static void handleBeforeDelete(List<EmailMessage> oldEmailMessages) {
		SCP_EmailMessageHelper.preventEmailDeletion(oldEmailMessages);
	}
}