@isTest
class SBJobHelperTest {
	@isTest
    public static void testSBJobHelper(){
        SBJobHelper.isJobRunning('SBEntitlementBatch');
        SBJobHelper.getActiveBatchCount('SBEntitlementBatch');
    }
}