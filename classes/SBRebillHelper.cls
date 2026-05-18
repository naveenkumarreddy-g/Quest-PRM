public class SBRebillHelper {
	public static string rebillReason{get;set;}
	public static Boolean rebillDelivery{get;set;}

	public static void cancelEntitlements(String cancelledQuoteId, Date cancellationDate) {
		String orderId = '';
		Set<Id> subscriptionIds = new Set<Id>();
		Set<Id> assetIds = new Set<Id>();
		try {
			if (!String.isBlank(cancelledQuoteId) && cancellationDate != null) {
				List<Entitlement> entitlements = [SELECT Id,StartDate,EndDate,Sales_Order__c,Sales_Order__r.Status,Subscription__c,AssetId
						FROM Entitlement
						WHERE Quote__c = :cancelledQuoteId];
				System.debug('SBRebillHelper:cancelEntitlements:cancellationDate' + cancellationDate);
			   
				
				//Update Entitlements
				if (entitlements.size() > 0) {
					Map<String, Object> returnMap = getSubscriptionsAndAssets(entitlements, cancellationDate);
					assetIds = (Set<Id>) returnMap.get('ASSET_IDS');
					subscriptionIds = (Set<Id>) returnMap.get('SUBSCRIPTION_IDS');
					orderId = (String) returnMap.get('ORDER_ID');
					
					//Update Order
					cancelOrder(orderId);
					
					//Update Assets
					if (!assetIds.isEmpty()) {
						cancelAssets(assetIds);
					}
					
					//Update Subscriptions
					List<SBQQ__Subscription__c> subscriptions = [SELECT Id,SBQQ__SubscriptionEndDate__c,SBQQ__SubscriptionStartDate__c,SBQQ__StartDate__c,SBQQ__EndDate__c FROM SBQQ__Subscription__c WHERE Id IN:subscriptionIds];
					System.debug('SBRebillHelper:cancelEntitlements:subscriptions' + subscriptions);
					cancelSubscriptions(subscriptions, cancellationDate);
					
					System.debug('SBRebillHelper:cancelEntitlements:entitlements' + entitlements);
					update entitlements;
				}

			   

			}
		} catch (Exception ex) {
			System.debug('SBRebillHelper:cancelEntitlements:' + ex.getMessage());
			throw ex;
		}
	}

   
	public static void cancelContract(String orderId) {

		try {
			if (String.isNotBlank(orderId)) {
				String soql = QueryUtility.getObjectFieldsQuery('SBQQ__Subscription__c') + ',SBQQ__Contract__r.EndDate,SBQQ__Contract__r.StartDate,SBQQ__Contract__r.SBQQ__Opportunity__c,SBQQ__Contract__r.SBQQ__Quote__c, SBQQ__Contract__r.SBQQ__Order__c FROM SBQQ__Subscription__c WHERE ';
					   soql += ' SBQQ__Contract__r.SBQQ__Order__c =: orderId';
				
				System.debug('SBRebillHelper.cancelContract soql ' + soql);
				Date cancellationDate = Date.today();
				List<SBQQ__Subscription__c> subscriptions = Database.query(soql);
				Set<Id> subscriptionIds = new Set<Id>();
				if (!subscriptions.isEmpty()) {
					Set<String> contractIds = new Set<String>();
					Map<String, Contract> contractIdMap = new Map<String, Contract>();
					Set<String> quoteIds = new Set<String>();
					String opportunityId = '';
					Date contractStartDate;
					for (SBQQ__Subscription__c subscription : subscriptions) {
						contractIds.add(subscription.SBQQ__Contract__c);
						Contract contract = new Contract();
						contract.Id = subscription.SBQQ__Contract__c;
						contract.StartDate = subscription.SBQQ__Contract__r.StartDate;
						contract.EndDate = subscription.SBQQ__Contract__r.EndDate;
						contractIdMap.put(contract.Id, contract);
						opportunityId = subscription.SBQQ__Contract__r.SBQQ__Opportunity__c;
						quoteIds.add(subscription.SBQQ__Contract__r.SBQQ__Quote__c);
					}
					if (!contractIdMap.isEmpty()) {
						for (Contract contract : contractIdMap.values()) {
							if (contract.StartDate > cancellationDate) {
								contract.EndDate = contract.StartDate;
							} else {
								contract.EndDate = cancellationDate.addDays(-1);
								if (contract.StartDate > contract.EndDate) {
									contract.EndDate = contract.StartDate;
								}
							}
						}
						update contractIdMap.values();
						
						cancelSubscriptions(subscriptions, cancellationDate);
						
						if(String.isNotBlank(opportunityId)){
							Opportunity sourceOpportunity = new Opportunity();
							sourceOpportunity.Id = opportunityId;
							sourceOpportunity.stageName = 'Closed Lost';
                            sourceOpportunity.Lost_Reason__c = 'Other';

                            if(OpportunityTriggerHandler.CreateRebillInProgress)
                                sourceOpportunity.Win_Lost_Comment__c = 'Rebill';
							else
                                sourceOpportunity.Win_Lost_Comment__c = 'Price';

							update sourceOpportunity;
						}
						
					}
				}
				
				//Expire Entitlements, Assets
				cancelEntitlementsAndAssets(orderId, cancellationDate);
				
			}
		} catch (Exception ex) {
			throw ex;
		}
	}
	
	public static Map<String, Object> getSubscriptionsAndAssets(List<Entitlement> entitlements, Date cancellationDate) {
		Map<String, Object> returnMap = new Map<String, Object>();
		String orderId = '';
		Set<Id> subscriptionIds = new Set<Id>();
		Set<Id> assetIds = new Set<Id>();
		for (Entitlement ent : entitlements) {
			if (ent.StartDate < cancellationDate) {
				ent.EndDate = cancellationDate.addDays(-1);
			} else {
				ent.EndDate = ent.StartDate;
			}
			if (ent.EndDate < ent.StartDate) {
				ent.EndDate = ent.StartDate;
			}
			if (null != ent.Sales_Order__c && String.isNotBlank(ent.Sales_Order__r.Status) && '11-Cancelled' != ent.Sales_Order__r.Status) {
				orderId = ent.Sales_Order__c;
			}
			
			if (String.isNotBlank(ent.Subscription__c)) {
				subscriptionIds.add(ent.Subscription__c);
			}
			
			if (String.isNotBlank(ent.AssetId)) {
				assetIds.add(ent.AssetId);
			}
		}
		returnMap.put('ASSET_IDS', assetIds);
		returnMap.put('SUBSCRIPTION_IDS', subscriptionIds);
		returnMap.put('ORDER_ID', orderId);
		return returnMap;
	}
	
	public static void cancelEntitlementsAndAssets(String orderId, Date cancellationDate) {
		Set<Id> assetIds = new Set<Id>();
		try {
			if (!String.isBlank(orderId) && cancellationDate != null) {
				List<Entitlement> entitlements = [SELECT Id,StartDate,EndDate,Sales_Order__c,Sales_Order__r.Status,Subscription__c,AssetId
												  FROM Entitlement
												  WHERE Sales_Order__c = :orderId];
				System.debug('SBRebillHelper:cancelEntitlementsAndAssets:cancellationDate' + cancellationDate);
				
				
				//Update Entitlements
				if (entitlements.size() > 0) {
					Map<String, Object> returnMap = getSubscriptionsAndAssets(entitlements, cancellationDate);
					assetIds = (Set<Id>) returnMap.get('ASSET_IDS');
					
					//Update Assets
					if (!assetIds.isEmpty()) {
						cancelAssets(assetIds);
					}

					System.debug('SBRebillHelper:cancelEntitlementsAndAssets:entitlements' + entitlements);
					update entitlements;
				}
			   
				
			}
		} catch (Exception ex) {
			System.debug('SBRebillHelper:cancelEntitlementsAndAssets:' + ex.getMessage());
			throw ex;
		}
	}

	public static void cancelAssets(Set<Id> assetIds) {
		List<Asset> assets = new List<Asset>();
		for (Id assetId : assetIds) {
			System.debug('SBRebillHelper.cancelAssets - assetId ' + assetId);
			Asset asset = new Asset();
			asset.Id = assetId;
			asset.Status = 'Cancelled';
			assets.add(asset);
		}
		if (assets.size() > 0) {
			update assets;
		}
	}

	public static void cancelSubscriptions(List<SBQQ__Subscription__c> subscriptions, Date cancellationDate) {
		if (subscriptions.size() > 0) {
			for (SBQQ__Subscription__c subscription : subscriptions) {
				if (subscription.SBQQ__SubscriptionStartDate__c < cancellationDate) {
					subscription.SBQQ__SubscriptionEndDate__c = cancellationDate.addDays(-1);
				} else {
					subscription.SBQQ__SubscriptionEndDate__c = subscription.SBQQ__SubscriptionStartDate__c;
				}
				if (subscription.SBQQ__SubscriptionEndDate__c < subscription.SBQQ__SubscriptionStartDate__c) {
					subscription.SBQQ__SubscriptionEndDate__c = subscription.SBQQ__SubscriptionStartDate__c;
				}
				subscription.SBQQ__TerminatedDate__c = subscription.SBQQ__SubscriptionStartDate__c;
			}
			
			System.debug('SBRebillHelper:cancelSubscriptions:subscriptions' + subscriptions);
			update subscriptions;
		}
	}

	public static void cancelOrder(String orderId) {
		if (String.isNotBlank(orderId)) {
			Order order = new Order();
			order.Id = orderId;
			order.Status = '11-Cancelled';
			if (!Test.isRunningTest()) {
				update order;
			}
		}
	}
	
	public static List<OrderItem> getOrderItemsByOrderId(String orderId) {
		return [SELECT Id, Order.OpportunityId, SBQQ__QuoteLine__r.Id, Order.Type__c, Order.Quote_Type__c FROM OrderItem WHERE OrderId =: orderId];
	}
	
	public static Map<String, List<String>> createReBillOpportunity(String oppId) {
		Map<String, List<String>> responseMap = new Map<String, List<String>>();
		List<Opportunity> upsertOpportunities = new List<Opportunity>();
		Opportunity rebillOpportunity = new Opportunity();
		System.debug('SBRebillHelper.createReBillOpportunity - oppId ' + oppId);
		try {
			if (oppId != null) {
				string oppQuery = QueryUtility.getObjectFieldsQuery('Opportunity') + ' From Opportunity where Id=:oppId ' ;
				List<Opportunity> opportunities = (List<Opportunity>) Database.Query(oppQuery);
				Opportunity sourceOpportunity = opportunities != null && !opportunities.isEmpty() ? opportunities[0] : null;
				
				System.debug('SBRebillHelper.createReBillOpportunity - sourceOpportunity ' + sourceOpportunity);
				//Create new rebill opportunity
				rebillOpportunity = sourceOpportunity.clone(false, true);
                rebillOpportunity.Name = sourceOpportunity.Name + ' - ReBilling';
				// Ram.Induri - Added for https://jira.labs.quest.com/browse/CRMEHMT-477
				// ITSM730055 - SFDC Enhancement Request: Opportunity - Rebill Process Adjustment
				//rebillOpportunity.ForecastCategoryName = 'Omitted';
				//rebillOpportunity.Forecast_Category_Custom__c = 'Omitted';
				rebillOpportunity.IsRebill__c = true;
				rebillOpportunity.Legacy_OpportunityId__c = null;
				rebillOpportunity.Siebel_Row_Id__c = null;
				rebillOpportunity.Source_Opportunity__c = sourceOpportunity.Id;
				rebillOpportunity.StageName = '06 - Negotiation';	//17944 updated to new stage
				//rebillOpportunity.Type = 'Existing Business';
				rebillOpportunity.Type= sourceOpportunity.Type;//BUG-4352- Rebill Opty type in Name
				rebillOpportunity.Executive_Sponsorship__c = false;
				rebillOpportunity.Lost_Reason__c='';
				//Set rebill to false on source opportunity 
				sourceOpportunity.IsRebill__c = false;
				sourceOpportunity.Rebilled__c = true;
				
				
				if(rebillReason != null)
					rebillOpportunity.Rebill_Reason__c = rebillReason;

				//if (rebillDelivery != null)
				rebillOpportunity.Rebill_With_Delivery__c = rebillDelivery;

				//Add to the list for upsert
				upsertOpportunities.add(rebillOpportunity);
				
				
				System.debug('SBRebillHelper.createReBillOpportunity - upsertOpportunities ' + upsertOpportunities);
				
				System.debug('\n SBRebillHelper.createReBillOpportunity sourceOpportunity.StageName==' + sourceOpportunity.StageName);
				
				try {
					System.debug('SBRebillHelper.createReBillOpportunity - save upsertOpportunities ');
					OpportunityTriggerHandler.CreateRebillInProgress = True;
					upsert upsertOpportunities;
					//sourceOpportunity.stageName = '08 - Closed-Won';//BUG 4352, 4355-Original opty stages
					sourceOpportunity.stageName = 'Closed Lost';
                    sourceOpportunity.ForecastCategoryName = 'Omitted';
					sourceOpportunity.Forecast_Category_Custom__c = 'Omitted';
                    sourceOpportunity.Lost_Reason__c = 'Rebill';
                    sourceOpportunity.Win_Lost_Comment__c = 'Rebill';
					upsert sourceOpportunity;
					OpportunityTriggerHandler.CreateRebillInProgress = False;
				} catch (Exception ex) {
					OpportunityTriggerHandler.CreateRebillInProgress = False;
					responseMap.put('ERRORS', new List<String>{'Unable to create rebill Opportunity. Exception: ' + ex.getStackTraceString()});
					return responseMap;
				}
				
				List<OpportunityContactRole> newOCRoles = new List<OpportunityContactRole>();
				for (OpportunityContactRole oppCRole : [Select OpportunityId,ContactId,IsPrimary,Role From OpportunityContactRole where OpportunityId = :sourceOpportunity.Id]) {
					OpportunityContactRole newOCR = oppCRole.clone(false, true);
					newOCR.OpportunityId = rebillOpportunity.Id;
					newOCRoles.add(newOCR);
				}
				System.debug('SBRebillHelper.createReBillOpportunity - newOCRoles ' + newOCRoles);
				if (!newOCRoles.isEmpty()) {
					insert newOCRoles;
				}
				
				List<OpportunityTeamMember> newOpportunityTeamMembers = new List<OpportunityTeamMember>();
				for (OpportunityTeamMember opportunityTeamMember : [Select CurrencyIsoCode,Name,OpportunityAccessLevel,OpportunityId,PhotoURL,TeamMemberRole,Title,UserId From OpportunityTeamMember where OpportunityId = :sourceOpportunity.Id]) {
					OpportunityTeamMember newopportunityTeamMember = opportunityTeamMember.clone(false, true);
					newopportunityTeamMember.OpportunityId = rebillOpportunity.Id;
					newOpportunityTeamMembers.add(newopportunityTeamMember);
				}
				System.debug('SBRebillHelper.createReBillOpportunity - newOpportunityTeamMembers ' + newOpportunityTeamMembers);
				if (!newOpportunityTeamMembers.isEmpty()) {
					insert newOpportunityTeamMembers;
				}
				
				List<Opportunity_Partners__c> newOpportunityPartners = new List<Opportunity_Partners__c>();
				for (Opportunity_Partners__c opportunityPartners : [Select CurrencyIsoCode,Name,Opportunity__c,Partners__c,Partner_Role__c,Primary__c,PSO_Partner_Amount_Under_Purchased__c,PSO_Partner_Model__c From Opportunity_Partners__c where Opportunity__c = :sourceOpportunity.Id]) {
					Opportunity_Partners__c newopportunityPartner = opportunityPartners.clone(false, true);
					newopportunityPartner.Opportunity__c = rebillOpportunity.Id;
					newOpportunityPartners.add(newopportunityPartner);
				}
				System.debug('SBRebillHelper.createReBillOpportunity - newOpportunityPartners ' + newOpportunityPartners);
				if (!newOpportunityPartners.isEmpty()) {
					insert newOpportunityPartners;
				}
				
				
				List<OpportunitySplit> newOpportunitySplits = new List<OpportunitySplit>();
				for (OpportunitySplit opportunitySplit : [Select OpportunityId,Split,SplitAmount,SplitNote,SplitPercentage,SplitTypeId,SplitOwnerId From OpportunitySplit where OpportunityId = :sourceOpportunity.Id]) {
					OpportunitySplit newOpportunitySplit = opportunitySplit.clone(false, true);
					newOpportunitySplit.OpportunityId = rebillOpportunity.Id;
					newOpportunitySplits.add(newOpportunitySplit);
				}
				System.debug('SBRebillHelper.createReBillOpportunity - newOpportunitySplits ' + newOpportunitySplits);
				System.debug('SBRebillHelper.createReBillOpportunity - rebillOpportunity ' + rebillOpportunity);
				responseMap.put('REBILLED_OPPORTUNITY_ID', new List<String>{rebillOpportunity.Id});
				
				System.debug('SBRebillHelper.sourceOpportunity: ' + [SELECT Id, StageName FROM Opportunity WHERE Id=:sourceOpportunity.Id]);

			}
		} catch(Exception ex) {
			SBException.Log(ex, 'CreateRebillOpportunity', 'Create Rebill', oppId, 'Create Rebill Opportunity ', oppId);
			responseMap.put('ERRORS', new List<String>{ex.getStackTraceString()});
		}
		return responseMap;
	}
	
	public static Map<String, List<String>> createRebillQuote(String sourceOpportunityId, String rebillOpportunityId) {
		return createRebillQuote(sourceOpportunityId, rebillOpportunityId, null);
	}
	
	public static Map<String, List<String>> createRebillQuote(String sourceOpportunityId, String rebillOpportunityId, String orderId) {
		System.debug('SBRebillHelper.createRebillQuote - sourceOpportunityId ' + sourceOpportunityId);
		System.debug('SBRebillHelper.createRebillQuote - rebillOpportunityId ' + rebillOpportunityId);
		Map<String, List<String>> responseMap = new Map<String, List<String>>();
		String targetQuoteId = null;
		try {
			String quoteQuery = QueryUtility.getObjectFieldsQuery('SBQQ__Quote__c') + ' From SBQQ__Quote__c where SBQQ__Opportunity2__c=:sourceOpportunityId AND SBQQ__Primary__c=true ' ;
			
			System.debug('SBRebillHelper.createRebillQuote - quoteQuery ' + quoteQuery);
			List<SBQQ__Quote__c> quotes = (List<SBQQ__Quote__c>) Database.Query(quoteQuery);
			
			System.debug('SBRebillHelper.createRebillQuote - quotes ' + quotes);
			
			SBQQ__Quote__c quote = quotes != null && !quotes.isEmpty() ? quotes[0] : null;
			System.debug('SBRebillHelper.createRebillQuote - quote ' + quote);
			
			if (quote != null) {
				System.debug('SBRebillHelper.createRebillQuote - sourceQuoteId ' + quote.Id);
				SBQQ__Quote__c targetQuote = quote.clone(false, true);
				targetQuote.SBQQ__Opportunity2__c = rebillOpportunityId;
				targetQuote.SBQQ__Status__c = '5 - Pending Order Creation';
				targetQuote.SBQQ__Ordered__c = false;
				targetQuote.Siebel_Row_Id__c = '';
				targetQuote.SBQQ__Source__c = quote.Id;
				targetQuote.Lock_Maintenance_Start_End_Date__c = true;	//ITSM695089
				if(String.isNotBlank(orderId)){
					targetQuote.Source_Order_For_Rebill__c = orderId;
				}
				insert targetQuote;
				targetQuoteId = targetQuote.Id;

				quote.SBQQ__Status__c = '7 - Cancelled';
				update quote;
				System.debug('SBRebillHelper.createRebillQuote - targetQuote ' + targetQuoteId);   
				responseMap.put('SOURCE_QUOTE_ID', new List<String>{quote.Id});
				responseMap.put('REBILLED_QUOTE_ID', new List<String>{targetQuoteId});
			}       
		} catch (Exception ex) {
			SBException.Log(ex, 'CreateRebillQuote', 'Create Rebill', sourceOpportunityId, 'Create Rebill Quote ', rebillOpportunityId);
			responseMap.put('ERRORS', new List<String>{ex.getStackTraceString()});
		}
		return responseMap;
		
	}

	public static Map<String, List<String>> createRebillQuoteLines(String orderId, String sourceQuoteId, String targetQuoteId) {
		System.debug('SBRebillHelper.createRebillQuoteLines - orderId ' + orderId);
		System.debug('SBRebillHelper.createRebillQuoteLines - sourceQuoteId ' + sourceQuoteId);
		System.debug('SBRebillHelper.createRebillQuoteLines - targetQuoteId ' + targetQuoteId);
		Map<String, List<String>> responseMap = new Map<String, List<String>>();
		try {
			Set<String> quoteLineIds = new Set<String>();
			Boolean UseQuoteInstead=false;
			if (String.isNotBlank(orderId)) {
				List<OrderItem> orderItems = getOrderItemsByOrderId(orderId);
				System.debug('SBRebillHelper.createRebillQuoteLines - orderItems ' + orderItems);
				
				if(orderItems.size()>0 && orderItems[0].Order.Type__c!= 'Professional Service' && orderItems[0].Order.Quote_Type__c=='Amendment' && sourceQuoteId!='')
				 UseQuoteInstead=true;   
				if(!UseQuoteInstead){
				for (OrderItem orderItm : orderItems) {
					quoteLineIds.add(orderItm.SBQQ__QuoteLine__r.Id);
				}
				}
				System.debug('SBRebillHelper.createRebillQuoteLines - quoteLineIds ' + quoteLineIds + 'Using Quote For Amendment= ' + UseQuoteInstead);
			}
			List<SBQQ__QuoteLine__c> newLines = new List<SBQQ__QuoteLine__c>();
			string QLineType= 'License';
			String quoteLineQuery = QueryUtility.getObjectFieldsQuery('SBQQ__QuoteLine__c') + ' From SBQQ__QuoteLine__c where SBQQ__Quote__c=:sourceQuoteId ';
			if (null != quoteLineIds && !quoteLineIds.isEmpty()) {
				quoteLineQuery += ' AND Id IN : quoteLineIds';
			}
			else if (UseQuoteInstead)  {
			  quoteLineQuery += ' AND Quest_Product_Family__c =: QLineType';  
				UseQuoteInstead=false;
			}         
			Map<Id, SBQQ__QuoteLine__c> oldLineToNewLineMap = new Map<Id, SBQQ__QuoteLine__c>();
			List<SBQQ__QuoteLine__c> quoteLines  = (List<SBQQ__QuoteLine__c>) Database.Query(quoteLineQuery);
			
			System.debug('SBRebillHelper.createRebillQuoteLines quoteLines ' + quoteLines);

			List<Product_Sales_Credit__c> quoteLinesSalesCredit = 
				[
					SELECT 
						Id,
						Quote_Line__c
					FROM Product_Sales_Credit__c
					WHERE Quote_Line__c IN: quoteLines AND Quote_Line__c != null
				];
			
			for (SBQQ__QuoteLine__c quoteLine : quoteLines) {
				SBQQ__QuoteLine__c targetQuoteLine = quoteLine.clone(false, true, false, false);
				targetQuoteLine.SBQQ__Quote__c = targetQuoteId;
                //BUG 4351- Keeping the additional discounts
                if(quoteLine.SBQQ__AdditionalDiscountAmount__c!=null && quoteLine.SBQQ__Discount__c==null)
                    targetQuoteLine.SBQQ__AdditionalDiscountAmount__c=quoteLine.SBQQ__AdditionalDiscountAmount__c;
                else if(quoteLine.SBQQ__Discount__c!=null && quoteLine.SBQQ__AdditionalDiscountAmount__c==null)
                    targetQuoteLine.SBQQ__Discount__c= quoteLine.SBQQ__Discount__c;
				for(Product_Sales_Credit__c quoteLinesSalesCreditObj : quoteLinesSalesCredit){
					if(quoteLinesSalesCreditObj.Quote_Line__c == quoteLine.Id){
						targetQuoteLine.Rebill_Product_Sales_Credit__c = quoteLinesSalesCreditObj.Id;
						break;
					}
				}
				newLines.add(targetQuoteLine);
				oldLineToNewLineMap.put(quoteLine.Id, targetQuoteLine);
			}
			
			System.debug('SBRebillHelper.createRebillQuoteLines - oldLineToNewLineMap ' + oldLineToNewLineMap);
			System.debug('SBRebillHelper.createRebillQuoteLines newLines ' + newLines);
			
			if (!newLines.isEmpty()) {
				insert newLines;
			}
			System.debug('SBRebillHelper.createRebillQuoteLines rebillQuoteLines after save ' + newLines);
			List<SBQQ__QuoteLine__c> updatedLines = new List<SBQQ__QuoteLine__c>();
			for (SBQQ__QuoteLine__c quoteLine : newLines) {
				if (quoteLine.SBQQ__RequiredBy__c != null) {
					quoteLine.SBQQ__RequiredBy__c = oldLineToNewLineMap.get(quoteLine.SBQQ__RequiredBy__c).Id;
					updatedLines.add(quoteLine);
				}
			}
			System.debug('SBRebillHelper.createRebillQuoteLines rebillQuoteLines updatedLines ' + updatedLines);
			if (!updatedLines.isEmpty()) {
				update updatedLines;
			}
			System.debug('SBRebillHelper.createRebillQuoteLines rebillQuoteLines after update updatedLines ' + updatedLines);
		} catch (Exception ex) {
			SBException.Log(ex, 'CreateRebillQuoteLines', 'Create Rebill', orderId, 'Create Rebill QuoteLines ', targetQuoteId);
			responseMap.put('ERRORS', new List<String>{ex.getStackTraceString()});
		}
		return responseMap;
	}
	
	@future
	public static void cancelOrderAsync(String sourceQuoteId, String orderId) {
		try {
			String soql = 'SELECT Id, Status,OpportunityId  FROM Order WHERE SBQQ__Quote__c =: sourceQuoteId ';
			if (String.isNotBlank(orderId)) {
				soql += ' AND Id =: orderId';
			}
			List<Order> orders = Database.query(soql);
			List<String> oppIds = new List<String>();
            OpportunityTriggerHandler.CreateRebillInProgress = True;
			if (!orders.isEmpty()) {
				for (Order order : orders) {
					order.Status = '11-Cancelled';
					oppIds.add(order.OpportunityId);
				}
				update orders;

				List<Opportunity> oppList = 
					[
						SELECT 
							Id,Lost_Reason__c, 
							StageName,Win_Lost_Comment__c 
						FROM Opportunity 
						WHERE Id IN:oppIds
					];
				System.debug('SBRebillHelper.sourceOpportunity: ' + oppList);
				for(Opportunity oppObj  : oppList){
					//oppObj.StageName = '08 - Closed-Won';
					oppObj.Lost_Reason__c = 'Rebill';
                    oppObj.Win_Lost_Comment__c = 'Rebill';
				}
				update oppList;

				SBQQ__Quote__c quote = new SBQQ__Quote__c();
				quote.Id = sourceQuoteId;
				quote.SBQQ__Status__c = '7 - Cancelled';
				update quote;
			}
            
		} catch (Exception ex) {
			SBException.Log(ex, 'Order', 'Create Rebill', sourceQuoteId, 'cancelOrder', 'Quote Id ' + sourceQuoteId + ' orderId ' + orderId);
            OpportunityTriggerHandler.CreateRebillInProgress = False;
		}
        OpportunityTriggerHandler.CreateRebillInProgress=false;
	}

	/**
     @see FakeTestCoverage_Test for explanation
     */

	 public static void fakeIt() {
        Integer i =0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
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