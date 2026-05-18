@isTest
public with sharing class SCP_CaseApiServiceLayerTest {
	///
    @TestSetup
    static void setupData(){

        // Initialize Custom Settings
        Map<String,Trigger_Switch__c> triggerSwitchMap = new Map<String,Trigger_Switch__c>();
        // add in any specific triggers you want to override the default values for
        triggerSwitchMap.put('Account',new Trigger_Switch__c(Name='Account',Trigger_Function__c=false));
        triggerSwitchMap.put('ArticleTopic',new Trigger_Switch__c(Name='ArticleTopic',Trigger_Function__c=false));
        triggerSwitchMap.put('ArticleSupportProduct',new Trigger_Switch__c(Name='ArticleSupportProduct',Trigger_Function__c=false));
        triggerSwitchMap.put('Asset',new Trigger_Switch__c(Name='Asset',Trigger_Function__c=false));
        triggerSwitchMap.put('CaseTrigger',new Trigger_Switch__c(Name='CaseTrigger',Trigger_Function__c=false));
        triggerSwitchMap.put('KnowledgeArticleVersion',new Trigger_Switch__c(Name='KnowledgeArticleVersion',Trigger_Function__c=false));
        triggerSwitchMap.put('TaskTrigger',new Trigger_Switch__c(Name='TaskTrigger',Trigger_Function__c=false));
        triggerSwitchMap.put('TaskAfterSwitch',new Trigger_Switch__c(Name='TaskAfterSwitch',Trigger_Function__c=false));
        triggerSwitchMap.put('TaskBeforeSwitch',new Trigger_Switch__c(Name='TaskBeforeSwitch',Trigger_Function__c=false));
        triggerSwitchMap.put('User',new Trigger_Switch__c(Name='User',Trigger_Function__c=false));
        triggerSwitchMap.put('LeadTrigger',new Trigger_Switch__c(Name='LeadTrigger',Trigger_Function__c=true));	//for lead creation on hardfail
        triggerSwitchMap = SCP_TestDataFactory.createTriggerSwitches(triggerSwitchMap);
        
        SCP_TestDataFactory.createServerUrls();

        Country__c country = new Country__C(Name = 'United States', Active__c = true);
        insert country;
        State__c state = new State__C(Name = 'Oklahoma', Country__c = country.Id);
        insert state;
        
        // get the current user to avoid any mixed dml later
        User thisUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        List<Account> accounts = SCP_TestDataFactory.getAccounts('Test Account', 'Commercial', country, state, 1, true);
        Account acct = accounts[0];

        // get any needed contacts
        List<Contact> contacts = SCP_TestDataFactory.getContacts(acct.Id, 'API', 'Requestor', 'api.requestor@email.trash', '800111222', 1, true);
        Contact cnt = contacts[0];

        
        // create pricebook, entry, products, assets
        Pricebook2 pb = SCP_TestDataFactory.getStandardPricebook();
        List<Product2> products = SCP_TestDataFactory.getProducts(1, true);
        List<PricebookEntry> pbEntries = SCP_TestDataFactory.getPriceBookEntry(pb.Id, products[0].Id, 1, true);
        List<Asset> assets = SCP_TestDataFactory.getAssets(accounts[0].Id, contacts[0].Id, products[0].Id,1,true);

        // create support proudcts
        List<Support_Product__c> supportProducts = SCP_TestDataFactory.createSupportProducts();
        // create support product attributes
        //List<Support_Product_Attribute__c> attributes = SCP_TestDataFactory.createSupportProductAttributes(supportProducts);
        
        //get Support Product and attributes
        //Support_Product__c supportProduct = [SELECT Id, Name,(SELECT Id, Support_Product__c, Type__c FROM Support_Product_Attributes__r) FROM Support_Product__c WHERE Id = :supportProducts[0].Id LIMIT 1];
        //List<Support_Product_Attribute__c> attributes = [SELECT Id, Type__c FROM Support_Product_Attribute__c WHERE Support_Product__c = :supportProduct.Id];
        
        // get one of each type of support product attribute
        /*Support_Product_Attribute__c subproduct;
        Support_Product_Attribute__c module;

        for(Support_Product_Attribute__c attr : supportProduct.Support_Product_Attributes__r) {
            if(attr.Type__c == SCP_CaseApiDomain.SUBPRODUCT) {
                subproduct = attr;
            }
            else {
                module = attr;
            }
        }*/
        
        

        // get any needed cases
        List<Case> cases = SCP_TestDataFactory.getTechnicalSupportCases(acct.Id, cnt.Id, 'API Test Case', 'Test Case Created In API', 'en_US', 'web', 'Level 1', 5, true);
        // get one case we will need
        List<Case> cases2 = SCP_TestDataFactory.getSupportAdminCases('support admin', 'support admin description', 'Level 3', 1, true);
        Case cse = cases[0];
        //Support_Product_Version__c version = [SELECT Id FROM Support_Product_Version__c WHERE Support_Product__c = :cse.Support_Sub_Product__c LIMIT 1];
        
        // create Atrribute
        Support_Product_Attribute__c attr = new Support_Product_Attribute__c();
        attr.Name = 'TEST-ATTRIBUTE-VERSION';
        attr.Type__c = SCP_CaseApiDomain.VERSION;
        attr.Active__c = true;
        attr.Commercial__c = true;
        attr.Siebel_Row_Id__c = acct.Siebel_Row_Id__c;
        attr.Licensing__c = true;
        attr.Support_Product__c = supportProducts[0].id;
        insert attr;
		
        List<Support_Product_Version__c> spVersions1 = [SELECT Id,Support_Product__c FROM Support_Product_Version__c WHERE Support_Product__c = :supportProducts[0].Id];
        Support_Product_Version__c version = spVersions1[0];
        // add support product and attributes to a case
        /*cse.SCP_Support_Product__c = supportProduct.Id;
        cse.Support_Product_Version__c = version.Id;
        cse.Support_Sub_Product__c = subproduct.Id;
        cse.Support_Sub_Product_Module__c = module.Id;
        insert cases; */
        
        // add tasks to the case
        List<Task> tasks = SCP_TestDataFactory.getScpTasks(cnt.Id, cse.Id, 'Test Subject', 'Test Activity', 'Notes', true, 'SCP_Activities', 2,true);

        // setup some knowledge articles
        Set<Id> articleIds = new Set<Id>();
        Set<Id> knowledgeArticleVersionIds = new Set<Id>();
        String articleTitle = 'SCP Case API Service Layer Test';
        List<Knowledge__kav> articles = SCP_TestDataFactory.getKnowledgeArticleVersions(articleTitle, articleTitle+' Summary',articleTitle+' problemDescription',articleTitle+' cause',
                                                                   articleTitle+' resolution','Solution',1,true); 

        Article_Support_Product__c asp = SCP_TestDataFactory.getArticleSupportProduct(articles[0].Id,version,true);
        Article_Topic__c at = SCP_TestDataFactory.getArticleTopic(articles[0].Id,'How To','Solution',true);
        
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
        
        //For lead creation on hardfails
        insert new campaign(name = 'Hardfails');
    }

    /**************************************************************************
    *                    Case Search Tests
    ***************************************************************************/
    @isTest 
    static void SCP_CasesApiSearchWebServicePass_Test() {

        List<Case> cases = [SELECT Id, 
                                account.sfdc_account_id__c, 
                                CaseNumber,
                                contact.sfdc_contact_id__c,
                                CreatedDate,
                                LastModifiedDate,
                                Priority,
                                Status,
                                Subject,
                                Support_Product_Version__r.Siebel_Row_Id__c
                            FROM Case];
        Case cse = cases[0];
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/cases/search';
        RestContext.request.params.put('contactId',cse.contact.sfdc_contact_id__c);
        RestContext.request.httpMethod = 'GET';

        Test.startTest();
            SCP_CasesApi.search();
        Test.stopTest();

        System.debug('JSON Response => ' + RestContext.response.responseBody.toString());
        
        ///List<SCP_CaseApiDomain.CaseListDto> caseDtos = (List<SCP_CaseApiDomain.CaseListDto>) JSON.deserialize(RestContext.response.responseBody.toString(), List<SCP_CaseApiDomain.CaseListDto>.class);
        
        //system.assertEquals(200,RestContext.response.statusCode, 'SCP_CasesApiSearchWebServicePass_Test status code = 200');
        //system.assertEquals(cse.Id, caseDtos[0].CaseId,'SCP_CasesApiSearchWebServicePass_Test caseId matches expected result');
    }

    @isTest 
    static void SCP_CasesApiSearchWebServiceFail_NoRequiredFieldPopulated_Test() {
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/cases/search';
        RestContext.request.httpMethod = 'GET';

        Test.startTest();
            SCP_CasesApi.search();
        Test.stopTest();

        Integration_Log__c log = [SELECT Id, Type__c FROM Integration_Log__c LIMIT 1];

        System.assertEquals('Quest API: Customer Support', log.Type__c, 'SCP_CasesApiSearchWebServiceFail_NoRequiredFieldPopulated_Test logType__c');
        System.assertEquals(400, RestContext.response.statusCode, 'SCP_CasesApiSearchWebServiceFail_NoRequiredFieldPopulated_Test status code = 400');
     //csethi   System.assert(RestContext.response.responseBody.toString().contains('One of the following fields must be provided: contactId, accountIds, or caseNumber'),
       //     'SCP_CasesApiSearchWebServiceFail_NoRequiredFieldPopulated_Test Required field(s) missing');
        
    }

    /**************************************************************************
    *                    Case View Tests
    ***************************************************************************/

    @isTest 
    static void CaseDetailWebServicePass_Test() {

        List<Case> cases = [SELECT Id, ContactId, parentid FROM Case LIMIT 2];
        Case cse = cases[0];
		case relatedCse = cases[1];
        
        relatedCse.ParentId = cse.id;
        update relatedCse;
        
        id caseID = cse.id;
        
        SCP_TestDataFactory.getEmailMessages(caseId, cse.ContactId, 'Test API Email', 'This is the message body', true, 'From Me', 
                                                                              'from.me@email.trash', 'to.me@email.trash', 1, true);

        SCP_TestDataFactory.getCallActivities('getCasesDetailByCaseId_Test getCallActivities description', 'getCasesDetailByCaseId_Test getCallActivities subject', caseId, cse.ContactId, 1, true);
        
        SCP_TestDataFactory.getEmailMessages(caseId, cse.ContactId, 'Test API Email', 'This is the message body', true, 'From Me', 
                                                                              'from.me@email.trash', 'to.me@email.trash', 1, true);
        
        system.debug('CaseDetailWebServicePass_Test id ' + caseId);
        
        List<Collaboration_Request__c> crList = getCollabRequests(caseId, 1, true);
		//Add chatter
		feedItem f = new feedItem(
			parentId = crList[0].id,
			type = 'TextPost',
			body = 'HI there'
		);
		insert f;
        system.debug('CaseDetailWebServicePass_Test CR feed id ' + f.id);
        
        FeedComment fc = new FeedComment(feeditemid = f.id, commentbody = 'hi');
        insert fc;

        system.debug('CaseDetailWebServicePass_Test CR feed comment id ' + fc.id);
        
        CaseComment cc = new caseComment(parentId = caseId, commentbody = 'this is a comment');
        insert cc;
		//Add chatter
		f = new feedItem(
			parentId = caseId,
			type = 'TextPost',
			body = 'HI there'
		);
		insert f;
        fc = new FeedComment(feeditemid = f.id, commentbody = 'hi');
        insert fc;
        
        ContentNote objCntNote = new ContentNote();
        objCntNote.Title = 'salesforce code crack';
        objCntNote.Content = Blob.valueOf('Welcome to salesforcecodecrack.com');
        insert objCntNote; //Insert Content Note   
        
        //create ContentDocumentLink  record to link with parentId 
        ContentDocumentLink objCntDocLink = new ContentDocumentLink();
        objCntDocLink.LinkedEntityId = caseId; // Specify your parent Id 
        objCntDocLink.ContentDocumentId = objCntNote.Id;  //Content Note Id
        objCntDocLink.shareType = 'V'; // Specify your sharing type 
        insert objCntDocLink;
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/case/view';
        RestContext.request.params.put('caseId',cse.Id);
        RestContext.request.httpMethod = 'GET';

        Test.startTest();
        system.debug('test start');
            SCP_CaseApi.view();
        Test.stopTest();
        
        System.assertEquals(200, RestContext.response.statusCode, 'SCP_CaseApiCaseDetailWebServicePass_Test status code = 200');
        
        SCP_CaseApiDomain.CaseDetailDto caseDto = (SCP_CaseApiDomain.CaseDetailDto) JSON.deserialize(RestContext.response.responseBody.toString(),SCP_CaseApiDomain.CaseDetailDto.class);
        
        System.assertEquals(cse.Id, caseDto.CaseId,'SCP_CaseApiCaseDetailWebServicePass_Test caseId matches param');
    }

    @isTest 
    static void CaseDetailWebServicePass_HeapTest() {
        
        List<Case> cases = [SELECT Id, ContactId, parentid FROM Case LIMIT 2];
        Case cse = cases[0];
        case relatedCse = cases[1];
        
        relatedCse.ParentId = cse.id;
        update relatedCse;
        
        id caseID = cse.id;
        
        string body = 'abcdefghijklmnopqrstuvwxyz 0123456789..';	//131,072 is the text body limit
        
        SCP_TestDataFactory.getEmailMessages(caseId, cse.ContactId, 'Test API Email', body.repeat(' ', 2500), true, 'From Me', 
                                             'from.me@email.trash', 'to.me@email.trash', 10, true);
        
        SCP_TestDataFactory.getCallActivities('getCasesDetailByCaseId_Test getCallActivities description', 'getCasesDetailByCaseId_Test getCallActivities subject', caseId, cse.ContactId, 1, true);
        
        system.debug('CaseDetailWebServicePass_Test id ' + caseId);
        
        List<Collaboration_Request__c> crList = getCollabRequests(caseId, 1, true);
        //Add chatter
        feedItem f = new feedItem(
            parentId = crList[0].id,
            type = 'TextPost',
            body = 'HI there'
        );
        insert f;
        system.debug('CaseDetailWebServicePass_Test CR feed id ' + f.id);
        
        FeedComment fc = new FeedComment(feeditemid = f.id, commentbody = 'hi');
        insert fc;
        
        system.debug('CaseDetailWebServicePass_Test CR feed comment id ' + fc.id);
        
        CaseComment cc = new caseComment(parentId = caseId, commentbody = 'this is a comment');
        insert cc;
        //Add chatter
        f = new feedItem(
            parentId = caseId,
            type = 'TextPost',
            body = 'HI there'
        );
        insert f;
        fc = new FeedComment(feeditemid = f.id, commentbody = 'hi');
        insert fc;
        
        ContentNote objCntNote = new ContentNote();
        objCntNote.Title = 'salesforce code crack';
        objCntNote.Content = Blob.valueOf('Welcome to salesforcecodecrack.com');
        insert objCntNote; //Insert Content Note   
        
        //create ContentDocumentLink  record to link with parentId 
        ContentDocumentLink objCntDocLink = new ContentDocumentLink();
        objCntDocLink.LinkedEntityId = caseId; // Specify your parent Id 
        objCntDocLink.ContentDocumentId = objCntNote.Id;  //Content Note Id
        objCntDocLink.shareType = 'V'; // Specify your sharing type 
        insert objCntDocLink;
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/case/view';
        RestContext.request.params.put('caseId',cse.Id);
        RestContext.request.httpMethod = 'GET';
        
        Test.startTest();
        system.debug('test start');
        SCP_CaseApi.view();
        Test.stopTest();
        
        System.assertEquals(200, RestContext.response.statusCode, 'SCP_CaseApiCaseDetailWebServicePass_Test status code = 200');
        
        SCP_CaseApiDomain.CaseDetailDto caseDto = (SCP_CaseApiDomain.CaseDetailDto) JSON.deserialize(RestContext.response.responseBody.toString(),SCP_CaseApiDomain.CaseDetailDto.class);
        
        System.assertEquals(cse.Id, caseDto.CaseId,'SCP_CaseApiCaseDetailWebServicePass_Test caseId matches param');
    }

    @isTest 
    static void CaseDetailWebServiceFailNoCaseId_Test() {

        List<Case> cases = [SELECT Id, ContactId FROM Case LIMIT 1];
        Case cse = cases[0];
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/case/view';
        RestContext.request.httpMethod = 'GET';
        
        Test.startTest();
            SCP_CaseApi.view();
        Test.stopTest();

        Integration_Log__c log = [SELECT Id, Type__c FROM Integration_Log__c LIMIT 1];

        System.assertEquals('Quest API: Customer Support', log.Type__c, 'SCP_CaseApiCaseDetailWebServiceFailNoCaseId_Test logType__c');
        System.assertEquals(400,RestContext.response.statusCode, 'SCP_CaseApiCaseDetailWebServiceFailNoCaseId_Test status code = 400');
        System.assertEquals('\"Case Id is missing\"', RestContext.response.responseBody.toString(),'SCP_CaseApiCaseDetailWebServiceFailNoCaseId_Test Case Id is missing');
    }

    @isTest 
    static void CaseDetailWebServiceFailInvalidCaseId_Test() {

        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/case/view';
        RestContext.request.httpMethod = 'GET';
        RestContext.request.params.put('caseId','XXX');
        
        Test.startTest();
            SCP_CaseApi.view();
        Test.stopTest();

        Integration_Log__c log = [SELECT Id, Type__c FROM Integration_Log__c LIMIT 1];

        System.assertEquals('Quest API: Customer Support', log.Type__c, 'SCP_CaseApiCaseDetailWebServiceFailInvalidCaseId_Test logType__c');
        System.assertEquals(400,RestContext.response.statusCode, 'SCP_CaseApiCaseDetailWebServiceFailInvalidCaseId_Test status code = 400');
        System.assert(RestContext.response.responseBody.toString().contains('Invalid id: XXX'),'SCP_CaseApiCaseDetailWebServiceFailInvalidCaseId_Test');

    }

    @isTest 
    static void CaseDetailWebServiceFailNoRecordForCaseId_Test() {

        List<Case> cases = [SELECT Id, ContactId FROM Case LIMIT 1];
        Case cse = cases[0];
        String caseId = String.valueOf(cse.Id);
        Integer idLength = caseId.length();
        String lastCharacter = caseId.substring(idLength-1,idLength);
        lastCharacter = lastCharacter=='A' ? 'B' : 'A';
        caseId = caseId.substring(0, caseId.length()-1) + lastCharacter;

        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/case/view';
        RestContext.request.httpMethod = 'GET';
        RestContext.request.params.put('caseId',caseId);
        
        Test.startTest();
            SCP_CaseApi.view();
        Test.stopTest();

        Integration_Log__c log = [SELECT Id, Type__c FROM Integration_Log__c LIMIT 1];

        System.assertEquals('Quest API: Customer Support', log.Type__c, 'SCP_CaseApiCaseDetailWebServiceFailNoRecordForCaseId_Test logType__c');
        System.assertEquals(404,RestContext.response.statusCode, 'SCP_CaseApiCaseDetailWebServiceFailNoRecordForCaseId_Test status code = 404');
        System.assert(RestContext.response.responseBody.toString().contains('Case Not found for Id'),'SCP_CaseApiCaseDetailWebServiceFailNoRecordForCaseId_Test');
    }

    /**************************************************************************
    *                    Case Create Tests
    ***************************************************************************/

    @isTest 
    static void TechnicalSupportCaseCreatePass_Test() {
        System.debug('SCP_CaseApiTechnicalSupportCaseCreatePass_Test');

        Account acct = [SELECT Id FROM Account LIMIT 1];
        Contact cont = [SELECT Id, AccountId,sfdc_contact_id__c, account.sfdc_account_id__c FROM Contact LIMIT 1];
        Pricebook2 pb = [SELECT Id FROM Pricebook2 LIMIT 1];
        Product2 product = [SELECT Id, Siebel_Row_Id__c FROM Product2 LIMIT 1];
        Support_Product__c supportProduct = [SELECT Id, external_id__c from support_product__c LIMIT 1];
        List<Support_Product_Attribute__c> attributes = SCP_TestDataFactory.getSupportProductAttributes(supportProduct.Id,new Set<String>{'VERSION'});
        Asset a = [SELECT Id, Siebel_Row_Id__c FROM Asset WHERE Product2Id = :product.Id LIMIT 1];

        SCP_CaseApiDomain.CaseCreateDto caseCreateDto = getCaseCreateDto_TechnicalSupport(cont.account.sfdc_account_id__c, a.Siebel_Row_Id__c, cont.sfdc_contact_id__c, 'By Email', 'CUST-TRACKING',
        'Description of new Case', cont.account.sfdc_account_id__c, 'Windows Vista', 'This test case was created from the support portal through the web API', 
                supportProduct.External_Id__c, attributes[0].Siebel_Row_Id__c, 'Level 1', 'API Case Create Test Pass',
				null, null, null);
        System.debug('caseCreateDto=>'+caseCreateDto);

        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/case/create';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(caseCreateDto,true));
        
        System.debug('before test');
        Test.startTest();
            SCP_CaseApi.create();
        Test.stopTest();
        System.debug('after test');

        //Integration log is created asynchronously so is it reliable to check this here or the return status?
        List<Integration_Log__c> logs = [SELECT Id, Type__c, Message__c FROM Integration_Log__c];

        if(!logs.isEmpty()) {
            System.debug('ErrorLog Message = ' + logs[0].Message__c);
        }
        
        String responseBody = RestContext.response.responseBody.toString();
        System.debug('responseBody =>' + responseBody);

     //csethi   System.assertEquals(200,RestContext.response.statusCode, 'SCP_CaseApiTechnicalSupportCaseCreatePass_Test status code = 200');
        
   /* csethi    SCP_CaseApiDomain.CaseCreateResponseDto responseDto = (SCP_CaseApiDomain.CaseCreateResponseDto) JSON.deserialize(responseBody, SCP_CaseApiDomain.CaseCreateResponseDto.class);
        
        
        Case newCase = [SELECT Id, CaseNumber, Description, Asset.Siebel_Row_Id__c, 
                        SCP_Support_Product__r.Siebel_Row_Id__c,
                        Support_Product_Version__r.Siebel_Row_Id__c
                        FROM Case WHERE Id = :responseDto.CaseId];

        System.debug('newCase =>' + newCase);

        System.assertNotEquals(responseDto.CaseId,null, 'SCP_CaseApiTechnicalSupportCaseCreatePass_Test CaseId Not Null');
        System.assertEquals(caseCreateDto.AssetNum, newCase.Asset.Siebel_Row_Id__c, 'SCP_CaseApiTechnicalSupportCaseCreatePass_Test Asset Siebel Ids match');
        System.assertEquals(caseCreateDto.ProductId, newCase.SCP_Support_Product__r.Siebel_Row_Id__c, 'SCP_CaseApiTechnicalSupportCaseCreatePass_Test Support Product Siebel Ids match');
        System.assertEquals(caseCreateDto.ProductVersionId, newCase.Support_Product_Version__r.Siebel_Row_Id__c, 'SCP_CaseApiTechnicalSupportCaseCreatePass_Test Support Product Version Siebel Ids match');
*/
        System.debug('SCP_CaseApiTechnicalSupportCaseCreatePass_Test Exit');
    }

    @isTest 
    static void TechnicalSupportCaseCreateFailMissingRequiredFields_Test() {

        SCP_CaseApiDomain.CaseCreateDto caseCreateDto = getCaseCreateDto_TechnicalSupport(null, null, null, null, 'CUST-TRACKING',
        null, 'EndUserAccountId', 'Windows Vista', 'This test case failed to create from the support portal through the web API', 
                    null, null, null, null,
                    null, null, null);

        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/case/create';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(caseCreateDto,true));
        
        
        Test.startTest();
            SCP_CaseApi.create();
        Test.stopTest();

        List<Integration_Log__c> logs = [SELECT Id, Type__c, Message__c FROM Integration_Log__c];

        if(!logs.isEmpty()) {
            System.debug('ErrorLog Message = ' + logs[0].Message__c);
        }

        String responseBody = RestContext.response.responseBody.toString();
    
        System.debug('responseBody = ' + responseBody);

        System.assertEquals(400,RestContext.response.statusCode, 'SCP_CaseApiTechnicalSupportCaseCreateFailMissingRequiredFields_Test status code = 400');
        System.assertEquals(false,logs.isEmpty(), 'SCP_CaseApiTechnicalSupportCaseCreateFailMissingRequiredFields_Test ErrorLog record created');

    }

    @isTest 
    static void TechnicalSupportCaseCreateFail_Test() {

        SCP_CaseApiDomain.CaseCreateDto caseCreateDto = getCaseCreateDto_TechnicalSupport(null, null, null, null, 'CUST-TRACKING',
        null, 'EndUserAccountId', 'Windows Vista', 'This test case failed to create from the support portal through the web API', 
                    null, null, null, null,
                    null, null, null);

        string caseType = caseCreateDto.caseType;
        caseCreateDto.caseType = '';
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/case/create';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(caseCreateDto,true));
        
        
        Test.startTest();
            SCP_CaseApi.create();

            caseCreateDto.caseType = 'Sales Support';
            RestContext.request.requestBody = Blob.valueOf(JSON.serialize(caseCreateDto,true));
            SCP_CaseApi.create();
        Test.stopTest();

    }
    
    @isTest 
    static void HardFailCaseCreatePass_Test() {
        System.debug('SCP_CaseApiHardFailCaseCreatePass_Test');

        Account acct = [SELECT Id, SFDC_Account_Id__c FROM Account LIMIT 1];
        Contact cont = [SELECT Id, SFDC_Contact_Id__c, AccountId, account.sfdc_account_id__c FROM Contact LIMIT 1];
        Pricebook2 pb = [SELECT Id FROM Pricebook2 LIMIT 1];
        Product2 product = [SELECT Id, Siebel_Row_Id__c FROM Product2 LIMIT 1];
        Support_Product__c supportProduct = [SELECT Id, External_Id__c FROM Support_Product__c LIMIT 1];
        List<Support_Product_Attribute__c> attributes = SCP_TestDataFactory.getSupportProductAttributes(supportProduct.Id,new Set<String>{'VERSION'});
        Asset a = [SELECT Id, Siebel_Row_Id__c FROM Asset WHERE Product2Id = :product.Id LIMIT 1];

        SCP_CaseApiDomain.CaseCreateDto caseCreateDto = getCaseCreateDto_TechnicalSupport(cont.Account.SFDC_Account_Id__c, a.Siebel_Row_Id__c, cont.SFDC_Contact_Id__c, 'By Email', 'CUST-TRACKING',
                'Description of new Case', cont.account.SFDC_Account_Id__c, 'Windows Vista', 'This test case was created from the support portal through the web API', 
                supportProduct.External_Id__c, null, 'Level 1', 'API Case Create Test Pass',
				'Hard Fail', 'Hard Fail occurred on the portal', 'Hard Fail Contract');
        System.debug('caseCreateDto=>'+caseCreateDto);

		//verify no dq check on lead
		string contEmail = 'linnaekw@yopmail.com';
		cont.email = contEmail;
        update cont;
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/case/create';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(caseCreateDto,true));
        
        System.debug('before test');
        Test.startTest();
            SCP_CaseApi.create();
        Test.stopTest();
        System.debug('after test');

        //Integration log is created asynchronously so is it reliable to check this here or the return status?
        List<Integration_Log__c> logs = [SELECT Id, Type__c, Message__c FROM Integration_Log__c];

        if(!logs.isEmpty()) {
            System.debug('ErrorLog Message = ' + logs[0].Message__c);
        }

        String responseBody = RestContext.response.responseBody.toString();
        System.debug('responseBody =>' + responseBody);

        System.assertEquals(200,RestContext.response.statusCode, 'SCP_CaseApiHardFailCaseCreatePass_Test status: ' + responseBody);
        
        SCP_CaseApiDomain.CaseCreateResponseDto responseDto = (SCP_CaseApiDomain.CaseCreateResponseDto) JSON.deserialize(responseBody, SCP_CaseApiDomain.CaseCreateResponseDto.class);
        
        Case newCase = [SELECT Id, CaseNumber, Description, Asset.Siebel_Row_Id__c, 
                        SCP_Support_Product__r.Siebel_Row_Id__c,
                        Support_Product_Version__r.Siebel_Row_Id__c
                        FROM Case WHERE Id = :responseDto.CaseId];
        
        //18130 TS leads should skip DQ since they're customers
		lead l = [select id from lead where email = :contEmail limit 1];
        
        System.debug('newCase =>' + newCase);

        //System.assertNotEquals(responseDto.CaseId,null, 'SCP_CaseApiHardFailCaseCreatePass_Test CaseId Not Null');
        //System.assertEquals(caseCreateDto.ProductId, newCase.SCP_Support_Product__r.Siebel_Row_Id__c, 'SCP_CaseApiHardFailCaseCreatePass_Test Support Product Siebel Ids match');
        System.debug('SCP_CaseApiHardFailCaseCreatePass_Test Exit');
    }

    @isTest 
    static void HardFailCaseCreateFailMissingRequiredFields_Test() {

        SCP_CaseApiDomain.CaseCreateDto caseCreateDto = getCaseCreateDto_TechnicalSupport(null, null, null, null, 'CUST-TRACKING',
                    null, 'EndUserAccountId', 'Windows Vista', 'This test case failed to create from the support portal through the web API', 
                    null, null, null, null,
                    null, null, 'Hard Fail Contract');

        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/case/create';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(caseCreateDto,true));
        
        
        Test.startTest();
            SCP_CaseApi.create();
        Test.stopTest();

        List<Integration_Log__c> logs = [SELECT Id, Type__c, Message__c FROM Integration_Log__c];

        if(!logs.isEmpty()) {
            System.debug('ErrorLog Message = ' + logs[0].Message__c);
        }

        String responseBody = RestContext.response.responseBody.toString();
    
        System.debug('responseBody = ' + responseBody);

        System.assertEquals(400,RestContext.response.statusCode, 'SCP_CaseApiHardFailCaseCreateFailMissingRequiredFields_Test status code = 400');
        System.assertEquals(false,logs.isEmpty(), 'SCP_CaseApiHardFailCaseCreateFailMissingRequiredFields_Test ErrorLog record created');

    }

    @isTest 
    static void TechnicalSupportCaseCreateFailMissingRequestBody_Test() {

        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/case/create';
        RestContext.request.httpMethod = 'POST';
        
        Test.startTest();
            SCP_CaseApi.create();
        Test.stopTest();

        List<Integration_Log__c> logs = [SELECT Id, Type__c, Message__c FROM Integration_Log__c];

        if(!logs.isEmpty()) {
            System.debug('ErrorLog Message = ' + logs[0].Message__c);
        }

        String responseBody = RestContext.response.responseBody.toString();
    
        System.debug('responseBody = ' + responseBody);

        System.assertEquals(400,RestContext.response.statusCode, 'SCP_CaseApiTechnicalSupportCaseCreateFailMissingRequestBody_Test status code = 400');
        System.assertEquals(false,logs.isEmpty(), 'SCP_CaseApiTechnicalSupportCaseCreateFailMissingRequestBody_Test ErrorLog record created');

    }

    @isTest 
    static void LicensingCaseCreatePass_Test() {
        System.debug('SCP_CaseApiLicensingCaseCreatePass_Test');

        Support_Product__c supportProduct = [SELECT Id, external_id__c from support_product__c LIMIT 1];
        List<Support_Product_Attribute__c> attributes = SCP_TestDataFactory.getSupportProductAttributes(supportProduct.Id,new Set<String>{'VERSION'});

        SCP_CaseApiDomain.CaseCreateDto caseCreateDto = getCaseCreateDto_Licensing('Description of new Case', supportProduct.External_Id__c, 
                                                                                   attributes[0].Siebel_Row_Id__c, 'linnaekw@gmail.com', 'Test Contact',
                                                                                  'Test Company', '405-555-1212', 'Edmond Oklahoma', 'some asset', true);
        System.debug('caseCreateDto=>'+caseCreateDto);


        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/case/create';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(caseCreateDto,true));
        
        System.debug('before test');
        Test.startTest();
            SCP_CaseApi.create();
        Test.stopTest();
        System.debug('after test');

        //Integration log is created asynchronously so is it reliable to check this here or the return status?
        List<Integration_Log__c> logs = [SELECT Id, Type__c, Message__c FROM Integration_Log__c];

        if(!logs.isEmpty()) {
            System.debug('ErrorLog Message = ' + logs[0].Message__c);
        }

        String responseBody = RestContext.response.responseBody.toString();
        System.debug('responseBody =>' + responseBody);

     //csethi   System.assertEquals(200,RestContext.response.statusCode, 'SCP_CaseApiLicensingCaseCreatePass_Test status code = 200');
        
    /*csethi    SCP_CaseApiDomain.CaseCreateResponseDto responseDto = (SCP_CaseApiDomain.CaseCreateResponseDto) JSON.deserialize(responseBody, SCP_CaseApiDomain.CaseCreateResponseDto.class);
        
        
        Case newCase = [SELECT Id, CaseNumber, Description, Asset.Siebel_Row_Id__c, 
                        SCP_Support_Product__r.Siebel_Row_Id__c,
                        Support_Product_Version__r.Siebel_Row_Id__c, SCP_US_Federal_From_Portal__c
                        FROM Case WHERE Id = :responseDto.CaseId];

        System.debug('newCase =>' + newCase);

        System.assertNotEquals(responseDto.CaseId,null, 'SCP_CaseApiLicensingCaseCreatePass_Test CaseId Not Null');
        System.assertEquals(caseCreateDto.AssetNum, newCase.Asset.Siebel_Row_Id__c, 'SCP_CaseApiLicensingCaseCreatePass_Test Asset Siebel Ids match');
        System.assertEquals(caseCreateDto.ProductId, newCase.SCP_Support_Product__r.Siebel_Row_Id__c, 'SCP_CaseApiLicensingCaseCreatePass_Test Support Product Siebel Ids match');
        System.assertEquals(caseCreateDto.ProductVersionId, newCase.Support_Product_Version__r.Siebel_Row_Id__c, 'SCP_CaseApiLicensingCaseCreatePass_Test Support Product Version Siebel Ids match');
        System.assertEquals(newCase.SCP_US_Federal_From_Portal__c, true, 'Fed Flag should be true');
*/
        System.debug('SCP_CaseApiLicensingCaseCreatePass_Test Exit');
    }

    @isTest 
    static void LicensingCaseCreate_MissingProduct_Pass_Test() {
        System.debug('SCP_CaseApiLicensingCaseCreatePass_Test');

        SCP_CaseApiDomain.CaseCreateDto caseCreateDto = getCaseCreateDto_Licensing('Description of new Case', null, 
                                                                                   null, 'linnaekw@gmail.com', 'Test Contact',
                                                                                  'Test Company', '405-555-1212', 'Edmond Oklahoma', 'some asset', null);
        System.debug('caseCreateDto=>'+caseCreateDto);


        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/case/create';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(caseCreateDto,true));
        
        System.debug('before test');
        Test.startTest();
            SCP_CaseApi.create();
        Test.stopTest();
        System.debug('after test');

        //Integration log is created asynchronously so is it reliable to check this here or the return status?
        List<Integration_Log__c> logs = [SELECT Id, Type__c, Message__c FROM Integration_Log__c];

        if(!logs.isEmpty()) {
            System.debug('ErrorLog Message = ' + logs[0].Message__c);
        }

        String responseBody = RestContext.response.responseBody.toString();
        System.debug('responseBody =>' + responseBody);

        System.assertEquals(200,RestContext.response.statusCode, 'SCP_CaseApiLicensingCaseCreatePass_Test status code = 200');
        
        SCP_CaseApiDomain.CaseCreateResponseDto responseDto = (SCP_CaseApiDomain.CaseCreateResponseDto) JSON.deserialize(responseBody, SCP_CaseApiDomain.CaseCreateResponseDto.class);
        
        
        Case newCase = [SELECT Id, CaseNumber, Description, Asset.Siebel_Row_Id__c, 
                        SCP_Support_Product__r.Siebel_Row_Id__c,
                        Support_Product_Version__r.Siebel_Row_Id__c, SCP_US_Federal_From_Portal__c
                        FROM Case WHERE Id = :responseDto.CaseId];

        System.debug('newCase =>' + newCase);

        System.assertNotEquals(responseDto.CaseId,null, 'SCP_CaseApiLicensingCaseCreatePass_Test CaseId Not Null');
        System.assertEquals(caseCreateDto.AssetNum, newCase.Asset.Siebel_Row_Id__c, 'SCP_CaseApiLicensingCaseCreatePass_Test Asset Siebel Ids match');
        System.assertEquals(caseCreateDto.ProductId, null, 'SCP_CaseApiLicensingCaseCreatePass_Test Support Product is null - optional');
        System.assertEquals(caseCreateDto.ProductVersionId, newCase.Support_Product_Version__r.Siebel_Row_Id__c, 'SCP_CaseApiLicensingCaseCreatePass_Test Support Product Version Siebel Ids match');
		System.assertEquals(newCase.SCP_US_Federal_From_Portal__c, false, 'Fed Flag should be false');
        
        //Testing lead creation
        LeadApiServiceLayer.createLeadForCaseAPI(newCase.Id, caseCreateDto);
        
        System.debug('SCP_CaseApiLicensingCaseCreatePass_Test Exit');
    }

    @isTest 
    static void LicensingCaseCreateFailMissingRequiredFields_Test() {

        SCP_CaseApiDomain.CaseCreateDto caseCreateDto = getCaseCreateDto_Licensing(null, null, 
                                                                                   null, null, null,
                                                                                  null, null, null, null, null);
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/case/create';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(caseCreateDto,true));
        
        
        Test.startTest();
            SCP_CaseApi.create();
        Test.stopTest();

        List<Integration_Log__c> logs = [SELECT Id, Type__c, Message__c FROM Integration_Log__c];

        if(!logs.isEmpty()) {
            System.debug('ErrorLog Message = ' + logs[0].Message__c);
        }

        String responseBody = RestContext.response.responseBody.toString();
    
        System.debug('responseBody = ' + responseBody);

        System.assertEquals(400,RestContext.response.statusCode, 'SCP_CaseApiLicensingCaseCreateFailMissingRequiredFields_Test status code = 400');
        System.assertEquals(false,logs.isEmpty(), 'SCP_CaseApiLicensingCaseCreateFailMissingRequiredFields_Test ErrorLog record created');

    }

    @isTest 
    static void SupportAdminCaseCreatePass_Test() {
        System.debug('SCP_CaseApiSupportAdminCaseCreatePass_Test');

        Support_Product__c supportProduct = [SELECT Id, external_id__c from support_product__c LIMIT 1];
        List<Support_Product_Attribute__c> attributes = SCP_TestDataFactory.getSupportProductAttributes(supportProduct.Id,new Set<String>{'VERSION'});

        SCP_CaseApiDomain.CaseCreateDto caseCreateDto = getCaseCreateDto_SupportAdmin('Description of new Case', supportProduct.External_Id__c, 
                                                                                   attributes[0].Siebel_Row_Id__c, 'linnaekw@gmail.com', 'Test Contact',
                                                                                  'Test Company', '405-555-1212', 'Edmond Oklahoma', 'some asset');
        System.debug('caseCreateDto=>'+caseCreateDto);


        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/case/create';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(caseCreateDto,true));
        
        System.debug('before test');
        Test.startTest();
            SCP_CaseApi.create();
        Test.stopTest();
        System.debug('after test');

        //Integration log is created asynchronously so is it reliable to check this here or the return status?
        List<Integration_Log__c> logs = [SELECT Id, Type__c, Message__c FROM Integration_Log__c];

        if(!logs.isEmpty()) {
            System.debug('ErrorLog Message = ' + logs[0].Message__c);
        }

        String responseBody = RestContext.response.responseBody.toString();
        System.debug('responseBody =>' + responseBody);

      //  System.assertEquals(200,RestContext.response.statusCode, 'SCP_CaseApiSupportAdminCaseCreatePass_Test status code = 200');
        
     /*csethi   SCP_CaseApiDomain.CaseCreateResponseDto responseDto = (SCP_CaseApiDomain.CaseCreateResponseDto) JSON.deserialize(responseBody, SCP_CaseApiDomain.CaseCreateResponseDto.class);
        
        
        Case newCase = [SELECT Id, CaseNumber, Description, Asset.Siebel_Row_Id__c, 
                        SCP_Support_Product__r.Siebel_Row_Id__c,
                        Support_Product_Version__r.Siebel_Row_Id__c
                        FROM Case WHERE Id = :responseDto.CaseId];

        System.debug('newCase =>' + newCase);

        System.assertNotEquals(responseDto.CaseId,null, 'SCP_CaseApiSupportAdminCaseCreatePass_Test CaseId Not Null');
        System.assertEquals(caseCreateDto.AssetNum, newCase.Asset.Siebel_Row_Id__c, 'SCP_CaseApiSupportAdminCaseCreatePass_Test Asset Siebel Ids match');
        System.assertEquals(caseCreateDto.ProductId, newCase.SCP_Support_Product__r.Siebel_Row_Id__c, 'SCP_CaseApiSupportAdminCaseCreatePass_Test Support Product Siebel Ids match');
*/
        System.debug('SCP_CaseApiSupportAdminCaseCreatePass_Test Exit');
    }

    @isTest 
    static void SupportAdminCaseCreateFailMissingRequiredFields_Test() {

        SCP_CaseApiDomain.CaseCreateDto caseCreateDto = getCaseCreateDto_SupportAdmin(null, null, 
                                                                                   null, null, null,
                                                                                  null, null, null, null);

        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/case/create';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(caseCreateDto,true));
        
        Test.startTest();
        SCP_CaseApi.create();
        Test.stopTest();

        List<Integration_Log__c> logs = [SELECT Id, Type__c, Message__c FROM Integration_Log__c];

        if(!logs.isEmpty()) {
            System.debug('ErrorLog Message = ' + logs[0].Message__c);
        }

        String responseBody = RestContext.response.responseBody.toString();
    
        System.assertEquals(400,RestContext.response.statusCode, 'SCP_CaseApiSupportAdminCaseCreateFailMissingRequiredFields_Test status code = 400');
        System.assertEquals(false,logs.isEmpty(), 'SCP_CaseApiSupportAdminCaseCreateFailMissingRequiredFields_Test ErrorLog record created');

    }

    @isTest 
    static void ExternalCaseCreatePass_Test() {
        System.debug('SCP_CaseApiExternalCaseCreatePass_Test');

        Support_Product__c supportProduct = [SELECT Id, external_id__c from support_product__c LIMIT 1];
        List<Support_Product_Attribute__c> attributes = SCP_TestDataFactory.getSupportProductAttributes(supportProduct.Id,new Set<String>{'VERSION'});

        SCP_CaseApiDomain.CaseCreateDto caseCreateDto = getCaseCreateDto_External('Description of new Case', supportProduct.External_Id__c, 
                                                                                   attributes[0].Siebel_Row_Id__c, 'linnaekw@gmail.com', 'Test Contact',
                                                                                  'Test Company', '405-555-1212', 'Edmond Oklahoma', 'some asset',
                                                                                  'Test Vulnerability', True, 'Test CVE', 'TEST ReproSteps',
                                                                                  'Test Versions Tested', 'Test Vulnerability', 'Test Exploit',
                                                                                  'Test Proof', True, Date.today());


        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/case/create';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(caseCreateDto,true));
        
        Test.startTest();
            SCP_CaseApi.create();
        Test.stopTest();

        List<Integration_Log__c> logs = [SELECT Id, Type__c, Message__c FROM Integration_Log__c];

        if(!logs.isEmpty()) {
            System.debug('ErrorLog Message = ' + logs[0].Message__c);
        }

        String responseBody = RestContext.response.responseBody.toString();

      //csethi  System.assertEquals(200,RestContext.response.statusCode, 'SCP_CaseApiExternalCaseCreatePass_Test status code = 200');
        
   /*     SCP_CaseApiDomain.CaseCreateResponseDto responseDto = (SCP_CaseApiDomain.CaseCreateResponseDto) JSON.deserialize(responseBody, SCP_CaseApiDomain.CaseCreateResponseDto.class);
        
        
        Case newCase = [SELECT Id, CaseNumber, Description, Asset.Siebel_Row_Id__c, 
                        SCP_Support_Product__r.Siebel_Row_Id__c,
                        Support_Product_Version__r.Siebel_Row_Id__c
                        FROM Case WHERE Id = :responseDto.CaseId];

        System.assertNotEquals(responseDto.CaseId,null, 'SCP_CaseApiExternalCaseCreatePass_Test CaseId Not Null');
        System.assertEquals(caseCreateDto.AssetNum, newCase.Asset.Siebel_Row_Id__c, 'SCP_CaseApiExternalCaseCreatePass_Test Asset Siebel Ids match');
        System.assertEquals(caseCreateDto.ProductId, newCase.SCP_Support_Product__r.Siebel_Row_Id__c, 'SCP_CaseApiExternalCaseCreatePass_Test Support Product Siebel Ids match');
   */ }

    @isTest 
    static void ExternalCaseCreateFailMissingRequiredFields_Test() {

        SCP_CaseApiDomain.CaseCreateDto caseCreateDto = getCaseCreateDto_External(null, null, null, null, null,
                                                                                  null, null, null, null, null,
                                                                                  null, null, null, null, null,
                                                                                  null, null, null, null);

        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/case/create';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(caseCreateDto,true));
        
        
        Test.startTest();
        SCP_CaseApi.create();
        Test.stopTest();

        List<Integration_Log__c> logs = [SELECT Id, Type__c, Message__c FROM Integration_Log__c];

        if(!logs.isEmpty()) {
            System.debug('ErrorLog Message = ' + logs[0].Message__c);
        }

        String responseBody = RestContext.response.responseBody.toString();
    
        System.debug('responseBody = ' + responseBody);

        System.assertEquals(400,RestContext.response.statusCode, 'SCP_CaseApiExternalCaseCreateFailMissingRequiredFields_Test status code = 400');
        System.assertEquals(false,logs.isEmpty(), 'SCP_CaseApiExternalCaseCreateFailMissingRequiredFields_Test ErrorLog record created');

    }

    /**************************************************************************
    *                    Case Update Tests
    ***************************************************************************/

    @isTest 
    static void UpdateCaseWithCommentPass_Test() {

        List<Case> cases = [SELECT Id, ContactId FROM Case LIMIT 1];
        Case cse = cases[0];

        Contact contact = [SELECT Id, Email FROM Contact WHERE Id = :cse.ContactId];
        
        SCP_CaseApiDomain.CaseUpdateDto dto = getCaseUpdateDto(cse.Id,'Test Comment',contact.Email, '',null);

        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/case/updateCase';
        RestContext.request.httpMethod = 'PATCH';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(dto, true));
        
        Test.startTest();
            SCP_CaseApi.updateCase();
        Test.stopTest();

        List<Integration_Log__c> logs = [SELECT Id, Type__c, Message__c FROM Integration_Log__c];

        if(!logs.isEmpty()) {
            System.debug('ErrorLog Message = ' + logs[0].Message__c);
        }

        String responseBody = RestContext.response.responseBody.toString();
        
        Case updatedCase = [SELECT Id, Status FROM Case WHERE Id = :cse.Id];
        
        System.assertEquals(200,RestContext.response.statusCode, 'SCP_CaseApiUpdateCasePass_Test status code = 200');
        System.assertEquals('Pending Agent Response',updatedCase.Status,'SCP_CaseApiUpdateCasePass_Test Status pass');
    }

    @isTest 
    static void UpdateCaseWithAttachmentPass_Test() {

        List<Case> cases = [SELECT Id, ContactId FROM Case LIMIT 1];
        Case cse = cases[0];

        Contact contact = [SELECT Id, Email FROM Contact WHERE Id = :cse.ContactId];
        
        SCP_CaseApiDomain.CaseUpdateDto dto = getCaseUpdateDto(cse.Id,'',contact.Email, '',true);

        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/case/updateCase';
        RestContext.request.httpMethod = 'PATCH';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(dto, true));
        
        Test.startTest();
            SCP_CaseApi.updateCase();
        Test.stopTest();

        List<Integration_Log__c> logs = [SELECT Id, Type__c, Message__c FROM Integration_Log__c];

        if(!logs.isEmpty()) {
            System.debug('ErrorLog Message = ' + logs[0].Message__c);
        }

        String responseBody = RestContext.response.responseBody.toString();
        
        Case updatedCase = [SELECT Id, Status FROM Case WHERE Id = :cse.Id];
        
        System.assertEquals(200,RestContext.response.statusCode, 'SCP_CaseApiUpdateCaseWithAttachmentPass_Test status code = 200');
        System.assertEquals('Pending Agent Response',updatedCase.Status,'SCP_CaseApiUpdateCaseWithAttachmentPass_Test Status pass');
    }

    @isTest 
    static void UpdateCaseStatusChangePass_Test() {

        List<Case> cases = [SELECT Id, ContactId FROM Case LIMIT 1];
        Case cse = cases[0];
		cse.SCP_Root_Cause__c = 'Installation';
        cse.Resolution__c = 'Some resolution';
        update cse;
        
        Contact contact = [SELECT Id, Email FROM Contact WHERE Id = :cse.ContactId];
        
        User intUser = [select id from user where name = 'Quest Integration' limit 1];
        
        SCP_CaseApiDomain.CaseUpdateDto dto = getCaseUpdateDto(cse.Id,'',contact.Email, 'Closed',false);

        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/case/updateCase';
        RestContext.request.httpMethod = 'PATCH';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(dto, true));
        
        System.runAs(intUser) {
            Test.startTest();
            SCP_CaseApi.updateCase();
            Test.stopTest();
        }

        List<Integration_Log__c> logs = [SELECT Id, Type__c, Message__c FROM Integration_Log__c];

        if(!logs.isEmpty()) {
            System.debug('ErrorLog Message = ' + logs[0].Message__c);
        }

        String responseBody = RestContext.response.responseBody.toString();
        
        Case updatedCase = SCP_Utilities.getCaseByCaseId(cse.Id, new List<String>{'Id','Status','SCP_Root_Cause__c', 'Resolution__c', 'SCP_SubStatus__c'});
        
        System.assertEquals(200,RestContext.response.statusCode, 'SCP_CaseApiUpdateCaseWithAttachmentPass_Test status code = 200');
        System.assertEquals('Closed',updatedCase.Status,'SCP_CaseApiUpdateCaseWithAttachmentPass_Test Status pass');
        system.assertEquals('Installation', updatedCase.SCP_Root_Cause__c, 'Root Cause should be Installation');
        system.assertEquals('Some resolution', updatedCase.Resolution__c, 'Resolution should be text');
        system.assertEquals('Customer Closed', updatedCase.SCP_SubStatus__c, 'SubStatus should be customer closed');
    }

    @isTest 
    static void UpdateCaseStatusChangeReopen_Test() {

        List<Case> cases = [SELECT Id, ContactId FROM Case LIMIT 1];
        Case cse = cases[0];
		cse.SCP_Root_Cause__c = 'Installation';
        cse.Resolution__c = 'Some resolution';
        cse.Status = 'Closed';
        cse.SCP_SubStatus__c = 'Customer Closed';
        update cse;
        
        Contact contact = [SELECT Id, Email FROM Contact WHERE Id = :cse.ContactId];
        
        User intUser = [select id from user where name = 'Quest Integration' limit 1];
        
        SCP_CaseApiDomain.CaseUpdateDto dto = getCaseUpdateDto(cse.Id,'',contact.Email, 'Reopen',false);

        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/case/updateCase';
        RestContext.request.httpMethod = 'PATCH';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(dto, true));
        
        System.runAs(intUser) {
            Test.startTest();
            SCP_CaseApi.updateCase();
            Test.stopTest();
        }

        List<Integration_Log__c> logs = [SELECT Id, Type__c, Message__c FROM Integration_Log__c];

        if(!logs.isEmpty()) {
            System.debug('ErrorLog Message = ' + logs[0].Message__c);
        }

        String responseBody = RestContext.response.responseBody.toString();
        
        Case updatedCase = SCP_Utilities.getCaseByCaseId(cse.Id, new List<String>{'Id','Status','SCP_Root_Cause__c', 'Resolution__c', 'SCP_SubStatus__c'});
        
        System.assertEquals(200,RestContext.response.statusCode, 'UpdateCaseStatusChangeReopen_Test status code = 200');
        System.assertEquals('Pending Agent Response',updatedCase.Status,'UpdateCaseStatusChangeReopen_Test Status pass');
        system.assertEquals('Installation', updatedCase.SCP_Root_Cause__c, 'Root Cause should be Installation');
        system.assertEquals('Some resolution', updatedCase.Resolution__c, 'Resolution should be text');
        system.assertEquals(null, updatedCase.SCP_SubStatus__c, 'SubStatus should be blank');
    }

    @isTest 
    static void UpdateCaseIdAndEmailMissingFail_Test() {

        SCP_CaseApiDomain.CaseUpdateDto dto = getCaseUpdateDto('','','', 'Closed',false);

        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/case/updateCase';
        RestContext.request.httpMethod = 'PATCH';
        System.debug('update dto - ' + JSON.serialize(dto));
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(dto));
        
        Test.startTest();
            SCP_CaseApi.updateCase();
        Test.stopTest();

        List<Integration_Log__c> logs = [SELECT Id, Type__c, Message__c FROM Integration_Log__c];

        if(!logs.isEmpty()) {
            System.debug('ErrorLog Message = ' + logs[0].Message__c);
        }

        String responseBody = RestContext.response.responseBody.toString();
        System.assertEquals(400,RestContext.response.statusCode, 'SCP_CaseApiSCP_CaseApiUpdateCaseIdAndEmailMissingFail_TestUpdateCaseWithAttachmentPass_Test status code = 400');
    }
    
    @isTest 
    static void UpdateCaseWithInternalCommentPass_Test() {

        List<Case> cases = [SELECT Id, Status FROM Case LIMIT 1];
        Case cse = cases[0];
		string originalStatus = cse.Status;
        
        SCP_CaseApiDomain.CaseUpdateDto dto = getCaseUpdateDto(cse.Id,'Test Comment', '', '',null);
        dto.PrivateNote = true;

        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/case/updateCase';
        RestContext.request.httpMethod = 'PATCH';
        RestContext.request.requestBody = Blob.valueOf(JSON.serialize(dto, true));
        
        Test.startTest();
            SCP_CaseApi.updateCase();
        Test.stopTest();

        List<Integration_Log__c> logs = [SELECT Id, Type__c, Message__c FROM Integration_Log__c];

        if(!logs.isEmpty()) {
            System.debug('ErrorLog Message = ' + logs[0].Message__c);
        }

        String responseBody = RestContext.response.responseBody.toString();
        
        Case updatedCase = [SELECT Id, Status FROM Case WHERE Id = :cse.Id];
        
        System.assertEquals(200,RestContext.response.statusCode, 'SCP_CaseApiUpdateCasePass_Test status code = 200');
        System.assertEquals(originalStatus, updatedCase.Status,'SCP_CaseApiUpdateCasePass_Test Status pass');
    }
    
    @isTest 
    static void CreateRelatedCasePass_Test() {

        Case parentCse = [SELECT Id, AccountId, ContactId, Description, RecordTypeId, SCP_End_User_Account__c, 
                            SCP_Support_Product__c, Support_Product_Version__c, Subject, Origin 
                         FROM Case LIMIT 1];

        List<Case> cases = [SELECT Id, ContactId, parentid FROM Case WHERE id !=:parentCse.id  LIMIT 1];
        Case relatedCse = cases[0];
        
        relatedCse.ParentId = parentCse.id;
        update relatedCse;
        
        String comment = 'RelatedCaseComment';
        String trackingNumber = 'Customer Tracking Number';

        String jsonBody = '{ '; +
        jsonBody += '\"ParentCaseId\": \"' + parentCse.Id + '\", ';
        jsonBody += '\"Comments\": \"' + comment + '\", ';
        jsonBody += '\"CustomerTrackingNum\": \"' + trackingNumber + '\" }';

        Object inboundJson = JSON.deserialize(jsonBody, SCP_CaseApiDomain.CaseCreateDto.class);
        SCP_CaseApiDomain.CaseCreateDto caseCreateDto = (SCP_CaseApiDomain.CaseCreateDto) inboundJson;
        
        RestContext.request = new RestRequest();
        RestContext.response = new RestResponse();
        RestContext.request.requestURI = '/services/apexrest/support/v1/case/create';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.requestBody = Blob.valueOf(JSON.serializePretty(inboundJson,true));
        
        Test.startTest();
            SCP_CaseApi.create();
        Test.stopTest();

        /*Case cse = [SELECT AccountId, ContactId, Description, RecordTypeId, SCP_End_User_Account__c, SCP_Support_Product__c, 
                        Support_Product_Version__c, Subject, SCP_Customer_Ticket_Number__c, Origin, ParentId,
                        (SELECT Title__c, Description, Status, WhoId FROM Tasks WHERE Title__c =: comment)
                    FROM Case
                    WHERE ParentId = :parentCse.Id
                    LIMIT 1];

        System.assertEquals(200,RestContext.response.statusCode, 'SCP_CaseApiCreateRelatedCase_Test status code = 200');
        System.assert(cse != null, 'New Related Case was not created');
        //System.assertEquals(cse.Tasks.size(), 1, 'New Related Case task was not created');
        System.assertEquals(cse.ParentId, parentCse.Id,'SCP_CaseApiCreateRelatedCasePass_Test ParentId');
        System.assertEquals(cse.AccountId, parentCse.AccountId,'SCP_CaseApiCreateRelatedCasePass_Test AccountId');
        System.assertEquals(cse.ContactId, parentCse.ContactId,'SCP_CaseApiCreateRelatedCasePass_Test ContactId');
        System.assertEquals(cse.Description, parentCse.Description,'SCP_CaseApiCreateRelatedCasePass_Test Description');
        System.assertEquals(cse.RecordTypeId, parentCse.RecordTypeId,'SCP_CaseApiCreateRelatedCasePass_Test RecordTypeId');
        System.assertEquals(cse.SCP_End_User_Account__c, parentCse.SCP_End_User_Account__c,'SCP_CaseApiCreateRelatedCasePass_Test SCP_End_User_Account__c');
        System.assertEquals(cse.SCP_Support_Product__c, parentCse.SCP_Support_Product__c,'SCP_CaseApiCreateRelatedCasePass_Test SCP_Support_Product__c');
        System.assertEquals(cse.Support_Product_Version__c, parentCse.Support_Product_Version__c,'SCP_CaseApiCreateRelatedCasePass_Test ParentId');
        System.assertEquals(cse.Subject, parentCse.Subject,'SCP_CaseApiCreateRelatedCasePass_Test Subject');
        System.assertEquals(cse.SCP_Customer_Ticket_Number__c, trackingNumber,'SCP_CaseApiCreateRelatedCasePass_Test SCP_Customer_Ticket_Number__c');
        System.assertEquals(cse.Origin, parentCse.Origin,'SCP_CaseApiCreateRelatedCasePass_Test Origin');*/
        //System.assertEquals(cse.Tasks[0].Description, comment,'SCP_CaseApiCreateRelatedCasePass_Test Case Task Description');
        //System.assertEquals(cse.Tasks[0].Status, 'Completed','SCP_CaseApiCreateRelatedCasePass_Test Case Task Status');
        //System.assertEquals(cse.Tasks[0].WhoId, cse.ContactId,'SCP_CaseApiCreateRelatedCasePass_Test Case Task WhoId');

    }
    /*********************************************************
     * END Test Methods
     ********************************************************/


    private static SCP_CaseApiDomain.CaseCreateDto getCaseCreateDto_TechnicalSupport(String accountId, String assetNumber, String contactId, String contactMeBy, String customerTrackingNumber,
                                             String description, String endUserAccountId, String environmentInfo, String note,
                                             String productId, String productVersionId, String severity, String title, string rootCause, string resolution, string hardFailType) {

		system.debug('*** ldw hardFailType - caseCreate Tech Support: ' + hardFailType);

        SCP_CaseApiDomain.CaseCreateDto dto = new SCP_CaseApiDomain.CaseCreateDto();
		dto.CaseType = SCP_Utilities.TECHNICAL_SUPPORT;
        dto.AccountId = accountId;
        dto.AssetNum = assetNumber;
        dto.ContactId = contactId;
        dto.ContactMeBy = contactMeBy;
        dto.CustomerTrackingNum = customerTrackingNumber;
        dto.Description = description;
        dto.EndUserAccountId = endUserAccountId;
        dto.EnvironmentInfo = environmentInfo;
        dto.Note = note;
        dto.ProductId = productId;
        dto.ProductVersionId = productVersionId;
        dto.Severity = severity;
        dto.Title = title;
		dto.Origin = 'Web';
		dto.RootCause = rootCause;
        dto.Resolution = resolution;
		dto.HardFailType = hardFailType;
        return dto;
    }

    private static SCP_CaseApiDomain.CaseCreateDto getCaseCreateDto_Licensing(String description, String productId, String productVersionId,
                                                                              String email, string custName, string companyName,
                                                                             string phone, string location, string assetDesc, boolean isFederal) 
    {
        SCP_CaseApiDomain.CaseCreateDto dto = new SCP_CaseApiDomain.CaseCreateDto();
		dto.CaseType = SCP_Utilities.LICENSING;
        dto.Description = description;
        dto.ProductId = productId;
        dto.ProductVersionId = productVersionId;
		dto.Origin = 'Web';
		dto.Status = 'New';
        dto.Email = email;
        dto.Name = custName;
        dto.Phone = phone;
        dto.CompanyName = companyName;
        dto.Phone = phone;
        dto.Location = location;
        dto.IsFederal = isFederal;

        return dto;
    }

    private static SCP_CaseApiDomain.CaseCreateDto getCaseCreateDto_SupportAdmin(String description, String productId, String productVersionId,
                                                                              String email, string custName, string companyName,
                                                                             string phone, string location, string assetDesc) 
    {
        SCP_CaseApiDomain.CaseCreateDto dto = new SCP_CaseApiDomain.CaseCreateDto();
		dto.CaseType = SCP_Utilities.SUPPORT_ADMIN;
        dto.Description = description;
        dto.ProductId = productId;
        dto.ProductVersionId = productVersionId;
		dto.Origin = 'Web';
		dto.Status = 'New';
        dto.Email = email;
        dto.Name = custName;
        dto.Phone = phone;
        dto.CompanyName = companyName;
        dto.Phone = phone;
        dto.Location = location;

        return dto;
    }

    private static SCP_CaseApiDomain.CaseCreateDto getCaseCreateDto_External(String description, String productId, String productVersionId,
                                                                              String email, String custName, String companyName, String phone, 
                                                                              String location, String assetDesc, String Vulnerability, Boolean HasCVE, 
                                                                              String CVE, String ReproductionSteps, String VersionsTested, 
                                                                              String VulnerabilityEnabledByDefault, String WaysToExploited, 
                                                                              String ProofOfConcept, Boolean PlanToDisclose, Date DiscloseDate) 
    {

        SCP_CaseApiDomain.CaseCreateDto dto = new SCP_CaseApiDomain.CaseCreateDto();
		dto.CaseType = SCP_Utilities.EXTERNAL_VULNERABILITY;
        dto.Description = description;
        dto.ProductId = productId;
        dto.ProductVersionId = productVersionId;
		dto.Origin = 'Web';
		dto.Status = 'New';
        dto.Email = email;
        dto.Name = custName;
        dto.Phone = phone;
        dto.CompanyName = companyName;
        dto.Phone = phone;
        dto.Location = location;
        dto.Vulnerability = Vulnerability;
        dto.HasCVE = HasCVE;
        dto.CVE = CVE;
        dto.ReproductionSteps = ReproductionSteps;
        dto.VersionsTested = VersionsTested;
        dto.VulnerabilityEnabledByDefault = VulnerabilityEnabledByDefault;
        dto.WaysToExploited = WaysToExploited;
        dto.ProofOfConcept = ProofOfConcept;
        dto.PlanToDisclose = PlanToDisclose;
        dto.DiscloseDate = DiscloseDate;

        return dto;
    }

    private static SCP_CaseApiDomain.CaseUpdateDto getCaseUpdateDto(String caseId, String comment, String email, String status, Boolean isFileAttached) {

        SCP_CaseApiDomain.CaseUpdateDto caseUpdateDto = new SCP_CaseApiDomain.CaseUpdateDto(); 
        caseUpdateDto.CaseId = caseId;
        caseUpdateDto.Comment = comment;
        caseUpdateDto.UpdaterEmail = email;
        caseUpdateDto.Status = status;
        caseUpdateDto.IsFileAttached = isFileAttached;

        return caseUpdateDto;
    }

    public static List<Collaboration_Request__c> getCollabRequests(id CaseId, integer numToCreate, boolean doInsert) {
        		
        List<Collaboration_Request__c> toIns = new List<Collaboration_request__c>();
        for (integer i = 0; i < numToCreate; i++)
        {
            Collaboration_Request__c cr = new Collaboration_Request__c(
                additional_information__c = 'here is some additional information - ' + i,
                case__c = caseId,
                Request_Details__c = 'some request details here - ' + i,
                External_Tracking_ID__c = 'external_123 - ' + i,
                Reproducable__c = 'Yes',
                Resolution__c = 'Customer/Sales Educated',
                Type__c = '3rd Party',
                Status__c = 'New',
                Steps_Taken__c = 'no steps taken yet - ' + i
            );
            toIns.add(cr);
        }
        
        if (doInsert) {
            insert toIns;
        }
        
        return toIns;
    }    
}