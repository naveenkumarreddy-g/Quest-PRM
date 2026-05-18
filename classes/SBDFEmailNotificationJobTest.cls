@IsTest
public class SBDFEmailNotificationJobTest {
    
    
    @IsTest
    static void test() {
        Test.startTest();
        SBDFEmailNotificationJob sbEmailNotificationJob = new SBDFEmailNotificationJob();
        String sch = '0 0 13 ? * MON-FRI';
        String jobID = System.schedule('SBDFEmailNotificationJob', sch, sbEmailNotificationJob);
        System.schedule('Test Sched', sch, sbEmailNotificationJob);
        Test.stopTest();
    }
}