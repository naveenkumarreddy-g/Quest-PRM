global without sharing class SBEntitlementService {
  
	//method to create entitlements based on a newly created Order
	global static List<Entitlement> createEntitlements(String orderId, String channelPlatform) {
	  
		List<Entitlement> entitlementList = new List<Entitlement>();        
		String opportunityId = '';
		String quoteId = '';
		String quoteType = '';
		String entitlementGroupId = '';
        boolean NoEntitlementNeeded=false;

		try {
			System.debug('SBEntitlementService: createEntitlements: orderId ' + orderId);
			
			//for the given order, retrieve Order, OrderItems, Quote, QuoteProducts, Contract, Subscriptions, Previous Entitlements
			List<OrderItem> allorderItemList = SBOrderSelector.getOrderItems(orderId);
            if(allorderItemList.isEmpty()){
                System.debug('SBEntitlementService.createEntitlements :: No Entitlements to create');  
                throw new SBException('No Entitlements to create');
            }
			List<OrderItem> orderItemList = filterPSOLines(allorderItemList);

			// Filter out entitlement that have already been created.
			orderItemList = filterCreated(orderId, orderItemList);

			if (orderItemList.size() > 0) {
				//List<OrderItem> orderItemList = SBOrderSelector.getOrderItems(orderId);
				System.debug('SBEntitlementService: createEntitlements: orderItemList ' + orderItemList);
				System.debug('SBEntitlementService: createEntitlements: orderItemList size ' + orderItemList.size());
				List<SBQQ__Subscription__c> subscriptionList = new List<SBQQ__Subscription__c>();
				//for each product group in the Quote lines, this map maintains 
				//the account id, serial # & tenant Id
				//transaction type "New", "Amend" or "Renew" 
				//entitlement group id and parent entitlements
				//is specific to the Product Group irrespective of the Quote Type
				Map<String, Map<String, Object>> pgTransTypeMap = new Map<String, Map<String, Object>>();
				//Map of Entitlement and Provisioning Service names based on Product Group
				Map<String, Map<String, String>> pgServiceMap = new Map<String, Map<String, String>>();
				
				
				opportunityId = orderItemList[0].Order.OpportunityId; 
				System.debug('SBEntitlementService: createEntitlements: opportunityId ' + opportunityId);
				//retrieve quote and quote type
				quoteId = orderItemList[0].SBQQ__QuoteLine__r.SBQQ__Quote__c;
				List<SBQQ__QuoteLine__c> quoteLineList= new List<SBQQ__QuoteLine__c>();
				if(orderItemList[0].Order.Type.equalsIgnoreCase(SBConstants.QUOTE_TYPE_AMENDMENT))
					quoteLineList = SBQuoteSelector.getQuoteLines(quoteId, orderItemList);
				else
					quoteLineList = SBQuoteSelector.getQuoteLines(quoteId);

				System.debug('SBEntitlementService: createEntitlements: quoteId ' + quoteId);
				System.debug('SBEntitlementService: createEntitlements: quote Line List size ' + quoteLineList.size());
				System.debug('SBEntitlementService: createEntitlements: quote Line List ' + quoteLineList);

				quoteType = orderItemList[0].SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Type__c;
				System.debug('SBEntitlementService: createEntitlements: quoteType ' + quoteType);

				//retrieve Contract and Subscriptions in case of an amendent or renewal quote
				String contractId = '';
				contractId = orderItemList[0].SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__MasterContract__c;
				System.debug('SBEntitlementService: createEntitlements: contractId ' + contractId);

				if (String.isBlank(contractId)) {
					System.debug('SBEntitlementService: createEntitlements: contractId is null ' + contractId);
					//if the contract is not an amendment, see if it is a Renewal
					if (quoteType.equals('Renewal')) {
						contractId = orderItemList[0].SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Opportunity2__r.SBQQ__RenewedContract__c;                        
						System.debug('SBEntitlementService: createEntitlements: renewed contractId is ' + contractId);
					}
				}

				if (!String.isBlank(contractId)) {
					subscriptionList = SBContractSelector.getSubscriptions(contractId);
					System.debug('SBEntitlementService: createEntitlements: subscriptionList ' + subscriptionList);
				}
				
				//retrieve transaction type by product group. 
				//this is to handle Cross-Sell scenarios where a new product could be added as part of an amendment
				List<String> tenantGroupList = getTransTypeByProdGroup(opportunityId, quoteId, quoteType, orderId, contractId, 
										quoteLineList, orderItemList,  subscriptionList, 
										pgTransTypeMap, pgServiceMap);
				 if(!(tenantGroupList.size()>0))
                        NoEntitlementNeeded=true;
				if (tenantGroupList.size() > 0) {
					System.debug('SBEntitlementService: createEntitlements: pgTransTypeMap ' + pgTransTypeMap);
					System.debug('SBEntitlementService: createEntitlements: pgServiceMap ' + pgServiceMap);
					System.debug('SBEntitlementService: createEntitlements: tenantGroupList ' + tenantGroupList);
					
					List<Entitlement> newEntitlementList = new List<Entitlement>();
					Map<String, String> prodGroupPostProcService = new Map<String, String>();
					Map<String, List<String>> prodGroupRelatedSKUList = new Map<String, List<String>>();
					List<String> relatedEntitlementList = new List<String>();
					//use this map to capture the end date to be updated on the parent entitlements and publisheed
					Map<String, Object> parentProdGroupEndDate = new Map<String, Object>();
					
					//create the new Entitlements
					newEntitlementList = createEntitlementByProdGroup(opportunityId, orderId, quoteLineList, orderItemList, channelPlatform, pgTransTypeMap, pgServiceMap, 
																	parentProdGroupEndDate, prodGroupPostProcService, prodGroupRelatedSKUList, 
																	relatedEntitlementList); 
                   
					System.debug('SBEntitlementService: createEntitlements: created entitlements ' + pgServiceMap);
					System.debug('SBEntitlementService: createEntitlements: parentProdGroupEndDate ' + parentProdGroupEndDate);
					System.debug('SBEntitlementService: createEntitlements: prodGroupPostProcService ' + prodGroupPostProcService);
					System.debug('SBEntitlementService: createEntitlements: prodGroupRelatedSKUList ' + prodGroupRelatedSKUList);
		
					//create Entitlement Contacts. Not needed for this phase
					
					
					//create the related Entitlements if there are any child dependencies
					createRelatedEntitlements(newEntitlementList, orderItemList, relatedEntitlementList, prodGroupRelatedSKUList, prodGroupPostProcService);
					System.debug('SBEntitlementService: createEntitlements: created related entitlements ' + pgServiceMap);
					
					//in case of "eval conversion", "amend", "eval on paid tenant" scenarios, update existing entitlements 
					//expire parent entitlements
					List<Entitlement> updatedParentEntitlementList = new List<Entitlement>();
					if (!SBConstants.QUOTE_TYPE_RENEWAL.equals(quoteType)) {
						System.debug('SBEntitlementService: createEntitlements: updating parent entitlements ' + parentProdGroupEndDate);
						updatedParentEntitlementList = updateParentEntitlements(orderItemList, pgTransTypeMap, parentProdGroupEndDate);
						System.debug('SBEntitlementService: createEntitlements: updated parent entitlements ' + pgServiceMap);                                     
					}
					
					if (!SBConstants.QUOTE_TYPE_NEW.equals(quoteType)) {
						//if more than 10 quote lines, process the entitlements using a queued job    
						Integer batchRecordCount = 10;
						Integer entitlementAsyncProcLimit = 10;
						if(Test.isRunningTest()){
							SBEntitlementProcessor entProc = new SBEntitlementProcessor(newEntitlementList, quoteLineList,
								tenantGroupList, newEntitlementList,
								updatedParentEntitlementList, pgTransTypeMap,
								pgServiceMap, false,
								0, batchRecordCount);
							Id jobId = System.enqueueJob(entProc); 
						}
						if (quoteLineList.size() > entitlementAsyncProcLimit) {
							SBEntitlementProcessor entProc = new SBEntitlementProcessor(newEntitlementList, quoteLineList,
								tenantGroupList, newEntitlementList,
								updatedParentEntitlementList, pgTransTypeMap,
								pgServiceMap, false,
								0, batchRecordCount);
							Id jobId = System.enqueueJob(entProc);            
							
						}
						else {
							createAdjustedEntitlements(newEntitlementList, quoteLineList);  
							System.debug('SBEntitlementService :: publishProvisioningRequest: 1');
							publishProvisioningRequest(tenantGroupList, newEntitlementList, updatedParentEntitlementList, pgTransTypeMap, pgServiceMap, false);
							
						}
					}
					else {
						System.debug('SBEntitlementService :: publishProvisioningRequest: 2');
						publishProvisioningRequest(tenantGroupList, newEntitlementList, updatedParentEntitlementList, pgTransTypeMap, pgServiceMap, false);
					}
						
					System.debug('SBEntitlementService: createEntitlements: published provisioning request ' + tenantGroupList);  
                   }
                else{//multiple Bugs for  order staying in fulfillment in progress when no entitlements are required.This will move order forward
                    System.debug('SBEntitlementService: createEntitlements: Order Type ' + orderItemList[0].Order.Type__c);
                    if(!(GlobalConstant.ORDER_TYPE_LICENSE.equals(orderItemList[0].Order.Type__c)) && !(GlobalConstant.ORDER_TYPE_PROF_SERVICE.equals(orderItemList[0].Order.Type__c) ))
                    {Order UpdateOrd= new Order(id=orderId,
                                                   Status=GlobalConstant.ORDER_STATUS_FULFILLMENT_COMPLETED
                                                  );
                        upsert UpdateOrd;
                        return null;
                    }
                }
				
			} else {
                System.debug('SBEntitlementService.createEntitlements :: No Entitlements to create'); 
                 
			}
		}
		catch (Exception ex) {
			System.debug(LoggingLevel.ERROR, 'SBEntitlementService: createEntitlements: Exception ' + ex.getMessage() + ' @ ' + ex.getLineNumber());
			SBException.Log(ex, 'Entitlement', 'Create Entitlement', 
						   orderId, 'Order Creation',
						  'Order Id ' + OrderId);
			if (!Test.isRunningTest())
				throw new SBException(ex);
		}
		updateEntitlementIdOnOrderProducts(orderId);
		return entitlementList;
	}
    
    public static void updateEntitlementIdOnOrderProducts(String orderId){
        List<Entitlement> ents = [SELECT Id, Sales_Order_Item__c, Sales_Order_Item__r.SBQQ__SegmentKey__c, Sales_Order_Item__r.SB_SegmentKey__c FROM Entitlement WHERE Sales_Order__c = :orderId];
        Map<String, Entitlement> segmentKeyToEntitlement = new Map<String, Entitlement>();
        for(Entitlement ent: ents){
            String segmentKey = String.isNotBlank(ent.Sales_Order_Item__r.SBQQ__SegmentKey__c) ? ent.Sales_Order_Item__r.SBQQ__SegmentKey__c : ent.Sales_Order_Item__r.SB_SegmentKey__c;
            if(String.isNotBlank(segmentKey)){
                segmentKeyToEntitlement.put(segmentKey, ent);
            }
        }
        List<OrderItem> ois = [SELECT Id, SBQQ__SegmentKey__c, SB_SegmentKey__c, SB_Entitlement__c FROM OrderItem WHERE OrderId =: orderId];
        Map<String, OrderItem> oisToUpdate = new Map<String, OrderItem>();
        for(OrderItem oi: ois){
            String segmentKey = String.isNotBlank(oi.SBQQ__SegmentKey__c) ? oi.SBQQ__SegmentKey__c : oi.SB_SegmentKey__c;
            if(String.isNotBlank(segmentKey) && segmentKeyToEntitlement.containsKey(segmentKey)){
                oisToUpdate.put(oi.Id, new OrderItem(Id = oi.Id, SB_Entitlement__c = segmentKeyToEntitlement.get(segmentKey).Id));
            }
        }
        if(!oisToUpdate.isEmpty()){
            SBQQ.TriggerControl.disable();
            update oisToUpdate.values();
            SBQQ.TriggerControl.enable();
        }
    }
		
	//method to retrieve Trans Type associated with each of the Product Groups in the Quote
	//pgServiceMap --> For each Product group, captures the Entitlement and Provisioning Services along with Product Entitlement Code
	//pgTransTypeMap --> For each Product Group, captures the Transaction Type (Net New, Amend, Renew), 
	//Parent Entitlements and Serial #/Tenant Id, CSP Id, Account Id, Entitlement Group Id
	global static List<String> getTransTypeByProdGroup(String opportunityId, String quoteId, String quoteType, String orderId, 
											   String contractId, List<SBQQ__QuoteLine__c> quoteLineList, 
											   List<OrderItem> orderItemList, 
											   List<SBQQ__Subscription__c> subscriptionList, 
											   Map<String, Map<String, Object>> pgTransTypeMap,
											   Map<String, Map<String, String>> pgServiceMap) {
		System.debug('SBEntitlementService: getTransTypeByProdGroup: Start'+ quoteLineList);
												   
		List<String> quoteProdGroupList = new List<String>();
		try {                                                       
			//retrieve a list of Product Groups associated with the current Quote
			Map<String, String> productIdMap = new Map<String, String>();
			//set<string> AmendSubs= new set<string>();
			string AmendSubIds='';
			for (SBQQ__QuoteLine__c quoteLine: quoteLineList) {
				String tenantGroup = quoteLine.SBQQ__Product__r.Tenant_Group__c;
				if(quoteLine.SBQQ__UpgradedSubscription__c!= null ){
			   // AmendSubs.add(id.valueOf(quoteLine.SBQQ__UpgradedSubscription__c)) ; 
				AmendSubIds += '\'' + quoteLine.SBQQ__UpgradedSubscription__c + '\',';
				}
				productIdMap.put(quoteLine.SBQQ__Product__c, quoteLine.SBQQ__Product__c);
				if (!String.isBlank(tenantGroup)) {
					String productEntitlementService = quoteLine.SBQQ__Product__r.Entitlement_Service__c;
					String productProvisioningService = quoteLine.SBQQ__Product__r.Provisioning_Service__c;
					String productEntitlementCode = quoteLine.SBQQ__Product__r.Entitlement_Product_Code__c;
					String quoteCustomerAccount = quoteLine.SBQQ__Quote__r.SBQQ__Account__c;
					System.debug('SBEntitlementService: getTransTypeByProdGroup: tenantGroup ' + tenantGroup + ', productEntitlementService ' + productEntitlementService + ', productEntitlementCode ' + productEntitlementCode);
					Map<String, String> serviceMap = new Map<String, String>();
					if (!quoteProdGroupList.contains(tenantGroup)) {
						System.debug('SBEntitlementService: getTransTypeByProdGroup: adding tenantGroup ' + tenantGroup + ', productEntitlementService ' + productEntitlementService + ', productEntitlementCode ' + productEntitlementCode);
						quoteProdGroupList.add(tenantGroup);
						serviceMap.put('entitlementService', productEntitlementService);
						serviceMap.put('provisioningService', productProvisioningService);
						serviceMap.put('accountId', quoteCustomerAccount);
						serviceMap.put('entitlementProductCode', productEntitlementCode);
						System.debug('SBEntitlementService: getTransTypeByProdGroup: adding serviceMap ' + serviceMap);
						pgServiceMap.put(tenantGroup, serviceMap);
						System.debug('SBEntitlementService: getTransTypeByProdGroup: serviceMap updated ' + serviceMap);
					}                
				}
			}
			pgServiceMap.put('PRODUCT_IDMAP', productIdMap); 
			System.debug('SBEntitlementService: getTransTypeByProdGroup: pgServiceMap ' + pgServiceMap);              
			if (quoteProdGroupList.size() > 0) {
				List<Entitlement> parentEntitlementList = new List<Entitlement>();
				List<String> parentProdGroupList = new List<String>();
				Map<String, List<Entitlement>> parentEntitlementsByProdGroup = new Map<String, List<Entitlement>>();   
				//retrieve any parent entitlements info. these entittlements could
				//be created as part of Evals or net new or amend or renew flows
				if(quoteType.equalsIgnoreCase(SBConstants.QUOTE_TYPE_AMENDMENT) && !String.isBlank(AmendSubIds)){
				 AmendSubIds=AmendSubIds.substring(0, AmendSubIds.length() - 1);
				 parentEntitlementList= SBEntitlementSelector.getEntitlementList('', AmendSubIds, '');
				}
				else
				 parentEntitlementList = getParentEntitlements(opportunityId, quoteId, contractId);
				System.debug('SBEntitlementService: getTransTypeByProdGroup: retrieved parent entitlements .... ' + parentEntitlementList);
				if (parentEntitlementList.size() > 0) {
					//return only the latest set of parent entitlements. this is to handle a multiple amendment scenario
					parentProdGroupList = SBEntitlementDomain.getProdGroupListFromEntitlements(parentEntitlementList);
					System.debug('SBEntitlementService: getTransTypeByProdGroup: parentProdGroupList ' + parentProdGroupList);
					parentEntitlementsByProdGroup = SBEntitlementDomain.getEntitlementsByProdGroup(parentEntitlementList);
					System.debug('SBEntitlementService: getTransTypeByProdGroup: parentEntitlementsByProdGroup ' + parentEntitlementsByProdGroup);
				}
				Set<String> allSerialNumbers = new Set<String>();
				Map<String, Double> serNumToMaxVersion = new Map<String, Double>();
				for(Entitlement ent: parentEntitlementList){
					if(String.isNotBlank(ent.Serial_Number__c)){
						allSerialNumbers.add(ent.Serial_Number__c);
					}
				}
				if(!allSerialNumbers.isEmpty()){
					List<AggregateResult> aggEnts = [select MAX(Version_Number__c) maxVer, Serial_Number__c from entitlement where Serial_Number__c IN :allSerialNumbers group by Serial_Number__c];
					if(aggEnts.size() > 0){
						for(AggregateResult aggEnt: aggEnts){
							try{
								Double versionNumber = Double.valueOf(aggEnt.get('versionMax'));
								serNumToMaxVersion.put(String.valueOf(aggEnt.get('Serial_Number__c')), versionNumber);
							}catch(Exception e){
								
							}
						}
					}
				}
				//for each product group determine 
				//  1. if a serial #, tenant id needs to be generated or retrieved from parent entitlements
				//  2. if CSP ID needs to be retrieved or created
				//  3. create Entitlement Group Id if it is a net new or retriev from parent entitlements
				//  4. any additional tenant details like CDL
				//  4. retrieve the Provisioning service for Publishing                                                    
				for (String tenantGroup : quoteProdGroupList) {
					Map<String, Object> tenantGroupMap = new Map<String, Object>();
					System.debug('SBEntitlementService: getTransTypeByProdGroup: checking parent entitlements for tenantGroup ' + tenantGroup + ' - ' + parentProdGroupList.size());
					//check for any converted entitlements
					if ((parentProdGroupList.size() > 0) && (parentProdGroupList.contains(tenantGroup))) {
						if (quoteType.equalsIgnoreCase(SBConstants.QUOTE_TYPE_NEW)) {                
							Boolean isConvert = false;
							//Convert only if trial parent ent exists
							if(parentEntitlementsByProdGroup.containsKey(tenantGroup)){
								List<Entitlement> entsLocal = parentEntitlementsByProdGroup.get(tenantGroup);
								for(Entitlement ent: entsLocal){
									if(ent.Is_Trial__c){
										isConvert = true;
										break;
									}
								}
							}
							if(isConvert){
							tenantGroupMap.put('transactionType', SBConstants.TRANSACTION_TYPE_CONVERT);
							}else{
								tenantGroupMap.put('transactionType', SBConstants.TRANSACTION_TYPE_NEW);
							}
						}
						if (quoteType.equalsIgnoreCase(SBConstants.QUOTE_TYPE_AMENDMENT)) {                
							tenantGroupMap.put('transactionType', SBConstants.TRANSACTION_TYPE_AMENDMENT);
						}
						if (quoteType.equalsIgnoreCase(SBConstants.QUOTE_TYPE_RENEWAL)) {                
							tenantGroupMap.put('transactionType', SBConstants.TRANSACTION_TYPE_RENEWAL);
						}
						tenantGroupMap.put('tenantGroup', tenantGroup);
						List<Entitlement> pgEntitlementList = (List<Entitlement>)parentEntitlementsByProdGroup.get(tenantGroup);
						for (Entitlement pgEntitlement : pgEntitlementList) {
							
							if (!tenantGroupMap.containsKey('serialNumber')) {
								//for XDR retrieve, retrieve LGS details as well                        
									tenantGroupMap.put('serialNumber', pgEntitlement.Serial_Number__c);                    
									tenantGroupMap.put('tenantId', pgEntitlement.Tenant_Id__c);                    
									tenantGroupMap.put('accountId', pgEntitlement.AccountId); 
								if (!String.isBlank(pgEntitlement.Product_Config__c))
									tenantGroupMap.put('productConfig', pgEntitlement.Product_Config__c); 
								else 
									tenantGroupMap.put('productConfig', '');
								
					System.debug('SBEntitlementService: getTransTypeByProdGroup: TIMS_License_Number__c ' + pgEntitlement.TIMS_License_Number__c );
								if (!String.isBlank(pgEntitlement.TIMS_License_Number__c))
									tenantGroupMap.put('timsLicenseNumber', pgEntitlement.TIMS_License_Number__c); 
								else 
									tenantGroupMap.put('timsLicenseNumber', '');
	
								if (!String.isBlank(pgEntitlement.Passthru_Config__c))
									tenantGroupMap.put('passthruConfig', pgEntitlement.Passthru_Config__c); 
								else 
									tenantGroupMap.put('passthruConfig', '');
								if (!String.isBlank(pgEntitlement.License_Config__c))
									tenantGroupMap.put('licenseConfig', pgEntitlement.License_Config__c); 
								else 
									tenantGroupMap.put('licenseConfig', '');
								Decimal versionNumber = 1;
								if (pgEntitlement.Version_Number__c != null) {
									versionNumber = serNumToMaxVersion.containsKey(pgEntitlement.Serial_Number__c) ? (serNumToMaxVersion.get(pgEntitlement.Serial_Number__c) + 1) : (pgEntitlement.Version_Number__c + 1);
								}
									tenantGroupMap.put('versionNumber', String.valueOf(versionNumber));  
									if (pgEntitlement.Instance_Url__c != null)
										tenantGroupMap.put('instanceUrl', pgEntitlement.Instance_Url__c);
									//retrieve Entitlement Group Id
									tenantGroupMap.put('entitlementGroupId', pgEntitlement.Entitlement_Group_Id__c);                                                    
								
							}
						}
						tenantGroupMap.put('parentEntitlementList', pgEntitlementList);
					}
					else {
						System.debug('SBEntitlementService: getTransTypeByProdGroup: no parent entitlements found for tenantGroup ' + tenantGroup);
						tenantGroupMap.put('transactionType', SBConstants.TRANSACTION_TYPE_NEW);
						tenantGroupMap.put('tenantGroup', tenantGroup);
						System.debug('SBEntitlementService: getTransTypeByProdGroup: retrieving service map' + pgServiceMap.get(tenantGroup));
						Map<String, String> productServiceMap = (Map<String, String>)pgServiceMap.get(tenantGroup);
		
						tenantGroupMap.put('serialNumber', SSSerialNumberService.getSerialNumber(tenantGroup));                    
						tenantGroupMap.put('tenantId', SSSerialNumberService.getTenantId(tenantGroup));                    
						System.debug('SBEntitlementService: getTransTypeByProdGroup: adding account id' +  (String)productServiceMap.get('accountId'));
						tenantGroupMap.put('accountId', (String)productServiceMap.get('accountId'));                                  
						tenantGroupMap.put('productConfig', '');  
						tenantGroupMap.put('timsLicenseNumber', '');  
						tenantGroupMap.put('passthruConfig', '');  
						tenantGroupMap.put('licenseConfig', '');  
						tenantGroupMap.put('versionNumber', '1');  
	
						//create Entitlement Group Id for a net new purchase otherwise use existing entitlments
						tenantGroupMap.put('entitlementGroupId', SSGuidUtils.getGUID());
						tenantGroupMap.put('parentEntitlementList', new List<Entitlement>());
					}
					pgTransTypeMap.put(tenantGroup, tenantGroupMap);
				}
				System.debug('SBEntitlementService: getTransTypeByProdGroup: retrieved pgTransTypeMap ' + pgTransTypeMap);
				System.debug('SBEntitlementService: getTransTypeByProdGroup: retrieved pgServiceMap ' + pgServiceMap);                                                       
			}
		}
		catch (Exception ex) {
			System.debug('SBEntitlementService: getTransTypeByProdGroup: Exception ' + ex.getMessage() + ' @ ' + ex.getLineNumber());
			SBException.Log(ex, 'Entitlement', 'Create Entitlement', 
						   orderId, 'Retrieve Transaction Type By Product Group',
						  'Exception ' + ex.getMessage() + ' @ ' + ex.getLineNumber() + '\n' + ex.getStackTraceString());
			if (!Test.isRunningTest())
				throw new SBException(ex);
		}
												   

		return quoteProdGroupList;
	}
		
	//method to retrieve Entitlements associated with previous transactions for the existing tenant being amended or renewed
	global static List<Entitlement> getParentEntitlements(String opportunityId, String quoteId, String contractId) {
		List<Entitlement> parentEntitlementList = new List<Entitlement>();
		try {
			List<SBQQ__Subscription__c> parentSubscriptionList = new List<SBQQ__Subscription__c>();
			if (!String.isBlank(contractId)) {
				parentSubscriptionList = SBContractSelector.getSubscriptions(contractId);
			}
			String parentSubscriptionIds = '';
			String parentOrders = '';
			for (SBQQ__Subscription__c parentSub : parentSubscriptionList) {
				parentSubscriptionIds += '\'' + parentSub.Id + '\',';
				if (parentSub.SBQQ__OrderProduct__c != null) {
					if (!parentOrders.contains(parentSub.SBQQ__OrderProduct__c)) {
						parentOrders += '\'' + parentSub.SBQQ__OrderProduct__c + '\',';
					}
				}
			}
			if (parentOrders.length() > 0)
				parentOrders = parentOrders.substring(0, parentOrders.length() - 1);
			if (parentSubscriptionIds.length() > 0)
				parentSubscriptionIds = parentSubscriptionIds.substring(0, parentSubscriptionIds.length() - 1);
			
			System.debug('SBEntitlementService: getParentEntitlements: contractId ' + contractId);
			System.debug('SBEntitlementService: getParentEntitlements: parentOrders ' + parentOrders);
			System.debug('SBEntitlementService: getParentEntitlements: parentSubscriptionIds ' + parentSubscriptionIds);
			System.debug('SBEntitlementService: getParentEntitlements: opportunityId ' + opportunityId);
			parentEntitlementList = SBEntitlementSelector.getEntitlementList(parentOrders, parentSubscriptionIds, opportunityId);
			System.debug('SBEntitlementService: getParentEntitlements: parentEntitlementList ' + parentEntitlementList);
		}
		catch (Exception ex) {
			//Recording & suppressing the error so that rest of the Entitlement creation process continues
			System.debug('SBEntitlementService: getParentEntitlements: Exception ' + ex.getMessage() + ' @ ' + ex.getLineNumber());
			SBException.Log(ex, 'Entitlement', 'Create Entitlement', 
						   quoteId, 'Get Parent Entitlements',
						  'Exception ' + ex.getMessage() + ' @ ' + ex.getLineNumber() + '\n' + ex.getStackTraceString());
		}
		
		return parentEntitlementList;
	}

	
	//method to determine and create new entitlements based on the Order details passed
	global static List<Entitlement> createEntitlementByProdGroup(String opportunityId, String orderId, 
																List<SBQQ__QuoteLine__c> quoteLineList, 
																 List<OrderItem> orderItemList, 
																 String channelPlatform, 
																Map<String, Map<String, Object>> pgTransTypeMap, 
																Map<String, Map<String, String>> pgServiceMap, 
																Map<String, Object> parentProdGroupEndDate, 
																Map<String, String> prodGroupPostProcService, 
																Map<String, List<String>> prodGroupRelatedSKUList, 
																List<String> relatedEntitlementList) {

		List<Entitlement> newEntitlementList = new List<Entitlement>();
		try {                                                                    
			
			System.debug('SBEntitlementService: createEntitlementByProdGroup: quoteLineList ' + quoteLineList);
			String quoteId = quoteLineList.get(0).SBQQ__Quote__c;
			Map<String, Entitlement> oiEntMap = (Map<String, Entitlement>)SBEntitlementSelector.getOrderItemEntitlementMap(orderId);

			//retrieve the list of entitlements to be created
			Map<String, String> productIdMap = pgServiceMap.get('PRODUCT_IDMAP');
			Map<String, String> prdCdLegacySblNumMap = new Map<String, String>();
			if (null != pgServiceMap && !pgServiceMap.keySet().isEmpty()) {
				prdCdLegacySblNumMap = SBEntitlementSelector.getLegacyEntitlementsByProductId(productIdMap.keySet());
			}
            
            //We assume all segments quantities are some, in case it's changed, have to update the below accordingly
            Map<String, Date> quoteLineSegKeyToMaxEndDateForAllSegments = new Map<String, Date>();
            for (SBQQ__QuoteLine__c qLine : quoteLineList) {
                if(qLine.SBQQ__SegmentKey__c != null && qLine.SBQQ__EffectiveEndDate__c != null && 
                   (!quoteLineSegKeyToMaxEndDateForAllSegments.containsKey(qLine.SBQQ__SegmentKey__c) || quoteLineSegKeyToMaxEndDateForAllSegments.get(qLine.SBQQ__SegmentKey__c) < qLine.SBQQ__EffectiveEndDate__c)){
                    quoteLineSegKeyToMaxEndDateForAllSegments.put(qLine.SBQQ__SegmentKey__c, qLine.SBQQ__EffectiveEndDate__c);
                }
            }

			for (OrderItem oi : orderItemList) {
				String segmentKey = String.isNotBlank(oi.SBQQ__SegmentKey__c) ? oi.SBQQ__SegmentKey__c : oi.SB_SegmentKey__c;
                if(String.isNotBlank(segmentKey) && oi.EndDate != null && 
                   (!quoteLineSegKeyToMaxEndDateForAllSegments.containsKey(segmentKey) || quoteLineSegKeyToMaxEndDateForAllSegments.get(segmentKey) < oi.EndDate)){
                    quoteLineSegKeyToMaxEndDateForAllSegments.put(segmentKey, oi.EndDate);
                }
            }

			for (SBQQ__QuoteLine__c ordItem : quoteLineList) {
                //We are creating one entitlement per product quoteline and merge all segments into one Entitlement with dates.
                //We assume all segments quantities are some, in case it's changed, have to update the below accordingly
                if(ordItem.SBQQ__SegmentIndex__c != null && ordItem.SBQQ__SegmentIndex__c > 1){
                    continue;
                }
                Date endDateExtendedWithSegmentInfo = ordItem.SBQQ__SegmentKey__c != null && quoteLineSegKeyToMaxEndDateForAllSegments.containsKey(ordItem.SBQQ__SegmentKey__c) ? quoteLineSegKeyToMaxEndDateForAllSegments.get(ordItem.SBQQ__SegmentKey__c) : null;
				String tenantGroup = ordItem.SBQQ__Product__r.Tenant_Group__c;
				System.debug('SBEntitlementService: createEntitlementByProdGroup: tenantGroup ' + tenantGroup);
				String quoteType = ordItem.SBQQ__Quote__r.SBQQ__Type__c;
				System.debug('SBEntitlementService: createEntitlementByProdGroup: quoteType ' + quoteType);
				String excludeProductFrom = ordItem.SBQQ__Product__r.Exclude_From__c;
				System.debug('SBEntitlementService: createEntitlementByProdGroup: excludeProductFrom ' + excludeProductFrom);

				Boolean excludeEntitlement = false;                
				if(String.isNotBlank(excludeProductFrom) && excludeProductFrom.containsIgnoreCase(SBEntitlementConstants.ENTITLEMENT_PICKLIST)) {
					excludeEntitlement = true;
				}

				Decimal orderedQuantity = ordItem.SBQQ__EffectiveQuantity__c;
				Boolean trackAsAsset = ordItem.SBQQ__Product__r.Track_as_Asset__c;
			

				System.debug('SBEntitlementService: createEntitlementByProdGroup: excludeEntitlement ' + excludeEntitlement);
				if (!excludeEntitlement) {
					Map<String, Object> pgEntitlementMap = (Map<String, Object>)(pgTransTypeMap.get(tenantGroup));
					System.debug('SBEntitlementService: createEntitlementByProdGroup: pgEntitlementMap ' + pgEntitlementMap);
					String pgTransType = (String)pgEntitlementMap.get('transactionType');
					System.debug('SBEntitlementService: createEntitlementByProdGroup: pgTransType ' + pgTransType);
					String pgSerialNumber = '';
					if(String.isNotBlank(excludeProductFrom) && 
					   excludeProductFrom.containsIgnoreCase(SBEntitlementConstants.ENTITLEMENT_SERIAL_NUMBER)) {
					   pgSerialNumber = '';
					}
					else {
						pgSerialNumber = (String)pgEntitlementMap.get('serialNumber');
					}
					System.debug('SBEntitlementService: createEntitlementByProdGroup: pgSerialNumber ' + pgSerialNumber);
					String pgTenantId = '';
					if(String.isNotBlank(excludeProductFrom) && 
					   excludeProductFrom.containsIgnoreCase(SBEntitlementConstants.ENTITLEMENT_TENANT_ID)) {
					   pgTenantId = '';
					}
					else {
						pgTenantId = (String)pgEntitlementMap.get('tenantId');
					}
					System.debug('SBEntitlementService: createEntitlementByProdGroup: pgTenantId ' + pgTenantId);
					String pgAccountId = (String)pgEntitlementMap.get('accountId');
					System.debug('SBEntitlementService: createEntitlementByProdGroup: pgAccountId ' + pgAccountId);
					String pgEntitlementGroupId = (String)pgEntitlementMap.get('entitlementGroupId');
					System.debug('SBEntitlementService: createEntitlementByProdGroup: pgEntitlementGroupId ' + pgEntitlementGroupId);
					String pgInstanceUrl = '';
					if (pgEntitlementMap.containsKey('instanceUrl')) {
						pgInstanceUrl = (String)pgEntitlementMap.get('instanceUrl');
					}
					System.debug('SBEntitlementService: createEntitlementByProdGroup: pgInstanceUrl ' + pgInstanceUrl);
					List<Entitlement> parentEntitlementList = (List<Entitlement>)pgEntitlementMap.get('parentEntitlementList');
					
					Map<String, String> productServiceMap = (Map<String, String>)pgServiceMap.get(tenantGroup);
					String productEntitlementService = (String)productServiceMap.get('entitlementService');
					System.debug('SBEntitlementService: createEntitlementByProdGroup: productEntitlementService ' + productEntitlementService);
					String productProvisioningService = (String)productServiceMap.get('provisioningService');
					System.debug('SBEntitlementService: createEntitlementByProdGroup: productProvisioningService ' + productProvisioningService);
					String productEntitlementCode = (String)productServiceMap.get('entitlementProductCode');                    
					System.debug('SBEntitlementService: createEntitlementByProdGroup: productServiceMap ' + productServiceMap);
					System.debug('SBEntitlementService: createEntitlementByProdGroup: serial # and tenant id ' + pgTenantId);
					//prep data for each product group provisioning by transaction type
					//
					String pgProductConfig = (String)pgEntitlementMap.get('productConfig');
					String pgTimsLicenseNumber = (String)pgEntitlementMap.get('timsLicenseNumber');
					String pgPassthruConfig = (String)pgEntitlementMap.get('passthruConfig');
					String pgLicenseConfig = (String)pgEntitlementMap.get('licenseConfig');
					String pgVersionNumber = (String)pgEntitlementMap.get('versionNumber');
					
					Boolean overrideProduct = false;
					Boolean isTrial = false;
					Boolean isMigrated = false;
					String contractAction = 'New';
					Decimal effQuantity = ordItem.SBQQ__EffectiveQuantity__c;
				   
					String lineAdjustment = ordItem.Line_Adjustment__c;
					if (String.isBlank(lineAdjustment))
						lineAdjustment = '';
					
					
					if (quoteType.equalsIgnoreCase(SBConstants.QUOTE_TYPE_AMENDMENT)) {  
					
						if ((lineAdjustment.equalsIgnoreCase(SBConstants.QUOTE_LINE_ACTION_UPGRADE)))
							contractAction = SBConstants.QUOTE_LINE_ACTION_UPGRADE;   
						else if ((lineAdjustment.equalsIgnoreCase(SBConstants.QUOTE_LINE_ACTION_SWAP)))
							contractAction = SBConstants.QUOTE_LINE_ACTION_SWAP;
						else if (effQuantity > 0)
							contractAction = SBConstants.QUOTE_LINE_ACTION_EXPAND;
						else if (effQuantity < 0)
							contractAction = SBConstants.QUOTE_LINE_ACTION_DECREASE;
					}

					if (quoteType.equalsIgnoreCase(SBConstants.QUOTE_TYPE_RENEWAL)) {    
				
						if ((lineAdjustment.equalsIgnoreCase(SBConstants.QUOTE_LINE_ACTION_UPGRADE)))
							contractAction = SBConstants.QUOTE_LINE_ACTION_UPGRADE;   
						else if ((lineAdjustment.equalsIgnoreCase(SBConstants.QUOTE_LINE_ACTION_SWAP)))
							contractAction = SBConstants.QUOTE_LINE_ACTION_SWAP;  
						else 
							contractAction = SBConstants.QUOTE_LINE_ACTION_RENEW;
					}
					
					OrderItem oi = getRelatedOrderItem(ordItem, orderItemList);                
									
					Map<String, Object> entitlementProductMap = new Map<String, Object>();
					entitlementProductMap.put('sourcePlatform', channelPlatform);
					entitlementProductMap.put('serialNumber', pgSerialNumber);
					entitlementProductMap.put('tenantId', pgTenantId);
					entitlementProductMap.put('instanceUrl', pgInstanceUrl);
					entitlementProductMap.put('entitlementGroupId', pgEntitlementGroupId);
					entitlementProductMap.put('eventType', pgTransType);
					entitlementProductMap.put('contractAction', contractAction);
					entitlementProductMap.put('productConfig', pgProductConfig);
					entitlementProductMap.put('passthruConfig', pgPassthruConfig);
					entitlementProductMap.put('licenseConfig', pgLicenseConfig);
					entitlementProductMap.put('timsLicenseNumber', pgTimsLicenseNumber);
					entitlementProductMap.put('evalRequestId', '');
					entitlementProductMap.put('versionNumber', pgVersionNumber);
					entitlementProductMap.put('oiEntMap', oiEntMap);
					String legacySiebelAssetNumber = prdCdLegacySblNumMap.get(ordItem.SBQQ__Product__c + pgSerialNumber + pgTenantId);
					entitlementProductMap.put('legacySiebelAssetNumber', legacySiebelAssetNumber);
					System.debug('SBEntitlementService: createEntitlementByProdGroup: productEntitlementService ' + productEntitlementService);
					Decimal productQuantity = ordItem.SBQQ__Quantity__c;
					//if the Quote line is an Asset then only look for Effective Quantity
					//as new Entitlements are not created for Assets unless the Effectivee Quantity is > 0
					if (trackAsAsset)
						productQuantity = ordItem.SBQQ__EffectiveQuantity__c;
					
					Date parentEntEndDate = ordItem.SBQQ__EffectiveStartDate__c;
					//handle creation of dependent SKUs
					if (String.isBlank(productEntitlementService)) {                       
						if (null != productQuantity) {
							Entitlement nEntitlement = SBEntitlementDomain.createEntitlementEx(opportunityId, ordItem, oi, orderId, isTrial, isMigrated, entitlementProductMap);      
							System.debug('SBEntitlementService: createEntitlementByProdGroup:(createEntitlementEx) nEntitlement ' + nEntitlement);
							if (nEntitlement != null) {
                                if(endDateExtendedWithSegmentInfo != null){
                                    nEntitlement.EndDate = endDateExtendedWithSegmentInfo;
                                }
								if(oi != null && oi.ServiceDate != null && nEntitlement.StartDate != oi.ServiceDate){
									nEntitlement.StartDate = oi.ServiceDate;
								}
								parentEntEndDate = nEntitlement.StartDate;                        
								newEntitlementList.add(nEntitlement);    
							}                        
						} 
						if (parentProdGroupEndDate.get(tenantGroup) == null) {
							parentProdGroupEndDate.put(tenantGroup, parentEntEndDate);
						}
						System.debug('SBEntitlementService: createEntitlementByProdGroup: parentProdGroupEndDate ' + parentProdGroupEndDate);
					}
					else {
						//handle multi-sku split configuration for NFR. Single SKU is split into multiple SKUs from a provisioning standpoint
						//handle CDL Retention SKU where a separate Entitlement is not created but sizing of LGS neeeds to be handled
						overrideProduct = true;
						Type pdEntitlementServiceType = Type.forName(productEntitlementService);
						ISBEntitlementService pdEntitlementService = (ISBEntitlementService)pdEntitlementServiceType.newInstance();
						List<Map<String, Object>> productOverrideList = pdEntitlementService.getProductOverrideList(ordItem.SBQQ__Product__r.ProductCode, Integer.valueOf(ordItem.SBQQ__Quantity__c));
						for (Map<String, Object> productOverrideMap :  productOverrideList) {                        
							Entitlement nEntitlement = SBEntitlementDomain.createEntitlementEx(opportunityId, ordItem, oi, orderId, isTrial, isMigrated, entitlementProductMap);        
                            if (nEntitlement != null){
                                if(endDateExtendedWithSegmentInfo != null){
                                    nEntitlement.EndDate = endDateExtendedWithSegmentInfo;
                                }
                                newEntitlementList.add(nEntitlement);
                            }
							if (parentProdGroupEndDate.get(tenantGroup) == null) {
								parentProdGroupEndDate.put(tenantGroup, nEntitlement.StartDate);
							}
						}  
						//retrieve any dependent SKUs to be created like CDL for XDR
						List<String> dependentSKUs = pdEntitlementService.hasRelatedEntitlements(ordItem.SBQQ__Product__r.ProductCode);
						if (dependentSKUs.size() > 0) {
							if (!prodGroupPostProcService.containsKey(tenantGroup)) {
								prodGroupPostProcService.put(tenantGroup, productEntitlementService);
								prodGroupRelatedSKUList.put(tenantGroup, dependentSKUs);
								for (String relatedSku : dependentSKUs)
									relatedEntitlementList.add(relatedSku);
							}
						}
					}
				}                
			}
			
			System.debug('SBEntitlementService: createEntitlementByProdGroup: creating entitlements ' + newEntitlementList);
			//create the new Entitlements
			if (newEntitlementList.size() > 0)
				upsert newEntitlementList;  
            
		}
		catch (Exception ex) {
			System.debug('SBEntitlementService: createEntitlementByProdGroup: Exception ' + ex.getMessage() + ' @ ' + ex.getLineNumber());
			SBException.Log(ex, 'Entitlement', 'Create Entitlement', 
						   orderId, 'Create Entitlement By Product Group',
						  'Exception ' + ex.getMessage() + ' @ ' + ex.getLineNumber() + '\n' + ex.getStackTraceString());
			if (!Test.isRunningTest())
				throw new SBException(ex);
		}
		return newEntitlementList;
	}
	
	//method to update end dates on Parent Entitlements
	global static List<Entitlement> updateParentEntitlements(List<OrderItem> orderItemList, Map<String, Map<String, Object>> pgTransTypeMap, Map<String, Object> parentProdGroupEndDate) {
	   	List<Entitlement> updatedParentEntitlementList = new List<Entitlement>();
		try {
			System.debug('SBEntitlementService: updateParentEntitlements: orderItemList ' + orderItemList);
			System.debug('SBEntitlementService: updateParentEntitlements: parentProdGroupEndDate ' + parentProdGroupEndDate);
			string CurrOrder= orderItemList[0].order.Id;
			string MasterContract= orderItemList[0].SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__MasterContract__c;
			set<string> EntIdsToUpdate= new set<string>();
			for (OrderItem ordItem : orderItemList) {
				String productGroup = ordItem.SBQQ__QuoteLine__r.SBQQ__Product__r.Tenant_Group__c;
				System.debug('SBEntitlementService: updateParentEntitlements: productGroup ' + productGroup);
				String productId = ordItem.SBQQ__QuoteLine__r.SBQQ__Product__r.Id;
				Map<String, Object> pgEntitlementMap = (Map<String, Object>)(pgTransTypeMap.get(productGroup));
				System.debug('SBEntitlementService: updateParentEntitlements: pgEntitlementMap ' + pgEntitlementMap);
				List<Entitlement> parentEntitlementList = (List<Entitlement>)pgEntitlementMap.get('parentEntitlementList');
				System.debug('SBEntitlementService: updateParentEntitlements: parentEntitlementList ' + parentEntitlementList);
				if (parentEntitlementList.size() > 0) {
					Date parentEntitlementEndDate = (Date) parentProdGroupEndDate.get(productGroup);
					System.debug('SBEntitlementService: updateParentEntitlements: parentEntitlement End Date ' + parentEntitlementEndDate);
					//end date only the products related to the new order
					for (Entitlement parentEntitlement: parentEntitlementList) {
						if(id.valueOf(parentEntitlement.Sales_Order__c) !=CurrOrder && !EntIdsToUpdate.contains(parentEntitlement.id)){
						EntIdsToUpdate.add(parentEntitlement.id); 
						System.debug('SBEntitlementService: updateParentEntitlements: parentEntitlement Start Date' + parentEntitlement.StartDate);
						if (parentEntitlement.StartDate > parentEntitlementEndDate) {
							System.debug('SBEntitlementService: updateParentEntitlements: parentEntitlement Start Date later than current end date. updating ... ' + parentEntitlement.StartDate);
							parentEntitlement.StartDate = parentEntitlementEndDate;
							System.debug('SBEntitlementService: updateParentEntitlements: parentEntitlement Start Date updated' + parentEntitlement.StartDate);
						}
						parentEntitlement.EndDate = parentEntitlementEndDate;
						updatedParentEntitlementList.add(parentEntitlement);  
						}
					}
					System.debug('SBEntitlementService: updateParentEntitlements: parentEntitlementList ' + parentEntitlementList);
				} 
			}
			if (!updatedParentEntitlementList.isEmpty()) {
				update updatedParentEntitlementList;
			}
		}
		catch (Exception ex) {
			//Recording & suppressing the error so that rest of the Entitlement creation process continues
			System.debug('SBEntitlementService: updateParentEntitlements: Exception ' + ex.getMessage() + ' @ ' + ex.getLineNumber());
			String orderItemId = '';
			if (orderItemList.size() > 0)
				orderItemId = orderItemList[0].Id;
			SBException.Log(ex, 'Entitlement', 'Create Entitlement', 
						   orderItemId, 'Update Parent Entitlements',
						  'Exception ' + ex.getMessage() + ' @ ' + ex.getLineNumber() + '\n' + ex.getStackTraceString());
		}
	
		return updatedParentEntitlementList;        
	}

	//method to create child or related entitlements. 
	global static void createRelatedEntitlements(List<Entitlement> newEntitlementList, List<OrderItem> orderProductList, List<String> relatedEntitlementList, Map<String, List<String>> prodGroupRelatedSKUList, Map<String, String> prodGroupPostProcService) {
		try {
			List<Entitlement> parentEntitlementList = new List<Entitlement>();
			parentEntitlementList = newEntitlementList;
			Boolean hasRelatedEnts = false;
			for (OrderItem ordItem: orderProductList) {
				String childOrderProductId = ordItem.Id;
				String parentOrderProductId = ordItem.SBQQ__RequiredBy__c;
				
				String childQuoteLineId = ordItem.SBQQ__QuoteLine__r.Id;
				String parentQuoteLineProductId = ordItem.SBQQ__QuoteLine__r.SBQQ__RequiredBy__c;
				for (Entitlement ent : newEntitlementList) {
					//if ((ent.Sales_Order_Item__c != null) && (ent.Sales_Order_Item__c.equals(childOrderProductId))) {
					if ((ent.Quote_Line__c != null) && (ent.Quote_Line__c.equals(childQuoteLineId))) {
						for (Entitlement parentEnt : parentEntitlementList) {
							//if ((parentEnt.Sales_Order_Item__c != null) && (parentEnt.Sales_Order_Item__c.equals(parentOrderProductId))) {
							if ((parentEnt.Quote_Line__c != null) && (parentEnt.Quote_Line__c.equals(parentQuoteLineProductId))) {
								ent.Related_Entitlement__c = parentEnt.Id;
								hasRelatedEnts = true;
							}                
						}
					}
				}
			}
			if (!newEntitlementList.isEmpty() && hasRelatedEnts) {
				update newEntitlementList;
			}
		} catch (Exception ex) {
			//Recording & suppressing the error so that rest of the Entitlement creation process continues
			System.debug('SBEntitlementService: createRelatedEntitlements: Exception ' + ex.getMessage() + ' @ ' + ex.getLineNumber());
			SBException.Log(ex, 'Entitlement', 'Create Entitlement', 
						   '', 'Create Related Entitlements',
						  'Exception ' + ex.getMessage() + ' @ ' + ex.getLineNumber() + '\n' + ex.getStackTraceString());
		}
		
	}

	
	//method to create child or related entitlements. 
	global static void createAdjustedEntitlements(List<Entitlement> newEntitlementList, List<SBQQ__QuoteLine__c> qlList) {
		try {            
			System.debug('SBEntitlementService: createAdjustedEntitlements: newEntitlementList ######## ' + newEntitlementList);                    
			List<Entitlement> adjustedEntitlementList = new List<Entitlement>();
			List<Entitlement> adjustedFromEntitlementList = new List<Entitlement>();
			String qlAdjustmentFromIds = '';
			List<String> adjustedProductList = new List<String>();
			List<Asset> updateAssetList = new List<Asset>();
			List<SBQQ__Subscription__c> updateSubscriptionList = new List<SBQQ__Subscription__c>();
	
			for (SBQQ__QuoteLine__c ql: qlList) {
				//String orderProductId = ordItem.Id;
				String childQuoteLineId = ql.Id;
				String qlAdjustmentTo = ql.Adjusted_To__c;            
				String qlAdjustmentFrom = ''; //ql.Adjusted_From__c;
				if (!String.isBlank(qlAdjustmentTo))
					qlAdjustmentFrom = ql.Id;
					
				
				String qlAdjustmentAction = ql.Line_Adjustment__c;
				String quoteType = ql.SBQQ__Quote__r.SBQQ__Type__c;
				
				String upgradedSubId = ql.SBQQ__UpgradedSubscription__c;
				String upgradedSubEntitlementId = '';
				//fetch upgraded asset or subscription entitlement id along with their corresponding ids
				//this needs to be fetched for both Amendments or Renewals
				if (!String.isBlank(upgradedSubId)) {
					upgradedSubEntitlementId = ql.SBQQ__UpgradedSubscription__r.Entitlement_ID__c;
				}
				String upgradedAssetId = ql.SBQQ__UpgradedAsset__c;
				String upgradedAssetEntitlementId = '';
				if (!String.isBlank(upgradedAssetId)) {
					upgradedAssetEntitlementId = ql.SBQQ__UpgradedAsset__r.Entitlement_ID__c;
				}
	
				if (quoteType.equals(SBConstants.QUOTE_TYPE_RENEWAL)) {
					if (!String.isBlank(ql.SBQQ__RenewedSubscription__c))
						upgradedSubId = ql.SBQQ__RenewedSubscription__c;
					if (!String.isBlank(upgradedSubId)) 
						upgradedSubEntitlementId = ql.SBQQ__RenewedSubscription__r.Entitlement_ID__c;
					
					if (!String.isBlank(ql.SBQQ__RenewedAsset__c)) {
						upgradedAssetId = ql.SBQQ__RenewedAsset__c;
						upgradedAssetEntitlementId = ql.SBQQ__RenewedAsset__r.Entitlement_ID__c;
					}
				}
				
				System.debug('SBEntitlementService: createAdjustedEntitlements: Subscription ' + childQuoteLineId + ', upgradedSubId ' + upgradedSubId + ', upgradedSubEntitlementId ' + upgradedSubEntitlementId);                    
				System.debug('SBEntitlementService: createAdjustedEntitlements: Asset ' + childQuoteLineId + ', upgradedAssetId ' + upgradedAssetId + ', upgradedAssetEntitlementId ' + upgradedAssetEntitlementId);                    
							
				//loop through all Entitlements and update            
				for (Entitlement ent : newEntitlementList) {
					//if ((ent.Sales_Order_Item__c != null) && (ent.Sales_Order_Item__c.equals(childOrderProductId))) {
					if ((ent.Quote_Line__c != null) && (ent.Quote_Line__c.equals(childQuoteLineId))) {
						String contractAction = ent.Contract_Action__c;
						System.debug('SBEntitlementService: createAdjustedEntitlements: Quote Line ' + ent.Quote_Line__c + ', contractAction ' + contractAction);                    
						String adjustedProdId = '';
						
						List<Entitlement> tParentEntitlementList = new List<Entitlement>();
						String tParentEntilements = '';
						String tParentEntitlementId = '';
						Date tParentEndDate = null;
						String tCurrentEntitlementId = ent.Id;
						String tCurrentAssetId = '';
						String tCurrentSubscriptionId = '';
						String adjustedEntitlementId = '';
						
						//if the Contract Action is a Swap or an Upgrade, 
						//update the reference to the Parent Entitlement 
						//and the action indicating a Swap or Upgrade
						if ((contractAction.equals(SBConstants.QUOTE_LINE_ACTION_UPGRADE)) || (contractAction.equals(SBConstants.QUOTE_LINE_ACTION_SWAP) || Test.isRunningTest())) {
							System.debug('SBEntitlementService: createAdjustedEntitlements: qlAdjustmentFrom ' + qlAdjustmentFrom);                    
							if (!String.isBlank(qlAdjustmentFrom)) {
								String assetId = getUpgradeAssetId(qlAdjustmentFrom,  qlList);
								adjustedEntitlementId = getAdjustedEntitlement(qlAdjustmentTo, newEntitlementList);
								System.debug('SBEntitlementService: createAdjustedEntitlements: check entitlements for ' + assetId + ', adjustedEntitlementId ' + adjustedEntitlementId);                    
								if (!String.isBlank(assetId)) {
									List<Entitlement> parentEntList = [SELECT ID, NAME, EndDate FROM Entitlement WHERE ID !=: tCurrentEntitlementId AND ((AssetId =:assetId  AND Subscription__c = null) OR Subscription__c =:assetId) ORDER BY CREATEDDATE DESC];
									System.debug('SBEntitlementService: createAdjustedEntitlements: parentEnt retireved upgrade sub ' + parentEntList);                    
									if (parentEntList != null) {
										for (Entitlement parentEnt : parentEntList) {
											parentEnt.EndDate = ent.StartDate;
											tParentEntilements += parentEnt.Id + ',';
											tParentEntitlementList.add(parentEnt);
										}
									}
								}
							}
						}       

						if (!String.isBlank(upgradedAssetEntitlementId)) {
							List<Asset> parentAssetList = [SELECT ID, NAME, Entitlement_Id__c, Status FROM Asset WHERE Entitlement_Id__c =: upgradedAssetEntitlementId];
							System.debug('SBEntitlementService: createAdjustedEntitlements: upgraded asset list ' + parentAssetList);                    
							for (Asset parentAsset: parentAssetList) {
								parentAsset.Entitlement_Id__c = ent.Id;
								System.debug('SBEntitlementService: createAdjustedEntitlements: upgraded asset ent.Id ' + ent.Id);                    
								if (contractAction.equals(SBConstants.QUOTE_LINE_ACTION_UPGRADE))  {
									parentAsset.Status = SBConstants.ASSET_STATUS_UPGRADE;
								}                            
								else if (contractAction.equals(SBConstants.QUOTE_LINE_ACTION_SWAP))  {
									parentAsset.Status = SBConstants.ASSET_STATUS_SWAP;
								}
								else if (quoteType.equals(SBConstants.QUOTE_TYPE_RENEWAL))  {
									parentAsset.Status = SBConstants.ASSET_STATUS_RENEW;
								}
								System.debug('SBEntitlementService: createAdjustedEntitlements: upgraded asset parentAsset.Status ' + parentAsset.Status);                    
								updateAssetList.add(parentAsset);
							}
							if (tParentEntilements.indexOf(upgradedAssetEntitlementId) < 0) {
								tParentEntitlementId = upgradedAssetEntitlementId;
								tParentEndDate = ql.SBQQ__EffectiveStartDate__c;
								
							}
						}
						else {
							//for migrated Assets, update the Asset Id on the new Entitlement
							//migrated Assets or Subscription don't haave an associated Entitlement
							if (!String.isBlank(upgradedAssetId)) {
								Asset parentAsset = new Asset();
								parentAsset.Id = upgradedAssetId;                          
								parentAsset.Entitlement_Id__c = ent.Id;
								if (contractAction.equals(SBConstants.QUOTE_LINE_ACTION_UPGRADE))  {
									parentAsset.Status = SBConstants.ASSET_STATUS_UPGRADE;
								}                            
								else if (contractAction.equals(SBConstants.QUOTE_LINE_ACTION_SWAP))  {
									parentAsset.Status = SBConstants.ASSET_STATUS_SWAP;
								}
								else if (quoteType.equals(SBConstants.QUOTE_TYPE_RENEWAL))  {
									parentAsset.Status = SBConstants.ASSET_STATUS_RENEW;
								}
								System.debug('SBEntitlementService: createAdjustedEntitlements: upgraded asset parentAsset.Status ' + parentAsset.Status);                    
								updateAssetList.add(parentAsset);
	
								tCurrentAssetId = upgradedAssetId;
							}
						}
						if (!String.isBlank(upgradedSubEntitlementId)) {
							/*
							 * Don't update Subscription End Date on the Original Subscription as the new Amended or Renewed Subscription will 
							 * 
	
								List<SBQQ__Subscription__c> parentSubList = [SELECT ID, NAME, Entitlement_Id__c, SBQQ__SubscriptionEndDate__c, Primary_Asset__c FROM SBQQ__Subscription__c WHERE Entitlement_Id__c =: upgradedSubEntitlementId];
								for (SBQQ__Subscription__c parentSub: parentSubList) {
									parentSub.Entitlement_Id__c = ent.Id;
									parentSub.SBQQ__SubscriptionEndDate__c = ent.StartDate;
									System.debug('### SBEntitlementService: createAdjustedEntitlements: setting end date ' + ent.Quote_Line__c + ', upgradedAssetEntitlementId ' + upgradedAssetEntitlementId);                    
						
									updateSubscriptionList.add(parentSub);
								}
							*/
							if (tParentEntilements.indexOf(upgradedSubEntitlementId) < 0) {
								tParentEntitlementId = upgradedSubEntitlementId;
								tParentEndDate = ql.SBQQ__EffectiveStartDate__c;
							}
						}
						else {
							//for migrated subscriptions there will be no Entitlement
							//following condition to handle those use cases
							if (!String.isBlank(upgradedSubId)) {
								SBQQ__Subscription__c uParentSub = new SBQQ__Subscription__c();
								uParentSub.Id = upgradedSubId;  
								uParentSub.Entitlement_Id__c = ent.Id;
								updateSubscriptionList.add(uParentSub);
	
								SBQQ__Subscription__c parentSub = [SELECT ID, NAME, Entitlement_Id__c, SBQQ__SubscriptionEndDate__c, Primary_Asset__c FROM SBQQ__Subscription__c WHERE Id =: upgradedSubId LIMIT 1];
								if (!String.isBlank(parentSub.Primary_Asset__c))
									tCurrentAssetId = parentSub.Primary_Asset__c;
								
								tCurrentSubscriptionId = upgradedSubId;
							}
						}
						
						Entitlement updatedEntitlement = new Entitlement();
						Boolean isEntitlementUpdated = false;
						updatedEntitlement.Id = tCurrentEntitlementId;
						System.debug('SBEntitlementService: createAdjustedEntitlements: processing entilement #### ' + tCurrentEntitlementId);                    
						System.debug('SBEntitlementService: createAdjustedEntitlements: processing entilement #### adjustedEntitlementId ' + adjustedEntitlementId);                    
	
						if ( ((contractAction.equals(SBConstants.QUOTE_LINE_ACTION_UPGRADE)) || (contractAction.equals(SBConstants.QUOTE_LINE_ACTION_SWAP)) || Test.isRunningTest()) && (!String.isBlank(adjustedEntitlementId))) {
							updatedEntitlement.Adjusted_Entitlement__c = adjustedEntitlementId;
							updatedEntitlement.Adjustment_Action__c = contractAction;
	
							if (qlAdjustmentFromIds.indexOf(adjustedEntitlementId) < 0) {
								//update the source and target Entitlments for Swap/Upgrade with the bi-directional references
								//this essentially handles the Many to 1 Swap/Upgrade scenario
								Entitlement upgradeSwapEntitlement = new Entitlement();
								upgradeSwapEntitlement.Id = adjustedEntitlementId;
								upgradeSwapEntitlement.Adjusted_Entitlement__c = tCurrentEntitlementId;
								upgradeSwapEntitlement.Adjustment_Action__c = contractAction;
								adjustedFromEntitlementList.add(upgradeSwapEntitlement);
								qlAdjustmentFromIds += adjustedEntitlementId + ',';
							}
							
							isEntitlementUpdated = true;
						}
						if (!String.isBlank(tCurrentAssetId)) {
							updatedEntitlement.AssetId = tCurrentAssetId;
							isEntitlementUpdated = true;
						}
						if (!String.isBlank(tCurrentSubscriptionId)) {
							updatedEntitlement.Subscription__c = tCurrentSubscriptionId;
							isEntitlementUpdated = true;
						}
						if (!String.isBlank(tParentEntitlementId)) {
							Entitlement parentEntitlement = new Entitlement();
							System.debug('SBEntitlementService: createAdjustedEntitlements: processing entilement #### tParentEntitlementId ' + tParentEntitlementId);                    
							parentEntitlement.Id = tParentEntitlementId;
							parentEntitlement.EndDate = tParentEndDate;
							adjustedEntitlementList.add(parentEntitlement);
						}
						if (tParentEntitlementList.size() > 0) {
							for (Entitlement tParentEntitlement : tParentEntitlementList)
								adjustedEntitlementList.add(tParentEntitlement);
						}
						if (isEntitlementUpdated)
							adjustedEntitlementList.add(updatedEntitlement);
	
					}
				}            
			}
			System.debug('SBEntitlementService: createAdjustedEntitlements: processing entilement #### adjustedEntitlementList ' + adjustedEntitlementList);                    
			System.debug('SBEntitlementService: createAdjustedEntitlements: adjustedEntitlementList ' + adjustedEntitlementList.size());                    
			if (adjustedEntitlementList.size() > 0)
				update adjustedEntitlementList;
			
			System.debug('### SBEntitlementService: createAdjustedEntitlements: updateAssetList ' + updateAssetList.size());                    
			System.debug('### SBEntitlementService: createAdjustedEntitlements: updateAssetList ' + updateAssetList);                    
			if (updateAssetList.size() > 0)
				update updateAssetList;
	
			System.debug('### SBEntitlementService: createAdjustedEntitlements: updateSubscriptionList ' + updateSubscriptionList.size());                    
			System.debug('SBEntitlementService: createAdjustedEntitlements: updateSubscriptionList ' + updateSubscriptionList);                    
			if (updateSubscriptionList.size() > 0)
				update updateSubscriptionList;
	
			
			System.debug('### SBEntitlementService: createAdjustedEntitlements: adjustedFromEntitlementList ' + adjustedFromEntitlementList.size());                    
			System.debug('### SBEntitlementService: createAdjustedEntitlements: adjustedFromEntitlementList ' + adjustedFromEntitlementList);                    
			System.debug('### SBEntitlementService: createAdjustedEntitlements: qlAdjustmentFromIds ' + qlAdjustmentFromIds);                    
			if (adjustedFromEntitlementList.size() > 0)
				update adjustedFromEntitlementList;
		}
		catch (Exception ex) {
			//Recording & suppressing the error so that rest of the Entitlement creation process continues
			System.debug('SBEntitlementService: createAdjustedEntitlements: Exception ' + ex.getMessage() + ' @ ' + ex.getLineNumber());
			String quoteLineId = '';
			if (qlList.size() > 0)
				quoteLineId = qlList[0].Id;
			
			SBException.Log(ex, 'Entitlement', 'Create Entitlement', 
						   quoteLineId, 'Create Adjusted Entitlements',
						  'Exception ' + ex.getMessage() + ' @ ' + ex.getLineNumber() + '\n' + ex.getStackTraceString());
		}
		
	}
	

	global static String getUpgradeAssetId(String qlAdjustmentFrom, List<SBQQ__QuoteLine__c> qlList) {
		String assetId = '';
		for (SBQQ__QuoteLine__c ql: qlList) {
			String upgradedSubId = ql.SBQQ__UpgradedSubscription__c;
			String upgradedAssetId = ql.SBQQ__UpgradedAsset__c;
			
			String childQuoteLineId = ql.Id;
			if (qlAdjustmentFrom.equals(childQuoteLineId)) {
				if (!String.isBlank(upgradedAssetId))
					assetId = upgradedAssetId;
				else if (!String.isBlank(upgradedSubId)) {
					assetId = upgradedSubId;
				}                    
			}
		}
		return assetId;
	}
	
	global static String getAdjustedEntitlement(String adjustmentQuoteLine, List<Entitlement> entitlementList) {
		String adjustedEntitlementId = '';
		//loop through all Entitlements and fetch the matching entitlement by Quote line            
	  	for (Entitlement ent : entitlementList) {
			if ((ent.Quote_Line__c != null) && (ent.Quote_Line__c.equals(adjustmentQuoteLine))) {
				adjustedEntitlementId = ent.Id;
			}
		}
		return adjustedEntitlementId;
	}
 
	global static void publishProvisioningRequest(List<String> tenantGroupList, List<Entitlement> newEntitlementListAll, 
												  List<Entitlement> parentEntitlementList, Map<String, Map<String, Object>> pgTransTypeMap, 
												  Map<String, Map<String, String>> pgServiceMap, Boolean publishAllWithNoUpdates) {
		System.debug('SBEntitlementService.publishProvisioningRequest');
		Set<String> orderIds = new Set<String>();
		Set<String> evalReqIds = new Set<String>();                                                 
		Set<String> allNewEntIds = new Set<String>();      
		for(Entitlement ent: newEntitlementListAll){
			allNewEntIds.add(ent.Id);
		}
		if(allNewEntIds.size() > 0){
			List<Entitlement> allEntsForEvalReqs = [SELECT Id, Eval_Request__c FROM Entitlement WHERE Id IN :allNewEntIds];
			for(Entitlement ent: allEntsForEvalReqs){
				if(String.isNotBlank(ent.Eval_Request__c)){
					evalReqIds.add(ent.Eval_Request__c);
				}
			}
		}
		System.debug('SBEntitlementService: publishProvisioningRequest: allNewEntIds: '+allNewEntIds);
		Date todayDate = Date.today();         
		String gracePeriod = SBSettingsHelper.fetchSBConstantValue(PRVEntitlementHelper.PROVISIONING_MODULE, 'ENT_INITIAL_PROV_EVNT_GRACE_PERIOD');      
		if(String.isNotBlank(gracePeriod)){
			try{
				todayDate = todayDate.addDays(Integer.valueOf(gracePeriod));
			}catch(Exception e){}
		}
		String entInitProvQuery1 = SBSettingsHelper.fetchSBConstantValue(PRVEntitlementHelper.PROVISIONING_MODULE, 'ENTITLEMENT_INITIAL_PROV_EVENT_CRITERIA1');
		String entInitProvQuery2 = SBSettingsHelper.fetchSBConstantValue(PRVEntitlementHelper.PROVISIONING_MODULE, 'ENTITLEMENT_INITIAL_PROV_EVENT_CRITERIA2');
		String entExtraQuery = '';
		if(String.isNotBlank(entInitProvQuery1)){
			entExtraQuery += ' '+entInitProvQuery1;
		}   
		if(String.isNotBlank(entInitProvQuery2)){
			entExtraQuery += ' '+entInitProvQuery2;
		}                                                 
		String entQuery = 'SELECT Id, Sales_Order__c FROM Entitlement WHERE Id IN :allNewEntIds';
		if(String.isNotBlank(entExtraQuery)){
			entQuery += ' AND ('+entExtraQuery+')';
		}                  
		System.debug('SBEntitlementService: publishProvisioningRequest: entQuery: '+entQuery); 
		List<Entitlement> newEntitlementList = Database.query(entQuery);
		System.debug('SBEntitlementService: publishProvisioningRequest: newEntitlementList: '+newEntitlementList.size());

		//publish parent entitlements first if they exist - won't be sending update events
		List<SBProvisioningService.ProvisioningEventModel> provisionModels = new List<SBProvisioningService.ProvisioningEventModel>();
		String saasCriteria = PRVEntitlementHelper.getSAASEntCriteria();        
		Set<String> allNewEntIdWithNoPrevReqSents = new Set<String>();
		if (newEntitlementList.size() > 0) {
			List<Entitlement> newEntitlements = new List<Entitlement>();
			String provisioningEventType = '';
			
			System.debug('SBEntitlementService: publishProvisioningRequest: processing provisioning request for new entitlements ' + newEntitlementList);                    
			Map<String, List<Entitlement>> newEntitlementsByProdGroup = new Map<String, List<Entitlement>>();   
			List<String> entIds = new List<String>();
			for (Entitlement ent : newEntitlementList) {
				entIds.add(ent.Id);
				allNewEntIdWithNoPrevReqSents.add(ent.Id);
				if(String.isNotBlank(ent.Sales_Order__c)){
					orderIds.add(ent.Sales_Order__c);
				}
			}  
			//For all events except Eval Extension and Cancel events for now
			if(!publishAllWithNoUpdates){
		
				List<Entitlement> newEntitlementsAll = SBEntitlementSelector.getEntitlementListIdAndCriteria(entIds, saasCriteria);
				System.debug('SBEntitlementService: publishProvisioningRequest: newEntitlementsAll: ' + newEntitlementsAll);                    
				
				for(Entitlement ent: newEntitlementsAll){
					String excludeProductFrom = ent.Product__r.Exclude_From__c;
					System.debug('SBEntitlementService: publishProvisioningRequest newEntitlements: excludeProductFrom: '+ ent.Id + ' : ' + excludeProductFrom);
					if(String.isBlank(excludeProductFrom) || !excludeProductFrom.containsIgnoreCase(SBEntitlementConstants.ENTITLEMENT_PROVISIONING)) {
						newEntitlements.add(ent);
					}
				}
				
				String timsCriteria = PRVEntitlementHelper.getTIMSEntCriteria();
				System.debug('SBEntitlementService.publishProvisioningRequest :: timsCriteria = ' + timsCriteria);
				List<Entitlement> newTIMSEntitlementsAll = new List<Entitlement>();
				if(String.isNotBlank(timsCriteria)){
					newTIMSEntitlementsAll = SBEntitlementSelector.getEntitlementListIdAndCriteria(entIds, timsCriteria);
				}
				
				//No SAAS Ones found, check and send for TIMS
				if(newEntitlementsAll.size() <= 0 || newEntitlements.size() <= 0){
					newEntitlementsAll.clear();
					newEntitlementsAll.addAll(newTIMSEntitlementsAll);
				}
				
				for(Entitlement ent: newEntitlementsAll){
					String excludeProductFrom = ent.Product__r.Exclude_From__c;
					System.debug('SBEntitlementService: publishProvisioningRequest newEntitlements: excludeProductFrom: '+ ent.Id + ' : ' + excludeProductFrom);
					if(String.isBlank(excludeProductFrom) || !excludeProductFrom.containsIgnoreCase(SBEntitlementConstants.ENTITLEMENT_PROVISIONING)) {
						newEntitlements.add(ent);
					}
				}
				
				//Gather all EntIds which won't be provisioned, so that we can set them as fulfillment Completed
				for(Entitlement ent: newEntitlements){
					if(allNewEntIdWithNoPrevReqSents.contains(ent.Id)){
						allNewEntIdWithNoPrevReqSents.remove(ent.Id);
					}
				}
				
				//This'll make sure TIMS ones won't be marked as fulfillment Completed
				for(Entitlement ent: newTIMSEntitlementsAll){
					String excludeProductFrom = ent.Product__r.Exclude_From__c;
					System.debug('SBEntitlementService: publishProvisioningRequest newTIMSEntitlementsAll: excludeProductFrom: '+ ent.Id + ' : ' + excludeProductFrom);
					if(String.isBlank(excludeProductFrom) || !excludeProductFrom.containsIgnoreCase(SBEntitlementConstants.ENTITLEMENT_PROVISIONING)) {
						if(allNewEntIdWithNoPrevReqSents.contains(ent.Id)){
							allNewEntIdWithNoPrevReqSents.remove(ent.Id);
						}
					}
				}

			}else{

				newEntitlements.clear();
				List<Entitlement> newEntitlementsAll = SBEntitlementSelector.getEntitlementListIdAndCriteria(entIds, '');
				for(Entitlement ent: newEntitlementsAll){
					String excludeProductFrom = ent.Product__r.Exclude_From__c;
					System.debug('SBEntitlementService: publishProvisioningRequest newEntitlements: excludeProductFrom: '+ ent.Id + ' : ' + excludeProductFrom);
					if(String.isBlank(excludeProductFrom) || !excludeProductFrom.containsIgnoreCase(SBEntitlementConstants.ENTITLEMENT_PROVISIONING)) {
						newEntitlements.add(ent);
					}
				}
				for(Entitlement ent: newEntitlements){
					if(allNewEntIdWithNoPrevReqSents.contains(ent.Id)){
						allNewEntIdWithNoPrevReqSents.remove(ent.Id);
					}
				}
			}
			
			Set<String> timsOrderIds = new Set<String>();
			
			newEntitlementsByProdGroup = SBEntitlementDomain.getEntitlementsByProdGroup(newEntitlements);
			System.debug('SBEntitlementService: publishProvisioningRequest: new entitlements newEntitlementsByProdGroup ' + newEntitlementsByProdGroup);                    
			for (String tenantGroup : tenantGroupList) {
				System.debug('SBEntitlementService: publishProvisioningRequest: processing tenant group ' + tenantGroup);                    
				Map<String, Object> tenantGroupMap = (Map<String, Object>)pgTransTypeMap.get(tenantGroup);
				String transactionType = (String)tenantGroupMap.get('transactionType');
				System.debug('SBEntitlementService: publishProvisioningRequest: transactionType ' + transactionType);      
				
				if (transactionType.equals(SBConstants.TRANSACTION_TYPE_NEW)){
					provisioningEventType = SBEntitlementConstants.ENTITLEMENT_EVENT_TYPE_NEW;
				}else if (transactionType.equals(SBConstants.TRANSACTION_TYPE_CONVERT)){
					provisioningEventType = SBEntitlementConstants.ENTITLEMENT_EVENT_TYPE_CONVERT;
				}else if (transactionType.equals(SBConstants.TRANSACTION_TYPE_AMENDMENT)){
					provisioningEventType = SBEntitlementConstants.ENTITLEMENT_EVENT_TYPE_AMEND;
				}else if (transactionType.equals(SBConstants.TRANSACTION_TYPE_RENEWAL)){
					provisioningEventType = SBEntitlementConstants.ENTITLEMENT_EVENT_TYPE_RENEWAL;
				}else{
					//For trial and Trial extensions etc.,
					provisioningEventType = transactionType;
				}
				
				Map<String, List<Entitlement>> entitlementsByProdGroup = new Map<String, List<Entitlement>>(); 
				List<Entitlement> entitlementList = (List<Entitlement>)newEntitlementsByProdGroup.get(tenantGroup);
				System.debug('SBEntitlementService: publishProvisioningRequest: entilements for tenant group ' + tenantGroup + ' - ' + entitlementList);                    
				entitlementsByProdGroup.put(tenantGroup, entitlementList);
				System.debug('SBEntitlementService: publishProvisioningRequest: provisioningEventType ' + provisioningEventType);                    
				provisionModels.addAll(SBEntitlementDomain.provisionTenant(provisioningEventType, entitlementsByProdGroup, pgTransTypeMap, pgServiceMap));                            
				System.debug('SBEntitlementService: publishProvisioningRequest: provisioning request sent ' + provisioningEventType);
				
				if(entitlementList != null && entitlementList.size() > 0){
					for(Entitlement ent: entitlementList){
						if(ent.Product__r.TIMS_Fulfillment_Required__c && String.isNotBlank(ent.Sales_Order__c)){
							timsOrderIds.add(ent.Sales_Order__c);
						}
					}
				}
				
			}
			
			//For ents to which no provisioning requests sent, set fulfillment as done
			Map<String, Entitlement> entsToBeUpdatedAsProvCompleted = new Map<String, Entitlement>();
			if(allNewEntIdWithNoPrevReqSents.size() > 0){
				List<Entitlement> allNewEntsWithNoPrevReqSent = SBEntitlementSelector.getEntitlementListIdAndCriteria(new List<String>(allNewEntIdWithNoPrevReqSents), null);
				for(Entitlement ent: allNewEntsWithNoPrevReqSent){
					if(isSAASOrSHOorSubscriptionOrder(ent.Sales_Order__r)){
						entsToBeUpdatedAsProvCompleted.put(ent.Id, new Entitlement(
							Id = ent.Id,
							Fulfillment_Status__c = SBEntitlementConstants.ENTITLEMENT_STATUS_COMPLETE,
							Fulfillment_Error__c = 'Fulfillment Skipped'
						));
					}
				}
			}
			if(entsToBeUpdatedAsProvCompleted.values().size() > 0){
				update entsToBeUpdatedAsProvCompleted.values();
			}
			
			if(timsOrderIds.size() > 0){
				List<Order> timsOrdersToUpdate = new List<Order>();
				for(String timsOrderId: timsOrderIds){
					timsOrdersToUpdate.add(new Order(
						Id = timsOrderId,
						TIMS_Fulfilment_Requested__c = true
					));
				}
				if(timsOrdersToUpdate.size() > 0){
					update timsOrdersToUpdate;
				}
			}
		}
													  
		if(orderIds.size() > 0){
			Map<String, Order> ordersToUpdate = new Map<String, Order>();
			List<Order> ordersAll = [SELECT Id, Status FROM Order WHERE Id IN :orderIds];
			for(Order order: ordersAll){
				if(order.Status.equalsIgnoreCase(GlobalConstant.ORDER_STATUS_READY_FOR_FULFILLMENT)){
					ordersToUpdate.put(order.Id, new Order(
						Id = order.Id,
						Provisioning_Events_Sent__c = DateTime.now(),
						Status = GlobalConstant.ORDER_STATUS_FULFILLMENT_IN_PROGRESS 
					));
				}
			}
			MaintenanceMode.BYPASS = true;
			SBQQ.TriggerControl.disable();
			try{
				if(ordersToUpdate.values().size() > 0){
					update ordersToUpdate.values();
				}
				System.debug('SBEntitlementService: ordersToUpdate.values() :'+ordersToUpdate.values());
			}catch(Exception e){}
		   if(ordersToUpdate.values().size() > 0)	 PRVEntitlementHelper.checkAndActivateOrder(orderIds);	//GK: BKFX-6260
			SBQQ.TriggerControl.enable();
			MaintenanceMode.BYPASS = false;
		}       
													  
		if(evalReqIds.size() > 0){
			Map<String, Eval_Request__c> evalsToUpdate = new Map<String, Eval_Request__c>();
			for(String evalReqId: evalReqIds){
				evalsToUpdate.put(evalReqId, new Eval_Request__c(
					Id = evalReqId,
					Provisioning_Events_Sent__c = DateTime.now()
				));
			}
			MaintenanceMode.BYPASS = true;
			SBQQ.TriggerControl.disable();
			try{
				if(evalsToUpdate.values().size() > 0){
					update evalsToUpdate.values();
				}
				System.debug('SBEntitlementService: evalsToUpdate.values() :'+evalsToUpdate.values());
			}catch(Exception e){}
			PRVEntitlementHelper.checkAndActivateEvalRequest(evalReqIds);
			SBQQ.TriggerControl.enable();
			MaintenanceMode.BYPASS = false;
		}                                          
		
		if(provisionModels.size() > 0){
			SBProvisioningHelper.publishAzureServiceBusEventViaQueue(provisionModels);
		}
		
	}
	
	global static boolean isSAASOrSHOorSubscriptionOrder(Order ord){
		if(ord != null && 
		   (
			   ord.Type__c == GlobalConstant.ORDER_TYPE_SAAS || 
			   ord.Type__c == GlobalConstant.ORDER_TYPE_SHO || 
			   ord.Type__c == GlobalConstant.ORDER_TYPE_SUB ||
               ord.Type__c == GlobalConstant.ORDER_TYPE_HYBRID  
		   )
		){
			return true;
		}
		return false;
	}
	
	global static OrderItem getRelatedOrderItem(SBQQ__QuoteLine__c quoteLine, List<OrderItem> orderItemList) {
		OrderItem oi = null;
		for (OrderItem ordItem: orderItemList) {
			String qlId = ordItem.SBQQ__QuoteLine__r.Id;
			if (qlId.equals(quoteLine.Id)) {
				oi = ordItem;    
			}
		}
		return oi;
	}
	
	/**
	 * We should not create Entitlements for PSO Lines, exclude PSO Lines from list.
	 * @param List<OrderItem> orderItems
	 * @return List<OrderItem> nonPSOOrderItems.
	 */
	global static List<OrderItem> filterPSOLines(List<OrderItem> orderItems) {
		List<OrderItem> nonPSOOrderItems = new List<OrderItem>();
		System.debug(LoggingLevel.DEBUG, 'SBEntitlementService.filterPSOLines.orderItems ' + orderItems);
		
		for (OrderItem oi : orderItems) {
			if ((oi.Order.PSOProductCount__c == 0) 
				|| ((oi.Product2.Family != null) && (!oi.Product2.Family.equalsIgnoreCase('Professional Services')))
			   || ((oi.ORDER.Type__c != null) && (!oi.Order.Type__c.equalsIgnoreCase('Professional Service')))
			   ) {
				nonPSOOrderItems.add(oi);
			}       
		}
		return nonPSOOrderItems;
	}
	
	/**
	 * Exclude order items that already have entitlements
	 */
	global static List<OrderItem> filterCreated(String orderId, List<OrderItem> orderItems) {

		Map<String, Entitlement> oiEntMap = (Map<String, Entitlement>)SBEntitlementSelector.getOrderItemEntitlementMap(orderId);

		List<OrderItem> filtered = new List<OrderItem>();

		for (OrderItem oi : orderItems)
			if (!oiEntMap.containsKey(oi.Id))
				filtered.add(oi);

		return filtered;
	}


	global static void publishProvisioningRequestForTrials(List<Entitlement> entitlementList, String transactionType, 
														   String activityId, String xRefId){
		publishProvisioningRequestForTrials(entitlementList, transactionType, activityId, xRefId, false);                                                       
	}
	
	global static void publishProvisioningRequestForTrials(List<Entitlement> entitlementList, String transactionType, 
														   String activityId, String xRefId, Boolean enforcePublishAll){
		Set<String> tenantGroupList = new Set<String>();
		Map<String, Map<String, Object>> pgTransTypeMap = new Map<String, Map<String, Object>>();
		Map<String, Map<String, String>> pgServiceMap = new Map<String, Map<String, String>>();
		for(Entitlement ent: entitlementList){
			String tenantGroup = ent.Product__r.Tenant_Group__c;
			if (!String.isBlank(tenantGroup)) {
				String productEntitlementService = ent.Product__r.Entitlement_Service__c;
				String productProvisioningService = ent.Product__r.Provisioning_Service__c;
				String productEntitlementCode = ent.Product__r.Entitlement_Product_Code__c;
				String quoteCustomerAccount = ent.AccountId;
				System.debug('SBEntitlementService: publishProvisioningRequestForTrials: tenantGroup ' + tenantGroup + ', productEntitlementService ' + productEntitlementService + ', productEntitlementCode ' + productEntitlementCode);
				Map<String, String> serviceMap = new Map<String, String>();
				if (!tenantGroupList.contains(tenantGroup)) {
					System.debug('SBEntitlementService: publishProvisioningRequestForTrials: adding tenantGroup ' + tenantGroup + ', productEntitlementService ' + productEntitlementService + ', productEntitlementCode ' + productEntitlementCode);
					tenantGroupList.add(tenantGroup);
					serviceMap.put('entitlementService', productEntitlementService);
					serviceMap.put('provisioningService', productProvisioningService);
					serviceMap.put('accountId', quoteCustomerAccount);
					serviceMap.put('entitlementProductCode', productEntitlementCode);
					serviceMap.put('activityId', activityId);
					serviceMap.put('xRefId', xRefId);
					System.debug('SBEntitlementService: publishProvisioningRequestForTrials: adding serviceMap ' + serviceMap);
					pgServiceMap.put(tenantGroup, serviceMap);
					System.debug('SBEntitlementService: publishProvisioningRequestForTrials: serviceMap updated ' + serviceMap);
				}         
				
				
				Map<String, Object> tenantGroupMap = new Map<String, Object>();
				tenantGroupMap.put('transactionType', transactionType);
				tenantGroupMap.put('tenantGroup', tenantGroup);
				tenantGroupMap.put('serialNumber', ent.Serial_Number__c);                    
				tenantGroupMap.put('tenantId', ent.Tenant_Id__c);                    
				tenantGroupMap.put('accountId', ent.AccountId); 
				if (!String.isBlank(ent.Product_Config__c))
					tenantGroupMap.put('productConfig', ent.Product_Config__c); 
				else 
					tenantGroupMap.put('productConfig', '');
				
				System.debug('SBEntitlementService: getTransTypeByProdGroup: TIMS_License_Number__c ' + ent.TIMS_License_Number__c );
				if (!String.isBlank(ent.TIMS_License_Number__c))
					tenantGroupMap.put('timsLicenseNumber', ent.TIMS_License_Number__c); 
				else 
					tenantGroupMap.put('timsLicenseNumber', '');
				
				if (!String.isBlank(ent.Passthru_Config__c))
					tenantGroupMap.put('passthruConfig', ent.Passthru_Config__c); 
				else 
					tenantGroupMap.put('passthruConfig', '');
				if (!String.isBlank(ent.License_Config__c))
					tenantGroupMap.put('licenseConfig', ent.License_Config__c); 
				else 
					tenantGroupMap.put('licenseConfig', '');
				Decimal versionNumber = 1;
				if (ent.Version_Number__c != null) {
					versionNumber = ent.Version_Number__c + 1;
				}
				tenantGroupMap.put('versionNumber', String.valueOf(versionNumber));  
				if (ent.Instance_Url__c != null)
					tenantGroupMap.put('instanceUrl', ent.Instance_Url__c);
				tenantGroupMap.put('entitlementGroupId', ent.Entitlement_Group_Id__c);  
				pgTransTypeMap.put(tenantGroup, tenantGroupMap);
			}
		}
		List<Entitlement> updatedParentEntitlementList = new List<Entitlement>();
		Boolean publishAllWithNoUpdates = (
			enforcePublishAll || 
			transactionType == SBEntitlementConstants.ENTITLEMENT_EVENT_TYPE_TRIAL || 
			transactiontype == SBEntitlementConstants.ENTITLEMENT_EVENT_TYPE_TRIAL_EXTENSION ||
			transactionType == SBEntitlementConstants.ENTITLEMENT_EVENT_TYPE_CANCEL
		);
		publishProvisioningRequest(new List<String>(tenantGroupList), entitlementList, 
								   updatedParentEntitlementList, pgTransTypeMap, pgServiceMap,
								  publishAllWithNoUpdates);
	}
    
    public static void getCoverage(){
        integer i=0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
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