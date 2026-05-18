@isTest
public with sharing class SCP_TaskHelperTest {

    @TestSetup
    static void setupData(){
        
        SCP_TestDataFactory.createTriggerSwitches();
        SCP_TestDataFactory.createServerUrls();
        List<Support_Product__c> supportProducts = SCP_TestDataFactory.createSupportProducts();
        SCP_TestDataFactory.createSupportProductAttributes(supportProducts);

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

    @isTest
    static void preventCaseTaskDeletion_Pass() {

        Case cse =  [SELECT Id, CaseNumber FROM Case LIMIT 1];
        Trigger_Switch__c ts = Trigger_Switch__c.getInstance('SCP_Task');
        ts.Trigger_Function__c = true;
        update ts;

        Test.startTest();

        //Insert task on second case
        Task newT = new Task();
        newT.Subject = 'TAsk';
        newT.WhatId = cse.Id;
        newT.ActivityDate = Date.today();
        newT.Status = 'Not Started';
        newT.Description = 'task Description';
        insert newT;

        Boolean pass = true;
        try {
            delete newT;
            pass = false;
        } catch (Exception ex) {
            System.assert( ex.getMessage().contains(SCP_Utilities.ERROR_EMAIL_TASK_DELETION), 'Deletion Prevention error message should have been caught');
        }

        Test.stopTest();
        
        System.assertEquals(True, pass, 'The deletion should not have succeeded');
    }
}