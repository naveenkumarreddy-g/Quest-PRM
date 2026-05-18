/**
 * @description       : 
 * @author            : Michael Allen
 * @group             : 
 * @last modified on  : 12-07-2021
 * @last modified by  : Michael Allen - Diabsolut
 * Modifications Log 
 * Ver   Date         Author          Modification
 * 1.0   07-09-2021   Michael Allen   Initial Version
**/
@isTest
private with sharing class  QSI_PrestagesToStageBatchTest {
    @testSetup
    private static void setup() {
        QSI_TestDataHelper.createSysAdminUser(true);       
    }
    
    @isTest
    private static void testCreateStageRecords() {
        QSI_TestDataHelper.init();
        
        pse__Proj__c timeAndMeterialsProject = QSI_TestDataHelper.createProject(true, 'Time and Materials');
        pse__Proj__c fixedPriceProject = QSI_TestDataHelper.createProject(true, 'Fixed Price');
        
        User user = [SELECT Id FROM User LIMIT 1];
        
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
        Database.executebatch(new  QSI_PrestageBatch(null));
        Test.stopTest();
        
        List<Draft_Revenue_Events__c> dreList = [SELECT  QSI_Status__c FROM Draft_Revenue_Events__c];
        System.debug('dreList --> ' + dreList);
        
        Database.executebatch(new  QSI_PrestagesToStageBatch(null));
        
        //List<RevPro_Staging__c> lstStagings = [SELECT Id FROM RevPro_Staging__c];
        
        //System.debug('lstStagings --> ' + lstStagings);
        //System.assertEquals(1, lstStagings.size(), 'No stagings were created');         
    }
    
    @isTest
    private static void testCreateStageRecords_throwError() {
        QSI_TestDataHelper.init();
        
        pse__Proj__c timeAndMeterialsProject = QSI_TestDataHelper.createProject(true, 'Time and Materials');
        pse__Proj__c fixedPriceProject = QSI_TestDataHelper.createProject(true, 'Fixed Price');
        
        User user = [SELECT Id FROM User LIMIT 1];
        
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
        Database.executebatch(new  QSI_PrestageBatch(null));
        Test.stopTest();      
        
        List<Draft_Revenue_Events__c> dreList = [SELECT  QSI_Status__c FROM Draft_Revenue_Events__c];
        System.debug('dreList --> ' + dreList);
        
        QSI_PrestagesToStageBatch.throwError = true;
        Database.executebatch(new  QSI_PrestagesToStageBatch(null));
    }
    
    @isTest
    private static void testhandlePrestageUpdateResults() {
        QSI_TestDataHelper.init();
        
        pse__Proj__c timeAndMeterialsProject = QSI_TestDataHelper.createProject(true, 'Time and Materials');
        pse__Proj__c fixedPriceProject = QSI_TestDataHelper.createProject(true, 'Fixed Price');
        Map<Id, Decimal> assignmentIds = new Map<Id, Decimal> ();
        Map<Id, Decimal> milestoneIds = new Map<Id, Decimal> ();
        Map<Id, Decimal> miscellaneousAdjustmentIds = new Map<Id, Decimal> ();
    
        User user = [SELECT Id FROM User LIMIT 1];
        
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
        Database.executebatch(new  QSI_PrestageBatch(null));
        Test.stopTest();      
        
        List<Draft_Revenue_Events__c> dreList = [SELECT  Id,QSI_Project__c,QSI_Status__c,QSI_SourceId__c,QSI_Source_Object__c,QSI_Release_Amount__c FROM Draft_Revenue_Events__c];
        System.debug('dreList --> ' + dreList);
        for (Draft_Revenue_Events__c dre : dreList) {

            if(!String.isBlank(dre.QSI_Source_Object__c) && dre.QSI_Source_Object__c.equals(QSI_Utils.SOURCE_ASSIGNMENT)) {
                assignmentIds.put(dre.QSI_SourceId__c, dre.QSI_Release_Amount__c);
                system.debug('dre1'+dre);
            } else if(!String.isBlank(dre.QSI_Source_Object__c) && dre.QSI_Source_Object__c.equals(QSI_Utils.SOURCE_MILESTONE)) {
                milestoneIds.put(dre.QSI_SourceId__c, dre.QSI_Release_Amount__c);
                system.debug('dre2'+dre);
            } else if(!String.isBlank(dre.QSI_Source_Object__c) && dre.QSI_Source_Object__c.equals(QSI_Utils.SOURCE_MISC_ADJUSTMENT)) {
                miscellaneousAdjustmentIds.put(dre.QSI_SourceId__c, dre.QSI_Release_Amount__c);
                system.debug('dre3'+dre);
            }
        }                  

        List<Database.SaveResult> prestageUpdateResults = Database.insert(dreList, false);
        // Remove records from maps to update, if related prestage update was failed
        QSI_Utils.handlePrestageUpdateResults(dreList, prestageUpdateResults, assignmentIds, milestoneIds, miscellaneousAdjustmentIds);
        
    }
    
    @isTest
    private static void getErrorMessagesTest(){
        Account acc = new Account();
        List<Account> listAccs = new  List<Account>();
        listAccs.add(acc);
        List<Database.SaveResult> stagingsUpsertResults = Database.insert(listAccs, FALSE);
        Database.SaveResult sr = stagingsUpsertResults[0];
        String errorMessage;
        
        Test.startTest();
        errorMessage = QSI_Utils.getErrorMessages(sr.getErrors(), 255);
        Test.stopTest(); 
        
        System.assertNotEquals(NULL, errorMessage);
    }
}