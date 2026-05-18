/**
 * @description       : 
 * @author            : Michael Allen - Diabsolut
 * @group             : 
 * @last modified on  : 02-23-2022
 * @last modified by  : Michael Allen - Diabsolut
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   02-03-2022   Michael Allen - Diabsolut   Initial Version
**/
@isTest
public with sharing class QSI_MilestoneTriggerTest {
    @testSetup
    private static void setup() {
        QSI_MilestoneDataFactory.createSysAdminUser();   
    }
    
    private static testMethod void updateBillRateTest() {
        User user = [SELECT Id FROM User WHERE lastName = 'TstUser' AND Alias = 'billing' LIMIT 1];
        System.runAs(user){    
            QSI_MilestoneDataFactory.init();
            F52_TriggerToggle__c triggerToggles = F52_TriggerToggle__c.getOrgDefaults();
            triggerToggles.QSI_UpdateBillRateMilestone__c           = true;
            triggerToggles.QSI_ForcedErrorInTestClass__c            = true;
            triggerToggles.QSI_CheckMilestoneTotalPlannedHours__c   = false;
            triggerToggles.QSI_CheckTimecardHours__c                = false;
            triggerToggles.QSI_PopulateBillRateOnAssignment__c      = false;
            triggerToggles.QSI_PopulateBillRateOnResourceRequest__c = false;
            triggerToggles.QSI_UpdateRevenueToRevProOnProject__c    = false;
            update triggerToggles;
        
            pse__Milestone__c milestone1 = QSI_MilestoneDataFactory.createMilestone();
        
            QSI_MilestoneDataFactory.createPermissionControl(user.Id);
            pse__Assignment__c assignment1;

            pse__Resource_Request__c resourceRequestRec = QSI_MilestoneDataFactory.createResourceRequest(milestone1.Id);
            insert resourceRequestRec;

            assignment1 = QSI_MilestoneDataFactory.createAssignment();
            assignment1.Product_Milestone__c = milestone1.Id;
            insert assignment1;

            pse__Timecard_Header__c timecardRec = QSI_MilestoneDataFactory.createTimecard(assignment1.Id);
            timecardRec.pse__Monday_Hours__c = 1;
            timecardRec.pse__Monday_Notes__c = 'x';
            timecardRec.pse__Location_Mon__c = 'Onsite';
            timecardRec.pse__Tuesday_Hours__c = 1;
            timecardRec.pse__Tuesday_Notes__c = 'x';
            timecardRec.pse__Location_Tue__c = 'Onsite';
            timecardRec.QSI_Rate_Type__c = 'Regular';
            insert timecardRec;

            pse__Timecard_Header__c timecardRec1 = QSI_MilestoneDataFactory.createTimecard(assignment1.Id);
            timecardRec1.pse__Wednesday_Hours__c = 1;
            timecardRec1.pse__Wednesday_Notes__c = 'x';
            timecardRec1.pse__Location_Wed__c = 'Onsite';
            timecardRec1.pse__Thursday_Hours__c = 1;
            timecardRec1.pse__Thursday_Notes__c = 'x';
            timecardRec1.pse__Location_Thu__c = 'Onsite';
            timecardRec1.QSI_Rate_Type__c = 'Time & Half';
            insert timecardRec1;

            pse__Timecard_Header__c timecardRec2 = QSI_MilestoneDataFactory.createTimecard(assignment1.Id);
            timecardRec2.pse__Friday_Hours__c = 1;
            timecardRec2.pse__Friday_Notes__c = 'x';
            timecardRec2.pse__Location_Fri__c = 'Onsite';
            timecardRec2.pse__Saturday_Hours__c = 1;
            timecardRec2.pse__Saturday_Notes__c = 'x';
            timecardRec2.pse__Location_Sat__c = 'Onsite';
            timecardRec2.QSI_Rate_Type__c = 'Double Time';
            insert timecardRec2;

            Test.startTest();
                milestone1.QSI_AdjustedPlannedHours__c = 15;
                update milestone1;
            Test.stopTest();
        }
        
    }
    
    private static testMethod void checkMilestoneHoursTest() {
        User user = [SELECT Id FROM User WHERE lastName = 'TstUser' AND Alias = 'billing' LIMIT 1];
        System.runAs(user){    
            QSI_MilestoneDataFactory.init();
            F52_TriggerToggle__c triggerToggles = F52_TriggerToggle__c.getOrgDefaults();
            triggerToggles.QSI_UpdateBillRateMilestone__c           = false;
            triggerToggles.QSI_ForcedErrorInTestClass__c            = false;
            triggerToggles.QSI_CheckMilestonePlannedHours__c        = true;
            triggerToggles.QSI_CheckMilestoneTotalPlannedHours__c   = false;
            triggerToggles.QSI_CheckTimecardHours__c                = false;
            triggerToggles.QSI_PopulateBillRateOnAssignment__c      = false;
            triggerToggles.QSI_PopulateBillRateOnResourceRequest__c = false;
            triggerToggles.QSI_UpdateRevenueToRevProOnProject__c    = false;
            update triggerToggles;
        
            pse__Milestone__c milestone1 = QSI_MilestoneDataFactory.createMilestone();

            Product2 productRec = [Select Id, QuantityUnitOfMeasure from Product2 LIMIT 1];
            productRec.QuantityUnitOfMeasure = 'Hourly';
            update productRec;
        
            QSI_MilestoneDataFactory.createPermissionControl(user.Id);
            pse__Assignment__c assignment1;


            assignment1 = QSI_MilestoneDataFactory.createAssignment();
            assignment1.Product_Milestone__c = milestone1.Id;
            insert assignment1;

            Test.startTest();
                milestone1.pse__Planned_Hours__c = 15;
                update milestone1;
            Test.stopTest();
        }
        
    }
}