/*********************************************************************************
Name : TestGenerateQuoteOnDemand
Created Date : 30th March, 2011
Usages : Class to test the functionality for GenerateQuoteOnDemand class 
*********************************************************************************/
@isTest
private class TestGenerateQuoteOnDemand {
    
    static testMethod void TestGenerateQuoteOnDemand() {
        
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
            String siebelQuoteId = GenerateQuoteOnDemand.createQuoteOnDemand(String.valueOf(testOpp.Id),'Quote');
            Test.stopTest();
            
            // Assert that the siebelQuoteId is returned and matches the mock value
            System.assertNotEquals(null, siebelQuoteId, 'Quote ID should not be null');
            System.assertEquals('MockQuoteId123', siebelQuoteId, 'Quote ID should be MockQuoteId123');
        }    
    }
    
        static testMethod void testGenerateQuoteConstructor() {
        // Create account and Opportunity
        Account testAcc = TestGenerateData.createAccount();
        Opportunity opp = new Opportunity(Name = 'Test Opp', StageName = 'Prospecting', CloseDate = System.today(), AccountId=testAcc.Id);
        insert opp;

        // Create a StandardController for the Opportunity SObject
        ApexPages.StandardController sc = new ApexPages.StandardController(opp);

        // Now instantiate the GenerateQuote class, which will call the constructor
        GenerateQuoteOnDemand generateQuoteObj = new GenerateQuoteOnDemand(sc);
        
        // Assert that the object is successfully instantiated
        System.assertNotEquals(null, generateQuoteObj, 'GenerateQuote object should not be null');
    }
}