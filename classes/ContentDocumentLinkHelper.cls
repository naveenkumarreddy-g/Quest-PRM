// test class = CFM_ApiServiceLayerTest
public with sharing class ContentDocumentLinkHelper {

	/**
	 *  @description afterInsert method for Trigger
	 * 
	 *  @params List<ContentDocumentLink> 
	 */
	public static void afterInsert(List<ContentDocumentLink> triggerNew) {
		uploadNewContentDocumentLinksToCloudAttachments(triggerNew);
	}

	/**
	 *  @description Handler that will upload new content version to cloud attachments based on
	 *               content document link.  Supports Files associated with EmailMessages on cases.  
	 *               using the ContentDocumentLink object to find the case the email message is a child of
	 *  @params      List<ContentVersion> 
	 **/
	public static void uploadNewContentDocumentLinksToCloudAttachments(List<ContentDocumentLink> links) {
		Set<Id> contentDocumentIds = new Set<Id>();

		for(ContentDocumentLink link : links) {
			contentDocumentIds.add(link.ContentDocumentId);
		}

		if (contentDocumentIds == null || contentDocumentIds.size() == 0)
			return;

		handleContentDocumentLinks(contentDocumentIds);
	}

	public static void handleContentDocumentLinks(set<id> contentDocumentIds)
	{

		// get all the ContentDocumentLinks
		List<ContentDocumentLink> allLinks = SCP_Utilities.getContentDocumentLinksByContentDocumentIds(contentDocumentIds,new List<String>{'Id','ContentDocumentId','LinkedEntityId','LinkedEntity.Type'});
		
		// build a map with a list of ContentDocumentLinks for an email if it contains multiple attachments.
		Map<Id,List<ContentDocumentLink>> contentDocumentLinksByEmailMessageIdMap  = new Map<Id,List<ContentDocumentLink>>();

		for(ContentDocumentLink link : allLinks) {
			
			// only process ContentDocument links EmailMessges
			if(link.LinkedEntity.Type == 'EmailMessage') {
				List<ContentDocumentLink> emailLinks = new List<ContentDocumentLink>();
				if(contentDocumentLinksByEmailMessageIdMap.containsKey(link.LinkedEntityId)) {
					emailLinks = contentDocumentLinksByEmailMessageIdMap.get(link.LinkedEntityId);
				}
				emailLinks.add(link);
				contentDocumentLinksByEmailMessageIdMap.put(link.LinkedEntityId,emailLinks);
			}
		}
		if(!contentDocumentLinksByEmailMessageIdMap.isEmpty()) {
			handleNewEmailMessageLinks(contentDocumentLinksByEmailMessageIdMap);
		}
	}

	/**
	 *  @description Handler ContentDocumentLinks associated with EmailMessages.  A map
	 *               with all the contentdocumentLinks assiciated with an email is passed in.
	 *               This handles emails with mulitple attachments.
	 *               
	 *  @params      Map<Id,List<ContentDocumentLink>> 
	 **/

	public static void handleNewEmailMessageLinks(Map<Id,List<ContentDocumentLink>> contentDocumentLinksByEmailMessageIdMap) {

		Set<Id> emailMessageIds = new Set<Id>();
		Map<Id,List<ContentDocumentLink>> contentDocumentLinksByCaseIdMap = new Map<Id,List<ContentDocumentLink>>();
	
		// get the email messages so we can the parents to see what is the parent object
		List<EmailMessage> emailMessages = SCP_Utilities.getEmailMessagesByIds(contentDocumentLinksByEmailMessageIdMap.keySet(),new List<String>{'Id','ParentId'});

		for(EmailMessage email : emailMessages) {
			// check if email parent is a case
			//BKFX-6100 throwing an error on the if statement, null pointer. apparently some emails don't have a parent object? Check for null
			if(email.ParentId != null && Schema.Case.getSObjectType() == email.ParentId.getSobjectType()) {
				contentDocumentLinksByCaseIdMap.put(email.ParentId,contentDocumentLinksByEmailMessageIdMap.get(email.Id));
			}
		}

		if(!contentDocumentLinksByCaseIdMap.isEmpty()) {
			handleCaseEmailMessages(contentDocumentLinksByCaseIdMap);
		} 
	}

	/**
	 *  @description Handler for EmailMessages associated with a Case.  The cases will get queried
	 *               so we can make sure we are only dealing the expected recordtypes.
	 *               
	 *  @params      Map<Id,List<ContentDocumentLink>> 
	 **/
	public static void handleCaseEmailMessages(Map<Id,List<ContentDocumentLink>> contentDocumentLinksByCaseIdMap) {

		List<Case> cases = SCP_Utilities.getCasesByCaseIds(contentDocumentLinksByCaseIdMap.keySet(), new List<String>{'Id','RecordType.DeveloperName'});
		Map<Id,Id> parentIdByContentDocumentLinkId = new Map<Id,Id>();

		for(Case cse : cases) {
			// make sure we are only dealing with the correct case recordtypes
			if(SCP_Utilities.customerSupportCase(cse.RecordType.DeveloperName)) {
				for(ContentDocumentLink link : contentDocumentLinksByCaseIdMap.get(cse.Id)) {
					parentIdByContentDocumentLinkId.put(link.ContentDocumentId,cse.Id);
				}
			}
		}

		if(!parentIdByContentDocumentLinkId.isEmpty()) {
			uploadEmailAttachmentsFuture(parentIdByContentDocumentLinkId);
		}
	}

	/**
	* @description Future method to upload content versions to cloud attachments (CFM).
	*              The content version will be retrieved using the contentdocumentId.  The 
	*              passed in map will get the parent id using the contentdocumentid.
	* @params - Map<Id,Id> Map of ParentIds with ContentDocumentIds as the key.     
	*
	**/
	@future(callout=true)
	public static void uploadEmailAttachmentsFuture(Map<Id,Id> parentIdByContentDocumentIdMap) {

		Set<Id> contentDocumentIds = parentIdByContentDocumentIdMap.keySet();
		List<ContentVersion> contentVersions = SCP_Utilities.getContentVersionsByContentDocumentIds(contentDocumentIds,
												new List<String>{'Id','ContentDocumentId','ContentSize','FileExtension','Title','VersionData','ContentDocument.ParentId','Checksum'});

		List<Integration_Log__c> iLogList = new List<Integration_Log__c>();

		for(ContentVersion version : contentVersions) {
			Id parentId = parentIdByContentDocumentIdMap.get(version.ContentDocumentId);
			try {
				CFM_ApiServiceLayer.uploadFile(version,parentId);
			} catch(Exception ex) {
				//Create an integration log error
				iLogList.add(addError(ex, 'uploadEmailAttachmentsFuture', 'ContentDocumentLinkHelper', 'uploadEmailAttachmentsFuture'));
			}
		}

		if (iLogList != null && iLogList.size() > 0)
		{
			insert iLogList;
		}   

		// delete the documents from the emails 
		// 8/30/22 we cannot delete the attachments associated to an email.  upon testing we realized that sending email through
		// salesforce you have the option to send an existing file from the "repository" or upload your own file to send
		// to the customer.  On an outbound email I had selected a file that I had used for testing on a different case
		// and after this ran the shared file was no longer available becuase it had been deleted with the code below.
		//  will have to discuss file storage limits but deleting them here is not an option.
	}
    
    public static Integration_Log__c addError(Exception ex, string msg, string file, string method)
    {
        return 	IntegrationLogService.createIntegrationLogRecord(
					null, 
					null, 
					msg + ' - ' + ex.getMessage(),
					'',
					'',
					file, 
					method, 
					false,
					ex.getStackTraceString());
    }
}