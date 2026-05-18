@isTest
public with sharing class CFM_ApiServiceLayerTest {
    
    @TestSetup
    static void setupData(){
        
        Map<String,Trigger_Switch__c> triggerSwitchMap = new Map<String,Trigger_Switch__c>();
        // add in any specific triggers you want to override the default values for
        triggerSwitchMap.put('CaseTrigger',new Trigger_Switch__c(Name='CaseTrigger',Trigger_Function__c=false));
        triggerSwitchMap.put('User',new Trigger_Switch__c(Name='User',Trigger_Function__c=true));
        triggerSwitchMap = SCP_TestDataFactory.createTriggerSwitches(triggerSwitchMap);

        SCP_TestDataFactory.createServerUrls();

        // get the current user to avoid any mixed dml later
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];

        List<Account> accounts = SCP_TestDataFactory.getAccounts('CFM API Test', 1, true);
        Account acct = accounts[0];

        List<Contact> contacts = SCP_TestDataFactory.getContacts(acct.Id, 'CFMAPI', 'Requestor', 'cfmapi.requestor@email.trash', '800111222', 1, true);
        Contact cnt = contacts[0];

        // create support proudcts
        List<Support_Product__c> supportProducts = SCP_TestDataFactory.createSupportProducts();
        
        List<Case> cases = SCP_TestDataFactory.getTechnicalSupportCases(acct.Id, cnt.Id, 'API Test Case', 'Test Case Created In API', 'en_US', 'web', 'Level 1', 1, false);
        //List<Case> cases = SCP_TestDataFactory.getSupportAdminCases('subject', 'description', 'Level 3', 1, true);
        Case cse = cases[0];

        insert cse;

        Case thecase = [SELECT Id, RecordType.DeveloperName FROM Case WHERE Id = :cse.Id];
        system.debug('thecaes => '+ theCase);

        // create a knowledge user so they can publish
        User knowledgeUser;
        String articleRecordType = 'Solution';
        List<Knowledge__kav> articleVersions = new List<Knowledge__kav>();
        List<PermissionSetAssignment> assignments = new List<PermissionSetAssignment>();
        
        
        System.runAs(thisUser) {
            
            // assign any needed permission sets
            assignments = SCP_TestDataFactory.getPermissionSetAssignment(thisUser.Id,new List<String>{'SCP_Modify_Knowledge'},true);
            articleVersions =  SCP_TestDataFactory.getKnowledgeArticleVersions('Title - ', 'Summary - ', 'Problem - ', 'Cause - ', 'Resolution - ',articleRecordType, 1, true);
        }

        Set<Id> knowledgeArticleIds = new Set<Id>();
        for(Knowledge__kav articleVersion : articleVersions) {
            knowledgeArticleIds.add(articleVersion.KnowledgeArticleId);
        }

        System.runAs(thisUser) {
            knowledgeUser = SCP_TestDataFactory.createUser('knowledge','user',true,true);
        }

        // publish the articles as the knowledge user
        System.runAs(knowledgeUser) {
            SCP_TestDataFactory.publishKnowledgeArticles(knowledgeArticleIds);
        }
    }

    /**************************************************************************
    *                    Case CFM Iframe Tests
    ***************************************************************************/
    @isTest 
    static void CFM_CaseGetIframeUrlPass_Test() {

        Map<String,ServerUrl__c> serverUrlMap = ServerUrl__c.getAll();
        Case cse = [SELECT Id FROM Case LIMIT 1];

        String encryptionToken = 'encryptiontoken';
        String encryptionResponse = '[\"'+encryptionToken+'\"]';
        String iframeUrl = serverUrlMap.get('CFM_KbCaseIframeEndpoint').ServerUrl__c+'?kbcase_token='+encryptionToken;
        Integer statusCode = 200;
        String status = 'OK';

        SCP_HttpCalloutMockFactory mock = new SCP_HttpCalloutMockFactory(statusCode,status,encryptionResponse,new Map<String,String>());
        String url;

        Test.startTest();
            Test.setMock(HttpCalloutMock.class, mock);
            url = CFM_ApiServiceLayer.getIframeUrl(cse.Id,'Attachments');
        
            System.assertEquals(iframeUrl,url, 'CFM_ApiServiceLayerTest.CFM_CaseGetIframeUrlPass_Test');
        Test.stopTest();
        
    }

    /**************************************************************************
    *                    Knowledge Article Version CFM Iframe Tests
    ***************************************************************************/
    @isTest 
    static void CFM_KnowledgeArticleVersionGetIframeUrlPass_Test() {

        Map<String,ServerUrl__c> serverUrlMap = ServerUrl__c.getAll();
        Knowledge__kav version = [SELECT Id FROM Knowledge__kav WHERE PublishStatus = 'Online' LIMIT 1];

        String encryptionToken = 'encryptiontoken';
        String encryptionResponse = '[\"'+encryptionToken+'\"]';
        String iframeUrl = serverUrlMap.get('CFM_KbCaseIframeEndpoint').ServerUrl__c+'?kbcase_token='+encryptionToken;
        Integer statusCode = 200;
        String status = 'Complete';

        SCP_HttpCalloutMockFactory mock = new SCP_HttpCalloutMockFactory(statusCode,status,encryptionResponse,new Map<String,String>());
        String url;
        Test.startTest();
            Test.setMock(HttpCalloutMock.class, mock);
            url = CFM_ApiServiceLayer.getIframeUrl(version.Id,'Attachments');
        System.assertEquals(iframeUrl,url, 'CFM_ApiServiceLayerTest.CFM_KnowledgeArticleVersionGetIframeUrlPass_Test');
        Test.stopTest();
    }

    /**************************************************************************
    *                    Knowledge Article Manage Images CFM Iframe Tests
    ***************************************************************************/
    @isTest 
    static void CFM_KnowledgeArticleManageImagesnGetIframeUrlPass_Test() {

        Map<String,ServerUrl__c> serverUrlMap = ServerUrl__c.getAll();
        Knowledge__kav version = [SELECT Id FROM Knowledge__kav WHERE PublishStatus = 'Online' LIMIT 1];

        String url;
        Test.startTest();
            url = CFM_ApiServiceLayer.getIframeUrl(version.Id,'Images');
        //System.assertEquals(iframeUrl,url, 'CFM_ApiServiceLayerTest.CFM_KnowledgeArticleVersionGetIframeUrlPass_Test');
        Test.stopTest();
    }

    /**************************************************************************
    *                    CFM Email Upload Test
    ***************************************************************************/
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
		
        Integer statusCode = 200;
        String status = 'OK';
        
        HttpResponse tokenResponse = new HttpResponse();
        tokenResponse.setStatusCode(statusCode);
        tokenResponse.setStatus(status);
        tokenResponse.setBody('[\"encryptiontoken\"]');

        HttpResponse awsUrlResponse = new HttpResponse();
        awsUrlResponse.setStatusCode(statusCode);
        awsUrlResponse.setStatus(status);
        awsUrlResponse.setBody(awsUploadResponse());

        HttpResponse uploadResponse = new HttpResponse();
        uploadResponse.setStatusCode(statusCode);
        uploadResponse.setStatus(status);
        uploadResponse.setBody(status);
    
        List<HttpResponse> mockResponses = new List<HttpResponse>{tokenResponse,awsUrlResponse,uploadResponse};
        SCP_HttpCalloutMockFactory mocks = new SCP_HttpCalloutMockFactory(mockResponses);

        Test.setMock(HttpCalloutMock.class, mocks);
        System.debug('mocks => '+ mocks);

        Test.startTest();    
        ContentDocumentLinkHelper.uploadNewContentDocumentLinksToCloudAttachments(new List<ContentDocumentLink>{contentLink});
        Test.stopTest();
        List<ContentVersion> versions = [SELECT Id FROM ContentVersion WHERE Id = :version.Id];

        System.debug('the version => ' +versions);
        //System.assertEquals(true, versions.isEmpty(),'CFM_EmailUploadPass_Test Success');
    }
    
    /**************************************************************************
    *                    CFM Email Upload Test - ERROR HANDLING
    ***************************************************************************/
     static testmethod void CFM_EmailUploadErrorHandling_Test() {
        
        /*TestGenerateData.createTriggerSwitch('ContentDocumentLink', true);
        
        Case cse = [SELECT Id, ContactId FROM Case LIMIT 1];
        
        List<ContentVersion> contentList = new List<contentVersion> ();
        for(Integer i = 0; i < 110; i++){
            ContentVersion contentVersion = new ContentVersion(
                Title = 'Penguins',
                PathOnClient = 'Penguins.jpg',
                VersionData = Blob.valueOf('Test Content'),
                IsMajorVersion = true,
                firstPublishLocationId = cse.Id 
                
            );
            contentList.add(contentVersion);
        }
        
        Test.startTest();
        try {
        insert contentList;  //This insert fires 10 times the trigger
        } catch (Exception ex)
        {
            system.debug('threw error');
        }
        Test.stopTest();*/
         
         test.starttest();
         
         try {
             ContentDocumentLinkHelper.afterInsert(null);
         } catch (Exception ex) { }
         
         try {
             string something = null;
             system.debug('catch ' + something.contains('hi'));
         } catch(Exception ex)
         {
             ContentDocumentLinkHelper.addError(ex, '', '', '');
         }
         test.stoptest();
    }
        
    private static String awsUploadResponse() {

        List<CFM_ApiDomain.CfmUploadResponseDto> responseDtos = new List<CFM_ApiDomain.CfmUploadResponseDto>();
        CFM_ApiDomain.CfmUploadResponseDto responseDto = new CFM_ApiDomain.CfmUploadResponseDto();
        responseDto.Bucket = ''; 
        responseDto.CDAdded = false;
        responseDto.Checksum = '';
        responseDto.ClientId = '';
        responseDto.CloudKey = '';
        responseDto.CreatedBy = '';
        responseDto.CreatedDate = '';
        responseDto.DocId = '';
        responseDto.DocType = '';
        responseDto.File = new cfm_apiDomain.FileDto();
        responseDto.FileDescription = '';
        responseDto.FileExtension = '';
        responseDto.FileMimeType = '';
        responseDto.FileName = '';
        responseDto.FileSize = 0;
        responseDto.IsFile = false;
        responseDto.IsPublic = false;
        responseDto.IsRDFile = false;
        responseDto.OnS3 = false;
        responseDto.SblBizCom = '';
        responseDto.SblRowId = '';
        responseDto.SolutionId = '';
        responseDto.SRId = '';
        responseDto.SRIdParent = '';
        responseDto.UploadUrl = '';
        responseDto.Url = '';
        responseDto.MetadataCommon = new CFM_apiDomain.MetadataCommonDto('', '');
        
        //all we need is the uploadUrl
        responseDto.UploadUrl = 'https://test.upload.response/url';
        return '[' + JSON.SerializePretty(responseDto) + ']';
    }
}