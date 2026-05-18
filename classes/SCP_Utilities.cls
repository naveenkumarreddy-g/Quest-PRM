public with sharing class SCP_Utilities {

	public final static String HTTPMETHOD_POST = 'POST';
	public final static String HTTPMETHOD_GET = 'GET';
	
	public static final String GMT_DATETIME_FORMAT = 'yyyy-MM-dd\'T\'HH:mm:ss\'Z\'';
	
	public static final String ERROR_EMAIL_TASK_DELETION = 'Emails and activities cannot be deleted from cases';
	
	public class ApiException extends Exception {}

	public static Id taskScpActivitiesRecordTypeId() {
		return Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('SCP_Activities').getRecordTypeId();
	}

	public static Trigger_Switch__c getTriggerSwitchByName(String name){
		Map<String,Trigger_Switch__c> triggerSwitchMap = Trigger_Switch__c.getAll();
		Trigger_Switch__c triggerSwitch;
		if(triggerSwitchMap.containsKey(name)) {
			triggerSwitch = triggerSwitchMap.get(name);
		}
		return triggerSwitch;
	}
	
	// Case Record Types
	public final static String EXTERNAL_VULNERABILITY = 'SCP_External_Vulnerability';
	public final static String GENERIC_SUPPORT = 'SCP_Generic_Support';
	public final static String TECHNICAL_SUPPORT = 'SCP_Technical_Support';
	public final static String SUPPORT_ADMIN = 'SCP_Support_Admin';
	public final static String LICENSING = 'SCP_Licensing';
	
	public static List<String> SCP_CASE_RECORD_TYPES = new List<String>{
		EXTERNAL_VULNERABILITY,
		GENERIC_SUPPORT,
		TECHNICAL_SUPPORT,
		SUPPORT_ADMIN,
		LICENSING
	};

	public static List<String> SCP_CASE_MILESTONE_RECORD_TYPES = new List<String>{
		TECHNICAL_SUPPORT,
		SUPPORT_ADMIN,
		LICENSING,
		EXTERNAL_VULNERABILITY
	};
	
	//Support Product Types
	public final static String SUPPORTPRODUCT_TYPE_VERSION = 'VERSION';

	/**
	* @description Search of for an asset 
	* @params - endpointUrl
	* @params - apiKey
	* @params - requestBody
	* @return - HttpResponse
	**/
	public static HttpResponse makeHttpCall(String methodType, String endpointUrl, String apiKey, String requestBody) {

		HttpRequest req = new HttpRequest();

		req.setMethod(methodType);     
		req.setHeader('content-type', 'application/json');
		req.setHeader('Accept', 'application/json');

		req.setEndpoint(endpointUrl);
		req.setHeader('X-ApiKey', apiKey);
		if(String.isNotBlank(requestBody)) {
			req.setBody(requestBody);
		}

		HttpResponse response;
		try{
			Http http = new Http();
			response = http.send(req);
		}
		catch(System.CalloutException e){
			throw new ApiException('SCP_Utilities.makeHttpCall Callout Error: ' + e.getMessage());
		}

		if(response.getStatusCode() == 200) {
			return response; 
		}
		else {
			throw new ApiException('SCP_Utilities.makeHttpCall Callout Error: ' + response.getBody());
		}
	}

	/**
	* @description Search of for an account 
	* @params - SiebelRowId
	* @return - Account
	**/
	public static Account getAccountBySiebelRowId(String siebelRowId, List<String> fields) {

		List<Account> accounts = getAccountsBySiebelRowIds(new Set<String>{siebelRowId},new List<String>{'Id','Siebel_Row_Id__c'});
		Account acct;

		if(accounts.size() == 1) {
			acct = accounts[0];
		} 

		return acct;
	}

	/**
	* @description Search of for an account 
	* @params - SiebelRowId
	* @return - List<Account>
	**/
	public static List<Account> getAccountsBySiebelRowIds(Set<String> siebelRowIds, List<String> fields) {

		String queryFields = String.join(fields,', ');
		String query = 'SELECT ' + queryFields + ' FROM Account WHERE Siebel_Row_Id__c IN :siebelRowIds WITH SECURITY_ENFORCED';

		return System.Database.query(query);
	}

	/**
	* @description Search of for an account 
	* @params - ExternalId
	* @return - Account
	**/
	public static Account getAccountByExternalId(String externalId, List<String> fields) {

		List<Account> accounts = getAccountsByExternalId(new Set<String>{externalId},new List<String>{'Id','SFDC_Account_ID__c'});
		Account acct;

		if(accounts.size() == 1) {
			acct = accounts[0];
		} 

		return acct;
	}

	/**
	* @description Search of for an account 
	* @params - ExternalId
	* @return - List<Account>
	**/
	public static List<Account> getAccountsByExternalId(Set<String> externalIds, List<String> fields) {

		String queryFields = String.join(fields,', ');
		String query = 'SELECT ' + queryFields + ' FROM Account WHERE SFDC_Account_ID__c IN :externalIds WITH SECURITY_ENFORCED';

		return System.Database.query(query);
	}

	/**
	* @description Search of for an asset 
	* @params - SiebelRowId
	* @return - Asset
	**/
	public static Asset getAssetBySiebelRowId(String siebelRowId) {

		List<Asset> assets = getAssetsBySiebelRowId(new Set<String>{siebelRowId},new List<String>{'Id','Siebel_Row_Id__c'});

		if(assets.size() == 0) {
			throw new ApiException('No asset found for: ' + siebelRowId);
		} else if(assets.size() > 1) {
			throw new ApiException('More than one asset found for: ' + siebelRowId);
		}

		return assets[0];
	}

	/**
	* @description Search of for an asset 
	* @params - String - SiebelRowId
	*           List<String> - query fields
	* @return - Asset
	**/
	public static Asset getAssetBySiebelRowId(String siebelRowId, List<String> fields) {

		List<Asset> assets = getAssetsBySiebelRowId(new Set<String>{siebelRowId},fields);
		Asset asset;

		if(assets.size() == 1) {
			asset = assets[0];
		} 
		return asset;
	}

	/**
	* @description Search of for an asset 
	* @params - Set<Id> - SiebelRowIds
	*           List<String> - query fields
	*
	* @return - List<Asset>
	**/
	public static List<Asset> getAssetsBySiebelRowId(Set<String> siebelRowIds, List<String> fields) {

		String queryFields = String.join(fields,', ');
		String query = 'SELECT ' + queryFields + ' FROM Asset WHERE Siebel_Row_Id__c IN :siebelRowIds WITH SECURITY_ENFORCED';

		return System.Database.query(query);
	}

	/**
	* @description Search of for an asset 
	* @params - String - Name
	*           List<String> - query fields
	* @return - Asset
	**/
	public static Asset getAssetByName(String name, List<String> fields) {

		List<Asset> assets = getAssetsByName(new Set<String>{name},fields);
		Asset asset;

		if(assets.size() == 1) {
			asset = assets[0];
		} 
		return asset;
	}

	/**
	* @description Search of for an asset 
	* @params - Set<String> - Name
	*           List<String> - query fields
	*
	* @return - List<Asset>
	**/
	public static List<Asset> getAssetsByName(Set<String> names, List<String> fields) {

		String queryFields = String.join(fields,', ');
		String query = 'SELECT ' + queryFields + ' FROM Asset WHERE Name IN :names WITH SECURITY_ENFORCED';

		return System.Database.query(query);
	}

	/**
	* @description Find EmailMessages by Ids 
	* @params - Set<Id> of emailIds
	*           List<String> - fields for the query
	* 
	* @return - List<EmailMessage>
	**/
	public static List<EmailMessage> getEmailMessagesByIds(Set<Id> emailIds, List<String> fields) {

		String queryFields = String.join(fields,', ');
		String query = 'SELECT ' + queryFields + ' FROM EmailMessage WHERE Id IN :emailIds WITH SECURITY_ENFORCED';

		return System.Database.query(query);
	}

	/**
	* @description Find Case by case id 
	* @params - Id - Case Id
	*           List<String> - fields for the query
	* 
	* @return - List<Case>
	**/
	public static Case getCaseByCaseId(Id caseId, List<String> fields) {

		Case cse;
		List<Case> cases = getCasesByCaseIds(new Set<Id>{caseId}, fields);

		if(cases.size()==1) {
			cse = cases[0]; 
		}
		return cse;
	}

	/**
	* @description Find Cases by case ids 
	* @params - Set<Id> of Case Ids
	*           List<String> - fields for the query
	* 
	* @return - List<Case>
	**/
	public static List<Case> getCasesByCaseIds(Set<Id> caseIds,List<String> fields) {

		String queryFields = String.join(fields,', ');
		String query = 'SELECT ' + queryFields + ' FROM Case WHERE Id IN :caseIds WITH SECURITY_ENFORCED';

		return System.Database.query(query);
	}

	/**
	* @description Find ContentVersions by contentdocumentids 
	* @params - Set<Id> of ContentDocument Ids
	*           List<String> - fields for the query
	* 
	* @return - List<ContentVersion>
	**/
	public static List<ContentVersion> getContentVersionsByContentDocumentIds(Set<Id> contentDocumentIds,List<String> fields) {

		String queryFields = String.join(fields,', ');
		//BKFX-6098 this query cannot run "with security enforced" because we're performing an admin function of uploading file
		// to cloud attachments.  Apparently users don't have the right permissions on this now that it's uploading files
		// from outbound attachments (running as user) vs. when it worked on inbound emails (case admin)
		String query = 'SELECT ' + queryFields + ' FROM ContentVersion WHERE ContentDocumentId IN :contentDocumentIds';

		return System.Database.query(query);
	}

	/**
	* @description Find ContentDocumentLinks by contentdocumentids 
	* @params - Set<Id> of ContentDocument Ids
	*           List<String> - fields for the query 
	* 
	* @return - List<ContentDocumentLink>
	**/
	public static List<ContentDocumentLink> getContentDocumentLinksByContentDocumentIds(Set<Id> contentDocumentIds, List<String> fields) {

		String queryFields = String.join(fields,', ');
		String query = 'SELECT ' + queryFields + ' FROM ContentDocumentLink WHERE ContentDocumentId IN :contentDocumentIds ';

		return System.Database.query(query);
	}

	/**
	* @description Find contact by emailaddress and case Id 
	* @params - String - email address
	*           Id - AccountId
	*           List<String> - fields for the query 
	* 
	* @return - Contact
	**/
	public static Contact getContactByEmailAndAccountId(String email, Id accountId, List<String> fields) {

		String queryFields = String.join(fields,', ');
		String query = 'SELECT ' + queryFields + ' FROM Contact WHERE Email = :email AND AccountId = :accountId WITH SECURITY_ENFORCED LIMIT 1';

		List<Contact> contacts = System.Database.query(query);
		Contact con;

		if(contacts.size()==1) {
			con = contacts[0];
		}
		return con;
	}

	/**
	* @description Find contact by siebel row id 
	* @params - String - siebel row id
	*           List<String> - fields for the query 
	* 
	* @return - Contact
	**/
	public static Contact getContactBySiebelRowId(String siebelRowId, List<String> fields) {

		List<Contact> contacts = getContactsBySiebelRowIds(new Set<String>{siebelRowId}, fields);
		Contact con;

		if(contacts.size()==1) {
			con = contacts[0];
		}
		return con;
	}

	/**
	* @description Find contacts by siebel row ids 
	* @params - Set<String> - siebel row ids
	*           List<String> - fields for the query 
	* 
	* @return - List<Contact>
	**/
	public static List<Contact> getContactsBySiebelRowIds(Set<String> siebelRowIds, List<String> fields) {

		String queryFields = String.join(fields,', ');
		String query = 'SELECT ' + queryFields + ' FROM Contact WHERE Siebel_Row_Id__c IN :siebelRowIds WITH SECURITY_ENFORCED LIMIT 1';
		return System.Database.query(query);
	}

	/**
	* @description Find contact by external Id
	* @params - String - ExternalId
	*           List<String> - fields for the query 
	* 
	* @return - Contact
	**/
	public static Contact getContactByExternalId(String externalId, List<String> fields) {

		List<Contact> contacts = getContactsByExternalId(new Set<String>{externalId}, fields);
		Contact con;

		if(contacts.size()==1) {
			con = contacts[0];
		}
		return con;
	}

	/**
	* @description Find contacts by external ids 
	* @params - Set<String> - siebel row ids
	*           List<String> - fields for the query 
	* 
	* @return - List<Contact>
	**/
	public static List<Contact> getContactsByExternalId(Set<String> externalIds, List<String> fields) {

		String queryFields = String.join(fields,', ');
		String query = 'SELECT ' + queryFields + ' FROM Contact WHERE SFDC_Contact_Id__c IN :externalIds WITH SECURITY_ENFORCED LIMIT 1';
		return System.Database.query(query);
	}

	/**
	* @description: gets a List of Knowledge__kav by Id
	* @params: versionId,
	*          List<String> - fields for query
	* @return Knowledge__kav
	*    
	**/
	public static Knowledge__kav getKnowledgeArticleVersionById(Id versionId, List<String> fields) {

		String queryFields = String.join(fields,', ');
		String query = 'SELECT ' + queryFields + ' FROM Knowledge__kav WHERE Id = :versionId LIMIT 1 ';
		List<Knowledge__kav> versions = System.Database.query(query);
		Knowledge__kav version;
		if(versions.size()==1) {
			version = versions[0];
		}
		return version;
	}

	/**
	* @description Search of for a Support_Product__c based on External_Id__c
	* @params - String ExternalId
	*           List<String> - query fields
	* @return - Support_Product__c
	**/
	public static Support_Product__c getSupportProductByExternalId(String externalId, List<String> fields) {

		List<Support_Product__c> supportProducts = getSupportProductsExternalId(new Set<String>{externalId},fields);
		Support_Product__c sp;
		if(supportProducts.size() == 1) {
			sp = supportProducts[0];
		}
		return sp;
	}

	/**
	* @description Search of for a Support_Product__c based on External_Id__c 
	* @params - Set<Id> - externalIds
	*           List<String> - query fields
	* @return - List<Support_Product__c>
	**/
	public static List<Support_Product__c> getSupportProductsExternalId(Set<String> externalIds, List<String> fields) {

		String queryFields = String.join(fields,', ');
		String query = 'SELECT ' + queryFields + ' FROM Support_Product__c WHERE External_Id__c IN :externalIds WITH SECURITY_ENFORCED';
		return System.Database.query(query);
	}


	/**
	* @description Search of for a Support_Product__c based on Siebel_Row_Id__c 
	* @params - String SiebelRowId
	*           List<String> - query fields
	* @return - Support_Product__c
	**/
	public static Support_Product__c getSupportProductBySiebelRowId(String siebelRowId, List<String> fields) {

		List<Support_Product__c> supportProducts = getSupportProductsBySiebelRowId(new Set<String>{siebelRowId},fields);
		Support_Product__c sp;
		if(supportProducts.size() == 1) {
			sp = supportProducts[0];
		}
		return sp;
	}

	/**
	* @description Search of for a Support_Product__c based on Siebel_Row_Id__c 
	* @params - Set<Id> - SiebelRowIds
	*           List<String> - query fields
	* @return - List<Support_Product__c>
	**/
	public static List<Support_Product__c> getSupportProductsBySiebelRowId(Set<String> siebelRowIds, List<String> fields) {

		String queryFields = String.join(fields,', ');
		String query = 'SELECT ' + queryFields + ' FROM Support_Product__c WHERE Siebel_Row_Id__c IN :siebelRowIds WITH SECURITY_ENFORCED';
		return System.Database.query(query);
	}


	/**
	* @description Search of for a Support_Product_Version__c based on External_Id__c 
	* @params - ExternalId
	* @return - Support_Product_Version__c
	**/
	public static Support_Product_Version__c getSupportProductVersionByExternalId(String externalId, List<String> fields) {

		List<Support_Product_Version__c> versions = getSupportProductVersionsByExternalId(new Set<String>{externalId},fields);
		Support_Product_Version__c version;

		if(versions.size() == 1) {
			version = versions[0];
		}
		return version;
	}

	/**
	* @description Search of for a Support_Product_Version__c based on External_Id__c 
	* @params - ExternalId
	* @return - List<Support_Product_Version__c>
	**/
	public static List<Support_Product_Version__c> getSupportProductVersionsByExternalId(Set<String> externalIds, List<String> fields) {

		String queryFields = String.join(fields,', ');
		String query = 'SELECT ' + queryFields + ' FROM Support_Product_Version__c WHERE External_Id__c IN :externalIds WITH SECURITY_ENFORCED';
		return System.Database.query(query);
	}


	/**
	* @description Search of for a Support_Product__c based on Siebel_Row_Id__c 
	* @params - SiebelRowId
	* @return - Support_Product_Attribute__c
	**/
	public static Support_Product_Attribute__c getSupportProductAttributeBySiebelRowId(String siebelRowId, List<String> fields) {

		List<Support_Product_Attribute__c> attributes = getSupportProductAttributesBySiebelRowIds(new Set<String>{siebelRowId},fields);
		Support_Product_Attribute__c attribute;

		if(attributes.size() == 1) {
			attribute = attributes[0];
		}
		return attribute;
	}

	/**
	* @description Search of for a Support_Product__c based on Siebel_Row_Id__c 
	* @params - SiebelRowId
	* @return - List<Support_Product_Attribute__c>
	**/
	public static List<Support_Product_Attribute__c> getSupportProductAttributesBySiebelRowIds(Set<String> siebelRowIds, List<String> fields) {

		String queryFields = String.join(fields,', ');
		String query = 'SELECT ' + queryFields + ' FROM Support_Product_Attribute__c WHERE Siebel_Row_Id__c IN :siebelRowIds WITH SECURITY_ENFORCED';
		return System.Database.query(query);
	}

	/**
	* @description checks if passed in RecordType developername is for a Service Cloud 
	*              Project customer support case 
	* @params - String - RecordType.DeveloperName
	*           
	* @return - Boolean
	**/
	public static Boolean customerSupportCase(String recordTypeDeveloperName) {
		return SCP_CASE_RECORD_TYPES.contains(recordTypeDeveloperName);
	}

	/**
	* @description checks if user record has knowledge user attribute
	*           
	* @return - Boolean
	**/
	public static Boolean knowledgeUser() {
		Id userId = UserInfo.getUserId();
		List<User> users = [SELECT Id FROM User WHERE Id = :userId AND UserPermissionsKnowledgeUser = true];
		return users.size()==1;
	}

	/**
	* @description checks if user can edit SCP Cases
	*           
	* @return - Boolean
	**/
	public static Boolean canEditSCPCases() {
		return FeatureManagement.checkPermission('Is_SCP_Manager') ||
			   FeatureManagement.checkPermission('Is_SCP_R_D_User') ||
			   FeatureManagement.checkPermission('Is_SCP_Support_Admin_User') ||
			   FeatureManagement.checkPermission('Is_SCP_TPS_User') ||
			   FeatureManagement.checkPermission('Is_SCP_TSE_User') ||
			   isAdminUser(UserInfo.getProfileId());
	}

	public static Boolean isAdminUser(Id profileId) {
		Map<Id,Profile> profilesMap = getProfilesByIdMap();

		if(profilesMap.containsKey(profileId)) {
			return profilesMap.get(profileId).Name == 'System Administrator';
		}
		return false;
	}

	public static Map<Id,Profile> getProfilesByIdMap() {

		Map<Id,Profile> profilesMap = new Map<Id,Profile>();
		for(Profile p : [SELECT Id, Name FROM Profile]) {
			profilesMap.put(p.Id,p);
		}
		return profilesMap;
	}

	/**
	* @description: checks if Case Id
	* @params: recordId
	* @return Boolean
	*    
	**/
	public static Boolean isCaseId(Id recordId) {
		return recordId.getSobjectType() == Schema.Case.getSObjectType();
	}

	/**
	* @description: checks if KnowledgeArticleVersion Id
	* @params: recordId
	* @return Boolean
	*    
	**/
	public static Boolean isKnowledgeArticleVersionId(Id recordId) {
		return recordId.getSobjectType() == Schema.Knowledge__kav.getSObjectType();
	}

	/**
	* @description: checks if ContentDocument Id
	* @params: recordId
	* @return Boolean
	*    
	**/
	public static Boolean isContentDocumentId(Id recordId) {
		return recordId.getSobjectType() == Schema.ContentDocument.getSObjectType();
	}

	/**
	* @description: adds trailing '/' to string 
	* @params: resource (endpoint)
	* @return: String
	*    
	**/
	public static String ensureStringEndsInSlash(String resource) {
		return resource.endsWith('/') ? resource : resource + '/';
	}

	/**
	 * @description: get Queue based on Developer Name
	 * @params: queue api name
	 * @return: Id
	 */
	public static Id getQueueId(String queueApiName) {
	   Group que = [SELECT Id FROM Group WHERE Type = 'Queue' AND DeveloperName =: queueApiName LIMIT 1];
	   if(que == null) {
		   return null;
	   }
	   return que.Id;
	}

	/**
	 * @description: get SCP Case record types.  Used by Create Related Case LWC
	 * @return: List<lwcPicklistOption> - List of lwcPicklistOptions - Name:Name; Value:Id
	 */
	@AuraEnabled(cacheable=true)
	public static List<lwcPicklistOption> getScpCaseRecordTypePicklist() {

		Map<String,Schema.RecordTypeInfo> rtInfoMap = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName();
		List<lwcPicklistOption> lwcPOs = new List<lwcPicklistOption>();

		for(String developerName : rtInfoMap.keySet()) {
			if(SCP_CASE_RECORD_TYPES.contains(developerName)) {
				lwcPicklistOption lwcPo = new lwcPicklistOption();
				lwcPo.Label = rtInfoMap.get(developerName).getName();
				lwcPo.Value = rtInfoMap.get(developerName).getRecordTypeId();

				lwcPOs.add(lwcPo);
			}
		}
		return lwcPOs;
	}

	/**
	* @description: format datetime to JSON friendly String
	* @param - Datetime - datetime to format
	*          String - format to convert date to
	* @return: String - formatted date
	*/
	public static String getDateTimeAsString(DateTime value, String format) {
		return value!=null ? value.formatGmt(format) : null;
	}

	/**
	* @description Get Account Team Member for a passed in role 
	* @params  Id - AccountId
	*          String - Role to search for
	*          List<String> - fields for query  
	* @return  AccountTeamMember - found account team member or initialized instance
	**/
	public static AccountTeamMember getAccountTeamMemberByRole(Id accountId, String role, List<String> fields) {

		AccountTeamMember member = new AccountTeamMember();
		String query = 'SELECT '+ String.join(fields,', ')+' FROM AccountTeamMember WHERE Role__c = :role and AccountID = :accountId LIMIT 1';
		List<AccountTeamMember> members = Database.query(query);

		if(!members.isEmpty()) {
			member = members[0];
		}
		return member;
	}

	/**
	* @description Get user Info including alias
	*
	* @return  User - current running user Id and Alias
	**/
	public static User getUserDetails() {
		return [SELECT Id, Alias FROM User WHERE Id = :UserInfo.getUserId()];
	}

	/**
	* @description Get integration user
	*
	* @return  User - current running user Id and Alias
	**/
	public static User getIntegrationUser()
	{
		List<User> uList = [SELECT Id FROM User WHERE Full_Name__c = 'Quest Integration' limit 1];
		if(uList != null && uList.size() > 0){
			return uList[0];
		}
		return null;
	}

	/**
	* @description Perform fuzzy search on support products by name. If defaultId is passed
	*              return that record.  Only returns active records
	* @params  String - Characters to seach name field on
	*          String - Default support product Id
	* @return  List<SObject> - found account team member or initialized instance
	**/
	@AuraEnabled(cacheable=true)
	public static List<SObject> supportProductsFuzzySearch(String searchTerm, String filter) {

		List<String> fields = new List<String>{'Id','Name'};
		List<String> whereClauses = new List<String>();
		
		if(String.isNotBlank(filter)) {
			whereClauses.add('Id = :filter ');
		}
		else {
			if(String.isNotBlank(searchTerm)) {
				whereClauses.add(' Name LIKE \'%'+searchTerm+'%\' ');
				whereClauses.add(' Active__c = true ');
			}
		}
		String query = 'SELECT '+String.join(fields,', ')+' FROM Support_Product__c ';
		if(!whereClauses.isEmpty()) {
			query += 'WHERE ';
			query += String.join(whereClauses, ' AND ');
		}
		query+=' ORDER BY Name LIMIT 5';
		return Database.query(query);
	}

	/**
	* @description Add record to Error Logs
	* @params  String - Error source
	*          String - Severity
	*          String - Error Message
	*          String - Error additionalInfo
	**/
	@future
	public static void addErrorLogAsync(String source, String severity, String description, String additionalInfo){
		addErrorLog(source, severity, description, additionalInfo);   
	}

	 /**
	* @description Add record to Error Logs
	* @params  String - Error source
	*          String - Severity
	*          String - Error Message
	*          String - Error additionalInfo
	**/
	public static void addErrorLog(String source, String severity, String description, String additionalInfo){
		ErrorLog__c err = new ErrorLog__c();
		err.Source__c = source;
		err.Severity__c = severity;
		err.Description__c = description;
		err.SCP_Additional_Info__c = additionalInfo;
		insert err;        
	}

	/**
	* @description Add record to Error Logs
	* @params  String - Error source
	*          String - Severity
	*          String - Error Message
	*          String - Error additionalInfo
	**/
	@future
	public static void addErrorLogAsync(String source, String severity, String description, String additionalInfo, Id sourceId){
		addErrorLog(source, severity, description, additionalInfo, sourceId);   
	}

	 /**
	* @description Add record to Error Logs
	* @params  String - Error source
	*          String - Severity
	*          String - Error Message
	*          String - Error additionalInfo
	**/
	public static void addErrorLog(String source, String severity, String description, String additionalInfo, Id sourceId){
		ErrorLog__c err = new ErrorLog__c();
		err.Source__c = source;
		err.Severity__c = severity;
		err.Description__c = description;
		err.SCP_Additional_Info__c = additionalInfo;
		err.Source_Record_Id__c = sourceId;

		System.debug('JJ _ error: ' + err);
		insert err;
	}
  
  /**
	* @description Get picklist string value of a Boolean 
	* @params  Boolean value  
	* @return  String - Converted picklist value
	**/
	public static String convertBooleanToString(Boolean value) {
		if (value == null) 
			return '';
		else if (value)
			return 'Yes';
		else
			return 'No';
		
	}

	public class lwcPicklistOption{
		@AuraEnabled
		public String label {set;get;}
		@AuraEnabled
		public String value {set;get;}
	}
}