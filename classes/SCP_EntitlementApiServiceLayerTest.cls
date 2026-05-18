@IsTest
public with sharing class SCP_EntitlementApiServiceLayerTest {

    @TestSetup
    static void setupData(){
        
        SCP_TestDataFactory.createTriggerSwitches();
        SCP_TestDataFactory.createServerUrls();
        List<Support_Product__c> supportProducts = SCP_TestDataFactory.createSupportProducts();
        
        List<Account> accounts = SCP_TestDataFactory.getAccounts('Entitlement API Test', 2, true);
        Account acct = accounts[0];

        List<Contact> contacts = SCP_TestDataFactory.getContacts(acct.Id, 'EntitlementAPI', 'Case Contact', 'EntitlementAPI.requestor@email.trash', '800111222', 1, true);
        Contact cnt = contacts[0];
        
        Trigger_Switch__c ts = new Trigger_Switch__c(Name='CaseTrigger', Trigger_Function__c=false);
        insert ts;
        List<Case> cases = SCP_TestDataFactory.getTechnicalSupportCases(acct.Id, cnt.Id, 'API Test Case', 'Test Case Created In API', 'en_US', 'web', 'Level 1', 5, true);
        delete ts;
        
        List<Product2> prods = SCP_TestDataFactory.getProducts(1, true);
        Product2 prod = prods[0];

        SCP_TestDataFactory.getAssets(acct.Id, cnt.Id, prod.Id, 1, true);

        Group testGroup = new Group(Name=CaseTriggerHandler.QUEUE_API_TSE, Type='Queue');
        insert testGroup;

        System.runAs(new User(Id=UserInfo.getUserId()))
        {
            QueuesObject testQueue = new QueueSObject(QueueID = testGroup.id, SObjectType = 'Case');
            insert testQueue;
        }
    }

    /**************************************************************************
    *                   Check Entitlement Tests
    ***************************************************************************/
    @isTest 
    static void EntitlementApiServiceLayer_PassWithAsset_Test() {

        DateTime commitTime = DateTime.now().addHours(3);
        String region = 'AMER';
        String supportLevel = 'JJSupportLevel';
        Asset asset = [SELECT Id, Siebel_Row_Id__c FROM Asset LIMIT 1];

        SCP_EntitlementApiDomain.EntitlementCheckResponseDto passResponse = new SCP_EntitlementApiDomain.EntitlementCheckResponseDto();
        passResponse.CommitTime = commitTime;
        passResponse.Entitled = true;
        passResponse.Region = region;
        passResponse.SupportLevel = supportLevel;
        passResponse.UpdatedAssetId = asset.Siebel_Row_Id__c;
        passResponse.Status = 'Not used status';

        String response = JSON.serialize(passResponse);
        Integer statusCode = 200;
        String status = 'Complete';

        Case cse = [SELECT Id FROM Case LIMIT 1];

        SCP_SingleRequestCalloutMock entitlementCheckResponse = new SCP_SingleRequestCalloutMock(statusCode,status,response,null);

        Test.startTest();
            Test.setMock(HttpCalloutMock.class, entitlementCheckResponse);
            cse = SCP_EntitlementApiServiceLayer.checkEntitlement(cse.Id, false);
        Test.stopTest();

        System.assertNotEquals(cse, null, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiServiceLayer_Pass_Test: Case is null');
        System.assertEquals(cse.SCP_SLA_Commit_To__c, commitTime, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiServiceLayer_Pass_Test.SCP_SLA_Commit_To__c');
        System.assertEquals(cse.SCP_Entitlement_Status__c, CaseTriggerHandler.ENTITLEMENTSTATUS_TRUE, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiServiceLayer_Pass_Test.SCP_Entitlement_Status__c');
        System.assertEquals(cse.SCP_Entitlement_Region__c, region, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiServiceLayer_Pass_Test.SCP_Entitlement_Region__c');
        System.assertEquals(cse.SCP_Entitlement_Level__c, supportLevel, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiServiceLayer_Pass_Test.SCP_Entitlement_Level__c');
        System.assertEquals(cse.AssetId, asset.Id, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiServiceLayer_Pass_Test.AssetId');
    }

    @isTest 
    static void EntitlementApiServiceLayer_PassWithMissingAsset_Test() {

        DateTime commitTime = DateTime.now().addHours(3);
        String region = 'AMER';
        String supportLevel = 'JJSupportLevel';
        Asset asset = [SELECT Id, Siebel_Row_Id__c FROM Asset LIMIT 1];

        SCP_EntitlementApiDomain.EntitlementCheckResponseDto passResponse = new SCP_EntitlementApiDomain.EntitlementCheckResponseDto();
        passResponse.CommitTime = commitTime;
        passResponse.Entitled = true;
        passResponse.Region = region;
        passResponse.SupportLevel = supportLevel;
        passResponse.UpdatedAssetId = 'FAKE ASSET Name';
        passResponse.Status = 'Not used status';

        String response = JSON.serialize(passResponse);
        Integer statusCode = 200;
        String status = 'Complete';

        Case cse = [SELECT Id FROM Case LIMIT 1];

        SCP_SingleRequestCalloutMock entitlementCheckResponse = new SCP_SingleRequestCalloutMock(statusCode,status,response,null);

        Test.startTest();
            Test.setMock(HttpCalloutMock.class, entitlementCheckResponse);
            cse = SCP_EntitlementApiServiceLayer.checkEntitlement(cse.Id, false);
        Test.stopTest();

        System.assertNotEquals(cse, null, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiServiceLayer_Pass_Test: Case is null');
        System.assertEquals(cse.SCP_SLA_Commit_To__c, commitTime, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiServiceLayer_Pass_Test.SCP_SLA_Commit_To__c');
        System.assertEquals(cse.SCP_Entitlement_Status__c, CaseTriggerHandler.ENTITLEMENTSTATUS_TRUE, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiServiceLayer_Pass_Test.SCP_Entitlement_Status__c');
        System.assertEquals(cse.SCP_Entitlement_Region__c, region, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiServiceLayer_Pass_Test.SCP_Entitlement_Region__c');
        System.assertEquals(cse.SCP_Entitlement_Level__c, supportLevel, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiServiceLayer_Pass_Test.SCP_Entitlement_Level__c');
        System.assertEquals(cse.AssetId, null, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiServiceLayer_Pass_Test.AssetId');
    }

    @isTest 
    static void EntitlementApiServiceLayer_PassHardTypeFail_Test() {

        String hardFailType = 'Trial';

        SCP_EntitlementApiDomain.EntitlementCheckResponseDto passResponse = new SCP_EntitlementApiDomain.EntitlementCheckResponseDto();
        passResponse.Entitled = false;
        passResponse.HardFailType = hardFailType;
        passResponse.Status = 'Failed status';

        String response = JSON.serialize(passResponse);
        Integer statusCode = 200;
        String status = 'Complete';

        SCP_SingleRequestCalloutMock entitlementCheckResponse = new SCP_SingleRequestCalloutMock(statusCode,status,response,null);
        Case cse = [SELECT Id, AccountId FROM Case LIMIT 1];
        Account acc = [SELECT Id FROM Account Where Id != :cse.AccountId];
        cse.SCP_End_User_Account__c = acc.Id;
        update cse;

        Test.startTest();
            Test.setMock(HttpCalloutMock.class, entitlementCheckResponse);
            cse = SCP_EntitlementApiServiceLayer.checkEntitlement(cse.Id, false);
        Test.stopTest();

        System.assertNotEquals(cse, null, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiServiceLayer_Pass_Test: Case is null');
        System.assertEquals(cse.SCP_Hard_Fail_Type__c, hardFailType, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiServiceLayer_Pass_Test.SCP_SLA_Commit_To__c');
        System.assertEquals(cse.SCP_Entitlement_Status__c, CaseTriggerHandler.ENTITLEMENTSTATUS_False, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiServiceLayer_Pass_Test.SCP_Entitlement_Status__c');
    }

    @isTest 
    static void EntitlementApiServiceLayer_FailBadCaseId_Test() {

        Test.startTest();
            Boolean passedTest;
            try {

                Case cse = SCP_EntitlementApiServiceLayer.checkEntitlement(Id.valueOf('001xa000003DIlo'), false);
                passedTest = false;
            } catch (SCP_EntitlementApiDomain.ApiException e) {
                passedTest = true;
                System.assert(e.getMessage().contains('SCP_EntitlementApiDomain.generateEntitlementCheckDto'), 'Correct error not caught');
            }
        Test.stopTest();

        System.assert(passedTest, 'Did not fail in not getting a case');
    }

    @isTest 
    static void EntitlementApiServiceLayer_FailBadRegion_Test() {

        DateTime commitTime = DateTime.now().addHours(3);
        String region = 'JJFAkeRegion';
        String supportLevel = 'JJSupportLevel';
        Asset asset = [SELECT Id, Siebel_Row_Id__c FROM Asset LIMIT 1];

        SCP_EntitlementApiDomain.EntitlementCheckResponseDto passResponse = new SCP_EntitlementApiDomain.EntitlementCheckResponseDto();
        passResponse.CommitTime = commitTime;
        passResponse.Entitled = true;
        passResponse.Region = region;
        passResponse.SupportLevel = supportLevel;
        passResponse.UpdatedAssetId = asset.Siebel_Row_Id__c;
        passResponse.Status = 'Not used status';

        Case cse = [SELECT Id FROM Case LIMIT 1];

        String response = JSON.serialize(passResponse);
        Integer statusCode = 200;
        String status = 'Complete';

        SCP_SingleRequestCalloutMock entitlementCheckResponse = new SCP_SingleRequestCalloutMock(statusCode,status,response,null);

        Test.startTest();
            Boolean passedTest;
            try {
                Test.setMock(HttpCalloutMock.class, entitlementCheckResponse);

                cse = SCP_EntitlementApiServiceLayer.checkEntitlement(cse.Id, true);
                passedTest = false;

            } catch (Exception e) {
                passedTest = true;
            }
            
        Test.stopTest();
        
        System.assert(passedTest, 'Did not fail in updating a wrong field value for region picklist');

        List<Integration_Log__c> iLogs = [SELECT Id FROM Integration_Log__c];
        System.assert(iLogs.size() > 0, 'Integration logs should have been created');
    }

    @isTest 
    static void EntitlementApiServiceLayer_FailMissingCaseFields_Test() {

        Case cse = [SELECT Id FROM Case LIMIT 1];
        cse.SCP_Support_Product__c = null;
        cse.Support_Sub_Product_Module__c = null;
        cse.Support_Sub_Product__c = null;
        cse.Support_Product_Version__c = null;
        update cse;

        Test.startTest();
            Boolean passedTest;
            try {
                cse = SCP_EntitlementApiServiceLayer.checkEntitlement(cse.Id, false);
                passedTest = false;
            } catch (SCP_EntitlementApiDomain.ApiException e) {
                passedTest = true;
                System.assert(e.getMessage().contains('SCP_EntitlementApiDomain.EntitlementCheckDto.validate'), 'Correct error not caught');
            }
        Test.stopTest();

        System.assert(passedTest, 'Did not fail in noting missing fields');
    }

    @isTest 
    static void EntitlementApiServiceLayer_FailHttpCall_Test() {

        Case cse = [SELECT Id FROM Case LIMIT 1];
        Integer statusCode = 400;
        String status = 'Complete';

        SCP_SingleRequestCalloutMock entitlementCheckResponse = new SCP_SingleRequestCalloutMock(statusCode,status,'',null);

        Test.startTest();
        Boolean passedTest;
            try {
                Test.setMock(HttpCalloutMock.class, entitlementCheckResponse);
                cse = SCP_EntitlementApiServiceLayer.checkEntitlement(cse.Id, false);
                passedTest = false;
            } catch (SCP_Utilities.ApiException e) {
                passedTest = true;
                System.assert(e.getMessage().contains('SCP_Utilities.makeHttpCall'), 'Correct error not caught');
            }
        Test.stopTest();

        System.assert(passedTest, 'Did not fail in making HTTP Call');
    }

    @isTest 
    static void EntitlementApiServiceLayer_Future_Pass_Test() {

        DateTime commitTime = DateTime.now().addHours(3);
        String region = 'AMER';
        String supportLevel = 'JJSupportLevel';
        Asset asset = [SELECT Id, Siebel_Row_Id__c FROM Asset LIMIT 1];

        SCP_EntitlementApiDomain.EntitlementCheckResponseDto passResponse = new SCP_EntitlementApiDomain.EntitlementCheckResponseDto();
        passResponse.CommitTime = commitTime;
        passResponse.Entitled = true;
        passResponse.Region = region;
        passResponse.SupportLevel = supportLevel;
        passResponse.UpdatedAssetId = asset.Siebel_Row_Id__c;
        passResponse.Status = 'Not used status';

        Case cse = [SELECT Id FROM Case LIMIT 1];

        String response = JSON.serialize(passResponse);
        Integer statusCode = 200;
        String status = 'Complete';

        SCP_SingleRequestCalloutMock entitlementCheckResponse = new SCP_SingleRequestCalloutMock(statusCode,status,response,null);

        Test.startTest();
            Test.setMock(HttpCalloutMock.class, entitlementCheckResponse);
            Set<Id> caseIds = new Set<Id> {cse.Id};
            SCP_EntitlementApiServiceLayer.checkEntitlementFuture(caseIds);
        Test.stopTest();
        
        cse = [SELECT Id, SCP_SLA_Commit_To__c, SCP_Entitlement_Status__c, SCP_Entitlement_Region__c, SCP_Entitlement_Level__c, AssetId
                FROM Case 
                LIMIT 1];

        System.assertNotEquals(cse, null, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiServiceLayer_Pass_Test: Case is null');
        System.assertEquals(cse.SCP_SLA_Commit_To__c, commitTime, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiServiceLayer_Pass_Test.SCP_SLA_Commit_To__c');
        System.assertEquals(cse.SCP_Entitlement_Status__c, CaseTriggerHandler.ENTITLEMENTSTATUS_TRUE, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiServiceLayer_Pass_Test.SCP_Entitlement_Status__c');
        System.assertEquals(cse.SCP_Entitlement_Region__c, region, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiServiceLayer_Pass_Test.SCP_Entitlement_Region__c');
        System.assertEquals(cse.SCP_Entitlement_Level__c, supportLevel, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiServiceLayer_Pass_Test.SCP_Entitlement_Level__c');
        System.assertEquals(cse.AssetId, asset.Id, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiServiceLayer_Pass_Test.AssetId');
    }

    @isTest 
    static void EntitlementApiServiceLayer_Future_FailMissingCaseFields_Test() {

        
        Trigger_Switch__c ts = new Trigger_Switch__c(Name='CaseTrigger', Trigger_Function__c=false);
        insert ts;

        Case cse = [SELECT Id FROM Case LIMIT 1];
        cse.SCP_Support_Product__c = null;
        cse.Support_Sub_Product_Module__c = null;
        cse.Support_Sub_Product__c = null;
        cse.Support_Product_Version__c = null;
        update cse;

        delete ts;
        
        Test.startTest();

            Set<Id> caseIds = new Set<Id> {cse.Id};
            SCP_EntitlementApiServiceLayer.checkEntitlementFuture(caseIds);

        Test.stopTest();

        List<Integration_Log__c> iLogs = [SELECT Id, Message__c FROM Integration_Log__c];
        System.assert(iLogs.size() > 0, 'Integration logs should have been created');
    }

    @isTest 
    static void EntitlementApiDomain_Recheck_NoChange_Test() {

        
        Trigger_Switch__c ts = new Trigger_Switch__c(Name='CaseTrigger', Trigger_Function__c=false);
        insert ts;

        Case cse = [SELECT Id FROM Case LIMIT 1];
        cse.SCP_Entitlement_Last_Checked__c = DateTime.now().addHours(-3);
        cse.SCP_Entitlement_Status__c = CaseTriggerHandler.ENTITLEMENTSTATUS_TRUE;
        cse.SCP_SLA_Status__c = CaseTriggerHandler.SLASTATUS_PENDING;
        cse.SCP_SLA_Commit_To__c = DateTime.now().addDays(31);
        update cse;

        delete ts;

        DateTime commitTime = DateTime.now().addHours(3);
        String region = 'AMER';
        String supportLevel = 'JJSupportLevel';
        Asset asset = [SELECT Id, Siebel_Row_Id__c FROM Asset LIMIT 1];

        SCP_EntitlementApiDomain.EntitlementCheckResponseDto passResponse = new SCP_EntitlementApiDomain.EntitlementCheckResponseDto();
        passResponse.CommitTime = commitTime;
        passResponse.Entitled = true;
        passResponse.Region = region;
        passResponse.SupportLevel = supportLevel;
        passResponse.UpdatedAssetId = asset.Siebel_Row_Id__c;
        passResponse.Status = 'Not used status';

        String response = JSON.serialize(passResponse);
        Integer statusCode = 200;
        String status = 'Complete';

        SCP_SingleRequestCalloutMock entitlementCheckResponse = new SCP_SingleRequestCalloutMock(statusCode,status,response,null);

        Test.startTest();
            Test.setMock(HttpCalloutMock.class, entitlementCheckResponse);
            cse = SCP_EntitlementApiServiceLayer.checkEntitlement(cse.Id, false);
        Test.stopTest();

        System.assertNotEquals(cse, null, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_NoChange_Test: Case is null');
        System.assertEquals(cse.SCP_SLA_Commit_To__c, commitTime, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_NoChange_Test.SCP_SLA_Commit_To__c');
        System.assertEquals(cse.SCP_Entitlement_Status__c, CaseTriggerHandler.ENTITLEMENTSTATUS_TRUE, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_NoChange_Test.SCP_Entitlement_Status__c');
        System.assertEquals(cse.SCP_Entitlement_Region__c, region, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_NoChange_Test.SCP_Entitlement_Region__c');
        System.assertEquals(cse.SCP_Entitlement_Level__c, supportLevel, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_NoChange_Test.SCP_Entitlement_Level__c');
        System.assertEquals(cse.AssetId, asset.Id, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_NoChange_Test.AssetId');
    }

    @isTest 
    static void EntitlementApiDomain_Recheck_FalseToTrue_Test() {

        
        Trigger_Switch__c ts = new Trigger_Switch__c(Name='CaseTrigger', Trigger_Function__c=false);
        insert ts;

        Case cse = [SELECT Id, OwnerId FROM Case LIMIT 1];
        cse.SCP_Entitlement_Last_Checked__c = DateTime.now().addHours(-3);
        cse.SCP_Entitlement_Status__c = CaseTriggerHandler.ENTITLEMENTSTATUS_FALSE;
        cse.Status = 'Closed';
        cse.SCP_Hard_Fail_Type__c = 'Trial';
        cse.IsEscalated  = True;
        cse.SCP_Root_Cause__c = 'Hard Fail';
        cse.Resolution__c = 'Hard Fail';
        update cse;

        delete ts;

        DateTime commitTime = DateTime.now().addHours(3);
        String region = 'AMER';
        String supportLevel = 'JJSupportLevel';
        Asset asset = [SELECT Id, Siebel_Row_Id__c FROM Asset LIMIT 1];

        SCP_EntitlementApiDomain.EntitlementCheckResponseDto passResponse = new SCP_EntitlementApiDomain.EntitlementCheckResponseDto();
        passResponse.CommitTime = commitTime;
        passResponse.Entitled = true;
        passResponse.Region = region;
        passResponse.SupportLevel = supportLevel;
        passResponse.UpdatedAssetId = asset.Siebel_Row_Id__c;
        passResponse.Status = 'Not used status';

        String response = JSON.serialize(passResponse);
        Integer statusCode = 200;
        String status = 'Complete';

        SCP_SingleRequestCalloutMock entitlementCheckResponse = new SCP_SingleRequestCalloutMock(statusCode,status,response,null);

        Test.startTest();
            Test.setMock(HttpCalloutMock.class, entitlementCheckResponse);
            cse = SCP_EntitlementApiServiceLayer.checkEntitlement(cse.Id, false);
        Test.stopTest();

        Group que = [SELECT Id FROM Group WHERE Type = 'Queue' AND DeveloperName = :CaseTriggerHandler.QUEUE_API_TSE LIMIT 1];

        System.assertNotEquals(cse, null, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_FalseToTrue_Test: Case is null');
        System.assertEquals(cse.SCP_SLA_Commit_To__c, commitTime, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_FalseToTrue_Test.SCP_SLA_Commit_To__c');
        System.assertEquals(cse.SCP_Entitlement_Status__c, CaseTriggerHandler.ENTITLEMENTSTATUS_TRUE, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_FalseToTrue_Test.SCP_Entitlement_Status__c');
        System.assertEquals(cse.SCP_Entitlement_Region__c, region, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_FalseToTrue_Test.SCP_Entitlement_Region__c');
        System.assertEquals(cse.SCP_Entitlement_Level__c, supportLevel, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_FalseToTrue_Test.SCP_Entitlement_Level__c');
        System.assertEquals(cse.AssetId, asset.Id, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_FalseToTrue_Test.AssetId');
        System.assertEquals(cse.Status, CaseTriggerHandler.STATUS_NEW, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_FalseToTrue_Test.Status');
        System.assertEquals(cse.SCP_Hard_Fail_Type__c, '', 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_FalseToTrue_Test.SCP_Hard_Fail_Type__c');
        System.assertEquals(cse.IsEscalated, False, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_FalseToTrue_Test.IsEscalated');
        System.assertEquals(cse.SCP_Root_Cause__c, '', 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_FalseToTrue_Test.SCP_Root_Cause__c');
        System.assertEquals(cse.Resolution__c, '', 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_FalseToTrue_Test.Resolution__c');
        System.assertEquals(cse.OwnerId, que.Id, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_FalseToTrue_Test.OwnerId');
    }

    @isTest 
    static void EntitlementApiDomain_Recheck_TrueToFalse_Test() {

        
        Trigger_Switch__c ts = new Trigger_Switch__c(Name='CaseTrigger', Trigger_Function__c=false);
        insert ts;

        Case cse = [SELECT Id FROM Case LIMIT 1];
        cse.SCP_Entitlement_Last_Checked__c = DateTime.now().addHours(-3);
        cse.SCP_Entitlement_Status__c = CaseTriggerHandler.ENTITLEMENTSTATUS_TRUE;
        cse.SCP_SLA_Commit_To__c = DateTime.now().addDays(31);
        cse.SCP_Entitlement_Region__c = 'AMER';
        cse.SCP_Entitlement_Level__c = 'JJSupportLevel';
        update cse;

        delete ts;

        String hardFailType = 'Trial';

        SCP_EntitlementApiDomain.EntitlementCheckResponseDto passResponse = new SCP_EntitlementApiDomain.EntitlementCheckResponseDto();
        passResponse.Entitled = false;
        passResponse.HardFailType = hardFailType;
        passResponse.Status = 'Failed status';

        String response = JSON.serialize(passResponse);
        Integer statusCode = 200;
        String status = 'Complete';

        SCP_SingleRequestCalloutMock entitlementCheckResponse = new SCP_SingleRequestCalloutMock(statusCode,status,response,null);

        Test.startTest();
            Test.setMock(HttpCalloutMock.class, entitlementCheckResponse);
            cse = SCP_EntitlementApiServiceLayer.checkEntitlement(cse.Id, false);
        Test.stopTest();


        System.assertNotEquals(cse, null, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_TrueToFalse_Test: Case is null');
        System.assertEquals(cse.SCP_Hard_Fail_Type__c, hardFailType, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_TrueToFalse_Test.SCP_Hard_Fail_Type__c');
        System.assertEquals(cse.SCP_Entitlement_Status__c, CaseTriggerHandler.ENTITLEMENTSTATUS_False, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_TrueToFalse_Test.SCP_Entitlement_Status__c');
        System.assertEquals(cse.Status, CaseTriggerHandler.STATUS_CLOSED, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_TrueToFalse_Test.Status');
        System.assertEquals(cse.SCP_Root_Cause__c, 'Hard Fail', 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_TrueToFalse_Test.SCP_Root_Cause__c');
        System.assertEquals(cse.SCP_Entitlement_Region__c, '', 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_TrueToFalse_Test.SCP_Entitlement_Region__c');
        System.assertEquals(cse.SCP_Entitlement_Level__c, '', 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_TrueToFalse_Test.SCP_Entitlement_Level__c');
        System.assertEquals(cse.SCP_SLA_Commit_To__c, null, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_TrueToFalse_Test.SCP_SLA_Commit_To__c');
    }

    @isTest 
    static void EntitlementApiDomain_Recheck_IncompleteToTrue_Test() {

        
        Trigger_Switch__c ts = new Trigger_Switch__c(Name='CaseTrigger', Trigger_Function__c=false);
        insert ts;

        Case cse = [SELECT Id FROM Case LIMIT 1];
        cse.SCP_Entitlement_Last_Checked__c = DateTime.now().addHours(-3);
        cse.SCP_Entitlement_Status__c = CaseTriggerHandler.ENTITLEMENTSTATUS_INCOMPLETE;
        update cse;

        delete ts;

        DateTime commitTime = DateTime.now().addHours(3);
        String region = 'AMER';
        String supportLevel = 'JJSupportLevel';
        Asset asset = [SELECT Id, Siebel_Row_Id__c FROM Asset LIMIT 1];

        SCP_EntitlementApiDomain.EntitlementCheckResponseDto passResponse = new SCP_EntitlementApiDomain.EntitlementCheckResponseDto();
        passResponse.CommitTime = commitTime;
        passResponse.Entitled = true;
        passResponse.Region = region;
        passResponse.SupportLevel = supportLevel;
        passResponse.UpdatedAssetId = asset.Siebel_Row_Id__c;
        passResponse.Status = 'Not used status';

        String response = JSON.serialize(passResponse);
        Integer statusCode = 200;
        String status = 'Complete';

        SCP_SingleRequestCalloutMock entitlementCheckResponse = new SCP_SingleRequestCalloutMock(statusCode,status,response,null);

        Test.startTest();
            Test.setMock(HttpCalloutMock.class, entitlementCheckResponse);
            cse = SCP_EntitlementApiServiceLayer.checkEntitlement(cse.Id, false);
        Test.stopTest();

        System.assertNotEquals(cse, null, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_NoChange_Test: Case is null');
        System.assertEquals(cse.SCP_SLA_Commit_To__c, commitTime, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_NoChange_Test.SCP_SLA_Commit_To__c');
        System.assertEquals(cse.SCP_Entitlement_Status__c, CaseTriggerHandler.ENTITLEMENTSTATUS_TRUE, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_NoChange_Test.SCP_Entitlement_Status__c');
        System.assertEquals(cse.SCP_Entitlement_Region__c, region, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_NoChange_Test.SCP_Entitlement_Region__c');
        System.assertEquals(cse.SCP_Entitlement_Level__c, supportLevel, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_NoChange_Test.SCP_Entitlement_Level__c');
        System.assertEquals(cse.AssetId, asset.Id, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiDomain_Recheck_NoChange_Test.AssetId');
    }
}