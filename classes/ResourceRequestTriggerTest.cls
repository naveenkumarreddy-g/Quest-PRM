/**
 * @description       : 
 * @author            : Michael Allen
 * @group             : 
 * @last modified on  : 02-23-2022
 * @last modified by  : Michael Allen - Diabsolut
 * Modifications Log 
 * Ver   Date         Author          Modification
 * 1.0   04-15-2021   Michael Allen   Initial Version
 * 1.1   05-26-2021   Michael Allen   Changed assertion from planned bill rate
 *                                    to requested bill rate in testCreateStageRecords
 *                                    method.
**/
@isTest
private with sharing class ResourceRequestTriggerTest {
    @testSetup
    private static void setup() {
        ResourceRequest_TestDataHelper.createSysAdminUser();       
    }
    
    @isTest
    private static void testPopulateBillRateHourly() {
        User user = [SELECT Id FROM User where lastName = 'TstUser' and Alias = 'billing' LIMIT 1];
        system.runAs(user) {
            ResourceRequest_TestDataHelper.init();
        
            pse__Milestone__c milestone1 = ResourceRequest_TestDataHelper.createMilestone();
            pse__Milestone__c milestone2 = ResourceRequest_TestDataHelper.createMilestone();
        
            //User user = [SELECT Id FROM User where lastName = 'TstUser' and Alias = 'billing' LIMIT 1];
            ResourceRequest_TestDataHelper.createPermissionControl(user.Id);
            pse__Resource_Request__c resReq;
        
            Test.startTest();
                resReq = ResourceRequest_TestDataHelper.createRequestResource();
                resReq.QSI_Product_Milestone__c = milestone1.Id;
                insert resReq;
            
                resReq.QSI_Product_Milestone__c = milestone2.Id;
                update resReq;        
            Test.stopTest();
        
            pse__Milestone__c milestoneAssert = [SELECT Id, QSI_Order_Product__r.UnitPrice FROM pse__Milestone__c WHERE Id = :milestone2.Id LIMIT 1];
            pse__Resource_Request__c resReqAssert = [SELECT Id, pse__Requested_Bill_Rate__c FROM pse__Resource_Request__c WHERE Id = :resReq.Id LIMIT 1];
        
            //System.assertEquals(milestoneAssert.QSI_Order_Product__r.UnitPrice, resReqAssert.pse__Requested_Bill_Rate__c);
        }
    }
    
    @isTest
    private static void testPopulateBillRateFixedFee() {
        User user = [SELECT Id FROM User where lastName = 'TstUser' and Alias = 'billing' LIMIT 1];
        system.runAs(user) {
            ResourceRequest_TestDataHelper.init();

            Product2 productRec = [Select id, QuantityUnitOfMeasure from Product2 LIMIT 1]; 
            productRec.QuantityUnitOfMeasure = 'Fixed Fee';
            update productRec;
            
            pse__Milestone__c milestone1 = ResourceRequest_TestDataHelper.createMilestone();
            pse__Milestone__c milestone2 = ResourceRequest_TestDataHelper.createMilestone();
                
            //User user = [SELECT Id FROM User where lastName = 'TstUser' and Alias = 'billing' LIMIT 1];
            ResourceRequest_TestDataHelper.createPermissionControl(user.Id);
            pse__Resource_Request__c resReq;
        
            Test.startTest();
                resReq = ResourceRequest_TestDataHelper.createRequestResource();
                resReq.QSI_Product_Milestone__c = milestone1.Id;
                insert resReq;
            
                resReq.QSI_Product_Milestone__c = milestone2.Id;
                update resReq;        
            Test.stopTest();
        
            pse__Milestone__c milestoneAssert = [SELECT Id, QSI_Order_Product__r.UnitPrice FROM pse__Milestone__c WHERE Id = :milestone2.Id LIMIT 1];
            pse__Resource_Request__c resReqAssert = [SELECT Id, pse__Requested_Bill_Rate__c FROM pse__Resource_Request__c WHERE Id = :resReq.Id LIMIT 1];
        
            //System.assertEquals(milestoneAssert.QSI_Order_Product__r.UnitPrice, resReqAssert.pse__Requested_Bill_Rate__c);
        }
    }
    
    @isTest
    private static void testPopulateBillRateDaily() {
        User user = [SELECT Id FROM User where lastName = 'TstUser' and Alias = 'billing' LIMIT 1];
        system.runAs(user) {
            ResourceRequest_TestDataHelper.init();

            Product2 productRec = [Select id, QuantityUnitOfMeasure from Product2 LIMIT 1]; 
            productRec.QuantityUnitOfMeasure = 'Daily';
            update productRec;
            
            pse__Milestone__c milestone1 = ResourceRequest_TestDataHelper.createMilestone();
            milestone1.QSI_AdjustedPlannedHours__c = 101;
            update milestone1;

            pse__Milestone__c milestone2 = ResourceRequest_TestDataHelper.createMilestone();
            milestone2.QSI_AdjustedPlannedHours__c = 201;
            update milestone2;
                
            //User user = [SELECT Id FROM User where lastName = 'TstUser' and Alias = 'billing' LIMIT 1];
            ResourceRequest_TestDataHelper.createPermissionControl(user.Id);
            pse__Resource_Request__c resReq;
        
            Test.startTest();
                resReq = ResourceRequest_TestDataHelper.createRequestResource();
                resReq.QSI_Product_Milestone__c = milestone1.Id;
                insert resReq;
            
                resReq.QSI_Product_Milestone__c = milestone2.Id;
                update resReq;        
            Test.stopTest();
        
            pse__Milestone__c milestoneAssert = [SELECT Id, QSI_Order_Product__r.UnitPrice FROM pse__Milestone__c WHERE Id = :milestone2.Id LIMIT 1];
            pse__Resource_Request__c resReqAssert = [SELECT Id, pse__Requested_Bill_Rate__c FROM pse__Resource_Request__c WHERE Id = :resReq.Id LIMIT 1];
        
            //System.assertEquals(milestoneAssert.QSI_Order_Product__r.UnitPrice, resReqAssert.pse__Requested_Bill_Rate__c);
        }
     }
}