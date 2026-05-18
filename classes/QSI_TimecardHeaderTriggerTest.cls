/**
 * @description       : 
 * @author            : Michael Allen
 * @group             : 
 * @last modified on  : 07-13-2021
 * @last modified by  : Michael Allen
 * Modifications Log 
 * Ver   Date         Author          Modification
 * 1.0   06-17-2021   Michael Allen   Initial Version
**/
@isTest
public with sharing class QSI_TimecardHeaderTriggerTest {
    @testSetup
    private static void setup() {
        QSI_TimecardDataFactory.createSysAdminUser();   
    }
    
    @isTest
    private static void testNewTimecard() {
        User user = [SELECT Id FROM User WHERE lastName = 'TstUser' AND Alias = 'billing' LIMIT 1];
        System.runAs(user){    
            QSI_TimecardDataFactory.init();
            F52_TriggerToggle__c triggerToggles = F52_TriggerToggle__c.getOrgDefaults();
            triggerToggles.QSI_CheckTimecardHours__c = true;
            update triggerToggles;
        
            pse__Milestone__c milestone1 = QSI_TimecardDataFactory.createMilestone();
        
            QSI_TimecardDataFactory.createPermissionControl(user.Id);
            pse__Assignment__c assignment1;


            assignment1 = QSI_TimecardDataFactory.createAssignment();
            assignment1.Product_Milestone__c = milestone1.Id;
            insert assignment1;
            Test.startTest();
                pse__Timecard_Header__c timecardRec = QSI_TimecardDataFactory.createTimecard(assignment1.Id);
                insert timecardRec;

                timecardRec = [Select id, name, pse__Monday_Hours__c,pse__Tuesday_Hours__c,pse__Wednesday_Hours__c,pse__Thursday_Hours__c,pse__Friday_Hours__c from pse__Timecard_Header__c limit 1];
                timecardRec.pse__Monday_Hours__c = 20;
                timecardRec.pse__Monday_Notes__c = 'x';
                timecardRec.pse__Location_Mon__c = 'Onsite';
                timecardRec.pse__Tuesday_Hours__c = 20;
                timecardRec.pse__Tuesday_Notes__c = 'x';
                timecardRec.pse__Location_Tue__c = 'Onsite';
                try {
                    update timecardRec;
                } catch (Exception e) {
                    String errMessage = e.getMessage();
                    system.assert(errMessage.contains(Label.QSI_TotalTimecardHoursExceedRemainingPlannedHours));
                }
                timecardRec = [Select id, name, pse__Monday_Hours__c,pse__Tuesday_Hours__c,pse__Wednesday_Hours__c,pse__Thursday_Hours__c,pse__Friday_Hours__c from pse__Timecard_Header__c limit 1];

            Test.stopTest();
        }
        
    }
}