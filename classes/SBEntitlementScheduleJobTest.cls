@isTest
private class SBEntitlementScheduleJobTest {
    
    @isTest
    static void testEntSchedule() {
        Test.startTest();
        SBEntitlementScheduleJob entSch = new SBEntitlementScheduleJob();
        String sch = '0 0 23 * * ?'; 
        System.schedule('Test Territory Check', sch, entSch);
        Test.stopTest();
    }

}