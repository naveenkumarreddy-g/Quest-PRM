@isTest
private class SBExceptionTest {

    @isTest
    static void testLog() {
        Test.startTest();
        SBException.log(null, 'test', 'test', 'recordId', 'triggeringEvent', 'additionalData');
        Test.stopTest();
    }
    
}