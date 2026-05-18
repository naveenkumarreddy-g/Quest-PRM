/**
 * @description       : 
 * @author            : Michael Allen - Diabsolut
 * @group             : 
 * @last modified on  : 04-06-2022
 * @last modified by  : Michael Allen - Diabsolut
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   04-06-2022   Michael Allen - Diabsolut   Initial Version
**/
@isTest
public with sharing class QSI_MilestoneUpdHoursFieldsBatchSchTest {
    @testSetup
    private static void setup() {
        Assignment_TestDataHelper.createSysAdminUser();       
    }

    public testmethod static void OAC_PsaPeriodEstVsActualsScheduleTest() {

        User user = [SELECT Id FROM User WHERE lastName = 'TstUser' AND Alias = 'billing' LIMIT 1];
        System.runAs(user){
            Assignment_TestDataHelper.init();

            String jobName = 'Milestone Update Hours Fields Test';
            QSI_MilestoneUpdateHoursFieldsBatchSch scheduledJob = new QSI_MilestoneUpdateHoursFieldsBatchSch();
            
            pse__Milestone__c milestone1 = Assignment_TestDataHelper.createMilestone();

            for (CronTrigger cron : [SELECT Id,
                                            State,
                                            TimesTriggered,
                                            NextFireTime,
                                            CronJobDetailId,
                                            CronJobDetail.Name,
                                            CronJobDetail.JobType
                                       FROM CronTrigger
                                      WHERE CronJobDetail.Name = :jobName
                                        AND CronJobDetail.JobType = '7'
                                    ]) {
                System.abortJob( cron.Id );
            }

            System.Test.startTest();
                Datetime dt = System.now().addSeconds(5);
                String cronExp = dt.second() + ' ' + dt.minute() + ' ' + dt.hour() + ' ' +  dt.day() + ' ' + dt.month() + ' ? ' + dt.year();
                System.schedule( jobName , cronExp, scheduledJob );            
            System.Test.stopTest();
        }
    }

}