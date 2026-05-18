@IsTest
class SBLimitsTest {
	@isTest
    static void testSBLimits(){
        Test.startTest();
        SBLimits.getAvailableQueueableLimit();
        SBLimits.getAvailableDMLLimit();
        SBLimits.getAvailableCallouts();
        Test.stopTest();
    }
}