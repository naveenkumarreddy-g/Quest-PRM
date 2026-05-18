/*********************************************************************************
Name : TestCheckContactController
Created Date : 25th Feb, 2011
Usages : Class to test the functionality for CheckContactController class 
*********************************************************************************/
@isTest
private class TestCheckContactController {
    
    
     static testMethod void TestCheckContactController1() {
        User u = TestGenerateData.createUser();
        system.runas(u){
            Test.startTest();
            Account testAcc = TestGenerateData.createAccount();
            Contact testContact = TestGenerateData.createContact(testAcc.Id);
            Opportunity testOpp = TestGenerateData.createOpportunity(testAcc.Id);
            ApexPages.Standardcontroller stdController = new ApexPages.Standardcontroller(testOpp);
            checkContactController ctrl = new checkContactController(stdController);
            System.assert(ctrl.redirectToContactTab().getUrl() == '/003/o');
            System.assert(ctrl.redirectToOpp() == null);
            Test.stopTest();
        }
        
    }
    
    static testMethod void TestCheckContactControllerWithParameters() {
        User u = TestGenerateData.createUser();
        System.runAs(u) {
            Test.startTest();
            // Step 1: Create test data
            Account testAcc = TestGenerateData.createAccount();
            Contact testContact = TestGenerateData.createContact(testAcc.Id);
            Opportunity testOpp = TestGenerateData.createOpportunity(testAcc.Id);
            
            // Step 2: Simulate the VF page and set parameters
            PageReference pageRef = Page.checkcontact; // Use checkcontact.vfp
            Test.setCurrentPage(pageRef);
            
            ApexPages.currentPage().getParameters().put('conid', testContact.Id);
            ApexPages.currentPage().getParameters().put('accId', testAcc.Id);
            ApexPages.currentPage().getParameters().put('opp6', 'Sample Opp6 Value');
            ApexPages.currentPage().getParameters().put('opp3', 'Sample Opp3 Value');
            ApexPages.currentPage().getParameters().put('opp9', '2025-12-31');
            ApexPages.currentPage().getParameters().put('respname', 'Test Response Name');
            ApexPages.currentPage().getParameters().put('respid', '001xx000003GkPZ');
            
           // Step 3: Create task and pass it to the params
            Task T = new Task();
            T.WhatId = testOpp.Id;
            insert T;
            
            Id TaskId = T.id;
            TaskId_Ref__c taskRef = new TaskId_Ref__c(Name = 'TaskId', Task_Id__c = TaskId);
            insert taskRef;
            
            // Step 4: Initialize the controller
            ApexPages.StandardController stdController = new ApexPages.StandardController(testOpp);
            checkContactController ctrl = new checkContactController(stdController);
            
            // Step 5: Validate the URL generated for Opportunity
            PageReference oppRedirect = ctrl.redirectToOpp();
            System.assertNotEquals(oppRedirect, null, 'Redirect to Opportunity should not be null.');
            String oppRedirectUrl = oppRedirect.getUrl();
            
            // Step 6: Validate that the URL contains the expected parameters
            System.assert(oppRedirectUrl.contains('conid=' + testContact.Id), 'URL should contain conid parameter.');
            System.assert(oppRedirectUrl.contains('accid=' + testAcc.Id), 'URL should contain accid parameter.');
            Test.stopTest();
        }
        
    }
    
    static testMethod void TestCheckContactControllerWithConAndAccParameters() {
        User u = TestGenerateData.createUser();
        System.runAs(u) {
            Test.startTest();
            // Step 1: Create test data
            Account testAcc = TestGenerateData.createAccount();
            Contact testContact = TestGenerateData.createContact(testAcc.Id);
            Opportunity testOpp = TestGenerateData.createOpportunity(testAcc.Id);
            
            // Step 2: Simulate the VF page and set parameters
            PageReference pageRef = Page.checkcontact; // Use checkcontact.vfp
            Test.setCurrentPage(pageRef);
            
            ApexPages.currentPage().getParameters().put('conid', testContact.Id);
            ApexPages.currentPage().getParameters().put('accId', testAcc.Id);
            
           // Step 3: Create task and pass it to the params
            Task T = new Task();
            T.WhatId = testOpp.Id;
            insert T;
            
            Id TaskId = T.id;
            TaskId_Ref__c taskRef = new TaskId_Ref__c(Name = 'TaskId', Task_Id__c = TaskId);
            insert taskRef;
            
            // Step 4: Initialize the controller
            ApexPages.StandardController stdController = new ApexPages.StandardController(testOpp);
            checkContactController ctrl = new checkContactController(stdController);
            
            // Step 5: Validate the URL generated for Opportunity
            PageReference oppRedirect = ctrl.redirectToOpp();
            System.assertNotEquals(oppRedirect, null, 'Redirect to Opportunity should not be null.');
            String oppRedirectUrl = oppRedirect.getUrl();
            
            // Step 6: Validate that the URL contains the expected parameters
            System.assert(oppRedirectUrl.contains('conid=' + testContact.Id), 'URL should contain conid parameter.');
            System.assert(oppRedirectUrl.contains('accid=' + testAcc.Id), 'URL should contain accid parameter.');
            
            Test.stopTest();
        }
        
    }
    
}