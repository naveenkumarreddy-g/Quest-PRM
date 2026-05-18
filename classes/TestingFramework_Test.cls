@isTest class TestingFramework_Test {

    @testSetup  static void testDataSetup() {
        TestingFramework.testSetup();
    }
    @isTest static void testController() {
        Test.startTest();
        TestingFramework.loadData();
        Test.stopTest();   
    }
}