/**
* Created by Quest
*/

/****************************************************************************************************
*                            M O D I F I C A T I O N   L O G                                        *
*****************************************************************************************************
*   Date        Developer   Description                                                             *
*   ----------  ----------- ------------------------------------------------------------------------*
*   2019-03-20  Quest  		Initial Creation                                                        *
*                                                                                                   *
*****************************************************************************************************
*/

@isTest class QuoteEditController_Test {
    @testSetup static void testDataSetup() {
        Q2CTestDataHelper.testSetup();
    }
    @isTest static void testController() {
        Test.startTest();
        Q2CTestDataHelper.loadData();
        SBQQ__Quote__c quote= Q2CTestDataHelper.q;
        Test.setCurrentPageReference(new PageReference('Page.QuoteEdit'));
        ApexPages.StandardController sc = new ApexPages.StandardController(quote);
        QuoteEditController extensionController = new QuoteEditController(sc);
        extensioncontroller.editQuoteDetail();

        quote = [SELECT SBQQ__Status__c FROM SBQQ__Quote__c WHERE Id = :quote.Id LIMIT 1];
        System.assert(quote.SBQQ__Status__c != null,'Quote is in correct status');
        extensioncontroller.goBack();
        Test.stopTest();

    }


}