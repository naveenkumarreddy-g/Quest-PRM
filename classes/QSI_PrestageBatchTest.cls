/**
 * @description       : 
 * @author            : Michael Allen
 * @group             : 
 * @last modified on  : 12-07-2021
 * @last modified by  : Michael Allen - Diabsolut
 * Modifications Log 
 * Ver   Date         Author          Modification
 * 1.0   07-08-2021   Michael Allen   Initial Version
**/
@isTest
public with sharing class QSI_PrestageBatchTest {
    @testSetup
    private static void setup() {
        QSI_TestDataHelper.createSysAdminUser(true);
    }
    @isTest
    private static void testCreatePrestageRecords() {
        QSI_TestDataHelper.init();

        pse__Proj__c timeAndMeterialsProject = QSI_TestDataHelper.createProject(true, 'Time and Materials');
        pse__Proj__c fixedPriceProject = QSI_TestDataHelper.createProject(true, 'Fixed Price');
        String subFilter = null;

        User user = [SELECT Id, Name FROM User LIMIT 1];
        system.debug('QSI_PrestageBatchTest.testDataHelper - user.Id: '+user.Id);
        system.debug('QSI_PrestageBatchTest.testDataHelper - user.Name: '+user.Name);

        QSI_TestDataHelper.createPermissionControl(user.Id, true);
        
        System.runAs(user){
            pse__Assignment__c assignmentRec = QSI_TestDataHelper.createAssignment(true, timeAndMeterialsProject);
            pse__Milestone__c milestoneRec = QSI_TestDataHelper.createMilestone(true, fixedPriceProject);
            pse__Miscellaneous_Adjustment__c miscellaneousAdjustmentRec = QSI_TestDataHelper.createMiscellaneousAdjustment(true, fixedPriceProject, milestoneRec, user.Id);
            pse__Billing_Event_Batch__c billingEventBatchRec = QSI_TestDataHelper.createBillingEventBatch(true, fixedPriceProject);
            pse__Billing_Event__c billingEventRec = QSI_TestDataHelper.createBillingEvent(true, billingEventBatchRec, fixedPriceProject);
            pse__Billing_Event_Item__c billingEventItemRec = QSI_TestDataHelper.createBillingEventItem(true, billingEventRec, miscellaneousAdjustmentRec);

            miscellaneousAdjustmentRec.pse__Approved__c = true;
            miscellaneousAdjustmentRec.pse__Billed__c = true;
            miscellaneousAdjustmentRec.pse__Billing_Event_Item__c = billingEventItemRec.Id;
            //miscellaneousAdjustmentRec.pse__Status__c = 'Approved';
            update miscellaneousAdjustmentRec;
        }

        Test.startTest();
            Database.executebatch(new QSI_PrestageBatch(subFilter));
        Test.stopTest();
        
        List<Draft_Revenue_Events__c> dreList = [SELECT QSI_Status__c FROM Draft_Revenue_Events__c];
        
        System.assertEquals(3, dreList.size());         
    } 
}