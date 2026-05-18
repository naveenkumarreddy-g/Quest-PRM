/**
 * Created by hmudunuri on 8/12/20.
 */
@isTest
private class SBQuoteTriggerSelectorTest {

    @testSetup  static void testController() {
        Q2CTestDataHelper.testSetup();
    }

    @isTest
    private static void testSelectorQueries() {
        set<Id> quoteIdSet = new set<Id>();
        set<Id> oppIdSet = new set<Id>();
        List<SBQQ__Quote__c> quotes = Q2CTestDataHelper.getTestQuotes();
        for(SBQQ__Quote__c qt: quotes){
            quoteIdSet.add(qt.Id);
            oppIdSet.add(qt.SBQQ__Opportunity2__c);
        }
        SBQuoteTriggerSelector.queryQuoteFields(quoteIdSet);
        SBQuoteTriggerSelector.queryQuotePrimaryFields(quoteIdSet,oppIdSet);
        SBQuoteTriggerSelector.queryOpportunityWithLineItems(oppIdSet);
    }
}