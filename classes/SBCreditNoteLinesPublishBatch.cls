global class SBCreditNoteLinesPublishBatch implements Database.Batchable<sObject>, Database.AllowsCallouts, Database.Stateful {
	global Database.QueryLocator start(Database.BatchableContext BC) {
        String qSql = 'SELECT Id, blng__Status__c FROM blng__CreditNoteLine__c WHERE blng__Status__c = \'Draft\' and blng__CreditNote__r.blng__Status__c = \'Posted\'';
        System.debug('SBCreditNoteLinesPublishBatch: qSql: '+qSql);
        return Database.getQueryLocator(qSql);  
    }
    global void execute(Database.BatchableContext BC, List<blng__CreditNoteLine__c> creditNoteLines) {
        for(blng__CreditNoteLine__c creditNoteLine: creditNoteLines){
            creditNoteLine.blng__Status__c = 'Posted';
        }
        SBQQ.TriggerControl.disable();
        update creditNoteLines;
        SBQQ.TriggerControl.enable();
    }
    global void finish(Database.BatchableContext BC) {
        
    }
}