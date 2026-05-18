@isTest
public with sharing class SCP_CollabRequestAPIServiceLayerTest {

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

		// get one of each type of support product attribute and needed cases
		List<Case> cases = SCP_TestDataFactory.getTechnicalSupportCases(acct.Id, cnt.Id, 'API Test Case', 'Test Case Created In API', 'en_US', 'web', 'Level 1', 5, true);
		Case cse = cases[0];

		// add collaboration request
		Collaboration_Request__c cr = new Collaboration_Request__c(
			additional_information__c = 'here is some additional information',
			case__c = cse.id,
			Request_Details__c = 'some request details here',
			External_Tracking_ID__c = 'external_123',
			Reproducable__c = 'Yes',
			Resolution__c = 'Customer/Sales Educated',
			Type__c = '3rd Party',
			Status__c = 'New',
			Steps_Taken__c = 'no steps taken yet'
		);
		insert cr;
		
		// add tasks to the CR
		List<Task> tasks = SCP_TestDataFactory.getScpTasks(cnt.Id, cr.Id, 'Test Subject', 'Test Activity', 'Notes', true, 'SCP_Activities', 2,true);

		//Add chatter
		feedItem f = new feedItem(
			parentId = cr.id,
			type = 'TextPost',
			body = 'HI there'
		);
		insert f;
		
		//add note
		ContentNote objCntNote = new ContentNote();
		objCntNote.Title = 'some note title';
		objCntNote.Content = Blob.valueOf('some note content');
		insert objCntNote; //Insert Content Note   
		
		//create ContentDocumentLink  record to link with parentId 
		ContentDocumentLink objCntDocLink = new ContentDocumentLink();
		objCntDocLink.LinkedEntityId = cr.id;
		objCntDocLink.ContentDocumentId = objCntNote.Id;  //Content Note Id
		objCntDocLink.shareType = 'V'; // Specify your sharing type 
		insert objCntDocLink;
		
	}

	/**************************************************************************
	*                    Collab Request View Tests
	***************************************************************************/

	@isTest 
	static void Pass() {

		List<Collaboration_Request__c> crList = [SELECT Id FROM Collaboration_Request__c LIMIT 1];
		Collaboration_Request__c cr = crList[0];

		RestContext.request = new RestRequest();
		RestContext.response = new RestResponse();
		RestContext.request.requestURI = '/services/apexrest/support/v1/collaborationcase/view';
		RestContext.request.params.put('requestId',cr.Id);
		RestContext.request.httpMethod = 'GET';

		Test.startTest();
			SCP_CollabRequestAPI.view();
		Test.stopTest();
		
		System.assertEquals(200, RestContext.response.statusCode, 'Pass status code = 200');
		
		SCP_CollabRequestAPIDomain.CRDetailDto crDto = (SCP_CollabRequestAPIDomain.CRDetailDto) JSON.deserialize(RestContext.response.responseBody.toString(),SCP_CollabRequestAPIDomain.CRDetailDto.class);
		
		System.assertEquals(cr.Id, crDto.RequestId,'Pass crId matches param');
	}

	@isTest 
	static void Pass_Num() {

		List<Collaboration_Request__c> crList = [SELECT Id, Name FROM Collaboration_Request__c LIMIT 1];
		Collaboration_Request__c cr = crList[0];

		RestContext.request = new RestRequest();
		RestContext.response = new RestResponse();
		RestContext.request.requestURI = '/services/apexrest/support/v1/collaborationcase/view';
		RestContext.request.params.put('requestNumber',cr.Name);
		RestContext.request.httpMethod = 'GET';

		Test.startTest();
			SCP_CollabRequestAPI.view();
		Test.stopTest();
		
		System.assertEquals(200, RestContext.response.statusCode, 'Pass status code = 200');
		
		SCP_CollabRequestAPIDomain.CRDetailDto crDto = (SCP_CollabRequestAPIDomain.CRDetailDto) JSON.deserialize(RestContext.response.responseBody.toString(),SCP_CollabRequestAPIDomain.CRDetailDto.class);
		
		System.assertEquals(cr.Name, crDto.RequestNumber,'Pass crNumber matches param');
	}
	
	@isTest 
	static void FailNoCaseId_Test() {

		List<Collaboration_Request__c> crList = [SELECT Id, Name FROM Collaboration_Request__c LIMIT 1];
		Collaboration_Request__c cr = crList[0];

		RestContext.request = new RestRequest();
		RestContext.response = new RestResponse();
		RestContext.request.requestURI = '/services/apexrest/support/v1/collaborationcase/view';
		RestContext.request.httpMethod = 'GET';
		
		Test.startTest();
			SCP_CollabRequestAPI.view();
		Test.stopTest();

		Integration_Log__c log = [SELECT Id, Type__c FROM Integration_Log__c LIMIT 1];

		System.assertEquals('Quest API: Customer Support', log.Type__c, 'FailNoCaseId_Test logType__c');
		System.assertEquals(400,RestContext.response.statusCode, 'FailNoCaseId_Test status code = 400');
		System.assertEquals('\"Must pass either the requestId or requestNumber.\"', RestContext.response.responseBody.toString(),'FailNoCaseId_Test Case Id is missing');
	}

	@isTest 
	static void FailInvalidCRNum_Test() {

		RestContext.request = new RestRequest();
		RestContext.response = new RestResponse();
		RestContext.request.requestURI = '/services/apexrest/support/v1/collaborationcase/view';
		RestContext.request.httpMethod = 'GET';
		RestContext.request.params.put('requestNumber','XXX');
		
		Test.startTest();
			SCP_CollabRequestAPI.view();
		Test.stopTest();

		Integration_Log__c log = [SELECT Id, Type__c FROM Integration_Log__c LIMIT 1];

		system.debug('test: ' + restContext.response.statusCode);
		
		System.assertEquals('Quest API: Customer Support', log.Type__c, 'FailInvalidCRNum_Test logType__c');
		System.assertEquals(404,RestContext.response.statusCode, 'FailInvalidCRNum_Test status code = 404');
		System.assert(RestContext.response.responseBody.toString().contains('Not found'),'FailInvalidCRNum_Test');

	}
    
    @isTest 
	static void FailInvalidCRId_Test() {

		RestContext.request = new RestRequest();
		RestContext.response = new RestResponse();
		RestContext.request.requestURI = '/services/apexrest/support/v1/collaborationcase/view';
		RestContext.request.httpMethod = 'GET';
		RestContext.request.params.put('requestId','XXX');
		
		Test.startTest();
			SCP_CollabRequestAPI.view();
		Test.stopTest();

		Integration_Log__c log = [SELECT Id, Type__c FROM Integration_Log__c LIMIT 1];

		system.debug('test: ' + restContext.response.statusCode);
		
		System.assertEquals('Quest API: Customer Support', log.Type__c, 'FailInvalidCRNum_Test logType__c');
		System.assertEquals(400,RestContext.response.statusCode, 'FailInvalidCRNum_Test status code = 400');

	}
}