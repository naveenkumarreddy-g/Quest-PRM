global with sharing class SBCreditCardExpireNotificationScheduler implements Schedulable {
    global void execute(SchedulableContext sc) {
        SBCreditCardExpireNotificationBatch creditCardExpireBatchObj = new SBCreditCardExpireNotificationBatch(); 
        Database.executebatch(creditCardExpireBatchObj, 50);
    }
}