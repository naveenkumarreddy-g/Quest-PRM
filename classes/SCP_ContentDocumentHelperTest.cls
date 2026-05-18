@isTest
public with sharing class SCP_ContentDocumentHelperTest {
     
    @TestSetup
    static void setupData(){
        

        // Initialize Custom Settings
        Map<String,Trigger_Switch__c> triggerSwitchMap = new Map<String,Trigger_Switch__c>();
        // add in any specific triggers you want to override the default values for
        triggerSwitchMap.put('ContentDocument',new Trigger_Switch__c(Name='ContentDocument',Trigger_Function__c=true));
        triggerSwitchMap.put('ContentDocumentLink',new Trigger_Switch__c(Name='ContentDocumentLink',Trigger_Function__c=true));

        SCP_TestDataFactory.createTriggerSwitches(triggerSwitchMap);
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

            SCP_TestDataFactory.createUser('test','user',true,true);
        }
    }

    @isTest
    static void preventCaseNoteDeletion_Pass() {

        Case cse =  [SELECT Id, CaseNumber FROM Case LIMIT 1];

        Test.startTest();

        //Insert content note
        ContentNote cnt = new ContentNote();
        cnt.Content = Blob.valueof('Cannot delete this note');
        cnt.Title = 'Content Note';
        insert cnt;

        ContentDocumentLink clnk = new ContentDocumentLink();
        clnk.LinkedEntityId = cse.Id;
        clnk.ContentDocumentId = cnt.Id;
        clnk.ShareType = 'I';
        insert clnk;

        Boolean pass = true;
        try {
            delete cnt;
            pass = false;
        } catch (Exception ex) {
            System.assert( ex.getMessage().contains(SCP_Utilities.ERROR_EMAIL_TASK_DELETION), 'Note can\'t be deleted');
        }

        Test.stopTest();
        
        System.assertEquals(True, pass, 'The deletion should not have succeeded');
    }

    @isTest 
    static void CFM_EmailUploadPass_Test() {

        Case cse = [SELECT Id, ContactId FROM Case LIMIT 1];
        
        EmailMessage msg = new EmailMessage(
            FromAddress = 'test@email.junk',
            FromName = 'Junk Mail',
            Incoming = true,
            ParentId = cse.Id,
            RelatedToId = cse.Id,
            Status = '0', //new
            Subject = 'Test Email',
            TextBody = 'Test Email',
            ToAddress = 'test@junk.trash'   
        );
        insert msg;
       
        ContentVersion version = new ContentVersion(
            Title = 'test email',
            PathOnClient = 'testAttach.jpg',
            VersionData = Blob.valueOf('this is the test attachment')
        );

        insert version;
        ContentDocument cdoc = [SELECT Id, ContentSize, FileType, ParentId, PublishStatus FROM ContentDocument LIMIT 1];
        version = [SELECT Id, ContentDocumentId, VersionData FROM ContentVersion WHERE Id = :version.Id];

        ContentDocumentLink contentlink=new ContentDocumentLink();
        contentlink.LinkedEntityId = msg.Id;  
        contentlink.ShareType= 'V';               
        contentlink.ContentDocumentId=cdoc.Id;
        contentlink.Visibility = 'AllUsers';
        insert contentlink;
    }
    
}