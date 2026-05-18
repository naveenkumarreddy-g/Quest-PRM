global with sharing class SCP_EmailMessageHelper {

	public static final String TIMS_LICENSE_EMAIL_1 = 'tims.license@quest.com';
	public static final String TIMS_LICENSE_EMAIL_2 = 'tims.licensegroup@quest.com';
	public static final String TIMS_EMAIL_SUBJECT_START = 'TIMS | Case Number:';
	public static final String TIMS_TASK_SUBJECT_START = 'Email: ' + TIMS_EMAIL_SUBJECT_START + '%';

	public static void reParentEmailMessage(List<EmailMessage> newEmailMessages) {

		//Iterate through emailMessages to determine if this is a TIMS Email or not 
		Map<Id, EmailMessage> emailMessageMap = new Map<Id, EmailMessage>();

		for(EmailMessage em: newEmailMessages) {
			if(em.Incoming == true
				&& em.ReplyToEmailMessageId == null
				&& em.ParentId != null 
				&& em.Subject.startsWith(TIMS_EMAIL_SUBJECT_START)
				&& (em.FromAddress == TIMS_LICENSE_EMAIL_1 
					|| em.FromAddress == TIMS_LICENSE_EMAIL_2)) {

				emailMessageMap.put(em.Id, em);
			}
		}

		if(emailMessageMap.size() > 0) {
			updateEmails(emailMessageMap);
		}
	}

	private static void updateEmails(Map<Id, EmailMessage> emsToUpdate) {
		
		//Reparent email messages
		Map<Id, String> emailIdToCaseNumber = new Map<Id, String>();
		for(EmailMessage em : emsToUpdate.values()) {
			String caseNumber = em.Subject.substringAfter(TIMS_EMAIL_SUBJECT_START).trim();
			if(caseNumber.length() >= 8) {
				caseNumber = caseNumber.substring(0,8);
				emailIdToCaseNumber.put(em.Id, caseNumber);
			}
		}

		//find all caseNumbers and put them in a map
		List<Case> existingCases = [
			SELECT Id, CaseNumber
			FROM Case
			WHERE CaseNumber IN :emailIdToCaseNumber.values()
		];
		Map<String, Id> caseNumberToId = new Map<String, Id>();
		for(Case cse : existingCases) {
			caseNumberToId.put(cse.CaseNumber, cse.Id);
		}

		Map<Id, Id> oldCaseNewCase = new Map<Id, Id>();
		for(EmailMessage em : emsToUpdate.values()) {
			if(emailIdToCaseNumber.containsKey(em.Id) 
			   && caseNumberToId.containsKey(emailIdToCaseNumber.get(em.Id))) {
				
			Id newCaseId = caseNumberToId.get(emailIdToCaseNumber.get(em.Id));
			oldCaseNewCase.put(em.ParentId, newCaseId);

			em.ParentId = newCaseId;
			em.RelatedToId = newCaseId;
		}
		}
		
		if(oldCaseNewCase.size() > 0) {
			handleCaseEmailTasks(oldCaseNewCase);
		}
	}

	private static void handleCaseEmailTasks(Map<Id, Id> oldCaseNewCase) {
		//Find all tasks to reParent, so that email shows up on activityHistory
		List<Task> tasksToReparent = [
			SELECT Id, WhatId
			FROM Task
			WHERE WhatId IN :oldCaseNewCase.keySet()
				AND Subject LIKE :TIMS_TASK_SUBJECT_START];
		
		for(Task t : tasksToReparent) {
			t.WhatId = oldCaseNewCase.get(t.WhatId);
		}

		try {
			update tasksToReparent;
			deleteTempCases(oldCaseNewCase.keySet());
		}
		catch (Exception ex) {
			SCP_Utilities.addErrorLogAsync('EmailMessageHelper.reParentCaseEmailMessage.handleTempCasesTasks', 
											'High', 
											ex.getMessage(),
											ex.getStackTraceString());
		}
	}

	private static void deleteTempCases(Set<Id> caseIdsToDelete) {
		//Delete Cases
		List<Case> casesToDelete = new List<Case>();
		for(Id caseId : caseIdsToDelete) {
			Case c = new Case();
			c.Id = caseId;
			casesToDelete.add(c);
		}

		try {
			delete casesToDelete;
		}
		catch (Exception ex) {
			SCP_Utilities.addErrorLogAsync('EmailMessageHelper.reParentCaseEmailMessage.deleteTempCases', 
											'High', 
											ex.getMessage(),
											ex.getStackTraceString());
		}
	}

	/**
	 * If a support admin or licensing reply email is sent to a case closed less than 30 days, reopen case
	 * Otherwise create new case and tie in this emailMessage to the new case.
	 * @param emailMessages: Trigger.New
	 */
	public static void determineEmailMessageCase(List<EmailMessage> emailMessages) { 

		//Email Message RelatedToId = Case that it is linked to and it is populated onBeforeInsert
		Map<Id, List<EmailMessage>> cseIdToEMs = new Map<Id, List<EmailMessage>>();

		Set<String> emSubjects = new Set<String>();
		//Get email subject if we need to query for the task that gets automatically created for each email on create
		
		list<EmailMessage> toUpdEM = new list<EmailMessage>();

		//Determine this is a reply email to an existing case
		//Is this email being sent to a license or support email to case emails.
		//Adding options for sandbox testing (routing email addresses)
		//8181 1/20/25 ldw adding oneidentity emails
		for(EmailMessage em : emailMessages) {
			if(em.RelatedToId != null 
				&& em.RelatedToId.getSObjectType().getDescribe().getName() == 'Case'
				&& em.ToAddress != null
                && (em.ToAddress == 'license@quest.com' || em.ToAddress == 'license@oneidentity.com'
                    || em.ToAddress == 'support@quest.com' || em.ToAddress == 'support@oneidentity.com'
					|| ((em.ToAddress.startsWith('support@') || em.ToAddress.startsWith('license@')) && em.ToAddress.endsWith('.case.sandbox.salesforce.com'))
					)) {
						
						system.debug('related to case ' + em.RelatedToId + ', to address ' + em.ToAddress);
						system.debug('subject ' + em.subject);

						if(!cseIdToEMs.containsKey(em.RelatedToId)) {
							cseIdToEMs.put(em.RelatedToId, new List<EmailMessage>());
						}
						cseIdToEMs.get(em.RelatedToId).add(em);

						emSubjects.add('Email: ' + em.Subject);
			}
		}

		if(cseIdToEMs.isEmpty()) {
			return;
		}

		//Get all closed cases of SCP licesning and SCP Support Admin type
		//Determine if related case is closed and older than 30 days.
		List<Case> oldClosedCases = [
			SELECT Id, ClosedDate, Owner.Type, Owner.IsActive, RecordType.DeveloperName, SCP_SubStatus__c,
				ContactId, SuppliedEmail, SuppliedName, CC_Address__c, AccountId, ParentId, SCP_License_No__c,
				subject, caseNumber, origin, ownerid, priority, recordtypeid, description, Next_Steps__c
			FROM Case
			WHERE Id IN :cseIdToEMs.keySet()
				AND (RecordType.DeveloperName = :SCP_Utilities.SUPPORT_ADMIN
					OR RecordType.DeveloperName = :SCP_Utilities.LICENSING)
				AND IsClosed = TRUE];

		//Determine if the case needs to be cloned OR if ijust needs to be reopened        
		Map<Id, Case> casesToClone = new Map<Id, Case>();
		List<Case> casesToOpen = new List<Case>(); 
		for(Case cse : oldClosedCases) {
			if(cse.ClosedDate < System.DateTime.now().addDays(-30) || cse.Next_Steps__c == 'QuestTest06222023-SCP1-3034') {
				system.debug('cloning case');
				
				Case cseClone = cse.clone();
				cseClone.ContactId = cse.ContactId;
				cseClone.SuppliedEmail = cse.SuppliedEmail;
				cseClone.SuppliedName = cse.SuppliedName;
				cseClone.CC_Address__c = cse.CC_Address__c;
				cseClone.AccountId = cse.AccountId;
				cseClone.ParentId = cse.ParentId == null ? cse.Id : cse.ParentId;
				cseClone.SCP_License_No__c = cse.SCP_License_No__c;
				cseClone.Subject = 'Created from inbound email to closed case - ' + cse.caseNumber;

				if (cseIdToEms.containskey(cse.Id)) {
					for (EmailMessage em : cseIdToEMs.get(cse.Id)) {
						string txt = em.TextBody;
						if (txt == null || txt.length() <= 32000)
							cseClone.Description = em.textBody;
						else 
							cseClone.Description = txt.left(32000);
					}
				}

				casesToClone.put(cse.Id, cseClone);
			}
			else {
				cse.Type = '';
				cse.Subtype__c = '';
				cse.SCP_Root_Cause__c = '';
				cse.Resolution__c = '';
				cse.SCP_Initial_Commit_Time__c = null;
				cse.SCP_Time_to_Relief_Date_Time__c = null;
				cse.Next_Steps__c = '';
				cse.Status = CaseTriggerHandler.STATUS_PENDINGAGENTRESPONSE;

				if(cse.RecordType.DeveloperName == SCP_Utilities.LICENSING) {
					cse.SCP_SubStatus__c = '';
				}

				if(cse.Owner.Type == 'User'
					&& !cse.Owner.IsActive) {
						
					if(cse.RecordType.DeveloperName == SCP_Utilities.SUPPORT_ADMIN) {
						cse.OwnerId = SCP_Utilities.getQueueId(CaseTriggerHandler.QUEUE_SUPPORT_ADMIN);
					}
					else {
						cse.OwnerId = SCP_Utilities.getQueueId(CaseTriggerHandler.QUEUE_LICENSING);
					}
				}

				casesToOpen.add(cse);
			}
		}
		
		if(!casesToOpen.isEmpty()) {
			try {
				update casesToOpen;
			} catch (Exception ex) {
				SCP_Utilities.addErrorLogAsync('EmailMessageHelper.determineEmailMessageCase.reOpenCase', 
											'High', 
											ex.getMessage(),
											ex.getStackTraceString());
			}
		}
		
		if(!casesToClone.isEmpty()) {
			try {
				//BKFX-7269 these cloned cases should have went through the reassignment process, not cloning the original owner.
				//insert casesToClone.values();
				SCPCaseHelper.assignCase(casesToClone.values(), 'Quest Master Case Assignement Rule');

				set<id> taskIdSet = new set<id>();

				//Update the email message to point to the cloned case - this is a before insert call so no update necessary
				for (case newC : casesToClone.values())
				{
					id parentId = newC.parentId;
					for (emailMessage em : cseIdToEms.get(parentId))
					{
						em.relatedToId = newC.id;
						em.parentId = newC.id;

						system.debug('email message activity is is ' + em.activityId);
						taskIdSet.add(em.activityId);
					}
				}

				//Update the task to point to the cloned case
				list<task> tasksToUpd = [select id, whatId from task where id in :taskIdSet];
				for (task t : tasksToUpd){
					id caseId = t.whatId;
					t.whatId = casesToClone.get(caseId).id;
				}

				update tasksToUpd;

			} catch (Exception ex) {
				SCP_Utilities.addErrorLogAsync('EmailMessageHelper.determineEmailMessageCase.cloneOldCase', 
											'High', 
											ex.getMessage(),
											ex.getStackTraceString());
			}
		}
		
	}

	public static void preventEmailDeletion(List<EmailMessage> emailMessages) {
		//Retrieve all tasks that are related to a case RecordType
		Map<Id, EmailMessage> emailRelatedToSCPCases = new Map<ID, EmailMessage>([
			SELECT Id, ParentId, RelatedToId 
			FROM EmailMessage 
			WHERE Id IN :emailMessages 
				AND ((ParentId != null
						AND Parent.RecordType.DeveloperName IN :SCP_Utilities.SCP_CASE_RECORD_TYPES)
					OR (RelatedToId != null
						AND RelatedTo.Type = 'Case'
						AND RelatedTo.RecordType.DeveloperName IN :SCP_Utilities.SCP_CASE_RECORD_TYPES))]);
		
		//If EmailMessages are related to a case, add error and prevent deletion
		for(EmailMessage em : emailMessages) {
			if(emailRelatedToSCPCases.containsKey(em.Id)) {
				em.addError(SCP_Utilities.ERROR_EMAIL_TASK_DELETION);
			}
		}

	}

}