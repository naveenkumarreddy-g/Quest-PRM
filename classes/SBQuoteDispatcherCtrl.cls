/**
 * Created by RajeshMudunuri on 5/6/20.
 */

public without sharing class SBQuoteDispatcherCtrl {
    private final ApexPages.StandardController controller;
    public Id quoteId{get; set;}

    public SBQuoteDispatcherCtrl(ApexPages.StandardController controller) {
        this.controller = controller;
        //fetch the current record Id from url
        quoteId =  ApexPages.currentPage().getParameters().get('id');
        System.debug('SBQuoteDispatcherCtrl:Constructor:quoteId'+quoteId);
    }

    public PageReference redirectToNewQuote() {
        PageReference qle = Page.SBQQ__SB;
        try{
            if(String.isNotBlank(quoteId) ){
                qle = new Pagereference('/apex/sbqq__sb?scontrolCaching=1&id='+quoteId);
                //maintain the view state
                qle.setRedirect(true);
                system.debug('SBQuoteDispatcherCtrl:redirectToNewQuote:qle url:'+qle);
            }
        } catch(Exception e) {
            System.debug('Stack trace:'+e.getStackTraceString());
            //ApexPages.Message myMsg = new  ApexPages.Message(ApexPages.Severity.ERROR,e.getMessage());
            ApexPages.addMessage(new  ApexPages.Message(ApexPages.Severity.ERROR,e.getMessage()));
            return null;
        }
        return qle;
    }
}