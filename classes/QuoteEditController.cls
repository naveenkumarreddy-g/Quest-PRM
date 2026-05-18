/*
 * Name: QuoteEditController
 * Type: Apex Class
 * Test Class: QuoteEditControllerTest
 * Description:  Controller class to edit quote
 * Change History:
 *=========================================================================================================
 * Version     Author               Date  Modified              Description
 * 1.0         Quest                3/20/2019              1. Initial Version created
 */
public with sharing class QuoteEditController {
    private final SBQQ__Quote__c quote;

    // Constructor - this only really matters if the editQuoteDetail function doesn't work right
    public QuoteEditController(ApexPages.StandardController stdController) {
        this.quote = (SBQQ__Quote__c) stdController.getRecord();
    }
    /**
   * This action is invoked on page load. It checks if the quote meets all the criteria for editting and then show the edit page layout
   *
   * @param  None
   * @return  PageReference to the record from where the action originated
   **/
    public PageReference editQuoteDetail() {
        String quoteId = ApexPages.currentPage().getParameters().get('id');
        quoteId = quoteId == null ? quote.Id : quoteId;
        System.debug('\n quoteId==' + quoteId);
        SBQQ__Quote__c quoteWithDetails;

        if (quoteId != null) {
            string quoteQuery = QueryUtility.getObjectFieldsQuery('SBQQ__Quote__c') + ' From SBQQ__Quote__c where Id=:quoteId ' ;
            List<SBQQ__Quote__c> quotes = (List<SBQQ__Quote__c>) Database.Query(quoteQuery);
            quoteWithDetails = quotes != null && !quotes.isEmpty() ? quotes[0] : null;
        }


        if(quoteWithDetails != null && quoteWithDetails.SBQQ__Status__c ==GlobalConstant.QUOTE_STATUS_CREATED_ORDER){

            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR,Label.Quote_Edit_Not_Allowed));
            return null;

        }
        // Redirect the user back to the original page
        PageReference pageRef = new PageReference('/' + quoteId+'/e?retURL='+quoteId);
        pageRef.setRedirect(true);
        return pageRef;

    }
    public pagereference goBack() {
        String quoteId = ApexPages.currentPage().getParameters().get('id');
        Pagereference pg =  new Pagereference('/'+quoteId);
        pg.setRedirect(true);
        return pg;
    }
}