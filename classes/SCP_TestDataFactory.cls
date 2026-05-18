//@isTest
public class SCP_TestDataFactory {

	public static User createUser(String firstName, String lastName, Boolean knowledgeUser, Boolean doInsert) {

		User u = new User();
		u.FirstName = firstName;
		u.LastName = lastName;
		u.Alias = lastName;
		u.CommunityNickname = lastName;
		u.Email = firstName+'@'+lastName+'.yuck';
		u.Username = u.Email;
		u.UserPermissionsKnowledgeUser = knowledgeUser;
		u.TimeZoneSidKey = 'America/Los_Angeles';
		u.EmailEncodingKey = 'UTF-8';
		u.LanguageLocaleKey = 'en_US';
		u.LocaleSidKey = 'en_US';
		u.ProfileId = getUserProfileByName('System Administrator').Id;
		u.UserRoleId = getUserRoleByName('President & CEO').Id;
		u.IsActive = true;

		if(doInsert) {
			insert u;
		}
		return u;
	}

	public static Profile getUserProfileByName(String name) {
		return [SELECT Id FROM Profile WHERE Name = :name];
	}
 
	public static UserRole getUserRoleByName(String name) {
		return [SELECT Id FROM UserRole WHERE Name = :name];
	}

	public static List<PermissionSetAssignment> getPermissionSetAssignment(Id userId,List<String> permissionsetNames, Boolean doInsert) {

		List<PermissionSet> permissionSets = [SELECT Id, Name FROM PermissionSet WHERE Name IN :permissionsetNames];
		List<PermissionSetAssignment> assignments = [SELECT Id, AssigneeId, PermissionSetId FROM PermissionSetAssignment WHERE AssigneeId = :userId AND PermissionSetId IN :permissionSets];
		
		Set<Id> permissionSetIdUserAlreadyHas = new Set<Id>();
		for(PermissionSetAssignment psa : assignments) {
			permissionSetIdUserAlreadyHas.add(psa.PermissionSetId);
		}

		for(PermissionSet ps : permissionSets) {
			if(permissionSetIdUserAlreadyHas.contains(ps.Id))
				continue;

			assignments.add(new PermissionSetAssignment(AssigneeId = userId, PermissionSetId = ps.Id));
		}

		if(doInsert) {
			upsert assignments;
		}
		return assignments;
	}

	public static Map<String,Trigger_Switch__c> createTriggerSwitches() {
		return createTriggerSwitches(null);
		
	}

	public static Map<String,Trigger_Switch__c> createTriggerSwitches(Map<String,Trigger_Switch__c> triggerSwtichOverridesMap) {
		/**
		*   Put all the object names in a list so we can loop and add a switch
		*   for each object name in the list.  Can extend this to have all the object
		*   names and add it to a utility test class so any test class can reference it.
		*   I see way too many test classes that have code inserting trigger switch records.
		*   Individual test classes can they update the Trigger_Function__c as neccessary for each
		*   Test class.  
		*/

		Set<String> triggerNames = new Set<String>{
			'Account',
			'ArticleTopic',
			'ArticleSupportProduct',
			'Asset',
			'Contact',
			'ContentDocument',
			'ContentDocumentLink',
			'FeedItemTrigger',
			'KnowledgeArticleVersion',
			'SCP_Task',
			'Task',
			'TaskafterSwitch',
			'TaskBeforeSwitch',
			'User'
		};        

		List<Trigger_Switch__c> triggerSwitches = new List<Trigger_Switch__c>();
		Map<String,Trigger_Switch__c> triggerSwitchMap = new Map<String,Trigger_Switch__c>();

		for(String triggerName : triggerNames) {
			Trigger_Switch__c ts = new Trigger_Switch__c(Name=triggerName, Trigger_Function__c=false);
			triggerSwitchMap.put(triggerName,ts);
		}

		if(triggerSwtichOverridesMap!=null) {
			for(String triggerName : triggerSwtichOverridesMap.keySet()) {
				triggerSwitchMap.put(triggerName,triggerSwtichOverridesMap.get(triggerName));
			}
		}
		
		insert triggerSwitchMap.values();
		return triggerSwitchMap;
	}
	
