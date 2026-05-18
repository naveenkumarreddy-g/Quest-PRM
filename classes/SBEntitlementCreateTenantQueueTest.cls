@IsTest
private class SBEntitlementCreateTenantQueueTest {
    
    
    @IsTest
    static void testExecute() {
        Test.startTest();
        ID jobID = System.enqueueJob(new SBEntitlementCreateTenantQueue('', ''));
        System.assertNotEquals(null, jobID);
        Test.stopTest();
    }
    
}