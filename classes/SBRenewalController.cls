public class SBRenewalController {

    @AuraEnabled
    public static String createRenewalQuote(String contractId) {
        String quoteId = '';
                
        //LDW Q2C2 8/22/20 need to set the flag to bypass sales credits, was happening in contract trigger
        //when the method to renew was just editing the flags.  when we changed to this button it started
        //doubling the forecast group amounts again.
        executionFlowutility.RenewalCreationIsRunning = true;
  
        try{
            
        System.debug('SBRenewalController:createRenewalQuote:contractId' + contractId);
        quoteId = SBQuoteHelper.createRenewalBackMaintainanceQL(contractId);
        }catch(Exception ex){
            System.debug('SBRenewalController:createRenewalQuote:contractId' + ex.getMessage());
            throw new AuraHandledException(ex.getMessage());
        }
        return quoteId;
    }

    @AuraEnabled
    public static String addBackwardMaintenanceLines(String quoteId) {
        try{
            System.debug('SBRenewalController: addBackwardMaintenanceLines: quoteId ' + quoteId);
            quoteId = SBQuoteHelper.addBackwardMaintenanceLines(quoteId);
        }
        catch(Exception ex){
            System.debug('SBRenewalController:addBackwardMaintenanceLines: quoteId' + ex.getMessage());
            throw new AuraHandledException(ex.getMessage());
        }
        return quoteId;
    }

    @AuraEnabled
    public static String updateQuoteFields(String quoteId) {
        SBQQ__Quote__c quote = SBQuoteHelper.queryQuote(quoteId);
        SBQuoteHelper.getQuoteFieldValues(quote);
        update quote;
        return quoteId;
    }
	@AuraEnabled
    public static String UpdatePrimaryFlags(String quoteId) {
    SBQQ__Quote__c Newquote = new SBQQ__Quote__c();
        string opportunityId= Newquote.SBQQ__Opportunity2__c;
     List<SBQQ__Quote__c> existingQuotes = SBMarkPrimarySelector.queryExistingPrimaryQuoteFields(opportunityId);
                System.debug('SBRenewalController:unCheckExistingPrimaryQuotes:existingQuotes' + existingQuotes.size());
                if (existingQuotes.size() > 0) {
                    for (SBQQ__Quote__c quote : existingQuotes) {
                        if(quote.SBQQ__Primary__c)
                        quote.SBQQ__Primary__c = false;
                    }
                    update existingQuotes;
                }
        Newquote.SBQQ__Primary__c=true;
        Newquote.Id= quoteId;
        update Newquote;
        return quoteId;
    }

}