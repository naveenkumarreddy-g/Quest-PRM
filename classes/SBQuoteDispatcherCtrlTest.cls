@isTest
Private class SBQuoteDispatcherCtrlTest  {
    @testSetup
    private static void testController() {
        Q2CTestDataHelper.testSetup();
    }

    @isTest
    private static void redirectToNewQuote() {
        SBQQ__Quote__c quote= Q2CTestDataHelper.getTestQuotes()[0];
        Test.startTest();
        
            
            
            PageReference pageRef = Page.SBQuoteDispatcherPage;
            pageRef.getParameters().put('id', String.valueOf(quote.Id));
            Test.setCurrentPage(pageRef);
            
             ApexPages.StandardController sc = new ApexPages.StandardController(quote);
             SBQuoteDispatcherCtrl  diplacherCont= new SBQuoteDispatcherCtrl (sc);
             diplacherCont.redirectToNewQuote();
        Test.stopTest();
    }
    
    
    }