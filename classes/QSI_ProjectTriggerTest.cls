/**
 * @description       : 
 * @author            : Michael Allen - Diabsolut
 * @group             : 
 * @last modified on  : 03-11-2022
 * @last modified by  : Michael Allen - Diabsolut
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-25-2022   Michael Allen - Diabsolut   Initial Version
**/
@isTest
public with sharing class QSI_ProjectTriggerTest {

    /**
    * @description 
    * @author Michael Allen - Diabsolut | 02-25-2022 
    **/
    @testSetup
    private static void setup() {
        QSI_ProjectDataFactory.createSysAdminUser();   
    }

    private static testMethod void updateBillRateTest() {
        User user = [SELECT Id FROM User WHERE firstName = 'Billing' LIMIT 1];
        System.runAs(user){    
            QSI_ProjectDataFactory.init();
            F52_TriggerToggle__c triggerToggles = F52_TriggerToggle__c.getOrgDefaults();
            triggerToggles.QSI_AheadOfPaperBillRateUpdates__c       = true;
            update triggerToggles;
            system.debug('QSI_ProjectTriggerTest.updateBillRateTest - triggerToggles.QSI_AheadOfPaperBillRateUpdates__c: '+triggerToggles.QSI_AheadOfPaperBillRateUpdates__c);
        
            List <pse__Proj__c> projectList = [SELECT Id, QSI_Ahead_of_Paper__c FROM pse__Proj__c];
            
            pse__Milestone__c milestone1 = QSI_ProjectDataFactory.createMilestone();
        
            QSI_ProjectDataFactory.createPermissionControl(user.Id);
            pse__Assignment__c assignment1;

            pse__Resource_Request__c resourceRequestRec = QSI_ProjectDataFactory.createResourceRequest(milestone1.Id);
            insert resourceRequestRec;

            assignment1 = QSI_ProjectDataFactory.createAssignment();
            assignment1.Product_Milestone__c = milestone1.Id;
            insert assignment1;

            pse__Timecard_Header__c timecardRec = QSI_ProjectDataFactory.createTimecard(assignment1.Id);
            timecardRec.pse__Monday_Hours__c = 1;
            timecardRec.pse__Monday_Notes__c = 'x';
            timecardRec.pse__Location_Mon__c = 'Onsite';
            timecardRec.pse__Tuesday_Hours__c = 1;
            timecardRec.pse__Tuesday_Notes__c = 'x';
            timecardRec.pse__Location_Tue__c = 'Onsite';
            timecardRec.QSI_Rate_Type__c = 'Regular';
            insert timecardRec;

            pse__Timecard_Header__c timecardRec1 = QSI_ProjectDataFactory.createTimecard(assignment1.Id);
            timecardRec1.pse__Wednesday_Hours__c = 1;
            timecardRec1.pse__Wednesday_Notes__c = 'x';
            timecardRec1.pse__Location_Wed__c = 'Onsite';
            timecardRec1.pse__Thursday_Hours__c = 1;
            timecardRec1.pse__Thursday_Notes__c = 'x';
            timecardRec1.pse__Location_Thu__c = 'Onsite';
            timecardRec1.QSI_Rate_Type__c = 'Time & Half';
            insert timecardRec1;

            pse__Timecard_Header__c timecardRec2 = QSI_ProjectDataFactory.createTimecard(assignment1.Id);
            timecardRec2.pse__Friday_Hours__c = 1;
            timecardRec2.pse__Friday_Notes__c = 'x';
            timecardRec2.pse__Location_Fri__c = 'Onsite';
            timecardRec2.pse__Saturday_Hours__c = 1;
            timecardRec2.pse__Saturday_Notes__c = 'x';
            timecardRec2.pse__Location_Sat__c = 'Onsite';
            timecardRec2.QSI_Rate_Type__c = 'Double Time';
            insert timecardRec2;

            Test.startTest();

                for (pse__Proj__c projectRec : projectList) {
                    projectRec.QSI_Ahead_of_Paper__c = true;
                }
                update projectList;
                for (pse__Proj__c projectRec : projectList) {
                    projectRec.QSI_Ahead_of_Paper__c = false;
                }
                update projectList;
    
            Test.stopTest();
        }
        
    }

}