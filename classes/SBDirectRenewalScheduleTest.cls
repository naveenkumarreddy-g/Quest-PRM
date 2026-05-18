@isTest
private with sharing class SBDirectRenewalScheduleTest {
    
    @isTest static void SBDirectRenewalSchedule(){
        Test.StartTest();
        SBDirectRenewalSchedule sh1 = new SBDirectRenewalSchedule();
        String sch = '0 0 23 * * ?';
        system.schedule('Test check', sch, sh1);
        Test.stopTest();
    }
    
}