/*
 * Name: InactivateQuoteBatch
 * Type: Apex Class
 * Test Class: InactivateQuoteBatchTest
 * Description:  Batch class to inactivate quote
 * Change History:
 *=========================================================================================================
 * Version     Author               Date  Modified             	Description
 * 1.0         Quest          	 	11/01/2018       		1. Initial Version created
 */
global class InactivateQuoteBatch implements Database.Batchable<sObject>, Database.Stateful {

	global static Boolean throwExceptionForTest = false;

    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query = Q2CUtility.getInactivateQuoteBatchQuery();

        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<SBQQ__Quote__c> quotes) {

        List<SBQQ__Quote__c> quotesToUpdate = Q2CUtility.processInactivateQuoteBatch(quotes);

        try {
			if (throwExceptionForTest){
				throw new DmlException('for test');
			}
            update quotesToUpdate;
        } catch (Exception e) {
                List<String> emails = new List<String>();
                String emailsLabel = Label.CPQQuoteErrorEmail;
                emails = emailsLabel == null ? new List<String>() : emailsLabel.split(',');

				if (emails.size() > 0) {
					Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();

					mail.setToAddresses(emails);
					mail.setSenderDisplayName('Batch Processing');
					mail.setSubject('Batch Process Completed');
					mail.setPlainTextBody('error ' + e);

					Messaging.sendEmail(new Messaging.SingleEmailMessage[]{
							mail
							});
				}
        }
    }

    global void finish(Database.BatchableContext BC) {

    }

}