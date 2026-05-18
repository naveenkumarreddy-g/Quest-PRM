@isTest(SeeAllData=true)
public with sharing class TestDellOpptyHistoricalBatch {
	
	static testMethod void testBatchClass()  {
                
        Test.startTest();
        RunDellIntegrationOne.runDellOneTime(100, 100);
        Test.stopTest();
    }
	

}