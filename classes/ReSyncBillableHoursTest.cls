@isTest
public with sharing class ReSyncBillableHoursTest {
    
    private static testMethod void testreSyncBillable() {
	        QSI_MilestoneDataFactory.init();
            pse__Milestone__c milestone1 = QSI_MilestoneDataFactory.createMilestone();
        	system.debug('ReSyncBillableHoursTest::milestone1' + milestone1);
        	ReSyncBillableHours.reSyncBillable(milestone1.Id);
        	ReSyncBillableHours.checkGenerateStatus(milestone1.Id);
    }

}