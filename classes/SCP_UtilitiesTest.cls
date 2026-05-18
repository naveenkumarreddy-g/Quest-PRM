@IsTest
public with sharing class SCP_UtilitiesTest {

    @TestSetup
    static void makeData(){

        // Initialize Custom Settings
        Map<String,Trigger_Switch__c> triggerSwitchMap = new Map<String,Trigger_Switch__c>();
        // add in any specific triggers you want to override the default values for
        triggerSwitchMap.put('CaseTrigger',new Trigger_Switch__c(Name='CaseTrigger',Trigger_Function__c=false));
        triggerSwitchMap.put('TaskAfterSwitch',new Trigger_Switch__c(Name='TaskAfterSwitch',Trigger_Function__c=false));
        triggerSwitchMap = SCP_TestDataFactory.createTriggerSwitches(triggerSwitchMap);

        // get a map back if you need to update them during any tests
        SCP_TestDataFactory.createServerUrls();

        // get the current user to avoid any mixed dml later
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        
        // get any needed accounts
        List<Account> accounts = SCP_TestDataFactory.getAccounts('SCP Utilities', 1, true);
        Account acct = accounts[0];

        List<Contact> contacts = SCP_TestDataFactory.getContacts(acct.Id, 'SCP', 'Utilities', 'test@email.trash', '800111222', 1, true);
        Contact contact = contacts[0];

        // create pricebook, entry, products, assets
        Pricebook2 pb = SCP_TestDataFactory.getStandardPricebook();
        List<Product2> products = SCP_TestDataFactory.getProducts(1, true);
        List<PricebookEntry> pbEntries = SCP_TestDataFactory.getPriceBookEntry(pb.Id, products[0].Id, 1, true);
        List<Asset> assets = SCP_TestDataFactory.getAssets(accounts[0].Id, contacts[0].Id, products[0].Id,1,true);

        // create support proudcts
        List<Support_Product__c> supportProducts = SCP_TestDataFactory.createSupportProducts();

        // create support product attributes
        //List<Support_Product_Attribute__c> attributes = SCP_TestDataFactory.createSupportProductAttributes(supportProducts);
        
		// create Atrribute
        /*Support_Product_Attribute__c attr = new Support_Product_Attribute__c();
        attr.Name = 'TEST-ATTRIBUTE-VERSION';
        attr.Type__c = SCP_CaseApiDomain.VERSION;
        attr.Active__c = true;
        attr.Commercial__c = true;
        attr.Siebel_Row_Id__c = 'SIEBEL' + String.valueOf(Integer.valueOf((Math.random()*1000)));
        attr.Licensing__c = true;
        attr.Support_Product__c = supportProducts[0].id;
        insert attr;*/

        // get any needed cases
        List<Case> cases = SCP_TestDataFactory.getTechnicalSupportCases(acct.Id, contact.Id, 'API Test Case', 'Test Case Created In API', 'en_US', 'web', 'Level 1', 5, true);
        Case cse = cases[0];
        // add tasks to the case
        List<Task> tasks = SCP_TestDataFactory.getScpTasks(contact.Id, cse.Id, 'Test Subject', 'Test Activity', 'Notes', true, 'SCP_Activities', 2,true);

        // setup some knowledge articles
        Set<Id> articleIds = new Set<Id>();
        Set<Id> knowledgeArticleVersionIds = new Set<Id>();
        String articleTitle = 'SCP Case API Service Layer Test';
        List<Knowledge__kav> articles = SCP_TestDataFactory.getKnowledgeArticleVersions(articleTitle,articleTitle+' Summary',articleTitle+' problemDescription',articleTitle+' cause',
                                                                   articleTitle+' resolution','Solution',3,true);   
        for(Knowledge__kav article : articles) {
            articleIds.add(article.KnowledgeArticleId);
            knowledgeArticleVersionIds.add(article.Id);
        }

        // create a knowledge user so they can publish
        User knowledgeUser;
        System.runAs(thisUser) {
            knowledgeUser = SCP_TestDataFactory.createUser('knowledge','user',true,true);
        }

        // publish the articles as the knowledge user
        System.runAs(knowledgeUser) {
            SCP_TestDataFactory.publishKnowledgeArticles(articleIds);
        }
        
        // link the articles to the case
        List<CaseArticle> caseArticles = SCP_TestDataFactory.getCaseArticles(cse.Id,articleIds,true);
    }
    
/*
    @IsTest
    static void makeHttpCallTest(){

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
            cse = SCP_EntitlementApiServiceLayer.checkEntitlement(cse.Id,true);
        Test.stopTest();

        System.assertNotEquals(cse, null, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiServiceLayer_Pass_Test: Case is null');
        System.assertEquals(cse.SCP_SLA_Commit_To__c, commitTime, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiServiceLayer_Pass_Test.SCP_SLA_Commit_To__c');
        System.assertEquals(cse.SCP_Entitlement_Status__c, 'True', 'SCP_EntitlementApiServiceLayerTest.EntitlementApiServiceLayer_Pass_Test.SCP_Entitlement_Status__c');
        System.assertEquals(cse.SCP_Entitlement_Region__c, region, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiServiceLayer_Pass_Test.SCP_Entitlement_Region__c');
        System.assertEquals(cse.SCP_Entitlement_Level__c, supportLevel, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiServiceLayer_Pass_Test.SCP_Entitlement_Level__c');
        System.assertEquals(cse.AssetId, asset.Id, 'SCP_EntitlementApiServiceLayerTest.EntitlementApiServiceLayer_Pass_Test.AssetId');
    }
*/

    @IsTest 
    static void getAssetBySiebelRowIdPass_Test() {

        List<Asset> assets = [SELECT Id, Siebel_Row_Id__c FROM Asset LIMIT 1];
        Asset foundAsset = SCP_Utilities.getAssetBySiebelRowId(assets[0].Siebel_Row_Id__c);
        System.assertEquals(assets[0].Siebel_Row_Id__c, foundAsset.Siebel_Row_Id__c, 'SCP_UtilitiesTest.getAssetBySiebelRowIdPass_Test');
    }

    @IsTest 
    static void getAssetBySiebelRowIdWithFieldsPass_Test() {

        List<Asset> assets = [SELECT Id, Siebel_Row_Id__c FROM Asset LIMIT 1];
        Asset foundAsset = SCP_Utilities.getAssetBySiebelRowId(assets[0].Siebel_Row_Id__c, new List<String>{'Id','Siebel_Row_Id__c'});
        System.assertEquals(assets[0].Siebel_Row_Id__c, foundAsset.Siebel_Row_Id__c, 'SCP_UtilitiesTest.getAssetBySiebelRowIdWithFieldsPass_Test');
    }

    @IsTest 
    static void getCaseByIdPass_Test() {

        List<Case> cases = [SELECT Id FROM Case LIMIT 1];
        Case foundCase = SCP_Utilities.getCaseByCaseId(cases[0].Id, new List<String>{'Id','CaseNumber'});
        System.assertEquals(cases[0].Id, foundCase.Id, 'SCP_UtilitiesTest.getCaseByIdPass_Test');
    }

    @IsTest 
    static void getSupportProductBySiebelRowIdPass_Test() {

        List<Support_Product__c> supportProducts = [SELECT Id, Siebel_Row_Id__c FROM Support_Product__c LIMIT 1];
        Support_Product__c foundSp = SCP_Utilities.getSupportProductBySiebelRowId(supportProducts[0].Siebel_Row_Id__c, new List<String>{'Id','Siebel_Row_Id__c'});
        System.assertEquals(supportProducts[0].Siebel_Row_Id__c, foundSp.Siebel_Row_Id__c, 'SCP_UtilitiesTest.getSupportProductsBySiebelRowIdPass_Test');
    }

    /*@IsTest 
    static void getSupportProductAttributeBySiebelRowIdPass_Test() {

        List<Support_Product_Attribute__c> attributes = [SELECT Id, Siebel_Row_Id__c FROM Support_Product_Attribute__c LIMIT 1];
        Support_Product_Attribute__c foundAttribute = SCP_Utilities.getSupportProductAttributeBySiebelRowId(attributes[0].Siebel_Row_Id__c, new List<String>{'Id','Siebel_Row_Id__c'});
        System.assertEquals(attributes[0].Siebel_Row_Id__c, foundAttribute.Siebel_Row_Id__c, 'SCP_UtilitiesTest.getSupportProductAttributeBySiebelRowIdPass_Test');
    }*/

    @IsTest 
    static void customerSupportCasePass_Test() {

        Boolean customerSupportCase = SCP_Utilities.customerSupportCase('SCP_Support_Admin');
        System.assertEquals(true, customerSupportCase, 'customerSupportCasePass_Test');
    }

    @IsTest 
    static void getContactByEmailAndAccountIdPass_Test() {

        List<Contact> contacts = [SELECT Id, AccountId, Email FROM Contact LIMIT 1];
        Contact foundContact = SCP_Utilities.getContactByEmailAndAccountId(contacts[0].Email,contacts[0].AccountId,new List<String>{'Id','AccountId','Email'});
        System.assertEquals(contacts[0].Email, foundContact.Email, 'SCP_UtilitiesTest.getContactByEmailAndAccountIdPass_Test');
    }

    @IsTest 
    static void ensureStringEndsInSlashPass_Test() {

        String noSlash = 'noSlash';
        String yesSlash = SCP_Utilities.ensureStringEndsInSlash(noSlash);
        System.assertEquals(true, yesSlash.endsWith('/'),'ensureStringEndsInSlashPass_Test');
    }

    @IsTest 
    static void canEditSCPCasesPass_Test() {
        Boolean canEditSCPCases = SCP_Utilities.canEditSCPCases();
    }

    @IsTest 
    static void isCaseIdPass_Test() {
        Case cse = [SELECT Id FROM Case LIMIT 1];
        Boolean isCaseId = SCP_Utilities.isCaseId(cse.Id);
        System.assertEquals(true, isCaseId,'isCaseIdPass_Test');
    } 

    @IsTest 
    static void knowledgeUserPass_Test() {

        User u = [SELECT Id, UserPermissionsKnowledgeUser FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];

        Boolean isKnowledgeUser = SCP_Utilities.knowledgeUser();
        System.assertEquals(u.UserPermissionsKnowledgeUser, isKnowledgeUser,'knowledgeUserPass_Test');
    }

    @IsTest 
    static void getKnowledgeArticleVersionById_Test() {

        Knowledge__kav version = [SELECT Id, KnowledgeArticleId FROM Knowledge__kav LIMIT 1];
        Knowledge__kav foundVersion = SCP_Utilities.getKnowledgeArticleVersionById(version.Id,new List<String>{'Id','KnowledgeArticleId'});
        System.assertEquals(version.Id, foundVersion.Id, 'SCP_UtilitiesTest.getKnowledgeArticleVersionById_Test');
    }

    @IsTest 
    static void isKnowledgeArticleVersionId_Test() {
        Knowledge__kav version = [SELECT Id, KnowledgeArticleId FROM Knowledge__kav LIMIT 1];
        Boolean isKnowledgeArticleVersionId = SCP_Utilities.isKnowledgeArticleVersionId(version.Id);
        System.assertEquals(true, isKnowledgeArticleVersionId,'isKnowledgeArticleVersionId_Test');
    } 

    @isTest 
    static void getQueueIdTest_Pass() {
        Group group1 = new Group(Name='Test',Type = 'Queue');
        insert group1;
        QueuesObject queue1 = new QueuesObject(QueueId = group1.Id, SobjectType = 'Case');
        insert queue1;

        ID foundQueueId = SCP_Utilities.getQueueId('Test');

        System.assertEquals(group1.Id, foundQueueId,'getQueueIdTest_Pass');
    }

    @isTest 
    static void getContactBySiebelRowId_Pass() {
        Contact con = [SELECT Id, Siebel_Row_Id__c FROM Contact LIMIT 1];

        Contact foundContact = SCP_Utilities.getContactBySiebelRowId(con.Siebel_Row_Id__c, new List<String>{'Id, Siebel_Row_Id__c'});
    
        System.assertEquals(con.Id, foundContact.Id, 'getContactBySiebelRowId_Pass');
    }

    @isTest 
    static void getAccountBySiebelRowId_Pass() {
        Account acc = [SELECT Id, Siebel_Row_Id__c FROM Account LIMIT 1];

        Account foundAccount = SCP_Utilities.getAccountBySiebelRowId(acc.Siebel_Row_Id__c, new List<String>{'Id, Siebel_Row_Id__c'});
    
        System.assertEquals(acc.Id, foundAccount.Id, 'getAccountBySiebelRowId_Pass');
    }

    @IsTest 
    static void getTriggerSwitchByName_Test() {

        Map<String,Trigger_Switch__c> triggerSwitchMap = Trigger_Switch__c.getAll();

        Trigger_Switch__c newTS = new Trigger_Switch__c(Name='TestSwitch',Trigger_Function__c=false);
        insert newTS;

        Trigger_Switch__c foundTS = SCP_Utilities.getTriggerSwitchByName('TestSwitch');

        System.assertEquals('TestSwitch', foundTs.Name,'getTriggerSwitchByName_Test');
    }
    
    @IsTest 
    static void LDWExtra_Test() {
        system.debug(SCP_Utilities.taskScpActivitiesRecordTypeId());
        //SCP_Utilities.makeHttpCall('', '', '', '');
        SCP_Utilities.getEmailMessagesByIds(new set<id>{userInfo.getUserId()}, new list<string>{'Id'});
        SCP_Utilities.getContentVersionsByContentDocumentIds(new set<id>{userInfo.getUserId()}, new list<string>{'Id'});
        SCP_Utilities.getContentDocumentLinksByContentDocumentIds(new set<id>{userInfo.getUserId()}, new list<string>{'Id'});
        SCP_Utilities.isAdminUser(UserInfo.getUserId());
        system.debug(SCP_Utilities.getProfilesByIdMap());
    }

    @IsTest 
    static void getScpCaseRecordTypePicklist_Test() {

        List<SCP_Utilities.lwcPicklistOption> scpCaseRecordTypePOList = SCP_Utilities.getScpCaseRecordTypePicklist();
        System.assert(scpCaseRecordTypePOList.size() > 0);
    }

    @IsTest
    static void getAccountTeamMemberByRole_Test() {

        Account a = [SELECT Id FROM Account LIMIT 1];
        String role = 'CSM';
        List<String> fields = new List<String>{'Id','Role__c','TeamMemberRole'};
        // Add account team member
        AccountTeamMember member = new AccountTeamMember(
            AccountAccessLevel = 'Read',    
            AccountId = a.Id,
            CaseAccessLevel = 'Read',
            ContactAccessLevel = 'Read',
            OpportunityAccessLevel = 'Read',
            Role__c = 'CSM',
            TeamMemberRole = 'Customer Success Manager',
            UserId = UserInfo.getUserId());
            
        insert member;

        AccountTeamMember foundMember = SCP_Utilities.getAccountTeamMemberByRole(a.Id,'CSM',fields);
        System.assertEquals(member.Id,foundMember.Id,'getAccountTeamMemberByRole_Test Passed');
    }

    @isTest
    static void supportProductsFuzzySearch_Test() {

        List<Support_Product__c> supportProducts = [SELECT Id, Name, Active__c FROM Support_Product__c];
        for(Integer i = 0; i < 2; i++) {
            supportProducts[i].Name = 'Test' + supportProducts[i].Name;
        }
        update supportProducts;

        List<SObject> searchSupportProducts = SCP_Utilities.supportProductsFuzzySearch('Test', null);
        system.assertEquals(2,searchSupportProducts.size(),'supportProductsFuzzySearch_Test size is 2');
    }

    @isTest
    static void supportProductsFuzzySearch_DefaultIdTest() {

        List<Support_Product__c> supportProducts = [SELECT Id, Name, Active__c FROM Support_Product__c];
        List<SObject> searchSupportProducts = SCP_Utilities.supportProductsFuzzySearch(null, supportProducts[0].Id);

        system.assertEquals(supportProducts[0].Id,searchSupportProducts[0].Id,'supportProductsFuzzySearch_DefaultIdTest default id match');
        system.assertEquals(1,searchSupportProducts.size(),'supportProductsFuzzySearch_DefaultIdTest size is 1');
    }
  
    @IsTest 
    static void convertBooleanToString_Test() {
        String boolConversion = SCP_Utilities.convertBooleanToString(True);
        System.assertEquals('Yes', boolConversion, 'True should have been converted to Yes');

        
        boolConversion = SCP_Utilities.convertBooleanToString(False);
        System.assertEquals('No', boolConversion, 'True should have been converted to No');
       
        boolConversion = SCP_Utilities.convertBooleanToString(null);
        System.assertEquals('', boolConversion, 'Null should have been converted to empty string');
    }

    @IsTest 
    static void getDateTimeAsStringGMT_Test() {

        DateTime dt = null;
        //Test for null.  should return null.
        String gmtString = SCP_Utilities.getDateTimeAsString(dt,SCP_Utilities.GMT_DATETIME_FORMAT);
        System.assertEquals(null, gmtString, 'getDateTimeAsStringUTC_Test test for null');

        //Test with a real date
        dt = System.now();
        gmtString = SCP_Utilities.getDateTimeAsString(dt,SCP_Utilities.GMT_DATETIME_FORMAT);
        DateTime convertedDate = DateTime.valueOf(gmtString.replace('T', ' ')); // remove the T so sf can convert back to date time
        System.debug('date= ' + dt);
        System.debug('converted date= ' + convertedDate);
        System.debug('utcString= ' + gmtString);

        System.assertEquals(true, gmtString.contains('T'), 'getDateTimeAsStringGMT_Test check for letter T that json expects');
        //System.assertEquals(dt, convertedDate, 'getDateTimeAsStringGMT_Test dates match');
    }

    @IsTest
    static void addErrorLog_Test() {
        String source = 'Source';
        String severity = 'Low';
        String description = 'Test Error';
        String additionalInfo = 'More Information';

        Test.startTest();
        SCP_Utilities.addErrorLog(source, severity, description, additionalInfo);

        Test.stopTest();

        List<ErrorLog__c> els = [SELECT Id, Source__c, Severity__c, Description__c, SCP_Additional_Info__c FROM ErrorLog__c];
        System.assertEquals(1, els.size(), 'There should be one error log created');
        System.assertEquals(source, els[0].Source__c, 'The error log source should be "Source"');
        System.assertEquals(severity, els[0].Severity__c, 'The error log source should be "Source"');
        System.assertEquals(description, els[0].Description__c, 'The error log source should be "Source"');
        System.assertEquals(additionalInfo, els[0].SCP_Additional_Info__c, 'The error log source should be "Source"');
    }
    
    @IsTest
    static void addErrorLogAsync_Test() {
        String source = 'Source';
        String severity = 'Low';
        String description = 'Test Error';
        String additionalInfo = 'More Information';

        Test.startTest();
        SCP_Utilities.addErrorLogAsync(source, severity, description, additionalInfo);

        Test.stopTest();

        List<ErrorLog__c> els = [SELECT Id, Source__c, Severity__c, Description__c, SCP_Additional_Info__c FROM ErrorLog__c];
        System.assertEquals(1, els.size(), 'There should be one error log created');
        System.assertEquals(source, els[0].Source__c, 'The error log source should be "Source"');
        System.assertEquals(severity, els[0].Severity__c, 'The error log source should be "Source"');
        System.assertEquals(description, els[0].Description__c, 'The error log source should be "Source"');
        System.assertEquals(additionalInfo, els[0].SCP_Additional_Info__c, 'The error log source should be "Source"');
    }
    
    static testmethod void testIntegrationUser() {
        test.startTest();
        
        scp_utilities.getintegrationuser();
        
        test.stopTest();
    } 
}