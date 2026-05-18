@isTest
global class SBJobLogHelperTest {
	@isTest
    static void insertSBJobLogTest(){
        SBJobLogHelper.insertSBJobLog('', SBJobLogHelper.JOB_TYPE_RENEWAL_NOTIFICATION);
    }
    @isTest
    static void getLastJobRunDateTest(){
        SBJobLogHelper.getLastJobRunDate(SBJobLogHelper.JOB_TYPE_RENEWAL_NOTIFICATION);
    }
}