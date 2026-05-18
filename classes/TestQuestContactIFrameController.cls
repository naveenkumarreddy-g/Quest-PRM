/*********************************************************************************
Name : TestQuestContactIFrameController
Created Date : 25th Feb, 2011
Usages : Class to test the functionality for QuestContactIFrameController class 
*********************************************************************************/
@isTest
private class TestQuestContactIFrameController {

    static testMethod void TestQuestContactIFrameController() {
        
        // Insert a mock ServerUrl__c record
        ServerUrl__c mockServerUrl = new ServerUrl__c(Name = 'estoreURL' ,ServerUrl__c = 'http://mockestore.com');
        insert mockServerUrl;
        
        User u = TestGenerateData.createUser();
        system.runas(u){
            Test.startTest();
                Account testAcc = TestGenerateData.createAccount();
                Contact testContact = TestGenerateData.createContact(testAcc.Id);
                ApexPages.Standardcontroller stdController = new ApexPages.Standardcontroller(testContact);
                QuestContactIFrameController ctrl = new QuestContactIFrameController(stdController);
                System.assert(ctrl.email == testContact.Email);
                System.assert(ctrl.ssoId == testContact.SSO_ID__c);
            Test.stopTest();
        }
        
    }
}