	public static void createServerUrls() {

		List<ServerUrl__c> serverUrls = new List<ServerUrl__c>();

		serverUrls.add(new ServerUrl__c(Name='CFM_ApiBaseUrl', ServerUrl__c='https://test.cfm.api.base.url'));
		serverUrls.add(new ServerUrl__c(Name='CFM_KbCaseEncryptionService', ServerUrl__c='https://test.cfm.kbcase.encryption.url', APIKey__c='testapikey'));
		serverUrls.add(new ServerUrl__c(Name='CFM_KbCaseIframeEndpoint', ServerUrl__c='https://test.cfm.apikbcase.iframe.endpoint'));
		serverUrls.add(new ServerUrl__c(Name='Quest_Rest_API', ServerUrl__c='https://test.stagex.quest.api.com', APIKey__c='testapikey'));
		serverUrls.add(new ServerUrl__c(Name='CFM_KbManageImagesBaseUrl', ServerUrl__c='https://stage-cfm-support-images.prod.quest.corp', APIKey__c='testapikey'));
		insert serverUrls;
	}

	public static List<Account> getAccounts(String name, String type, Country__c country, State__c state, Integer numberToCreate, Boolean doInsert) {

		List<Account> accounts = new List<Account>();

		for(Integer i = 0; i < numberToCreate; i++) {
			Account acct = new Account();
			acct.Name = name + ' - ' + String.valueOf(i);
			acct.Type = type;
			acct.Street__c ='Test Street';
			acct.City__c = 'Test City';
			acct.State__c = state.Id;
			acct.Country__c = country.Id;
			acct.Zip_Postal_Code__c = '123';
			acct.Siebel_Row_Id__c = 'SIEBELROWID-'+String.valueOf(i);
			acct.Site = 'The moon';
			
			accounts.add(acct);
		}
		if(doInsert) {
			insert accounts;
		}
		return accounts;

	}

	public static List<Account> getAccounts(String name, Integer numberToCreate, Boolean doInsert) {

		List<Account> accounts = new List<Account>();

		for(Integer i = 0; i < numberToCreate; i++) {
			Account acct = new Account();
			acct.Name = name + ' - ' + String.valueOf(i);
			acct.Site = 'The moon';
			acct.Siebel_Row_Id__c = 'SIEBELROWID-'+String.valueOf(i);

			accounts.add(acct);
		}
		if(doInsert) {
			insert accounts;
		}
		return accounts;
	}

	public static List<Task> getScpTasks(Id contactId, Id caseId, String subject, String description, String type, Boolean isPublic, 
														 String recordType, Integer numberToCreate, Boolean doInsert) {

		List<Task> tasks = new List<Task>();



		for(Integer i = 0; i < numberToCreate; i++) {
			Task tsk = new Task();
			tsk.WhoId = contactId;
			tsk.WhatId = caseId;
			tsk.Description = description + String.valueOf(i);
			tsk.Subject = subject + String.valueOf(i);
			tsk.Type = type;
			tsk.IsVisibleInSelfService = isPublic;
			tsk.RecordTypeId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get(recordType).getRecordTypeId();

			tasks.add(tsk);
		}
		if(doInsert) {
			insert tasks;
		}
		return tasks;
	}

	public static List<Asset> getAssets(String accountId, String contactId, String productId, Integer numberToCreate, Boolean doInsert) {

		List<Asset> assets = new List<Asset>();

		for(Integer i=0; i<numberToCreate; i++) {
			Asset a = new Asset();
			a.AccountId = accountId;
			a.contactId = contactId;
			a.Name = 'AA-ASSET'+String.valueOf(i);
			a.Product2Id = productId;
			a.Siebel_Row_Id__c = 'SIEBELROWID-'+String.valueOf(i);

			assets.add(a);
		}

		if(doInsert) {
			insert assets;
		}
		return assets;
	}

	public static List<Contact> getContacts(Id accountId, String firstName, String lastName, String email, String phoneNumber, Integer numberToCreate, Boolean doInsert) {

		List<Contact> contacts = new List<Contact>();

		for(Integer i = 0; i < numberToCreate; i++) {
			Contact cntact = new Contact();
			cntact.accountId = accountId;
			cntact.FirstName = firstName;
			cntact.LastName = lastName + String.valueOf(i);
			cntact.Email = email + String.valueOf(i);
			Integer intPhone = Integer.valueOf(phoneNumber) + i;
			cntact.Phone = String.valueOf(intPhone);
			cntact.Siebel_Row_Id__c = 'SIEBELROWID-'+String.valueOf(i);

			contacts.add(cntact);
		}

		if(doInsert) {
			insert contacts;
		}

		return contacts;
	}

