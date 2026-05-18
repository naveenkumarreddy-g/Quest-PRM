trigger CPQQuoteTrigger on SBQQ__Quote__c (before Insert, before update, after update, after insert, after delete) {

	if (MaintenanceMode.checkCPQ()) return;
	
	if (!(Test.isRunningTest() && !CustomSettings.exists('CPQQuoteTrigger')))
		if (!CustomSettings.TriggerSwitch('CPQQuoteTrigger').Trigger_Function__c) return;

	if (executionflowutility.doNotFireQuoteTrigger) return;
	

	if (Trigger.isAfter && Trigger.isInsert) {
		
		if (CPQQuoteTriggerHandler.runAfterInsertOnce()) {
			
		}	
        SBQuoteTriggerHandler.checkAndSetSegmentedMultiYearBooleanBasedOnOriginal(Trigger.New);

	} else if (Trigger.isBefore && Trigger.isUpdate) {

		if (CPQQuoteTriggerHandler.runBeforeUpdateOnce()) {
			CPQQuoteTriggerHandler.markOtherQuotesAsNonPrimary(Trigger.New, trigger.oldMap);
			CPQQuoteTriggerHandler.populateQuoteName(false, Trigger.New, trigger.oldMap);
			CPQQuoteTriggerHandler.updateRequiresSignedQuote(Trigger.New);
			CPQQuoteTriggerHandler.setLegalEntityInfo(Trigger.New, trigger.oldMap);
			CPQQuoteTriggerHandler.populateBusinessUnit(Trigger.New, trigger.oldMap);
			CPQQuoteTriggerHandler.setVATRequiredFlag(Trigger.New, trigger.oldMap);
			CPQQuoteTriggerHandler.updateOpportunityFields(Trigger.New, trigger.oldMap);

			if(!(Test.isRunningTest()))
				CPQQuoteTriggerHandler.setQuoteRecordType(Trigger.newMap, trigger.oldMap);

			CPQQuoteTriggerHandler.populateRecordTypeName(false, Trigger.New, trigger.oldMap);
			CPQQuoteTriggerHandler.checkSameNameAccountsForMsta(Trigger.new, trigger.oldMap);
            SBQuoteTriggerHandler.setRenewalTermAndUplifts(Trigger.new, trigger.oldMap);
		}

	} else if (Trigger.isAfter && Trigger.isUpdate) {
		
		if (CPQQuoteTriggerHandler.runAfterUpdateOnce()) {
			CPQQuoteTriggerHandler.generateWebQuoteOrder(Trigger.New, trigger.oldMap);
			CPQQuoteTriggerHandler.emailNotifications(Trigger.newMap, Trigger.oldMap);
			CPQQuoteTriggerHandler.oppLifecycle(Trigger.newMap, Trigger.oldMap);
			CPQQuoteTriggerHandler.sendPSORequiredEmail(Trigger.New, trigger.newMap, trigger.oldMap);
			CPQQuoteTriggerHandler.getTaxInfo(Trigger.New, trigger.oldMap);
			CPQQuoteTriggerHandler.checkPO(Trigger.New, trigger.oldMap);
		}

		OwnerChangeUtility.handleOwnerChangeQuote(Trigger.newMap, Trigger.oldMap);
		ProductSalesCreditTriggerHelper.doQuoteChanges(trigger.new, trigger.oldmap, trigger.isUpdate, trigger.isDelete);

	} 
	else if (Trigger.isBefore && Trigger.isInsert) {
		if (CPQQuoteTriggerHandler.runBeforeInsertOnce()) {
			CPQQuoteTriggerHandler.resetProfessionalServiceFields(Trigger.New);
			CPQQuoteTriggerHandler.updateRequiresSignedQuote(Trigger.New);
			CPQQuoteTriggerHandler.populateQuoteName(true, Trigger.New, trigger.oldMap);
			CPQQuoteTriggerHandler.defaultQuoteValues(Trigger.New);
			CPQQuoteTriggerHandler.setQuoteCurrency(Trigger.New, trigger.oldMap);
			CPQQuoteTriggerHandler.setLegalEntityInfo(Trigger.New, trigger.oldMap);
			CPQQuoteTriggerHandler.populateBusinessUnit(Trigger.New, trigger.oldMap);
			CPQQuoteTriggerHandler.setVATRequiredFlag(Trigger.New, trigger.oldMap);
			CPQQuoteTriggerHandler.updateOpportunityFields(Trigger.New, trigger.oldMap);
			CPQQuoteTriggerHandler.populateRecordTypeName(true, Trigger.New, trigger.oldMap);
		}


	}

	if (trigger.isafter && trigger.isdelete) {
		ProductSalesCreditTriggerHelper.doQuoteChanges(trigger.new, trigger.oldmap, trigger.isUpdate, trigger.isDelete);
	}

}