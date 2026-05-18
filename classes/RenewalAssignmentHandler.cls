//Test class = productsalescredittriggerhelper_test & quotelinetriggerhandler_test

public with sharing class RenewalAssignmentHandler {

	public static map<id, TMRouting_Helper.assignee> doRenewalOpptyAssignment(List<OpportunityLineItem> records)
	{
		map<id, TMRouting_Helper.assignee> toAssign = new map<id, TMRouting_Helper.assignee>();

		map<id, OpportunityLineItem> useTheseOppties = new map<id, OpportunityLineItem>();
		for (OpportunityLineItem r : records)
		{
			useTheseOppties.put(r.id, r);
			toAssign.put(r.id, new TMRouting_Helper.assignee(r.id, r.opportunityId, r.pricebookentry.product2.product_hierarchy__r.assignment_sales_team__r.name, 
					'ALL', r.pricebookentry.product2.Product_Type2__c, 'ANY', null));
		}

		system.debug('doRenewalOpptyAssignment : toAssign (' + toAssign.size() + ') = ' + toAssign);

		if (toAssign == null || toAssign.size() == 0) return null;

		//Get territory(ies) for each oppty in the list from the oppty account.
		Map<id, list<TMRouting_Helper.territory>> opptyToTerritoryMap = getTerritories(useTheseOppties.values());
		for (id objId : toAssign.keyset())
		{
			TMRouting_Helper.assignee obj = toAssign.get(objId);
			if (opptyToTerritoryMap.containskey(obj.parentId))
				toAssign.get(objId).territories = opptyToTerritoryMap.get(obj.parentId);
		}

		system.debug('doRenewalOpptyAssignment : toAssign with territories = ' + toAssign);

		//Do oppty assignment
		TMRouting.doAssignment(TMRouting.ASSIGNMENT_TYPE_RENEWAL, toAssign);

		//Return results
		return toAssign;
	}

	public static map<id, TMRouting_Helper.assignee> doRenewalQuoteAssignment(List<sbqq__quoteline__c> records)
	{
		map<id, TMRouting_Helper.assignee> toAssign = new map<id, TMRouting_Helper.assignee>();

		map<id, sbqq__quoteline__c> useTheseQuotes = new map<id, sbqq__quoteline__c>();
		for (sbqq__quoteline__c r : records)
		{
			useTheseQuotes.put(r.id, r);
			toAssign.put(r.id, new TMRouting_Helper.assignee(r.id, r.sbqq__quote__c, r.sbqq__product__r.product_hierarchy__r.assignment_sales_team__r.name, 
					'ALL', r.sbqq__product__r.Product_Type2__c, 'ANY', null));
		}

		system.debug('doRenewalQuoteAssignment : toAssign (' + toAssign.size() + ') = ' + toAssign);

		if (toAssign == null || toAssign.size() == 0) return null;

		//Get territory(ies) for each oppty in the list from the quote account.
		Map<id, list<TMRouting_Helper.territory>> quoteToTerritoryMap = getTerritories(useTheseQuotes.values());
		for (id objId : toAssign.keyset())
		{
			TMRouting_Helper.assignee obj = toAssign.get(objId);
			if (quoteToTerritoryMap.containskey(obj.parentId))
				toAssign.get(objId).territories = quoteToTerritoryMap.get(obj.parentId);
		}

		system.debug('doRenewalQuoteAssignment : toAssign with territories = ' + toAssign);

		//Do oppty assignment
		TMRouting.doAssignment(TMRouting.ASSIGNMENT_TYPE_RENEWAL, toAssign);

		//Return results
		return toAssign;
	}

	public static Map<id, List<TMRouting_Helper.territory>> getTerritories(List <SObject> records)
	{
		//get account IDs to get account territories
		Map<id, list<TMRouting_Helper.territory>> acctTerrMap = new map<id, list<TMRouting_Helper.territory>>();
		for(sobject r : records)
		{
			id acctId = null;
			if (r.id.getSObjectType() == Schema.OpportunityLineItem.getSObjectType()) acctId = ((OpportunityLineItem)r).opportunity.accountid;
			else if (r.id.getSObjectType() == Schema.sbqq__quoteline__c.getSObjectType()) acctId = ((sbqq__quoteline__c)r).sbqq__quote__r.SBQQ__Account__c;

			if (acctId != null) acctTerrMap.put(acctId, new list<TMRouting_Helper.territory>());
		}
		
		system.debug('RenewalAssignmentHandler.getTerritories : acctTerrMap = ' + acctTerrMap);

		//Territories for opportunities/quote come from the account
		if (acctTerrMap != null && acctTerrMap.size() > 0) { 
			system.debug('RenewalAssignmentHandler.getTerritories : acctTerrMap.keyset() = ' + acctTerrMap.keyset());

			for (objectTerritory2Association ot : TMRouting_helper.getAccount2TerritoryRecords(acctTerrMap.keyset())) 
			{
				system.debug('RenewalAssignmentHandler.getTerritories : found account territory = ' + ot.territory2.name);

				acctTerrMap.get(ot.objectId).add(new TMRouting_Helper.territory(ot.Territory2.Name, ot.Territory2Id, ot.AssociationCause, ot.territory2.territory2type.masterlabel));
			}
		}

		system.debug('RenewalAssignmentHandler.getTerritories : acctTerrMap with territories = ' + acctTerrMap);

		Map<id, List<TMRouting_Helper.territory>> objToTerritoryMap = new map<id, list<TMRouting_Helper.territory>>();

		//Combine back into map of oppty/quote ID to list of territories
		for (sobject r : records){
			id parentId = null;
			id acctId = null;

			if (r.id.getSObjectType() == Schema.OpportunityLineItem.getSObjectType()) {
				parentId = ((OpportunityLineItem)r).opportunityid;
				acctId = ((OpportunityLineItem)r).opportunity.accountid;
			}
			else if (r.id.getSObjectType() == Schema.sbqq__quoteline__c.getSObjectType()) {
				parentId = ((sbqq__quoteline__c)r).sbqq__quote__c;
				acctId = ((sbqq__quoteline__c)r).sbqq__quote__r.SBQQ__Account__c;
			}

			if (!objToTerritoryMap.containskey(parentId))
			objToTerritoryMap.put(parentId, acctTerrMap.get(acctId));
		}

		system.debug('RenewalAssignmentHandler.getTerritories : objToTerritoryMap = ' + objToTerritoryMap);

		return objToTerritoryMap;
	} 

	public static boolean isTermProduct(string productType) {
		return (productType == 'TERM LICENSE/MAINTENANCE');
	}
	public static boolean isSaaSSubProduct(string productGroup, string productType) {
		boolean saasException = false;
		if (productType == 'SAAS' && productGroup != '' && productGroup.toLowercase() == 'kace as a service (sma)') saasException = true;
		
		return ((productType == 'SAAS' && !saasException) || productType == 'LICENSE SUB');
	}
	public static boolean isTermSubSaaSProduct(string productGroup, string productType) {

		//LDW 2/21/2021 KES-582 - one SAAS product line doesn't behave as term, so make an exception. 

		return (isTermProduct(productType) || isSaaSSubProduct(productGroup, productType));
	}

	public static boolean isContractRepAssignment(Id recordId, set<id> termSubSaaS, set<id> nottermSubSaaS, 
						string productBU, string geoRegion, string productGroup, string productType, boolean isFed) {

		//If the quote/oppty only has Term or term + Sub/Saas then the assignment goes to the last license rep (contract renewal owner).
		//If the quote/oppty has a mix of perpetual and term (nonTermSubSaaS is not null) then the assignment goes through the engine.
		//
		//From the excel grid:
		// if PB or PB+TB or PB+SUB/SaaS or PB+TB+SUB/SaaS - assignment goes to renewal rep (assignment engine)
		// if TB or TB_SUB/SaaS or SUB/SaaS - assignment goes to sales rep (contract rep)
		// 
		// The exceptions Low talks about are with repsect to manual splitting that happens after this assignment, so for this
		// purpose they don't come into play.
			
		//4/18/2023 CRMEHMT 1172:  Need to update the Oppty/Quote assignment engine and SRC object to allow for assignment routing of 
		//		TERM and SAAS renewal opptys/CPQ Quotes, in addition to Perpetual Renewal oppty/quotes, for the following teams:
		// PM term and SaaS for NAM excluding US Fed and EMEA (no LatAm or APJ)
		// OI SaaS for NAM excluding US Fed and EMEA (no LatAm or APJ)
		// DP term for NAM excluding US Fed and EMEA (no LatAm or APJ)

        //8/19/2024 ADO 4617 - All IM/DP/UEM now gets assigned via the engine, regardless of product type or mix of.
        //4/21/25 ADO 12748 adding APJ
        
		boolean buGeoException = false;
                            
		if ((geoRegion == 'NAM' && !isFed) || geoRegion == 'EMEA' || geoRegion == 'APJ')
		{
            //PM & ISM always assigns everything through the engine, never is the contract rep so can always return false
			if (productBU == 'Platform Management' ||
                productBU == 'Information Management' ||
                productBU == 'Unified Endpoint Management' ||
                productBU == 'Data Protection') 
            {
				system.debug('*** ldw isContractRepAssignment bu ' + productBU + ' is always assignment engine, returning false');
                return false;
            }
            
            //Still need to check OI depending on product combo
			if (productBU == 'Identity and Security Management' && isSaaSSubProduct(productGroup, productType)) buGeoException = true;
		}

		system.debug('*** ldw isContractRepAssignment geoRegion ' + geoRegion + ', isFed ' + isFed + ', bu ' + productBU + ', exception ' + buGeoException);

		if (termSubSaas != null && termSubSaas.size() > 0 && termSubSaas.contains(recordId) && 
			(notTermSubSaas == null || notTermSubSaaS.size() == 0 || !notTermSubSaaS.contains(recordId)) && 
			!buGeoException)
		{
			//Oppties/Quotes with only term / sub / saas (unless an exception above) go to the field rep (the contract rep)
			return true;
		}

		//else Any other combo of products (or the BU exception above) goes to the renewal rep (goes through the assignment engine)
		return false;
	}
}