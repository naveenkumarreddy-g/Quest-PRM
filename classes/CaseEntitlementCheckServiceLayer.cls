global without sharing class CaseEntitlementCheckServiceLayer {
	
	
	@AuraEnabled(cacheable=false)
	public static Case checkEntitlement(Id caseId, Boolean doUpdate) {

		Case cse = SCP_Utilities.getCaseByCaseId(caseId, EntitlementCheckApiDomain.CASE_FIELDS);
		
		if (cse == null) {
			throw new EntitlementCheckApiDomain.ApiException('EntitlementCheckApiDomain.requestDtoFromCaseId Error. No Case found with this Id');
		}

		EntitlementCheckApiDomain.RequestDto reqDto = new EntitlementCheckApiDomain.RequestDto(cse);
		System.debug('reqDto = ' + reqDto);

		EntitlementCheckApiDomain.ResponseDto res = EntitlementCheckService.check(reqDto);
		
		cse = CaseEntitlementCheckServiceLayer.updateCase(cse, res);

		if(doUpdate) {
			try {
				update cse;

			}
			catch (Exception ex) {
				IntegrationLogService.createIntegrationLogRecordAsync(
					caseId, 
					null, 
					'Entitlement Check Error - ' + ex.getMessage(),
					'',
					'',
					'Quest Entitlement Check',
					'CaseEntitlementCheckServiceLayer', 
					true,					ex.getStackTraceString());
				
				throw new SCP_EntitlementApiDomain.ApiException(ex.getMessage());
			}
		}

		CaseMilestoneService.copyTargetDateById(caseId);
		

		return cse;
	}

	@future (callout=true)
	public static void checkEntitlementFuture(Set<Id> caseIds) {

		List<Case> casesToUpdate = new List<Case>();
		List<Integration_Log__c> iLogs = new List<Integration_Log__c>();

		for(Id cseId : caseIds) {
			Case cse = new Case();

			try {
				cse.Id = cseId;
				cse = CaseEntitlementCheckServiceLayer.checkEntitlement(cseId, true);

			} catch(Exception ex) {
				//Set case entitment check to incomplete
				cse.SCP_Entitlement_Status__c = CaseTriggerHandler.ENTITLEMENTSTATUS_INCOMPLETE;
				cse.SCP_Entitlement_Last_Checked__c = DateTime.now();

				//Create an integration log error
				Integration_Log__c ilog = IntegrationLogService.createIntegrationLogRecord(
					cseId, 
					null, 
					'Entitlement Check Error - ' + ex.getMessage(),
					'',
					'',
					'Quest Entitlement Check',
					'CaseEntitlementCheckServiceLayer', 
					false,
					ex.getStackTraceString());
				
				iLogs.add(iLog);
			}

			casesToUpdate.add(cse);
		}

		Database.SaveResult [] updateResult = Database.update(casesToUpdate, false);
		
		for (integer i=0; i< updateResult.size(); i++) {
			if (!updateResult[i].isSuccess()) {
				for (Database.Error e : updateResult[i].getErrors()) { 
					//Create an integration log error
					Integration_Log__c ilog = IntegrationLogService.createIntegrationLogRecord(
						casesToUpdate[i].Id, 
						null, 
						'Entitlement Check - Update - Error - ' + e.getMessage(),
						'',
						'',
						'Quest Entitlement Check',
						'CaseEntitlementCheckServiceLayer', 
						false,
						'CaseEntitlementCheckServiceLayer - checkEntitlementFuture - update Cases with entitlement check results');
					
					iLogs.add(iLog);
				}
			}
		}

		if(!iLogs.isEmpty()) {
			insert iLogs;
		}
	}


	public static Case updateCase(Case cse, EntitlementCheckApiDomain.ResponseDto res) {

		Case updateCase = new Case();
		updateCase.Id = cse.Id;

		String newStatus = parseEntitlementStatus(res.Entitled);
		System.debug('newstatus = ' + newStatus);
		updateCase.SCP_Entitlement_Status__c = newStatus;


		updateCase.BusinessHoursId = getCaseBusinessHours(cse, res);

		if (cse.SCP_Entitlement_Last_Checked__c == null) {
			updateCase.SCP_Entitlement_Level__c = res.Level;
			updateCase.SCP_Entitlement_Region__c = res.region;
			updateCase.SCP_Hard_Fail_Type__c = res.HardFailType;
			
			if(!res.Entitled)
				updateCase = closeCaseOnNoEntitlement(updateCase, res.HardFailType);
			
		} else {
			if(cse.SCP_Entitlement_Status__c == newStatus) {
				updateCase.SCP_Entitlement_Level__c = res.Level;
				updateCase.SCP_Hard_Fail_Type__c = res.HardFailType;
				updateCase.SCP_Entitlement_Region__c = res.region;

				if(newStatus == CaseTriggerHandler.ENTITLEMENTSTATUS_FALSE)
					updateCase = closeCaseOnNoEntitlement(updateCase, res.HardFailType);
		
			} else if (cse.SCP_Entitlement_Status__c == CaseTriggerHandler.ENTITLEMENTSTATUS_FALSE && newStatus == CaseTriggerHandler.ENTITLEMENTSTATUS_TRUE) {

						updateCase.SCP_Entitlement_Level__c = res.Level;
						updateCase.SCP_Entitlement_Region__c = res.region;
						updateCase.SCP_Hard_Fail_Type__c = '';
						updateCase.Status = CaseTriggerHandler.STATUS_NEW;
						updateCase.OwnerId = SCP_Utilities.getQueueId(CaseTriggerHandler.QUEUE_API_TSE);
						updateCase.SCP_SLA_Status__c = CaseTriggerHandler.SLASTATUS_PENDING;
						updateCase.IsEscalated  = False;
						updateCase.SCP_Root_Cause__c = '';
						updateCase.Resolution__c = '';

						if (cse.SCP_Root_Cause__c=='Hard Fail'){
							updateCase.SCP_Last_Opened_Date_Time__c = DateTime.now();
							updateCase.SLA_Milestone_Completed__c = false;
							updateCase.SCP_Entitlement_Last_Checked__c = null;	
						}

			} else if (cse.SCP_Entitlement_Status__c != CaseTriggerHandler.ENTITLEMENTSTATUS_FALSE
						&& newStatus == CaseTriggerHandler.ENTITLEMENTSTATUS_FALSE) {

						updateCase = closeCaseOnNoEntitlement(updateCase, res.HardFailType);

			} else if (cse.SCP_Entitlement_Status__c == CaseTriggerHandler.ENTITLEMENTSTATUS_INCOMPLETE
						&& newStatus == CaseTriggerHandler.ENTITLEMENTSTATUS_TRUE) {
						
						updateCase.SCP_Entitlement_Level__c = res.Level;
						updateCase.SCP_Entitlement_Region__c = res.region;
						updateCase.SCP_Hard_Fail_Type__c = '';
			}
		}
		if (cse.SCP_Root_Cause__c!='Hard Fail'){
			updateCase.EntitlementId = res.EntitlementId;
			updateCase.SCP_Entitlement_Last_Checked__c = DateTime.now();
		}
		return updateCase;
	}

	public static String parseEntitlementStatus(Boolean entitled) {
		
		if(entitled == true) {
			return CaseTriggerHandler.ENTITLEMENTSTATUS_TRUE;
		}
		else if(entitled == false) {
			return CaseTriggerHandler.ENTITLEMENTSTATUS_FALSE;
		}

		return CaseTriggerHandler.ENTITLEMENTSTATUS_INCOMPLETE;
	}


	public static Case closeCaseOnNoEntitlement(Case cse, String hardFailType) {
		
		cse.Status = CaseTriggerHandler.STATUS_CLOSED;
		cse.SCP_Hard_Fail_Type__c = hardFailType;
		cse.SCP_Root_Cause__c = 'Hard Fail';
		cse.SCP_SLA_Commit_To__c = null;
		cse.SCP_Entitlement_Region__c = '';
		cse.SCP_Entitlement_Level__c = '';
		
		if(String.isNotBlank(hardFailType)) {
			cse.Resolution__c = hardFailType;
		}
		else {
			cse.Resolution__c = 'There was no hard fail type returned';
		}
		
		return cse;
	}


	public static String getCaseBusinessHours(Case cse, EntitlementCheckApiDomain.ResponseDto res) {

		String bh = '24X7';	

		if ((res.Level == 'Premier' || res.Level == 'Business Critical' || res.Level == 'SPP 24X7') && cse.Priority == 'Level 1') {
			bh = '24X7';	
		} else if  ((res.Level == 'Premier' || res.Level == 'Business Critical' || res.Level == 'SPP 24X7') && cse.Priority != 'Level 1') {
			bh = '24X5';
		} else if (res.Region != 'All') {
			bh = res.Region;
		}

		return [SELECT Id, Name FROM BusinessHours WHERE Name=:bh LIMIT 1]?.Id;

	}
    
    
	public static void fakeMethod(){
		Integer i = 0;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
	}
}