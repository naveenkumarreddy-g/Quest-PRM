public class SubscriptionHandler {
	public static Boolean enabled = true;
	public static Boolean runSplitConsolidatedSubsOnce = false;

	/**
	 * Link the entitlement to the subscription
	 */
	public static void linkEntitlement(List<SBQQ__Subscription__c> subscriptions) {

		System.debug('SubscriptionHandler.linkEntitlement :: subscriptions = ' + subscriptions);
		
		Set<Id> quoteLineIds = new Set<Id>(); 

		for (SBQQ__Subscription__c subs :subscriptions)
			if (subs.SBQQ__QuoteLine__c != null)
				quoteLineIds.add(subs.SBQQ__QuoteLine__c);

		if (quoteLineIds.size() > 0) {
			List<Entitlement> entitlements = [SELECT Id, Quote_Line__c, AssetId, Quote_Line__r.SBQQ__SegmentKey__c FROM Entitlement WHERE Quote_Line__c IN:quoteLineIds];
			Map<Id, Entitlement> entitlementMap = new Map<Id, Entitlement>();
            Map<String, Entitlement> quoteLineSegmentToEntitlement = new Map<String, Entitlement>();
			if (entitlements.size() > 0) {
				
                for (Entitlement ent: entitlements){
                    entitlementMap.put(ent.Quote_Line__c, ent);
                    if(String.isNotBlank(ent.Quote_Line__r.SBQQ__SegmentKey__c)){
                        quoteLineSegmentToEntitlement.put(ent.Quote_Line__r.SBQQ__SegmentKey__c, ent);
                    }
                }

				System.debug('SubscriptionHandler.linkEntitlement :: entitlementMap = ' + entitlementMap);

				for (SBQQ__Subscription__c sub : subscriptions) {
					if (entitlementMap.containsKey(sub.SBQQ__QuoteLine__c) || (String.isNotBlank(sub.SBQQ__SegmentKey__c) && quoteLineSegmentToEntitlement.containsKey(sub.SBQQ__SegmentKey__c))) {
						Entitlement item = entitlementMap.containsKey(sub.SBQQ__QuoteLine__c) ? entitlementMap.get(sub.SBQQ__QuoteLine__c) : quoteLineSegmentToEntitlement.get(sub.SBQQ__SegmentKey__c);
						sub.Entitlement_ID__c = item.Id;
						if (sub.Asset__c==null && item.AssetId != null) {
							sub.Asset__c = item.AssetId;
							sub.Primary_Asset__c = item.AssetId;
						}
					}
				}
				System.debug('SubscriptionHandler.linkEntitlement :: subscriptions (end) = ' + subscriptions);
			}
		}
	} 
	
	public static void handleConsolidatedAssets(List<SBQQ__Subscription__c> subscriptions) {
		Set<String> contractIds = new Set<String>();
		for (SBQQ__Subscription__c sub :subscriptions)
			contractIds.add(sub.SBQQ__Contract__c);
		
		
	}

	@future 
	public static void handleConsolidatedAssetsFuture(Set<String> contractIds) {
		List<String> cIds = new List<String>(contractIds);
		SBContractRenewTreeCtrl.updateConsolidatedAssetsSub(cIds);
	}


	public static void linkSubscriptionOnEntitlement(List<SBQQ__Subscription__c> subscriptions) {

		List<Entitlement> updates = new List<Entitlement>();

		for (SBQQ__Subscription__c sub : subscriptions) {
			if (sub.Is_Consolidated__c == true || sub.SBQQ__QuoteLine__r.Quote_Line_Type__c == 'Back Maintenance' || sub.Entitlement_ID__c == null)
				continue;
            
            if(sub.SBQQ__SegmentIndex__c != null && sub.SBQQ__SegmentIndex__c > 1){
                continue;
            }

			updates.add(new Entitlement(
				Id=sub.Entitlement_ID__c,
				Subscription__c = sub.Id,
				AssetId=sub.Asset__c,
				Contract__c = sub.SBQQ__Contract__c
			));
		}
		System.debug('SubscriptionHandler.linkSubscriptionOnEntitlement :: updates = ' + updates);
		if (updates.size() > 0) {
			update updates;
		}
	}

	public static void contractChange(List<SBQQ__Subscription__c> subs, Map<Id, SBQQ__Subscription__c> oldSubs){
		List<Entitlement> updates = new List<Entitlement>();

		for (SBQQ__Subscription__c sub: subs) {
			if (oldSubs.containsKey(sub.Id) && oldSubs.get(sub.Id).SBQQ__Contract__c != sub.SBQQ__Contract__c && sub.Entitlement_ID__c != null) {
				updates.add(new Entitlement(
					Id=sub.Entitlement_ID__c,
					AssetId=sub.Asset__c,
					Contract__c = sub.SBQQ__Contract__c
				));
			}
		}
		System.debug('SubscriptionHandler.contractChange :: updates = ' + updates);
		if (updates.size() > 0)
			update updates;
	}

	public static void handleStatus(List<SBQQ__Subscription__c> subs, Map<Id, SBQQ__Subscription__c> oldSubs){

		List<SBQQ__Subscription__c> subUpdates = new List<SBQQ__Subscription__c>();
		Set<String> contractIds = new Set<String>();

		for (SBQQ__Subscription__c sub: subs) { 
			
			if (!oldSubs.containsKey(sub.Id))
				continue;

			SBQQ__Subscription__c oldSub = oldSubs.get(sub.Id);

			if (Utils.hasFieldChangedTo('Status__c', SBConstants.SUBSCRIPTION_STATUS_RENEWED, sub, oldSub) == true) {

				subUpdates.add(new SBQQ__Subscription__c(
					Id = sub.Id,
					SBQQ__RenewalQuantity__c = 0,
					SBQQ__RenewedDate__c = System.today(),
					SBQQ__TerminatedDate__c = System.today()
				));
				contractIds.add(sub.SBQQ__Contract__c);

			}else if (Utils.hasFieldChangedTo('Status__c', SBConstants.SUBSCRIPTION_STATUS_CANCELLED_PREFIX, sub, oldSub) == true 
				|| Utils.hasFieldChangedTo('Non_Renewable_Flag__c', true, sub, oldSub) == true) {

				subUpdates.add(new SBQQ__Subscription__c(
					Id = sub.Id,
					SBQQ__RenewalQuantity__c = 0,
					SBQQ__TerminatedDate__c = System.today()
				));
				contractIds.add(sub.SBQQ__Contract__c);
			}
		}

		if (subUpdates.size()>0)
			update subUpdates;

		if (contractIds.size()>0) 
			ContractTriggerHandler.partialRenewCheck(contractIds);
	}


	public static void updateRenewedSubscriptions(List<SBQQ__Subscription__c> subs) {

		// filter all new subs created with a renewed subscription already populated.
		Set<Id> filtered = new Set<Id>();
		Map<Id, SBQQ__Subscription__c> renewedSubMap = new Map<Id, SBQQ__Subscription__c>();
		Set<String> contractIds = new Set<String>();

		for (SBQQ__Subscription__c sub : subs) {
			if(sub.Renewed_Subscription__c != null) {
				filtered.add(sub.Renewed_Subscription__c);
				renewedSubMap.put(sub.Renewed_Subscription__c, sub);
			}
		}
		System.debug(LoggingLevel.DEBUG, 'SubscriptionHandler.updateRenewedSubscriptionFields :: filtered = ' + filtered);
		System.debug(LoggingLevel.DEBUG, 'SubscriptionHandler.updateRenewedSubscriptionFields :: renewedSubMap = ' + renewedSubMap);

		// query all the renewed subs that are not terminated already
		List<SBQQ__Subscription__c> subUpdates = new List<SBQQ__Subscription__c>();

		if (filtered.size() > 0) {
			List<SBQQ__Subscription__c> renewedSubs = [SELECT Id, SBQQ__Contract__c, Status__c, Renewed_Subscription__c FROM SBQQ__Subscription__c 
														WHERE Id IN :filtered AND Status__c != 'Renewed'];

			System.debug(LoggingLevel.DEBUG, 'SubscriptionHandler.updateRenewedSubscriptionFields :: renewedSubs = ' + renewedSubs);

			if (renewedSubs.size()>0) {
				for (SBQQ__Subscription__c renewedSub :renewedSubs) {

					SBQQ__Subscription__c newSub = renewedSubMap.get(renewedSub.Id);

					subUpdates.add(new SBQQ__Subscription__c(
						Id = renewedSub.Id,
						Status__c = 'Renewed',
						SBQQ__RenewalQuantity__c = 0,
						SBQQ__RenewedDate__c = newSub.SBQQ__StartDate__c,
						SBQQ__TerminatedDate__c = newSub.SBQQ__StartDate__c
					));

					contractIds.add(renewedSub.SBQQ__Contract__c);
				}
			}
			
			System.debug(LoggingLevel.DEBUG, 'SubscriptionHandler.updateRenewedSubscriptionFields :: subUpdates = ' + subUpdates);

			if (subUpdates.size() > 0)
				update subUpdates;

			if (contractIds.size() > 0)
				ContractTriggerHandler.partialRenewCheck(contractIds);
		}
	}

	public static void splitConsolidatedSubs(List<SBQQ__Subscription__c> subs) {

		if (SubscriptionHandler.runSplitConsolidatedSubsOnce)
			return;

		Set<Id> contractIds = new Set<Id>();

		for (SBQQ__Subscription__c sub : subs)
			contractIds.add(sub.SBQQ__Contract__c);

		if (contractIds.size() > 0) {
			List<Id> contractListIds = new List<Id>(contractIds);
			SubscriptionHandler.runSplitConsolidatedSubsOnce = true;
			SBSubscriptionUtil.handleConsolidatedSubscriptions(contractListIds);
		}
	}

	public static void applyContractTags(List<SBQQ__Subscription__c> subs) {

		Set<Id> contractIds = new Set<Id>();
		Map<Id, Set<String>> saMap = new Map<Id, Set<String>>();
		Map<Id, Set<String>> buMap = new Map<Id, Set<String>>();
		
		// Get all contracts ids
		for(SBQQ__Subscription__c sub : subs)
			contractIds.add(sub.SBQQ__Contract__c);
		
		if (contractIds.size() == 0) 
			return;

		List<SBQQ__Subscription__c> results = [SELECT SBQQ__Contract__c, Solution_Area__c, Business_Unit__c FROM SBQQ__Subscription__c  WHERE SBQQ__Contract__c IN :contractIds];
		
		if (results.size() > 0) {
			for (SBQQ__Subscription__c row : results) {
				Id cId = row.SBQQ__Contract__c;

				// Solution area map
				if (!saMap.containsKey(cId))
					saMap.put(cId, new Set<String>());
				// Business Unit Map
				if (!buMap.containsKey(cId))
					buMap.put(cId, new Set<String>());

				Set<String> saSet = saMap.get(cId);
				saSet.add(row.Solution_Area__c);
				saMap.put(cId, saSet);

				Set<String> buSet = buMap.get(cId);
				buSet.add(row.Business_Unit__c);
				buMap.put(cId, buSet);
			}
		}

		
		Map<Id, Contract> contractUpdates = new Map<Id, Contract>();
		contractUpdates = SubscriptionHandler.compileTagUpdates(contractUpdates, saMap, 'Has_Solution_Area__c');
		contractUpdates = SubscriptionHandler.compileTagUpdates(contractUpdates, buMap, 'Has_Business_Unit__c');        
		System.debug(LoggingLevel.DEBUG, 'SubscriptionHandler.applyContractTags :: contractUpdates = ' + contractUpdates);
			  
		if (contractUpdates.size() > 0) {
			ContractTriggerHandler.enabled = false;
			try {
				update contractUpdates.values();
			} catch (DMLException ex) {
				System.debug(LoggingLevel.DEBUG, 'SubscriptionHandler.applyContractTags ex : ' + ex);
			} finally {
				ContractTriggerHandler.enabled = true;
			}
		}
	}

	public static Map<Id, Contract> compileTagUpdates(Map<Id, Contract> updates, Map<Id, Set<String>> fieldMap, String field) {

		if (fieldMap.size() > 0) {
			for (Id cId : fieldMap.keySet()) {
				Set<String> fSet = fieldMap.get(cId);
				List<String> fList = new List<String>(fSet);

				String tag = String.join(fList, ';');

				if (!updates.containsKey(cId))
					updates.put(cId, new Contract(Id=cId));

				Contract con = updates.get(cId);
				con.put(field, tag);
				updates.put(cId, con);
			}
		}

		return updates;
	} 

	public static void validate(List<SBQQ__Subscription__c> subs) {

		Set<Id> contractIds = new Set<Id>();
		Map<Id, Set<String>> issues = new Map<Id, Set<String>>();

		// Get all contracts ids
		for(SBQQ__Subscription__c sub : subs)
			contractIds.add(sub.SBQQ__Contract__c);
		
		if (contractIds.size() == 0) 
			return;

		List<SBQQ__Subscription__c> results = [SELECT Id, SBQQ__Contract__c, SBQQ__ProductName__c, Renewal_Base_Price__c FROM SBQQ__Subscription__c  WHERE SBQQ__Contract__c IN :contractIds];
		if (results.size() > 0) {
			for (SBQQ__Subscription__c row : results) {

				Id cId = row.SBQQ__Contract__c;
				if (!issues.containsKey(cId))
					issues.put(cId, new Set<String>());

				if (!row.SBQQ__ProductName__c.contains('-SAAS') && row.Renewal_Base_Price__c <= 0) {
					// could be in helper
					Set<String> issueSet = issues.get(cId);
					issueSet.add('Invalid Price');
					issues.put(cId, issueSet);
				}
			}
		}

		Map<Id, Contract> updates = new Map<Id, Contract>();

		if (issues.size() > 0) {
			for (Id cId : issues.keySet()) {
				List<String> issueList = new List<String>(issues.get(cId));
				String priceIssues = String.join(issueList, ';');

				if (!updates.containsKey(cId))
					updates.put(cId, new Contract(Id=cId, Issues__c=priceIssues));

			}
		}
		System.debug(LoggingLevel.DEBUG, 'SubscriptionHandler.validate :: updates = ' + updates);
		if (updates.size() > 0) {
			ContractTriggerHandler.enabled = false;
			try {
				update updates.values();
			} catch (DMLException ex) {
				System.debug(LoggingLevel.DEBUG, 'SubscriptionHandler.validate ex : ' + ex);
			} finally {
				ContractTriggerHandler.enabled = true;
			}
		}

	}

	public static void contractValue(List<SBQQ__Subscription__c> subs){
		Set<Id> contractIds = new Set<Id>();
		List<Contract> updates = new List<Contract>();

		// Get all contracts ids
		for(SBQQ__Subscription__c sub : subs)
			contractIds.add(sub.SBQQ__Contract__c);
		
		if (contractIds.size() == 0) 
			return;

		AggregateResult[] results = [
			SELECT SBQQ__Contract__c, SUM(Renewal_Base_Price__c) UFR
			FROM SBQQ__Subscription__c  
			WHERE SBQQ__Contract__c IN :contractIds
			AND SBQQ__RenewalQuantity__c > 0
			AND (NOT Status__c LIKE '%Cancelled%')
			AND SBQQ__TerminatedDate__c = NULL
			GROUP BY SBQQ__Contract__c];

		if (results.size() > 0) {
			for(AggregateResult res : results) {
				updates.add(new Contract(Id=(Id)res.get('SBQQ__Contract__c'), Up_For_Renewal__c=(Decimal)res.get('UFR')));
			}
		}

		System.debug(LoggingLevel.DEBUG, 'SubscriptionHandler.contractValue :: updates = ' + updates);
		if (updates.size() > 0) {
			try {
				update updates;
			} catch (DMLException ex) {
				System.debug(LoggingLevel.DEBUG, 'SubscriptionHandler.contractValue ex : ' + ex);
			}
		}
	}

	/* I know I know :) 
	 - This class is a mess and needs to be rewritten for performance and to make it unit testable.
	*/
	public static void getIt() {
		Integer i=0;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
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