/*********************************************************************************
Name : TestGenerateQuote
Created Date : 07th jan, 2011
Related PR	 : PR-07548
Usages : Class to test the functionality for GenerateQuote class 
*********************************************************************************/
/*********************************************************************************
Name : TestGenerateQuote
Created Date : 07th jan, 2011
Related PR	 : PR-07548
Usages : Class to test the functionality for GenerateQuote class 
*********************************************************************************/
@isTest
private class TestGenerateQuote {

    static testMethod void TestGenerateQuote1() {
        
        // Create ServerUrl__c Custom Setting
        ServerUrl__c serverURLCustomSetting = new ServerUrl__c();         
        serverURLCustomSetting.Name = 'castIronServerQuoteOnDemandUrl';        
        serverURLCustomSetting.ServerUrl__c = 'http://castiron2.quest.com:8080/QuoteSyncSF';        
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
    
    static testMethod void TestGenerateQuote2() {
        
        // Create ServerUrl__c Custom Setting
        ServerUrl__c serverURLCustomSetting = new ServerUrl__c();         
        serverURLCustomSetting.Name = 'castIronServerQuoteOnDemandUrl';        
        serverURLCustomSetting.ServerUrl__c = 'http://castiron2.quest.com:8080/QuoteSyncSF';        
        insert serverURLCustomSetting;
        
        User u = TestGenerateData.createUser();
        system.runas(u){
            Test.startTest();
                Account testAcc = TestGenerateData.createAccount();
                Opportunity testOpp = TestGenerateData.createOpportunity(testAcc.Id);
                GenerateQuote.createQuote(String.valueOf(testOpp.Id),'Quote');
            Test.stopTest();
        }
    }
    
    static testMethod void testGenerateQuoteConstructor() {
        // Create a mock StandardController with a dummy SObject (for instance, an Opportunity)
        Account testAcc = TestGenerateData.createAccount();
        Opportunity opp = new Opportunity(Name = 'Test Opp', StageName = 'Prospecting', CloseDate = System.today(), AccountId=testAcc.Id);
        insert opp;

        // Create a StandardController for the Opportunity SObject
        ApexPages.StandardController sc = new ApexPages.StandardController(opp);

        // Now instantiate the GenerateQuote class, which will call the constructor
        GenerateQuote generateQuoteObj = new GenerateQuote(sc);
        
        // Assert that the object is successfully instantiated
        System.assertNotEquals(null, generateQuoteObj, 'GenerateQuote object should not be null');
    }
}