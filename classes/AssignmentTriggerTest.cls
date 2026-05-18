/**
 * @description       : 
 * @author            : Foundry52
 * @group             : 
 * @last modified on  : 04-06-2022
 * @last modified by  : Michael Allen - Diabsolut
 * Modifications Log 
 * Ver   Date         Author          Modification
 * 1.0   04-15-2021   Foundry52       Initial Version
 * 1.1   05-15-2021   Michael Allen   Changed assertion from planned bill rate
 *                                    to bill rate in testCreateStageRecords
 *                                    method.
 *                                    Added testCapOnPlannedHours method
 * 1.2   08-18-2021   Michael Allen   Added testCapOnPlannedHoursNoHoursPerDay method
**/
@isTest
private with sharing class AssignmentTriggerTest {
    @testSetup
    private static void setup() {
        Assignment_TestDataHelper.createSysAdminUser();       
    }
    
    @isTest
    private static void testSetBillRate() {
        system.debug('START AssignmentTriggerTest.testSetBillRate');
        User user = [SELECT Id FROM User WHERE lastName = 'TstUser' AND Alias = 'billing' LIMIT 1];
        System.runAs(user){
            Assignment_TestDataHelper.init();
            F52_TriggerToggle__c triggerToggles = F52_TriggerToggle__c.getOrgDefaults();
            triggerToggles.QSI_CheckMilestoneTotalPlannedHours__c = false;
            triggerToggles.QSI_PopulateBillRateOnAssignment__c = true;
            update triggerToggles;
        
            pse__Milestone__c milestone1 = Assignment_TestDataHelper.createMilestone();
            pse__Milestone__c milestone2 = Assignment_TestDataHelper.createMilestone();
        
            Assignment_TestDataHelper.createPermissionControl(user.Id);
            pse__Assignment__c assignment;
        
            Test.startTest();
                assignment = Assignment_TestDataHelper.createAssignment();
                assignment.Product_Milestone__c = milestone1.Id;
                insert assignment;
            
                assignment.Product_Milestone__c = milestone2.Id;
                update assignment;
        
            Test.stopTest();
        
            pse__Milestone__c milestoneAssert = [SELECT Id, QSI_Order_Product__r.UnitPrice FROM pse__Milestone__c WHERE Id = :milestone2.Id LIMIT 1];
            pse__Assignment__c assignmentAssert = [SELECT Id, pse__Planned_Bill_Rate__c,pse__Bill_Rate__c FROM pse__Assignment__c WHERE Id = :assignment.Id LIMIT 1];
        
        }
        system.debug('START AssignmentTriggerTest.testSetBillRate');
    }
    
    @isTest
    private static void testProjectAheadOfPaperBillRate() {
        system.debug('START AssignmentTriggerTest.testProjectAheadOfPaperBillRate');
        User user = [SELECT Id FROM User WHERE lastName = 'TstUser' AND Alias = 'billing' LIMIT 1];
        System.runAs(user){
            Assignment_TestDataHelper.init();
            F52_TriggerToggle__c triggerToggles = F52_TriggerToggle__c.getOrgDefaults();
            triggerToggles.QSI_CheckMilestoneTotalPlannedHours__c = false;
            triggerToggles.QSI_PopulateBillRateOnAssignment__c = true;
            update triggerToggles;

            pse__Proj__c projectRec = [Select id, QSI_Ahead_of_Paper__c from pse__Proj__c LIMIT 1];
            projectRec.QSI_Ahead_of_Paper__c = true;
            update projectRec;
            
            pse__Milestone__c milestone1 = Assignment_TestDataHelper.createMilestone();
            pse__Milestone__c milestone2 = Assignment_TestDataHelper.createMilestone();
            milestone2.QSI_AdjustedPlannedHours__c = milestone2.pse__Planned_Hours__c * 1.5;
            update milestone2;
        
            Assignment_TestDataHelper.createPermissionControl(user.Id);
            pse__Assignment__c assignment;
        
            Test.startTest();
                assignment = Assignment_TestDataHelper.createAssignment();
                assignment.Product_Milestone__c = milestone1.Id;
                insert assignment;
            
                assignment.Product_Milestone__c = milestone2.Id;
                update assignment;
        
            Test.stopTest();
        
            pse__Milestone__c milestoneAssert = [SELECT Id, QSI_Order_Product__r.UnitPrice FROM pse__Milestone__c WHERE Id = :milestone2.Id LIMIT 1];
            pse__Assignment__c assignmentAssert = [SELECT Id, pse__Planned_Bill_Rate__c,pse__Bill_Rate__c FROM pse__Assignment__c WHERE Id = :assignment.Id LIMIT 1];
        
        }
        system.debug('START AssignmentTriggerTest.testProjectAheadOfPaperBillRate');
    }
    
    @isTest
    private static void testCapOnPlannedHours() {
        system.debug('START AssignmentTriggerTest.testCapOnPlannedHours');
        User user = [SELECT Id FROM User WHERE lastName = 'TstUser' AND Alias = 'billing' LIMIT 1];
        System.runAs(user){
            Assignment_TestDataHelper.init();
            F52_TriggerToggle__c triggerToggles = F52_TriggerToggle__c.getOrgDefaults();
            triggerToggles.QSI_PopulateBillRateOnAssignment__c = false;
            triggerToggles.QSI_CheckMilestoneTotalPlannedHours__c = true;
            update triggerToggles;
            
            pse__Milestone__c milestone1 = Assignment_TestDataHelper.createMilestone();
            pse__Milestone__c milestone2 = Assignment_TestDataHelper.createMilestone();
            
            Assignment_TestDataHelper.createPermissionControl(user.Id);
            pse__Assignment__c assignment1;
            pse__Assignment__c assignment2;
            pse__Assignment__c assignment3;
            
            Test.startTest();
                assignment1 = Assignment_TestDataHelper.createAssignment();
                assignment1.Product_Milestone__c = milestone1.Id;
                insert assignment1;
                
                assignment2 = Assignment_TestDataHelper.createAssignment();
                assignment2.Product_Milestone__c = milestone2.Id;
                insert assignment2;
                
                assignment3 = Assignment_TestDataHelper.createAssignment();
                assignment3.Product_Milestone__c = milestone2.Id;
                insert assignment3;

                List <pse__Assignment__c> assignmentList = new List <pse__Assignment__C>();
                assignment1.pse__Planned_Hours__c = 1;
                assignment2.pse__Planned_Hours__c = 1;
                assignment3.pse__Planned_Hours__c = 1;
                assignmentList.add(assignment1);
                assignmentList.add(assignment2);
                assignmentList.add(assignment3);
                update assignmentList;

                delete assignment1;
            
            Test.stopTest();
        }
        system.debug('END AssignmentTriggerTest.testCapOnPlannedHours');
    }

    @isTest
    private static void testCapOnPlannedHoursNoHoursPerDay() {
        system.debug('START AssignmentTriggerTest.testCapOnPlannedHoursNoHoursPerDay');
        User user = [SELECT Id FROM User WHERE lastName = 'TstUser' AND Alias = 'billing' LIMIT 1];
        System.runAs(user){
            Assignment_TestDataHelper.init();
            F52_TriggerToggle__c triggerToggles = F52_TriggerToggle__c.getOrgDefaults();
            triggerToggles.QSI_PopulateBillRateOnAssignment__c = false;
            triggerToggles.QSI_CheckMilestoneTotalPlannedHours__c = true;
            update triggerToggles;

            pse__Work_Calendar__c workCalendar = [SELECT Id, pse__Standard_Hours_Per_Day__c FROM pse__Work_Calendar__c LIMIT 1];
            workCalendar.pse__Standard_Hours_Per_Day__c = null;
            update workCalendar;
            
            pse__Milestone__c milestone1 = Assignment_TestDataHelper.createMilestone();
            
            Assignment_TestDataHelper.createPermissionControl(user.Id);
            pse__Assignment__c assignment1;
            pse__Assignment__c assignment2;
            pse__Assignment__c assignment3;
            
            Test.startTest();

                try {
                    assignment1 = Assignment_TestDataHelper.createAssignment();
                    assignment1.Product_Milestone__c = milestone1.Id;
                    insert assignment1;
                } catch (Exception e) {
                    String errMessage = e.getMessage();
                    system.assert(errMessage.contains(Label.QSI_Project_Work_Calendar_Error));
                }
            
            Test.stopTest();
        }
        system.debug('END AssignmentTriggerTest.testCapOnPlannedHoursNoHoursPerDay');
             
    }
    
    @isTest
    private static void testAheadOfPaperProjectCapHours() {
        system.debug('START AssignmentTriggerTest.testCapOnPlannedHours');
        User user = [SELECT Id FROM User WHERE lastName = 'TstUser' AND Alias = 'billing' LIMIT 1];
        System.runAs(user){
            Assignment_TestDataHelper.init();
            F52_TriggerToggle__c triggerToggles = F52_TriggerToggle__c.getOrgDefaults();
            triggerToggles.QSI_PopulateBillRateOnAssignment__c = false;
            triggerToggles.QSI_CheckMilestoneTotalPlannedHours__c = true;
            update triggerToggles;

            pse__Proj__c projectRec = [Select id, QSI_Ahead_of_Paper__c from pse__Proj__c LIMIT 1];
            projectRec.QSI_Ahead_of_Paper__c = true;
            update projectRec;
            
            pse__Milestone__c milestone1 = Assignment_TestDataHelper.createMilestone();
            pse__Milestone__c milestone2 = Assignment_TestDataHelper.createMilestone();
            milestone2.QSI_AdjustedPlannedHours__c = milestone2.pse__Planned_Hours__c * 1.5;
            update milestone2;
            
            Assignment_TestDataHelper.createPermissionControl(user.Id);
            pse__Assignment__c assignment1;
            pse__Assignment__c assignment2;
            pse__Assignment__c assignment3;
            
            Test.startTest();
                assignment1 = Assignment_TestDataHelper.createAssignment();
                assignment1.Product_Milestone__c = milestone1.Id;
                insert assignment1;
                
                assignment2 = Assignment_TestDataHelper.createAssignment();
                assignment2.Product_Milestone__c = milestone2.Id;
                insert assignment2;
                
                assignment3 = Assignment_TestDataHelper.createAssignment();
                assignment3.Product_Milestone__c = milestone2.Id;
                insert assignment3;

                List <pse__Assignment__c> assignmentList = new List <pse__Assignment__C>();
                assignment1.pse__Planned_Hours__c = 1;
                assignment2.pse__Planned_Hours__c = 1;
                assignment3.pse__Planned_Hours__c = 1;
                assignmentList.add(assignment1);
                assignmentList.add(assignment2);
                assignmentList.add(assignment3);
                update assignmentList;

                delete assignment1;
            
            Test.stopTest();
        }
        system.debug('END AssignmentTriggerTest.testCapOnPlannedHours');
    }

    static testMethod void milestoneHoursUpdates () {
        system.debug('START AssignmentTriggerTest.testCapOnPlannedHoursNoHoursPerDay');
        User user = [SELECT Id FROM User WHERE lastName = 'TstUser' AND Alias = 'billing' LIMIT 1];
        System.runAs(user){
            Assignment_TestDataHelper.init();
            F52_TriggerToggle__c triggerToggles = F52_TriggerToggle__c.getOrgDefaults();
            triggerToggles.QSI_UpdateMilestoneHoursFields__c = true;
            update triggerToggles;
        
            pse__Milestone__c milestone1 = Assignment_TestDataHelper.createMilestone();
            pse__Milestone__c milestone2 = Assignment_TestDataHelper.createMilestone();
        
            Assignment_TestDataHelper.createPermissionControl(user.Id);
            pse__Assignment__c assignment;
        
            Test.startTest();
                assignment = Assignment_TestDataHelper.createAssignment();
                assignment.Product_Milestone__c = milestone1.Id;
                insert assignment;
            
                assignment.Product_Milestone__c = milestone2.Id;
                update assignment;
        
            Test.stopTest();
        }

     }
}