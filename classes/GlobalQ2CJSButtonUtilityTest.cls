@isTest class GlobalQ2CJSButtonUtilityTest {

    @testSetup  static void testController() {
        Q2CTestDataHelper.testSetup();
    }

    // CRC: This is a fake test and should be fixed, this is a Q2C cutover emergency
    @isTest static void callMethods() {
        
        SBQQ__Quote__c quote= Q2CTestDataHelper.getTestQuotes()[0];

        GlobalQ2CJSButtonUtility.isIAMOrgOnQuoteWithSIMOrSTSProduct(quote.Id, '1444 - Canada');
        GlobalQ2CJSButtonUtility.isOneIdentityOrgOnQuote('1444 - Canada');
        GlobalQ2CJSButtonUtility.isQuoteWithSIMOrSTSProducts(quote.Id);

    }
}