	public static List<Case> getSupportAdminCases(String subject,String description,String severity,Integer numberToCreate,Boolean doInsert) {
		List<Case> cases = new List<Case>();

		for(Integer i=0;i<numberToCreate;i++) {
			Case cse = new Case();
			cse.Subject = subject;
			cse.Description = description;
			cse.Language = 'en_US';
			cse.Priority = severity;
			cse.RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('SCP_Support_Admin').getRecordTypeId();
			
			cases.add(cse);
		}
		if(doInsert) {
			insert cases;
		}
		return cases;
	}

	public static List<Case> getTechnicalSupportCases(Id accountId, Id contactId, String subject, String description, 
													  String language, String origin, String priority, 
													  Integer numberToCreate, Boolean doInsert) {

		//get Support Product and attributes
		Support_Product__c sp = [SELECT Id, Name,
                         	(SELECT Id, Name FROM Support_Product_Versions__r),
                         	(SELECT Id, Name,
                             	(SELECT Id, Name FROM Support_Sub_Product_Modules__r)
                             FROM Support_Sub_Products__r)
                        FROM Support_Product__c
                        LIMIT 1];

		
		// get one of each type of support product attribute
		Support_Product_Version__c version = sp?.Support_Product_Versions__r;
		Support_Sub_Product__c subproduct = sp?.Support_Sub_Products__r;
		Support_Sub_Product_Module__c module = sp?.Support_Sub_Products__r?.Support_Sub_Product_Modules__r;

		List<Case> cases = new List<Case>();
		for(Integer i = 0; i < numberToCreate; i++)  {
			Case cse = new Case();
			cse.AccountId = accountId;
			cse.ContactId = contactId;
			cse.Description = description + ' - ' + String.valueOf(i);
			cse.Language = language;
			cse.Origin = origin;
			cse.Priority = priority;
			cse.RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('SCP_Technical_Support').getRecordTypeId();
			cse.Subject = subject + ' - ' + String.valueOf(i);
			cse.SCP_Entitlement_Level__c = 'Standard';
			cse.SCP_Support_Product__c = sp.Id;
			cse.Support_Product_Version__c = version.Id;
			cse.Support_Sub_Product__c = subproduct.Id;
			cse.Support_Sub_Product_Module__c = module.Id;

			cases.add(cse);
		}

		if(doInsert) {
			insert cases;
		}

		return cases;
	}

