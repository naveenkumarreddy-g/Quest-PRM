/*********************************************************************************
Name : TestQuoteSyncSF
Created Date : 30 March 2011
Usages : Class to cover test coverage for WSDL generated class QuoteSyncSF.
*********************************************************************************/
@isTest(SeeAllData = false)
private class TestQuoteSyncSF {
    static testMethod void TestQuoteSyncSF1() {
        
        // Create ServerUrl__c Custom Setting
        ServerUrl__c serverURLCustomSetting = new ServerUrl__c();         
        serverURLCustomSetting.Name = 'castIronServerQuoteOnDemandUrl';        
        serverURLCustomSetting.ServerUrl__c = 'http://castiron2.quest.com:8080/QuoteSyncSF'; // dummy        
        insert serverURLCustomSetting;
        
        // Create Account, Opportunity and User
        Account testAcc = TestGenerateData.createAccount();
		Opportunity testOpp = TestGenerateData.createOpportunity(testAcc.Id);
    	User u = TestGenerateData.createUser();
        
        // Set the mock response for web service callouts
        Test.setMock(WebServiceMock.class, new QuoteSyncOnDemandSFMock());
        
		system.runas(u){
			Test.startTest();
				String siebelQuoteId = GenerateQuote.createQuote(String.valueOf(testOpp.Id),'Quote');
			Test.stopTest();
            
            // Assert that the siebelQuoteId is returned and matches the mock value
            System.assertNotEquals(null, siebelQuoteId, 'Quote ID should not be null');
            System.assertEquals('MockQuoteId123', siebelQuoteId, 'Quote ID should be MockQuoteId123');
		}
    }
}