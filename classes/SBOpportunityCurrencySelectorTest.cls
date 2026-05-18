/**
 * Created by hmudunuri on 9/29/20.
 */
@isTest
private class SBOpportunityCurrencySelectorTest {

    @isTest
    public static void testSelectorMethods(){
        Test.startTest();
        SBOpportunityCurrencySelector.queryCurrencyTypes();
        SBOpportunityCurrencySelector.queryPrimaryQuote('');
        SBOpportunityCurrencySelector.queryOpportunityQuotes('');
        SBOpportunityCurrencySelector.queryQuoteLines('');
        SBOpportunityCurrencySelector.queryPricebookEntries(new Set<Id>(),'');
        SBOpportunityCurrencySelector.queryDatedExchangeEntry('USD');
        Test.stopTest(); 
    }
}