	public Static List<EmailMessage> getEmailMessages(String parentId, String contactId, String subject, String messageBody,
													  Boolean incoming, String fromName, String fromAddress, String toAddress,
													  Integer numberToCreate, Boolean doInsert) {
		List<EmailMessage> emailMessages = new List<EmailMessage>();

		for(Integer i = 0; i < numberToCreate; i++) {
			EmailMessage emailMessage = new EmailMessage();

			emailMessage.FromAddress = fromAddress;
			emailMessage.FromName = fromName;
			emailMessage.Incoming = incoming;
			emailMessage.HtmlBody = messageBody;
			emailMessage.ParentId = parentId;
			emailMessage.RelatedToId = parentId;
			emailMessage.Subject = subject;
			emailMessage.TextBody = messageBody;
			emailMessage.ToAddress = toAddress;

			emailMessages.add(emailMessage);
		}

		if(doInsert) {
			insert emailMessages;
		}

		return emailMessages;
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
	
	public static List<Product2> getProducts(Integer numberToCreate, Boolean doInsert) {
		List<Product2> products = new List<Product2>();
		
		for(Integer i=0; i < numberToCreate; i++) {
			Product2 product = new Product2();
			product.Name = 'TEST-PRODUCT'+String.valueOf(i);
			product.ProductCode = product.Name;
			product.IsActive = true;
			product.Siebel_Row_Id__c = 'SIEBEL' + String.valueOf(i);
			
			products.add(product);
		}   

		if(doInsert) {
			insert products;
		}

		return products;
	}

	public static List<PricebookEntry> getPriceBookEntry(String priceBookId, String productId, Integer numberToCreate, Boolean doInsert) {
		List<PriceBookEntry> entries = new List<PriceBookEntry>();

		for(Integer i=0; i<numberToCreate; i++) {   
			PricebookEntry pbe = new PricebookEntry();
				
			pbe.Pricebook2Id = priceBookId;
			pbe.Product2Id = productId;
			pbe.UnitPrice = 1000 + i;
			pbe.IsActive = true;

			entries.add(pbe);
		}

		if(doInsert) {
			insert entries;
		}
		return entries;
	}

	public static Pricebook2 getStandardPricebook() {
		Pricebook2 pb = new Pricebook2(Id=Test.getStandardPricebookId(),
									   IsActive=true);
		
		update pb;
		return pb;
	}

	public static List<Task> getCallActivities(String description, String subject, String whatId, String whoId,
													  Integer numberToCreate, Boolean doInsert) {
		List<Task> tasks = new List<Task>();

		for(Integer i = 0; i < numberToCreate; i++) {
			Task tsk = new Task();

			tsk.CallType = 'Outbound';
			tsk.Description = description;
			tsk.Subject = subject;
			tsk.Type = 'Call';
			tsk.TaskSubtype = 'Call';
			tsk.WhatId = whatId;
			tsk.WhoId = whoId;

			tasks.add(tsk);
		}

		if(doInsert) {
			insert tasks;
		}

		return tasks;
	}

	public static List<Support_Product__c> createSupportProducts() {

		List<Support_Product__c> supportProducts = new List<Support_Product__c>();
		
		for(Integer i = 0; i < 5; i++) {
			Support_Product__c supportProduct = new Support_Product__c();
			supportProduct.Name = 'SP' + String.valueOf(i);
			supportProduct.Support_Offering__c = 'Business Critical Optional';
			supportProduct.Active__c = true;
			supportProduct.Siebel_Row_Id__c = 'SP' + String.valueOf(Integer.valueOf((Math.random()*1000)));
			supportProduct.Commercial__c = true;
			supportProduct.Licensing__c = true;
			supportProduct.Product_Family__c = 'Family';
			supportProduct.Product_Group__c = Math.mod(i,2)==0?'Data Protection':'Platform Management';
			supportProduct.Product_Line__c = 'Line';
			supportProduct.Portfolio__c = 'Quest';

			supportProducts.add(supportProduct);
		}

		insert supportProducts;
		
		createSupportProductVersions(supportProducts);
		createSupportSubProductsWithModules(supportProducts);

		return supportProducts;
	}

	public static List<Support_Product__c> createSupportProducts(List<Support_Product__c> supportProducts) {
		
		createSupportProductVersions(supportProducts);
		createSupportSubProductsWithModules(supportProducts);

		return supportProducts;
	}

	public static List<Support_Product_Version__c> createSupportProductVersions(List<Support_Product__c> supportProducts) {

		List<Support_Product_Version__c> versions = new List<Support_Product_Version__c>();

		Integer ctr = 0;
		for(Support_Product__c sp : supportProducts) {
			//ctr++;

			Support_Product_Version__c version = new Support_Product_Version__c();
			version.Name = sp.Name+'-'+ctr;
			version.Stage__c = 'Full Support';
			version.Support_Product__c = sp.Id;
			version.Siebel_Row_Id__c = 'SPV' + String.valueOf(Integer.valueOf((Math.random()*1000)));
			version.PLC__c = true;
			version.Portal_Searchable__c = true;
			version.Commercial__c = true;
			version.Licensing__c = true;
			versions.add(version);
            ctr++;
		}

		insert versions;
		return versions;
	}

	public static List<Support_Sub_Product__c> createSupportSubProductsWithModules(List<Support_Product__c> supportProducts) {

		List<Support_Sub_Product__c> subs = new List<Support_Sub_Product__c>();

		Integer ctr = 0;
		for(Support_Product__c sp : supportProducts) {
			//ctr++;
			Support_Sub_Product__c sub = new Support_Sub_Product__c();
			sub.Name = 'sub-'+ ctr;
			sub.Support_Product__c = sp.Id;
			sub.Siebel_Row_Id__c = 'sub-' + String.valueOf(Integer.valueOf((Math.random()*1000)));
			sub.Active__c = true;
			sub.Commercial__c = true;
			subs.add(sub);
            ctr++;
		}

		insert subs;

		List<Support_Sub_Product_Module__c> modules = new List<Support_Sub_Product_Module__c>();

		ctr=0;
		for(Support_Sub_Product__c sub : subs) {
			ctr++;
			Support_Sub_Product_Module__c module = new Support_Sub_Product_Module__c();
			module.Name__c = 'Module-'+ctr;
			module.Support_Product__c = sub.Support_Product__c;
			module.Support_Sub_Product__c = sub.Id;
			module.Siebel_Row_Id__c = 'module-'+String.valueOf(Integer.valueOf((Math.random()*1000)));
			module.Active__c = true;
			modules.add(module);
		}   
		insert modules;


		return subs;
	}

	public static List<Knowledge__kav> getKnowledgeArticleVersions(String title, String language, String summary, String problemDescription, String cause, String resolution, 
																   String recordType, Integer numberToCreate, Integer startNumber, Boolean doInsert) {


		List<Knowledge__kav> articleVersions = new List<Knowledge__kav>();
		List<Knowledge__kav> insertedArtivleVersions = new List<Knowledge__kav>();
		Set<Id> articleVersionIds = new Set<Id>();

		for(Integer i=startNumber; i < numberToCreate; i++) {
			Knowledge__kav articleVersion = new Knowledge__kav();
			articleVersion.Title = title + String.valueOf(i);
			articleVersion.Language = language;
			articleVersion.Problem_Description__c = problemDescription + String.valueOf(i);
			articleVersion.Cause__c = cause + String.valueOf(i);
			articleVersion.Resolution__c = resolution + String.valueOf(i);
			articleVersion.UrlName = 'URL'+String.valueOf(i);
			articleVersion.RecordTypeId = Schema.SObjectType.Knowledge__kav.getRecordTypeInfosByDeveloperName().get(recordType).getRecordTypeId();
			
			articleVersions.add(articleVersion);
		}

		if(doInsert) {
			insert articleVersions;
			for(Knowledge__kav version : articleVersions) {
				articleVersionIds.add(version.Id);
			}
			articleVersions = [SELECT Id, KnowledgeArticleId FROM Knowledge__kav WHERE PublishStatus = 'Draft'];
		}
		return articleVersions;
	}

	public static Article_Topic__c getArticleTopic(Id articleVersionId, String topic, String recordType, Boolean doInsert) {

		Article_Topic__c at = new Article_Topic__c();
		at.Article__c = articleVersionId;
		at.Topic__c = topic;
		at.RecordTypeId = Schema.SObjectType.Article_Topic__c.getRecordTypeInfosByDeveloperName().get(recordType).getRecordTypeId();
		
		if(doInsert) {
			insert at;
		}
		return at;
	}

	public static Article_Support_Product__c getArticleSupportProduct(Id articleVersionId, Support_Product_Version__c spVersion, Boolean doInsert) {

		return getArticleSupportProductAndVersions(articleVersionId, spVersion.Support_Product__c, new List<Support_Product_Version__c>{spVersion}, doInsert);
	}

	public static Article_Support_Product__c getArticleSupportProductAndVersions(Id articleVersionId, Id supportProductId, List<Support_Product_Version__c> versions, Boolean doInsert) {
		
		Article_Support_Product__c asp = new Article_Support_Product__c();
		asp.Article__c = articleVersionId;
		asp.Support_Product__c = supportProductId;

		if(doInsert) {
			insert asp;

			getArticleSupportProductVersions(asp.Id, versions, true);
		}

		return asp;
	}

	public static void publishKnowledgeArticles(Set<Id> knowledgeArticleIds) {

		for(Id articleId : knowledgeArticleIds) {
			KbManagement.PublishingService.publishArticle(articleId, true);
		}
	}

	public static List<CaseArticle> getCaseArticles(Id caseId, Set<Id> articleIds, Boolean doInsert) {

		List<CaseArticle> caseArticles = new List<CaseArticle>();
		for(Id articleId : articleIds) {
			caseArticles.add(new CaseArticle(CaseId=caseId, KnowledgeArticleId=articleId));
		}

		if(doInsert) {
			insert caseArticles;
		}
		return caseArticles;
	}

	public static List<Support_Product_Attribute__c> getSupportProductAttributes(Id supportProductId, Set<String> types) {

		List<Support_Product_Attribute__c> attributes = [SELECT Id, Siebel_Row_Id__c 
														 FROM Support_Product_Attribute__c 
													WHERE Type__c IN :types
													AND Support_Product__c = :supportProductId];
		return attributes;
	}

	public static List<Knowledge__kav> getDraftSolutionKnowledgeArticles(String title, Integer numberToCreate, Boolean doInsert) {
		return getDraftSolutionKnowledgeArticles(title, 'en_US', numberToCreate, 0, doInsert);
	}
	
	public static List<Knowledge__kav> getDraftSolutionKnowledgeArticles(String title, String language, Integer numberToCreate, Integer startNumber, Boolean doInsert) {

		// setup some knowledge articles
		String articleTitle = title+'-';
		String articleRecordType = 'Solution';
		List<Knowledge__kav> articles = getKnowledgeArticleVersions(articleTitle, language, articleTitle+'Summary',articleTitle+'problemDescription',articleTitle+'cause',
																   articleTitle+'resolution',articleRecordType,numberToCreate,startNumber,doInsert);

		if(doInsert) {

			// create support proudcts
			List<Support_Product__c> supportProducts = SCP_TestDataFactory.createSupportProducts();
			// get a support product version
			List<Support_Product_Version__c> spVersions1 = [SELECT Id,Support_Product__c FROM Support_Product_Version__c WHERE Support_Product__c = :supportProducts[0].Id];
			List<Support_Product_Version__c> spVersions2 = [SELECT Id,Support_Product__c FROM Support_Product_Version__c WHERE Support_Product__c = :supportProducts[1].Id LIMIT 1];

			List<Article_Topic__c> articleTopics = new List<Article_Topic__c>();
			List<Article_Support_Product__c> articleSupportProducts = new List<Article_Support_Product__c>();
			
			for(Knowledge__kav article : articles) {
				articleTopics.add(getArticleTopic(article.Id,'How To',articleRecordType,false));
				getArticleSupportProductAndVersions(article.Id, supportProducts[0].Id, spVersions1, true);
				getArticleSupportProductAndVersions(article.Id, supportProducts[1].Id, spVersions2, true);
			}
	
			insert articleTopics;
		}

		return articles;
	}

	public static List<Article_Support_Product_Version__c> getArticleSupportProductVersions(Id articleSupportProductId, List<Support_Product_Version__c> versions, Boolean doInsert) {

		List<Article_Support_Product_Version__c> aspvs = new List<Article_Support_Product_Version__c>();
		for(Support_Product_Version__c version : versions) {
			Article_Support_Product_Version__c aspv = new Article_Support_Product_Version__c();
			aspv.SCP_Article_Support_Product__c = articleSupportProductId;
			aspv.SCP_Support_Product_Version2__c = version.Id;
			aspvs.add(aspv);
		}

		if(doInsert) {
			insert aspvs;
		}

		return aspvs;
	}
	
	public static List<Knowledge__kav> getKnowledgeArticleVersions(String title, String summary, String problemDescription, String cause, String resolution, 
																   String recordType, Integer numberToCreate, Boolean doInsert) {

		// THIS IS THE ORIGINAL TEST METHOD - pasted this back in because other test classes are using this method and the changes above are causing promotion failures.
		// DO NOT DELETE THIS ONE.
		
		List<Knowledge__kav> articleVersions = new List<Knowledge__kav>();
		List<Knowledge__kav> insertedArtivleVersions = new List<Knowledge__kav>();
		Set<Id> articleVersionIds = new Set<Id>();

		for(Integer i=0; i < numberToCreate; i++) {
			Knowledge__kav articleVersion = new Knowledge__kav();
			articleVersion.Title = title + String.valueOf(i);
			articleVersion.Problem_Description__c = problemDescription + String.valueOf(i);
			articleVersion.Cause__c = cause + String.valueOf(i);
			articleVersion.Resolution__c = resolution + String.valueOf(i);
			articleVersion.UrlName = 'URL-'+String.valueOf(i);
			articleVersion.RecordTypeId = Schema.SObjectType.Knowledge__kav.getRecordTypeInfosByDeveloperName().get(recordType).getRecordTypeId();
			
			articleVersions.add(articleVersion);
		}

		if(doInsert) {
			insert articleVersions;
			for(Knowledge__kav version : articleVersions) {
				articleVersionIds.add(version.Id);
			}
			articleVersions = [SELECT Id, KnowledgeArticleId FROM Knowledge__kav WHERE PublishStatus = 'Draft'];
		}
		return articleVersions;
	}    
}