/**
 * crc: WOW Queries within loops!!!  
 * This needs to be fixed
 */
trigger EchoSignAgreementTrigger on echosign_dev1__SIGN_Agreement__c (after update) {

    // Get all of the closed quote statuses - if a quote status is set to a closed stage to not move it to stage 4
    List<Quote_Process__mdt> quoteProcess = [SELECT QuoteStatus__c FROM Quote_Process__mdt WHERE Status_Type__c='Closed'];
    Set<String> closedStatuses = new Set<String>();
    if (quoteProcess.size() > 0)
        for (Quote_Process__mdt qp: quoteProcess)
            closedStatuses.add(qp.QuoteStatus__c);
    System.debug(LoggingLevel.DEBUG, 'EchoSignAgreementTrigger :: closedStatuses = ' + closedStatuses);

    for (echosign_dev1__SIGN_Agreement__c agreement: trigger.new) {
        String stage = agreement.echosign_dev1__Status__c;
        String quoteId;
        
        System.debug('EchoSignAgreementTrigger :: Stage = ' + stage);

        String agrDocumentId = agreement.SBES__Quote_Document__c;
        System.debug('\n agrDocumentId: ' + agrDocumentId);
        List<SBQQ__QuoteDocument__c> cpqQuoteDocuments = new List<SBQQ__QuoteDocument__c>();
        if(agrDocumentId != null){
            cpqQuoteDocuments = [select Id,SBQQ__Quote__c from SBQQ__QuoteDocument__c where Id=:agrDocumentId ];
            SBQQ__QuoteDocument__c quoteDocument = cpqQuoteDocuments != null && !cpqQuoteDocuments.isEmpty() ? cpqQuoteDocuments.get(0) : null;
            quoteId = quoteDocument != null ? quoteDocument.SBQQ__Quote__c : null;
        }

        System.debug('EchoSignAgreementTrigger :: New QuoteID: ' + quoteId);
        
        List<SBQQ__Quote__c> cpqQuotes = [Select Id, SBQQ__Status__c from
                SBQQ__Quote__c where Id =: quoteId];
 
        if(cpqQuotes != null && !cpqQuotes.isEmpty()) {
            String cpqQuoteStatus = cpqQuotes[0].SBQQ__Status__c;
            System.debug('cpqQuoteStatus=='+cpqQuoteStatus);
            SBQQ__Quote__c cpqQuote = new SBQQ__Quote__c();
            System.debug('stage=='+stage);
            if (stage.equals('Out for Signature') && cpqQuoteStatus!='6 - Created Order') {
                System.debug('2222 stage=='+stage);
                cpqQuote.SBQQ__Status__c ='3 - Sent to Customer';
                cpqQuote.Id=cpqQuotes[0].id;
                update cpqQuote;
            }
            else if (stage.equals('Signed') && !closedStatuses.contains(cpqQuoteStatus)) {
                System.debug('Signed stage=='+stage);
                cpqQuote.Id=cpqQuotes[0].id;
                cpqQuote.SBQQ__Status__c = '4 - Received from Customer';
                update cpqQuote;
            }
        }
    }

}