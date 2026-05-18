/**
 * @description       : 
 * @author            : Michael Allen - Diabsolut
 * @group             : 
 * @last modified on  : 01-20-2022
 * @last modified by  : Michael Allen - Diabsolut
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   01-20-2022   Michael Allen - Diabsolut   Initial Version
**/
@isTest
public with sharing class QSI_RevProToTimecardBatchTest {
    @testSetup
    private static void setup() {
        QSI_TestDataHelper.createSysAdminUser(true);
    }
    @isTest
    private static void testHourlyRevProToTimecards() {

        List<Draft_Revenue_Events__c> updateDreList = new List <Draft_Revenue_Events__c>();
        List <pse__Milestone__c> updateMilestoneList = new List <pse__Milestone__c>();
        Set<Id> draftRevenueEventIdSet = new Set<Id>();

        String HOURLY = 'Hourly';
        String FIXEDFEE = 'Fixed Fee';
        QSI_TestDataHelper.init();
        Account account = QSI_TestDataHelper.createAccount();
        Product2 hourlyProduct = QSI_TestDataHelper.createBaseBillingProduct(HOURLY);
        Order hourlyOrder = QSI_TestDataHelper.createOrder(account);
        OrderItem hourlyOrderItem  = QSI_TestDataHelper.createOrderItem(hourlyOrder,hourlyProduct);
    
        pse__Proj__c timeAndMeterialsProject = QSI_TestDataHelper.createProject(false, 'Time and Materials');
        timeAndMeterialsProject.QSI_Ahead_of_Paper__c = true;
        insert timeAndMeterialsProject;

        User user = [SELECT Id, Name FROM User LIMIT 1];

        QSI_TestDataHelper.createPermissionControl(user.Id, true);
        
        System.runAs(user){
            pse__Milestone__c hourlyMilestoneRec      = QSI_TestDataHelper.createMilestone(true, timeAndMeterialsProject);
            pse__Assignment__c hourlyAssignmentRec    = QSI_TestDataHelper.createAssignment(true, hourlyMilestoneRec);
            hourlyAssignmentRec.pse__Bill_Rate__c = 100;
            update hourlyAssignmentRec;
            hourlyMilestoneRec.QSI_Order__c           = hourlyOrder.id;
            hourlyMilestoneRec.QSI_Order_Product__c   = hourlyOrderItem.id;
            hourlyMilestoneRec.QSIProduct__c          = hourlyProduct.id;
            updateMilestoneList.add(hourlyMilestoneRec);
            update updateMilestoneList;
            pse__Timecard_Header__c hourlyTimecard1 = QSI_TestDataHelper.createTimecard(true, timeAndMeterialsProject, hourlyAssignmentRec);
            pse__Timecard_Header__c hourlyTimecard2 = QSI_TestDataHelper.createTimecard(true, timeAndMeterialsProject, hourlyAssignmentRec);

            Draft_Revenue_Events__c hourlyDRE1 = QSI_TestDataHelper.createDraftRevenueEvents ('Assignment', hourlyAssignmentRec, hourlyMilestoneRec);
            //Draft_Revenue_Events__c hourlyDRE2 = QSI_TestDataHelper.createDraftRevenueEvents ('Assignment', hourlyAssignmentRec, hourlyMilestoneRec);

            RevPro_Staging__c hourlyRevPro = QSI_TestDataHelper.createRevProStaging (hourlyAssignmentRec.pse__Billable_Amount_In_Financials__c, hourlyMilestoneRec);
            system.debug('QSI_RevProToTimecardBatchTest.testHourlyRevProToTimecards - hourlyRevPro.Id: '+hourlyRevPro.Id);
            system.debug('QSI_RevProToTimecardBatchTest.testHourlyRevProToTimecards - hourlyRevPro.Name: '+hourlyRevPro.Name);
            system.debug('QSI_RevProToTimecardBatchTest.testHourlyRevProToTimecards - hourlyRevPro.QSI_Milestone__c: '+hourlyRevPro.QSI_Milestone__c);
            system.debug('QSI_RevProToTimecardBatchTest.testHourlyRevProToTimecards - hourlyRevPro.QSI_ReleaseAmount__c: '+hourlyRevPro.QSI_ReleaseAmount__c);

            hourlyDRE1.QSI_Release_Amount__c = hourlyDRE1.QSI_Release_Amount__c * 2;
            hourlyDRE1.QSI_Status__c = 'Final';
            hourlyDRE1.QSI_RevPro_Staging__c = hourlyRevPro.Id;
            updateDreList.add(hourlyDRE1);
            //hourlyDRE1.QSI_Status__c = 'Final';
            //hourlyDRE2.QSI_RevPro_Staging__c = hourlyRevPro.Id;
            //updateDreList.add(hourlyDRE2);
            update updateDreList;
            for (Draft_Revenue_Events__c updateDreRec : updateDreList) {
                system.debug('QSI_RevProToTimecardBatchTest.testHourlyRevProToTimecards - updateDreRec.Id: '+updateDreRec.Id);
                system.debug('QSI_RevProToTimecardBatchTest.testHourlyRevProToTimecards - updateDreRec.QSI_Assignment__c: '+updateDreRec.QSI_Assignment__c);
                system.debug('QSI_RevProToTimecardBatchTest.testHourlyRevProToTimecards - updateDreRec.QSI_Milestone__c: '+updateDreRec.QSI_Milestone__c);
                system.debug('QSI_RevProToTimecardBatchTest.testHourlyRevProToTimecards - updateDreRec.QSI_RevPro_Staging__c: '+updateDreRec.QSI_RevPro_Staging__c);
                system.debug('QSI_RevProToTimecardBatchTest.testHourlyRevProToTimecards - updateDreRec.QSI_SourceId__c: '+updateDreRec.QSI_SourceId__c);
                system.debug('QSI_RevProToTimecardBatchTest.testHourlyRevProToTimecards - updateDreRec.QSI_Source_Object__c: '+updateDreRec.QSI_Source_Object__c);
                system.debug('QSI_RevProToTimecardBatchTest.testHourlyRevProToTimecards - updateDreRec.QSI_Release_Amount__c: '+updateDreRec.QSI_Release_Amount__c);
                system.debug('QSI_RevProToTimecardBatchTest.testHourlyRevProToTimecards - updateDreRec.QSI_Status__c: '+updateDreRec.QSI_Status__c);
                draftRevenueEventIdSet.add(updateDreRec.Id);
            }
            
        }

        Test.startTest();
            Database.executebatch(new QSI_RevProToTimecardBatch(draftRevenueEventIdSet));
        Test.stopTest();

        List <pse__Timecard_Header__c> timecardList = [Select id, 
                                                              name, 
                                                              pse__Approved__c,
                                                              pse__Bill_Rate__c,
                                                              pse__Total_Hours__c,
                                                              pse__Total_Billable_Amount__c,
                                                              pse__Assignment__c,
                                                              pse__Milestone__c,
                                                              QSI_RevProStaging__c 
                                                         from pse__Timecard_Header__c
                                                        where QSI_RevProStaging__c != null];
        for (pse__Timecard_Header__c timecardRec : timecardList) {
            system.debug('QSI_RevProToTimecardBatchTest.testHourlyRevProToTimecards - timecardRec.Name: '+timecardRec.Name);
            system.debug('QSI_RevProToTimecardBatchTest.testHourlyRevProToTimecards - timecardRec.QSI_RevProStaging__c: '+timecardRec.QSI_RevProStaging__c);
            system.debug('QSI_RevProToTimecardBatchTest.testHourlyRevProToTimecards - timecardRec.pse__Approved__c: '+timecardRec.pse__Approved__c);
            system.debug('QSI_RevProToTimecardBatchTest.testHourlyRevProToTimecards - timecardRec.pse__Bill_Rate__c: '+timecardRec.pse__Bill_Rate__c);
            system.debug('QSI_RevProToTimecardBatchTest.testHourlyRevProToTimecards - timecardRec.pse__Total_Billable_Amount__c: '+timecardRec.pse__Total_Billable_Amount__c);
            system.debug('QSI_RevProToTimecardBatchTest.testHourlyRevProToTimecards - timecardRec.pse__Total_Hours__c: '+timecardRec.pse__Total_Hours__c);
            system.debug('QSI_RevProToTimecardBatchTest.testHourlyRevProToTimecards - timecardRec.pse__Assignment__c: '+timecardRec.pse__Assignment__c);
            system.debug('QSI_RevProToTimecardBatchTest.testHourlyRevProToTimecards - timecardRec.pse__Milestone__c: '+timecardRec.pse__Milestone__c);
        }
        system.assertEquals(2, timecardList.size());

    } 

    @isTest
    private static void testFixedFeeRevProToTimecards() {
        List<Draft_Revenue_Events__c> updateDreList = new List <Draft_Revenue_Events__c>();
        List <pse__Milestone__c> updateMilestoneList = new List <pse__Milestone__c>();
        Set<Id> draftRevenueEventIdSet = new Set<Id>();

        String FIXEDFEE = 'Fixed Fee';
        QSI_TestDataHelper.init();
        Account account = QSI_TestDataHelper.createAccount();
        Product2 fixedFeeProduct = QSI_TestDataHelper.createBaseBillingProduct(FIXEDFEE);
        Order fixedFeeOrder = QSI_TestDataHelper.createOrder(account);
        OrderItem fixedFeeOrderItem = QSI_TestDataHelper.createOrderItem(fixedFeeOrder,fixedFeeProduct);
    
        pse__Proj__c fixedPriceProject = QSI_TestDataHelper.createProject(false, 'Fixed Price');
        fixedPriceProject.QSI_Ahead_of_Paper__c = true;
        insert fixedPriceProject;

        User user = [SELECT Id, Name FROM User LIMIT 1];

        QSI_TestDataHelper.createPermissionControl(user.Id, true);
        
        System.runAs(user){
            pse__Milestone__c fixedFeeMilestoneRec    = QSI_TestDataHelper.createMilestone(true, fixedPriceProject);
            pse__Assignment__c fixedFeeAssignmentRec  = QSI_TestDataHelper.createAssignment(true, fixedFeeMilestoneRec);
            fixedFeeAssignmentRec.pse__Bill_Rate__c = 100;
            update fixedFeeAssignmentRec;
            fixedFeeMilestoneRec.QSI_Order__c         = fixedFeeOrder.id;
            fixedFeeMilestoneRec.QSI_Order_Product__c = fixedFeeOrderItem.id;
            fixedFeeMilestoneRec.QSIProduct__c        = fixedFeeProduct.id;
            updateMilestoneList.add(fixedFeeMilestoneRec);
            update updateMilestoneList;
            pse__Timecard_Header__c fixedFeeTimecard1 = QSI_TestDataHelper.createTimecard(true, fixedPriceProject, fixedFeeAssignmentRec);
            pse__Timecard_Header__c fixedFeeTimecard2 = QSI_TestDataHelper.createTimecard(true, fixedPriceProject, fixedFeeAssignmentRec);

            Draft_Revenue_Events__c fixedFeeDRE1 = QSI_TestDataHelper.createDraftRevenueEvents ('Milestone', null, fixedFeeMilestoneRec);
            //Draft_Revenue_Events__c fixedFeeDRE2 = QSI_TestDataHelper.createDraftRevenueEvents ('Milestone', null, fixedFeeMilestoneRec);

            RevPro_Staging__c fixedFeeRevPro = QSI_TestDataHelper.createRevProStaging (null, fixedFeeMilestoneRec);
            fixedFeeRevPro.QSI_ReleaseAmount__c = fixedFeeRevPro.QSI_ReleaseAmount__c * 2;
            update fixedFeeRevPro;
            system.debug('QSI_RevProToTimecardBatchTest.testFixedFeeRevProToTimecards - fixedFeeRevPro.Id: '+fixedFeeRevPro.Id);
            system.debug('QSI_RevProToTimecardBatchTest.testFixedFeeRevProToTimecards - fixedFeeRevPro.Name: '+fixedFeeRevPro.Name);
            system.debug('QSI_RevProToTimecardBatchTest.testFixedFeeRevProToTimecards - fixedFeeRevPro.QSI_Milestone__c: '+fixedFeeRevPro.QSI_Milestone__c);
            system.debug('QSI_RevProToTimecardBatchTest.testFixedFeeRevProToTimecards - fixedFeeRevPro.QSI_ReleaseAmount__c: '+fixedFeeRevPro.QSI_ReleaseAmount__c);

            fixedFeeDRE1.QSI_Release_Amount__c = fixedFeeDRE1.QSI_Release_Amount__c * 2;
            fixedFeeDRE1.QSI_Status__c = 'Final';
            fixedFeeDRE1.QSI_RevPro_Staging__c = fixedFeeRevPro.Id;
            updateDreList.add(fixedFeeDRE1);
            //fixedFeeDRE2.QSI_Status__c = 'Final';
            //fixedFeeDRE2.QSI_RevPro_Staging__c = fixedFeeRevPro.Id;
            //updateDreList.add(fixedFeeDRE2);
            update updateDreList;
            for (Draft_Revenue_Events__c updateDreRec : updateDreList) {
                system.debug('QSI_RevProToTimecardBatchTest.testFixedFeeRevProToTimecards - updateDreRec.Id: '+updateDreRec.Id);
                system.debug('QSI_RevProToTimecardBatchTest.testFixedFeeRevProToTimecards - updateDreRec.QSI_Assignment__c: '+updateDreRec.QSI_Assignment__c);
                system.debug('QSI_RevProToTimecardBatchTest.testFixedFeeRevProToTimecards - updateDreRec.QSI_Milestone__c: '+updateDreRec.QSI_Milestone__c);
                system.debug('QSI_RevProToTimecardBatchTest.testFixedFeeRevProToTimecards - updateDreRec.QSI_RevPro_Staging__c: '+updateDreRec.QSI_RevPro_Staging__c);
                system.debug('QSI_RevProToTimecardBatchTest.testFixedFeeRevProToTimecards - updateDreRec.QSI_SourceId__c: '+updateDreRec.QSI_SourceId__c);
                system.debug('QSI_RevProToTimecardBatchTest.testFixedFeeRevProToTimecards - updateDreRec.QSI_Source_Object__c: '+updateDreRec.QSI_Source_Object__c);
                system.debug('QSI_RevProToTimecardBatchTest.testFixedFeeRevProToTimecards - updateDreRec.QSI_Release_Amount__c: '+updateDreRec.QSI_Release_Amount__c);
                system.debug('QSI_RevProToTimecardBatchTest.testFixedFeeRevProToTimecards - updateDreRec.QSI_Status__c: '+updateDreRec.QSI_Status__c);
                draftRevenueEventIdSet.add(updateDreRec.Id);
            }
            
        }

        Test.startTest();
            Database.executebatch(new QSI_RevProToTimecardBatch(draftRevenueEventIdSet));
        Test.stopTest();

        List <pse__Timecard_Header__c> timecardList = [Select id, 
                                                              name, 
                                                              pse__Approved__c,
                                                              pse__Bill_Rate__c,
                                                              pse__Total_Hours__c,
                                                              pse__Total_Billable_Amount__c,
                                                              pse__Assignment__c,
                                                              pse__Milestone__c,
                                                              QSI_RevProStaging__c 
                                                         from pse__Timecard_Header__c
                                                        where QSI_RevProStaging__c != null];
        for (pse__Timecard_Header__c timecardRec : timecardList) {
            system.debug('QSI_RevProToTimecardBatchTest.testFixedFeeRevProToTimecards - timecardRec.Name: '+timecardRec.Name);
            system.debug('QSI_RevProToTimecardBatchTest.testFixedFeeRevProToTimecards - timecardRec.QSI_RevProStaging__c: '+timecardRec.QSI_RevProStaging__c);
            system.debug('QSI_RevProToTimecardBatchTest.testFixedFeeRevProToTimecards - timecardRec.pse__Approved__c: '+timecardRec.pse__Approved__c);
            system.debug('QSI_RevProToTimecardBatchTest.testFixedFeeRevProToTimecards - timecardRec.pse__Bill_Rate__c: '+timecardRec.pse__Bill_Rate__c);
            system.debug('QSI_RevProToTimecardBatchTest.testFixedFeeRevProToTimecards - timecardRec.pse__Total_Billable_Amount__c: '+timecardRec.pse__Total_Billable_Amount__c);
            system.debug('QSI_RevProToTimecardBatchTest.testFixedFeeRevProToTimecards - timecardRec.pse__Total_Hours__c: '+timecardRec.pse__Total_Hours__c);
            system.debug('QSI_RevProToTimecardBatchTest.testFixedFeeRevProToTimecards - timecardRec.pse__Assignment__c: '+timecardRec.pse__Assignment__c);
            system.debug('QSI_RevProToTimecardBatchTest.testFixedFeeRevProToTimecards - timecardRec.pse__Milestone__c: '+timecardRec.pse__Milestone__c);
        }
        system.assertEquals(2, timecardList.size());

    } 
    @isTest
    private static void testNoTimecardsFound() {
        List<Draft_Revenue_Events__c> updateDreList = new List <Draft_Revenue_Events__c>();
        List <pse__Milestone__c> updateMilestoneList = new List <pse__Milestone__c>();
        Set<Id> draftRevenueEventIdSet = new Set<Id>();

        String FIXEDFEE = 'Fixed Fee';
        QSI_TestDataHelper.init();
        Account account = QSI_TestDataHelper.createAccount();
        Product2 fixedFeeProduct = QSI_TestDataHelper.createBaseBillingProduct(FIXEDFEE);
        Order fixedFeeOrder = QSI_TestDataHelper.createOrder(account);
        OrderItem fixedFeeOrderItem = QSI_TestDataHelper.createOrderItem(fixedFeeOrder,fixedFeeProduct);
    
        pse__Proj__c fixedPriceProject = QSI_TestDataHelper.createProject(false, 'Fixed Price');
        fixedPriceProject.QSI_Ahead_of_Paper__c = true;
        insert fixedPriceProject;

        User user = [SELECT Id, Name FROM User LIMIT 1];

        QSI_TestDataHelper.createPermissionControl(user.Id, true);
        
        System.runAs(user){
            pse__Milestone__c fixedFeeMilestoneRec    = QSI_TestDataHelper.createMilestone(true, fixedPriceProject);
            pse__Assignment__c fixedFeeAssignmentRec  = QSI_TestDataHelper.createAssignment(true, fixedFeeMilestoneRec);
            fixedFeeAssignmentRec.pse__Bill_Rate__c = 100;
            update fixedFeeAssignmentRec;
            fixedFeeMilestoneRec.QSI_Order__c         = fixedFeeOrder.id;
            fixedFeeMilestoneRec.QSI_Order_Product__c = fixedFeeOrderItem.id;
            fixedFeeMilestoneRec.QSIProduct__c        = fixedFeeProduct.id;
            updateMilestoneList.add(fixedFeeMilestoneRec);
            update updateMilestoneList;
            pse__Timecard_Header__c fixedFeeTimecard1 = QSI_TestDataHelper.createTimecard(true, fixedPriceProject, fixedFeeAssignmentRec);
            pse__Timecard_Header__c fixedFeeTimecard2 = QSI_TestDataHelper.createTimecard(true, fixedPriceProject, fixedFeeAssignmentRec);

            Draft_Revenue_Events__c fixedFeeDRE1 = QSI_TestDataHelper.createDraftRevenueEvents ('Milestone', null, fixedFeeMilestoneRec);

            RevPro_Staging__c fixedFeeRevPro = QSI_TestDataHelper.createRevProStaging (null, fixedFeeMilestoneRec);
            fixedFeeRevPro.QSI_ReleaseAmount__c = 1;
            update fixedFeeRevPro;

            fixedFeeDRE1.QSI_Release_Amount__c = 1;
            fixedFeeDRE1.QSI_Status__c = 'Final';
            fixedFeeDRE1.QSI_RevPro_Staging__c = fixedFeeRevPro.Id;
            updateDreList.add(fixedFeeDRE1);
            update updateDreList;
            for (Draft_Revenue_Events__c updateDreRec : updateDreList) {
                system.debug('QSI_RevProToTimecardBatchTest.testNoTimecardsFound - updateDreRec.Id: '+updateDreRec.Id);
                system.debug('QSI_RevProToTimecardBatchTest.testNoTimecardsFound - updateDreRec.QSI_Assignment__c: '+updateDreRec.QSI_Assignment__c);
                system.debug('QSI_RevProToTimecardBatchTest.testNoTimecardsFound - updateDreRec.QSI_Milestone__c: '+updateDreRec.QSI_Milestone__c);
                system.debug('QSI_RevProToTimecardBatchTest.testNoTimecardsFound - updateDreRec.QSI_RevPro_Staging__c: '+updateDreRec.QSI_RevPro_Staging__c);
                system.debug('QSI_RevProToTimecardBatchTest.testNoTimecardsFound - updateDreRec.QSI_SourceId__c: '+updateDreRec.QSI_SourceId__c);
                system.debug('QSI_RevProToTimecardBatchTest.testNoTimecardsFound - updateDreRec.QSI_Source_Object__c: '+updateDreRec.QSI_Source_Object__c);
                system.debug('QSI_RevProToTimecardBatchTest.testNoTimecardsFound - updateDreRec.QSI_Release_Amount__c: '+updateDreRec.QSI_Release_Amount__c);
                system.debug('QSI_RevProToTimecardBatchTest.testNoTimecardsFound - updateDreRec.QSI_Status__c: '+updateDreRec.QSI_Status__c);
                draftRevenueEventIdSet.add(updateDreRec.Id);
            }
            
        }

        Test.startTest();
            QSI_RevProToTimecardBatch revProToTimecardBatch = new QSI_RevProToTimecardBatch(draftRevenueEventIdSet);
            Database.executebatch(revProToTimecardBatch);
        Test.stopTest();

        List <pse__Timecard_Header__c> timecardList = [Select id, 
                                                              name, 
                                                              pse__Approved__c,
                                                              pse__Bill_Rate__c,
                                                              pse__Total_Hours__c,
                                                              pse__Total_Billable_Amount__c,
                                                              pse__Assignment__c,
                                                              pse__Milestone__c,
                                                              QSI_RevProStaging__c 
                                                         from pse__Timecard_Header__c
                                                        where QSI_RevProStaging__c = null];
        for (pse__Timecard_Header__c timecardRec : timecardList) {
            system.debug('QSI_RevProToTimecardBatchTest.testNoTimecardsFound - timecardRec.Name: '+timecardRec.Name);
            system.debug('QSI_RevProToTimecardBatchTest.testNoTimecardsFound - timecardRec.QSI_RevProStaging__c: '+timecardRec.QSI_RevProStaging__c);
            system.debug('QSI_RevProToTimecardBatchTest.testNoTimecardsFound - timecardRec.pse__Approved__c: '+timecardRec.pse__Approved__c);
            system.debug('QSI_RevProToTimecardBatchTest.testNoTimecardsFound - timecardRec.pse__Bill_Rate__c: '+timecardRec.pse__Bill_Rate__c);
            system.debug('QSI_RevProToTimecardBatchTest.testNoTimecardsFound - timecardRec.pse__Total_Billable_Amount__c: '+timecardRec.pse__Total_Billable_Amount__c);
            system.debug('QSI_RevProToTimecardBatchTest.testNoTimecardsFound - timecardRec.pse__Total_Hours__c: '+timecardRec.pse__Total_Hours__c);
            system.debug('QSI_RevProToTimecardBatchTest.testNoTimecardsFound - timecardRec.pse__Assignment__c: '+timecardRec.pse__Assignment__c);
            system.debug('QSI_RevProToTimecardBatchTest.testNoTimecardsFound - timecardRec.pse__Milestone__c: '+timecardRec.pse__Milestone__c);
        }
        system.assertEquals(2, timecardList.size());

    } 

    @isTest
    private static void testForceErrorProToTimecards() {
        List<Draft_Revenue_Events__c> updateDreList = new List <Draft_Revenue_Events__c>();
        List <pse__Milestone__c> updateMilestoneList = new List <pse__Milestone__c>();
        Set<Id> draftRevenueEventIdSet = new Set<Id>();

        String HOURLY = 'Hourly';
        String FIXEDFEE = 'Fixed Fee';
        QSI_TestDataHelper.init();
        Account account = QSI_TestDataHelper.createAccount();
        Product2 hourlyProduct = QSI_TestDataHelper.createBaseBillingProduct(HOURLY);
        Order hourlyOrder = QSI_TestDataHelper.createOrder(account);
        OrderItem hourlyOrderItem  = QSI_TestDataHelper.createOrderItem(hourlyOrder,hourlyProduct);
    
        pse__Proj__c timeAndMeterialsProject = QSI_TestDataHelper.createProject(false, 'Time and Materials');
        timeAndMeterialsProject.QSI_Ahead_of_Paper__c = true;
        insert timeAndMeterialsProject;

        User user = [SELECT Id, Name FROM User LIMIT 1];

        QSI_TestDataHelper.createPermissionControl(user.Id, true);
        
        System.runAs(user){
            pse__Milestone__c hourlyMilestoneRec      = QSI_TestDataHelper.createMilestone(true, timeAndMeterialsProject);
            pse__Assignment__c hourlyAssignmentRec    = QSI_TestDataHelper.createAssignment(true, hourlyMilestoneRec);
            hourlyAssignmentRec.pse__Bill_Rate__c = 100;
            update hourlyAssignmentRec;
            hourlyMilestoneRec.QSI_Order__c           = hourlyOrder.id;
            hourlyMilestoneRec.QSI_Order_Product__c   = hourlyOrderItem.id;
            hourlyMilestoneRec.QSIProduct__c          = hourlyProduct.id;
            updateMilestoneList.add(hourlyMilestoneRec);
            update updateMilestoneList;
            pse__Timecard_Header__c hourlyTimecard1 = QSI_TestDataHelper.createTimecard(true, timeAndMeterialsProject, hourlyAssignmentRec);
            pse__Timecard_Header__c hourlyTimecard2 = QSI_TestDataHelper.createTimecard(true, timeAndMeterialsProject, hourlyAssignmentRec);

            Draft_Revenue_Events__c hourlyDRE1 = QSI_TestDataHelper.createDraftRevenueEvents ('Assignment', hourlyAssignmentRec, hourlyMilestoneRec);
            //Draft_Revenue_Events__c hourlyDRE2 = QSI_TestDataHelper.createDraftRevenueEvents ('Assignment', hourlyAssignmentRec, hourlyMilestoneRec);

            RevPro_Staging__c hourlyRevPro = QSI_TestDataHelper.createRevProStaging (hourlyAssignmentRec.pse__Billable_Amount_In_Financials__c, hourlyMilestoneRec);
            system.debug('QSI_RevProToTimecardBatchTest.testForceErrorProToTimecards - hourlyRevPro.Id: '+hourlyRevPro.Id);
            system.debug('QSI_RevProToTimecardBatchTest.testForceErrorProToTimecards - hourlyRevPro.Name: '+hourlyRevPro.Name);
            system.debug('QSI_RevProToTimecardBatchTest.testForceErrorProToTimecards - hourlyRevPro.QSI_Milestone__c: '+hourlyRevPro.QSI_Milestone__c);
            system.debug('QSI_RevProToTimecardBatchTest.testForceErrorProToTimecards - hourlyRevPro.QSI_ReleaseAmount__c: '+hourlyRevPro.QSI_ReleaseAmount__c);

            hourlyDRE1.QSI_Release_Amount__c = hourlyDRE1.QSI_Release_Amount__c * 2;
            hourlyDRE1.QSI_Status__c = 'Final';
            hourlyDRE1.QSI_RevPro_Staging__c = hourlyRevPro.Id;
            updateDreList.add(hourlyDRE1);
            //hourlyDRE1.QSI_Status__c = 'Final';
            //hourlyDRE2.QSI_RevPro_Staging__c = hourlyRevPro.Id;
            //updateDreList.add(hourlyDRE2);
            update updateDreList;
            for (Draft_Revenue_Events__c updateDreRec : updateDreList) {
                system.debug('QSI_RevProToTimecardBatchTest.testForceErrorProToTimecards - updateDreRec.Id: '+updateDreRec.Id);
                system.debug('QSI_RevProToTimecardBatchTest.testForceErrorProToTimecards - updateDreRec.QSI_Assignment__c: '+updateDreRec.QSI_Assignment__c);
                system.debug('QSI_RevProToTimecardBatchTest.testForceErrorProToTimecards - updateDreRec.QSI_Milestone__c: '+updateDreRec.QSI_Milestone__c);
                system.debug('QSI_RevProToTimecardBatchTest.testForceErrorProToTimecards - updateDreRec.QSI_RevPro_Staging__c: '+updateDreRec.QSI_RevPro_Staging__c);
                system.debug('QSI_RevProToTimecardBatchTest.testForceErrorProToTimecards - updateDreRec.QSI_SourceId__c: '+updateDreRec.QSI_SourceId__c);
                system.debug('QSI_RevProToTimecardBatchTest.testForceErrorProToTimecards - updateDreRec.QSI_Source_Object__c: '+updateDreRec.QSI_Source_Object__c);
                system.debug('QSI_RevProToTimecardBatchTest.testForceErrorProToTimecards - updateDreRec.QSI_Release_Amount__c: '+updateDreRec.QSI_Release_Amount__c);
                system.debug('QSI_RevProToTimecardBatchTest.testForceErrorProToTimecards - updateDreRec.QSI_Status__c: '+updateDreRec.QSI_Status__c);
                draftRevenueEventIdSet.add(updateDreRec.Id);
            }
            
        }

        Test.startTest();
            QSI_RevProToTimecardBatch revProToTimecardBatch = new QSI_RevProToTimecardBatch(draftRevenueEventIdSet);
            revProToTimecardBatch.FORCE_ERROR = true;
            Database.executebatch(revProToTimecardBatch);
        Test.stopTest();

        List <pse__Timecard_Header__c> timecardList = [Select id, 
                                                              name, 
                                                              pse__Approved__c,
                                                              pse__Bill_Rate__c,
                                                              pse__Total_Hours__c,
                                                              pse__Total_Billable_Amount__c,
                                                              pse__Assignment__c,
                                                              pse__Milestone__c,
                                                              QSI_RevProStaging__c 
                                                         from pse__Timecard_Header__c];
                                                        //where QSI_RevProStaging__c != null];
        for (pse__Timecard_Header__c timecardRec : timecardList) {
            system.debug('QSI_RevProToTimecardBatchTest.testForceErrorProToTimecards - timecardRec.Name: '+timecardRec.Name);
            system.debug('QSI_RevProToTimecardBatchTest.testForceErrorProToTimecards - timecardRec.QSI_RevProStaging__c: '+timecardRec.QSI_RevProStaging__c);
            system.debug('QSI_RevProToTimecardBatchTest.testForceErrorProToTimecards - timecardRec.pse__Approved__c: '+timecardRec.pse__Approved__c);
            system.debug('QSI_RevProToTimecardBatchTest.testForceErrorProToTimecards - timecardRec.pse__Bill_Rate__c: '+timecardRec.pse__Bill_Rate__c);
            system.debug('QSI_RevProToTimecardBatchTest.testForceErrorProToTimecards - timecardRec.pse__Total_Billable_Amount__c: '+timecardRec.pse__Total_Billable_Amount__c);
            system.debug('QSI_RevProToTimecardBatchTest.testForceErrorProToTimecards - timecardRec.pse__Total_Hours__c: '+timecardRec.pse__Total_Hours__c);
            system.debug('QSI_RevProToTimecardBatchTest.testForceErrorProToTimecards - timecardRec.pse__Assignment__c: '+timecardRec.pse__Assignment__c);
            system.debug('QSI_RevProToTimecardBatchTest.testForceErrorProToTimecards - timecardRec.pse__Milestone__c: '+timecardRec.pse__Milestone__c);
        }
        //system.assertEquals(2, timecardList.size());

    } 

}