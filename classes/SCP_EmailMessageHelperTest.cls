@IsTest
public with sharing class SCP_EmailMessageHelperTest {

    @TestSetup
    static void setupData(){
        
        SCP_TestDataFactory.createTriggerSwitches();
        SCP_TestDataFactory.createServerUrls();
        List<Support_Product__c> supportProducts = SCP_TestDataFactory.createSupportProducts();
        //SCP_TestDataFactory.createSupportProductAttributes(supportProducts);

        List<Account> accounts = SCP_TestDataFactory.getAccounts('Entitlement API Test', 2, true);
        Account acct = accounts[0];

        List<Contact> contacts = SCP_TestDataFactory.getContacts(acct.Id, 'EntitlementAPI', 'Case Contact', 'EntitlementAPI.requestor@email.trash', '800111222', 1, true);
        Contact cnt = contacts[0];
        
        Trigger_Switch__c ts = new Trigger_Switch__c(Name='CaseTrigger', Trigger_Function__c=false);
        insert ts;
        List<Case> cases = SCP_TestDataFactory.getTechnicalSupportCases(acct.Id, cnt.Id, 'API Test Case', 'Test Case Created In API', 'en_US', 'web', 'Level 1', 5, true);
        list<Case> moreCases = SCP_testDataFactory.getSupportAdminCases('closed case test case','closed case notification testing','Level 1',1,true);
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
    *                   Email Message Helper Test
    ***************************************************************************/
    @isTest
    static void timsEmail1InboundTest() {

        List<Case> cases = [SELECT Id, CaseNumber FROM Case];
        System.assert(cases.size() >= 2, 'Case(s) should already have been created');
        Integer initialCasesCount = cases.size();

        Case cse = cases[0];

        Test.startTest();

        //Insert task on second case
        Task newT = new Task();
        newT.Subject = 'Email: ' + SCP_EmailMessageHelper.TIMS_EMAIL_SUBJECT_START + cse.CaseNumber;
        newT.WhatId = cases[1].Id;
        newT.TaskSubtype = 'Email';
        newT.ActivityDate = Date.today();
        newT.Status = 'Not Started';
        newT.Description = 'task Description';
        insert newT;

        //Insert emailmessage for second case
        EmailMessage email = new EmailMessage();
        email.FromAddress = SCP_EmailMessageHelper.TIMS_LICENSE_EMAIL_1;
        email.Incoming = True;
        email.ToAddress= 'test@xyz.org';
        email.Subject = SCP_EmailMessageHelper.TIMS_EMAIL_SUBJECT_START + cse.CaseNumber;
        email.HtmlBody = 'Test email body';
        email.ParentId = cases[1].Id; 
        insert email;

        Test.stopTest();
        
        cases = [SELECT Id, CaseNumber FROM Case];
        System.assertEquals(initialCasesCount - 1, cases.size(), 'The number of cases should decrease by 1');
        
        email = [SELECT Id, ParentId, RelatedToId FROM EmailMessage WHERE Id = :email.Id];
        System.assertEquals(cse.Id, email.ParentId, 'The email parentId should be the case Id');
        System.assertEquals(cse.Id, email.RelatedToId, 'The email relatedToId should be the case Id');

        newT = [SELECT Id, WhatId FROM Task WHERE Id = :newT.Id];
        System.assertEquals(cse.Id, newT.WhatId);
    }

    @isTest
    static void timsEmail2InboundTest() {

        List<Case> cases = [SELECT Id, CaseNumber FROM Case];
        System.assert(cases.size() >= 2, 'Case(s) should already have been created');
        Integer initialCasesCount = cases.size();

        Case cse = cases[0];

        Test.startTest();

        //Insert task on second case
        Task newT = new Task();
        newT.Subject = 'Email: ' + SCP_EmailMessageHelper.TIMS_EMAIL_SUBJECT_START + cse.CaseNumber;
        newT.WhatId = cases[1].Id;
        newT.TaskSubtype = 'Email';
        newT.ActivityDate = Date.today();
        newT.Status = 'Not Started';
        newT.Description = 'task Description';
        insert newT;

        //Insert emailmessage for second case
        EmailMessage email = new EmailMessage();
        email.FromAddress = SCP_EmailMessageHelper.TIMS_LICENSE_EMAIL_2;
        email.Incoming = True;
        email.ToAddress= 'test@xyz.org';
        email.Subject = SCP_EmailMessageHelper.TIMS_EMAIL_SUBJECT_START + cse.CaseNumber;
        email.HtmlBody = 'Test email body';
        email.ParentId = cases[1].Id; 
        insert email;

        Test.stopTest();
        
        cases = [SELECT Id, CaseNumber FROM Case];
        System.assertEquals(initialCasesCount - 1, cases.size(), 'The number of cases should decrease by 1');
        
        email = [SELECT Id, ParentId, RelatedToId FROM EmailMessage WHERE Id = :email.Id];
        System.assertEquals(cse.Id, email.ParentId, 'The email parentId should be the case Id');
        System.assertEquals(cse.Id, email.RelatedToId, 'The email relatedToId should be the case Id');

        newT = [SELECT Id, WhatId FROM Task WHERE Id = :newT.Id];
        System.assertEquals(cse.Id, newT.WhatId);
    }

    @isTest
    static void preventCaseEmailDeletion_Pass() {

        Case cse =  [SELECT Id, CaseNumber FROM Case LIMIT 1];

        Test.startTest();

        //Insert emailmessage for second case
        EmailMessage email = new EmailMessage();
        email.FromAddress = 'testfrom@test.org';
        email.Incoming = True;
        email.ToAddress= 'test@xyz.org';
        email.Subject = 'email subject';
        email.HtmlBody = 'Test email body';
        email.ParentId = cse.Id; 
        insert email;

        Boolean pass = true;
        try {
            delete email;
            pass = false;
        } catch (Exception ex) {
            System.assert( ex.getMessage().contains(SCP_Utilities.ERROR_EMAIL_TASK_DELETION), 'Deletion Prevention error message should have been caught');
        }

        Test.stopTest();
        
        System.assertEquals(True, pass, 'The deletion should not have succeeded');
    }
    
    @isTest
    static void closedEmail1InboundTest_less30days() {

        List<Case> cases = [SELECT Id, CaseNumber FROM Case where recordtypeid = :Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('SCP_Support_Admin').getRecordTypeId()];
        System.assert(cases.size() >= 1, 'Case(s) should already have been created');
        Integer initialCasesCount = cases.size();

        Case cse = cases[0];
        cse.Type = 'Spam';
		cse.status = 'Closed';
        update cse;
        
        Test.startTest();

        //Insert task on second case
        Task newT = new Task();
        newT.Subject = 'Testing email to closed case';
        newT.WhatId = cse.id;
        newT.TaskSubtype = 'Email';
        newT.ActivityDate = Date.today();
        newT.Status = 'Not Started';
        newT.Description = 'task Description';
        insert newT;

        //Insert emailmessage for second case
        EmailMessage email = new EmailMessage();
        email.FromAddress = 'linnae.wright@quest.com';
        email.Incoming = True;
        email.ToAddress= 'license@t-blahblahblah.case.sandbox.salesforce.com';
        email.Subject = 'Testing email to closed case';
        email.HtmlBody = 'Test email body';
        email.relatedtoid = cse.id;
        email.activityId = newT.id;
        insert email;

        Test.stopTest();
        
		cse = [select id, status from case where id = :cse.id limit 1];
        system.assert(cse.Status == CaseTriggerHandler.STATUS_PENDINGAGENTRESPONSE, 'Case should be reopened to pending agent response');
        
        email = [select id, relatedtoid, parentid, activityid from emailmessage where id = :email.id limit 1];
        system.assert(email.relatedToId == cse.id && email.parentid == cse.id, 'Email should still be attached to first case');
        
        task t = [select id, whatid from task where id = :email.activityid limit 1];
        system.assert(t.whatid == cse.id, 'Task should still be attached to first case');
    }
    
    @isTest
    static void closedEmail1InboundTest_morethan30days() {

        List<Case> cases = [SELECT Id, CaseNumber FROM Case where recordtypeid = :Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('SCP_Support_Admin').getRecordTypeId()];
        System.assert(cases.size() >= 1, 'Case(s) should already have been created');
        Integer initialCasesCount = cases.size();

        Case cse = cases[0];
        cse.Type = 'Spam';
		cse.status = 'Closed';
        cse.Next_Steps__c = 'QuestTest06222023-SCP1-3034';	//Can't modify number of days closed to had to create an "or" condition for testing to go into the clone
        update cse;
        
        Test.startTest();

        //Insert task on second case
        Task newT = new Task();
        newT.Subject = 'Testing email to closed case';
        newT.WhatId = cse.id;
        newT.TaskSubtype = 'Email';
        newT.ActivityDate = Date.today();
        newT.Status = 'Not Started';
        newT.Description = 'task Description';
        insert newT;

        //Insert emailmessage for second case
        EmailMessage email = new EmailMessage();
        email.FromAddress = 'linnae.wright@quest.com';
        email.Incoming = True;
        email.ToAddress= 'license@t-blahblahblah.case.sandbox.salesforce.com';
        email.Subject = 'Testing email to closed case';
        email.HtmlBody = 'Test email body';
        email.relatedtoid = cse.id;
        email.activityId = newT.id;
        insert email;

        Test.stopTest();
        
		Case newCse = [select id, status from case where parentid = :cse.id limit 1];
        system.assert(newCse != null && newCse.Id != cse.Id, 'Case should be cloned');
        
        email = [select id, relatedtoid, parentid, activityid from emailmessage where id = :email.id limit 1];
        system.assert(email.relatedToId == newCse.id && email.parentid == newCse.id, 'Email should be attached to cloned case');
        
        task t = [select id, whatid from task where id = :email.activityid limit 1];
        system.assert(t.whatid == newCse.id, 'Task should be attached to cloned case');
    }    
    
    @isTest
    static void closedEmail1InboundTest_nullToAddress() {

        List<Case> cases = [SELECT Id, CaseNumber FROM Case where recordtypeid = :Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('SCP_Support_Admin').getRecordTypeId()];
        System.assert(cases.size() >= 1, 'Case(s) should already have been created');
        Integer initialCasesCount = cases.size();

        Case cse = cases[0];
        cse.Type = 'Spam';
		cse.status = 'Closed';
        cse.Next_Steps__c = 'QuestTest06222023-SCP1-3034';	//Can't modify number of days closed to had to create an "or" condition for testing to go into the clone
        update cse;
        
        Test.startTest();

        //Insert task on second case
        Task newT = new Task();
        newT.Subject = 'Testing email to closed case';
        newT.WhatId = cse.id;
        newT.TaskSubtype = 'Email';
        newT.ActivityDate = Date.today();
        newT.Status = 'Not Started';
        newT.Description = 'task Description';
        insert newT;

        //Insert emailmessage for second case
        EmailMessage email = new EmailMessage();
        email.FromAddress = 'linnae.wright@quest.com';
        email.Incoming = True;
        email.ToAddress = null;
        email.Subject = 'Testing email to closed case';
        email.HtmlBody = 'Test email body';
        email.relatedtoid = cse.id;
        email.activityId = newT.id;
        insert email;

        Test.stopTest();
    }      
}