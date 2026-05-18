//Test Class Name: OrderTriggerHandlerTest
public  class  OrderTriggerHandler {
	
	public static boolean triggerEnabled = true;
	
	public static boolean runBeforeInsertOnce = true;
	public static boolean runBeforeInsertOnce() {
		if (runBeforeInsertOnce) {
			runBeforeInsertOnce = false;
			return true;
		} else {
			return runBeforeInsertOnce;
		}
	}
	public static boolean runBeforeUpdateOnce = true;
	public static boolean runBeforeUpdateOnce() {
		if (runBeforeUpdateOnce) {
			runBeforeUpdateOnce = false;
			return true;
		} else {
			return runBeforeUpdateOnce;
		}
	}
	public static boolean runAfterInsertOnce = true;
	public static boolean runAfterInsertOnce() {
		if (runAfterInsertOnce) {
			runAfterInsertOnce = false;
			return true;
		} else {
			return runAfterInsertOnce;
		}
	}
	public static boolean runAfterUpdateOnce = true;
	public static boolean runAfterUpdateOnce() {
		if (runAfterUpdateOnce) {
			runAfterUpdateOnce = false;
			return true;
		} else {
			return runAfterUpdateOnce;
		}
	}


	public static boolean runPaymentCallOnce = true;
	public static boolean runPaymentCallOnce() {
		if (runPaymentCallOnce) {
			runPaymentCallOnce = false;
			return true;
		} else {
			return runPaymentCallOnce;
		}
	}
	
	public static void setByPassValidation(List<Order> orders) {
		
		for(Order myOrder : orders){
			myOrder.Bypass_Validation__c =true;
		}
		
	}
	
	public static void setByPassValidationFalse(List<Order> orders) {
		
		for(Order myOrder : orders){
			myOrder.Bypass_Validation__c =false;
		}
		
	}
	
	/**
	 * Order Fullfilment Complete
	 * Handles regular and hardware fulfillment
	 */
	public static void orderFullfilmentCompleteHandler(List<Order> orders, Map<Id, Order> oldOrders) {

		List<Order> updates = new List<Order>();
		Set<Id> orderIdsToContract = new Set<ID>();

		for (Order o :orders) {
			if (!oldOrders.containsKey(o.Id) || oldOrders.get(o.Id).Status == null)
				continue;
			
			// look for status changes
			String status = o.Status;
			String oldStatus = oldOrders.get(o.Id).Status;

			Order u = new Order(Id=o.Id);
			if (status == GlobalConstant.ORDER_STATUS_FULFILLMENT_COMPLETED) {

				if(o.Order_Type__c == GlobalConstant.ORDER_TYPE_HYBRID) {
					u.Status = GlobalConstant.ORDER_STATUS_SUBMISSION_REQUESTED;
				} else {
					u.Status = SBEntitlementConstants.ORDER_STATUS_ACTIVATED;
					orderIdsToContract.add(o.Id);
				}

				if (o.Hardware_Fulfillment_Required__c == true && o.Hardware_Fulfillment_Completed__c==false && o.blng__InvoiceBatch__c == 'Batch 1') {
					u.blng__InvoiceBatch__c = 'Pending Hardware Fulfillment';
				}
				

			} else {
				continue;
			}

			updates.add(u);
		}

		if (updates.size() > 0)
			update updates;

		System.debug('OrderTriggerHandler.orderFullfilmentCompleteHandler :: orderIdsToContract = ' + orderIdsToContract);
		OrderTriggerHandler.queueContracting(orderIdsToContract);
	}

	public static void queueContracting(Set<Id> orderIds) {
		if (orderIds.size() > 0) {
			for (id orderId : orderIds) {
				System.enqueueJob(new OrderContractQueue(orderId));
			}
		}
	}

	/**
	 * Prevent Order Status loops
   	 */
	public static void orderStatusValidation(List<Order> orders, Map<Id, Order> oldOrders) {
		
		for (Order o :orders) {
			if (!oldOrders.containsKey(o.Id) || oldOrders.get(o.Id).Status == null)
				continue;
			
			// look for status changes
			String newStatus = o.Status;
			String curStatus = oldOrders.get(o.Id).Status;
			
			if (curStatus == newStatus)
				continue;
			
			// preventing the compliance hold loop when fulfillment is in progress
			if ((curStatus == GlobalConstant.ORDER_STATUS_READY_FOR_FULFILLMENT || curStatus == GlobalConstant.ORDER_STATUS_FULFILLMENT_IN_PROGRESS || curStatus == GlobalConstant.ORDER_STATUS_PENDING_HARDWARE_FULFILLMENT) && newStatus == GlobalConstant.ORDER_STATUS_COMPLIANCE_HOLD)
				newStatus = curStatus;
			
			
		}
		
	}
	
	
	/**
* Check the quote and count the number of SAAS/SUB skus on the quote lines. If there is atleast one then set the
* order record type to Hybrid
*/
	public static void orderType(List<Order> orders) {
		
		Map<String, Order> updates = new Map<String, Order>();
		Map<Id, Set<Id>> quoteIdMap = new Map<Id,Set<Id>>();
		for(Order o:orders){
			if(!quoteIdMap.containsKey(o.SBQQ__Quote__c)){
				quoteIdMap.put(o.SBQQ__Quote__c, new Set<Id>());
			}
			quoteIdMap.get(o.SBQQ__Quote__c).add(o.Id);
		}
		
		System.debug(LoggingLevel.DEBUG, 'OrderTriggerHandler.orderType :: quoteIdMap = ' + quoteIdMap);
		
		if (quoteIdMap.size() > 0) {
			
			Map<String, RecordType> orderRtMap = getRecordTypesByName('Order');
			if (orderRtMap.containsKey(GlobalConstant.ORDER_RT_SHO) || orderRtMap.containsKey(GlobalConstant.ORDER_RT_HYBRID)) {
				
				RecordType hybridRecordType = orderRtMap.get(GlobalConstant.ORDER_RT_SHO);
				
				// check for Hybrid Quotes
				List<SBQQ__Quote__c > quoteLst = [SELECT Id,Order_Fulfillment_Type__c FROM SBQQ__Quote__c WHERE Id IN:quoteIdMap.keySet()];
				for(SBQQ__Quote__c q: quoteLst) { 
					
					Set<Id> oIds = quoteIdMap.get(q.Id);
					if(q.Order_Fulfillment_Type__c != null){
						if(q.Order_Fulfillment_Type__c == GlobalConstant.ORDER_TYPE_PROF_SERVICE){
							hybridRecordType = orderRtMap.get(GlobalConstant.ORDER_RT_PSO);                           
						} else if(q.Order_Fulfillment_Type__c == GlobalConstant.ORDER_TYPE_LICENSE){
							hybridRecordType = orderRtMap.get(GlobalConstant.ORDER_RT);
						} else{
							hybridRecordType = orderRtMap.get(q.Order_Fulfillment_Type__c);
							System.debug('OrderTriggerHandler.orderType :: Found Hybrid :: QuoteId ='+hybridRecordType);
						}                        
						for(Id oId: oIds){
							updates.put(oId, new Order(Id=oId, RecordTypeId=hybridRecordType.Id));   
						}
					}
				}
			}
			
			System.debug(LoggingLevel.DEBUG, 'OrderTriggerHandler.orderType :: Updates = ' + updates);
			if (updates.values().size()> 0) {
				update updates.values();
			}
			
			System.debug(LoggingLevel.DEBUG, 'OrderTriggerHandler.orderType :: quoteIdMap = ' + quoteIdMap);
		}
	} 
	
	/**
* Set the auto book flag but unsure no exception have been met
*/
	public static void handleAutoBook(List<Order> orders) {
		
		for (Order o: orders) {
			Boolean exFound = false;
			String exMsg ='';
			if (o.Quote_Source__c != 'Web') {
				System.debug(LoggingLevel.DEBUG, 'OrderTriggerHandler.handAutoBook :: Is_Rebill_Opportunity__c   = ' + o.Is_Rebill_Opportunity__c   );
				
				if (o.Is_Rebill_Opportunity__c == true) {
					exFound = true;
					exMsg = Label.Order_Auto_Book_Rebill_Exception;
				} else if (o.PaymentTerms__c == 'Credit Card') {
					exFound = true;
					exMsg = Label.Order_Auto_Book_Payment_Term_Exception;
				} else if (o.BillToLegalEntity__c == '462 - Brazil' || o.BillToLegalEntity__c == '1764 - Brazil') {
					exFound = true;
					exMsg = Label.Order_Auto_Book_Country_Exception;
				}
				
				o.Previous_OP_Owner__c = UserInfo.getUserId();
				
				if (exFound == true) {
					o.Auto_Book__c = false;
					o.Auto_Book_Exception__c = true;
					o.Auto_Book_Exception_Message__c = exMsg;
					System.debug(LoggingLevel.DEBUG, 'OrderTriggerHandler.handAutoBook :: exMsg  = ' + exMsg);
				} else {
					o.Auto_Book__c = true;
					o.OPOwner__c = Credentials__c.getOrgDefaults().Renewal_1K_User_Id__c;
				}
			}
			else{   //Q2C2-640
				System.debug(LoggingLevel.DEBUG, 'OrderTriggerHandler.handAutoBook web order :: PaymentTerms__c   = ' + o.PaymentTerms__c   );
				if (o.PaymentTerms__c != 'Credit Card') {
					o.Auto_Book__c = true;
					o.OPOwner__c = Credentials__c.getOrgDefaults().Web_10K_User_Id__c;
				}
			}
		}
	}
	
	
	/**
* Triggered when the user changes the 
*/
	public static void autoBookOnChange(List<Order> orders, Map<Id, Order> oldOrders) {
		
		String autoUserId = Credentials__c.getOrgDefaults().Renewal_1K_User_Id__c;
		
		for (Order o: orders) {
			
			// auto book is being checked
			if (o.Auto_Book__c == true && oldOrders.get(o.Id).Auto_Book__c == false) {
				if (o.Quote_Source__c != 'Web') 
					o.OPOwner__c = autoUserId;
				else    
					o.OPOwner__c = Credentials__c.getOrgDefaults().Web_10K_User_Id__c;
				// Auto book is being unchecked
			} else if (o.Auto_Book__c == false && oldOrders.get(o.Id).Auto_Book__c == true) {
				o.OPOwner__c = o.Previous_OP_Owner__c;
			}
			
		}
		
	}
	
	/**
* Triggered when the user changes the OP Owner save the user in the previous field
*/
	public static void OPOwnerChanged(List<Order> orders, Map<Id, Order> oldOrders) {
		
		String autoUserId = Credentials__c.getOrgDefaults().Renewal_1K_User_Id__c;
		String webUserId = Credentials__c.getOrgDefaults().Web_10K_User_Id__c;
		
		for (Order o: orders) {
			if (o.OPOwner__c != oldOrders.get(o.Id).OPOwner__c && (o.OPOwner__c != autoUserId && o.OPOwner__c != webUserId)) {
				o.Previous_OP_Owner__c = o.OPOwner__c;
			}
		}
		
	}
	
	/**
* Order Cancellation
* Delete all the order products on this order and ensure the attached quote has the ordered flag unchecked
*/   
	public static void cancellation(List<Order> orders, Map<Id, Order> oldOrders) {
		
		Set<String> saasSubSHOOrders = new Set<String>();
		Map<String, String> saasSubSHOOrderToOldStatus = new Map<String, String>();
		String kestrelCancelOrderTypes = SBSettingsHelper.fetchSBConstantValue(GlobalConstant.ORDER_CANCELLATION, GlobalConstant.ORDER_CANCELLATION_TYPES_FOR_KESTREL);
		if(String.isBlank(kestrelCancelOrderTypes)){
			kestrelCancelOrderTypes = '';
		}
		List<String> kestrelCancelOrderTypesList = kestrelCancelOrderTypes.split(',');
		System.debug('OrderTriggerHandler: cancellation: kestrelCancelOrderTypesList: '+kestrelCancelOrderTypesList);
		
		List<Order> filtered = new List<Order>();
		Set<Id> quoteIds = new Set<Id>();
		Set<Id> orderIds = new Set<Id>();
		List<Messaging.SingleEmailMessage> lstMsgs = new List<Messaging.SingleEmailMessage>(); 
		
		map<string,OrderCancelNotification__mdt> ordCancelNotifyMetaDataMap = new  map<string,OrderCancelNotification__mdt>();  
		list<OrderCancelNotification__mdt> ordCanclNotifyMetaData = [select Default_Contact_Id__c, EndUserRegion__c, Template_Id__c, toAddress__c  from OrderCancelNotification__mdt];  
		
		
		for(OrderCancelNotification__mdt ordCancelMetaData: ordCanclNotifyMetaData ){
			ordCancelNotifyMetaDataMap.put(ordCancelMetaData.EndUserRegion__c,ordCancelMetaData);
		}
		
		for (Order o: orders) {
			Order oldOrder = oldOrders.get(o.Id);
			if (o.Status == '11-Cancelled' && o.Status != oldOrder.Status) {
				System.debug('OrderTriggerHandler: cancellation: o.Type__c: '+o.Type__c);
				if(kestrelCancelOrderTypesList.contains(o.Type__c)){
					saasSubSHOOrders.add(o.Id);
					saasSubSHOOrderToOldStatus.put(o.Id, oldOrder.StatusCode);
				} else {
					filtered.add(o);
					orderIds.add(o.Id);
					quoteIds.add(o.SBQQ__Quote__c);             
					if(oldOrder.Status == '1-Prof. Services Approved') {
						if(ordCancelNotifyMetaDataMap.containskey(o.End_User_Region__c)) {
							setOrdCancelNotifyEmailMessages(o, ordCancelNotifyMetaDataMap, lstMsgs);
						}
					}
				}   
			}    
		}
		
		if(lstMsgs.size()>0){
			messaging.sendEmail(lstMsgs);
		}
		if (filtered.size() > 0) {
			
			List<OrderItem> orderItems = [SELECT Id, SBQQ__QuoteLine__c FROM OrderItem WHERE OrderId IN :orderIds];
			List<SBQQ__Quote__c> quotes = [SELECT Id, SBQQ__Ordered__c, SBQQ__Status__c FROM SBQQ__Quote__c WHERE SBQQ__Ordered__c=true AND Id IN :quoteIds];
			
			if (orderItems.size() > 0 && !OpportunityTriggerHandler.CreateRebillInProgress) {
				try{
					delete orderItems;
				} catch (DMLException ex) {
					System.debug('OrderTriggerHandler.cancelation :: ex = ' + ex.getMessage());
					try{
						for(OrderItem oi: orderItems){
							oi.SBQQ__QuoteLine__c = null;
							oi.SBQQ__Status__c = 'Draft';
						}
						update orderItems;
						delete orderItems;
					} catch (DMLException ex2) {
						System.debug('OrderTriggerHandler.cancelation2 :: ex = ' + ex2.getMessage());
						
					}
				}
			}
			
			if (quotes.size() > 0 && !OpportunityTriggerHandler.CreateRebillInProgress) {
				try {
					for (SBQQ__Quote__c q: quotes) {
						q.SBQQ__Ordered__c = false;
						q.SBQQ__Status__c = '5 - Pending Order Creation';
					}
					
					update quotes;
					
				} catch (DMLException ex) {
					System.debug('OrderTriggerHandler.cancelation :: ex = ' + ex.getMessage());
				} 
				
			}
			//Handle Order cancellation - update assets/entitlement/contracts/subscriptions
			for (String orderId : orderIds) {
				SBRebillHelper.cancelContract(orderId);
			}
			
		}
		
		System.debug('OrderTriggerHandler: cancellation: saasSubSHOOrders: '+saasSubSHOOrders);        
		//for SAAS / SUB / SHO Orders
		if(saasSubSHOOrders.size() > 0){
			String reason = SBSettingsHelper.fetchSBConstantValue(GlobalConstant.ORDER_CANCELLATION, GlobalConstant.ORDER_CANCELLATION_REASON);
			if(String.isNotBlank(reason)){
				reason = 'Price';
			}
            if(OpportunityTriggerHandler.CreateRebillInProgress)
                reason = 'Rebill';
			for(String orderId: saasSubSHOOrders){
				SBOrderCancelController.cancelOrder(orderId, reason, saasSubSHOOrderToOldStatus.get(orderId));
			}
		}
		OpportunityTriggerHandler.CreateRebillInProgress=false;
	}
	
	@TestVisible
	private static void setOrdCancelNotifyEmailMessages(Order ord, Map<String,OrderCancelNotification__mdt> ordCancelNotifyMetaDataMap, List<Messaging.SingleEmailMessage> lstMsgs) {
		List<string> emailAddresses = new List<string>();
		System.debug(ord + ' ord.End_User_Region__c ' + ord.End_User_Region__c + ' ordCancelNotifyMetaDataMap ' + ordCancelNotifyMetaDataMap);
		emailAddresses.add(ordCancelNotifyMetaDataMap.get(ord.End_User_Region__c).toAddress__c);
		Messaging.SingleEmailMessage emailMessage = new Messaging.SingleEmailMessage();
		emailMessage.setToAddresses(emailAddresses);
		emailMessage.setTemplateId(ordCancelNotifyMetaDataMap.get(ord.End_User_Region__c).Template_Id__c);
		emailMessage.setTargetObjectId(ordCancelNotifyMetaDataMap.get(ord.End_User_Region__c).Default_Contact_Id__c);
		emailMessage.setWhatId(ord.Id);
		emailMessage.setTreatTargetObjectAsRecipient(false);
		emailMessage.setSaveAsActivity(false);
		lstMsgs.add(emailMessage);
	}
	
	/**
* If the order type is blank ensure its populated
*/
	public static void ensureTypePopulated(List<Order> orders) {
		// collect the order with blank order type
		for (Order o: orders) {
			System.debug(LoggingLevel.DEBUG, 'OrderTriggerHandler.ensureTypePopulated :: type = ' + o.Type__c);
			if (o.Type__c == null || String.isBlank(o.Type__c)) {
				if (o.PSOProductCount__c > 0) {
					o.Type__c = GlobalConstant.ORDER_TYPE_PROF_SERVICE;
				} else if(o.LicenseProductCount__c > 0) {
					o.Type__c = GlobalConstant.ORDER_TYPE_LICENSE;
				}
			}
		}
		
	}
	
	public static void setOrderStatus(List<Order> orders, Map<Id, Order> oldOrders, boolean isInsert) {
		
		Set<Id> webOrderIds = new Set<Id>();
		Set<Id> quoteIds = new Set<Id>();
		Set<Id> webQuoteIds = new Set<Id>();
		Set<Id> accountIds = new Set<Id>();
		
		Map<Id, String> rebillMap = new Map<Id, String>();
        
        for (Order myOrder : orders) {
            if(String.isNotBlank(myOrder.SBQQ__Quote__c)){
                quoteIds.add(myOrder.SBQQ__Quote__c);
            }
        }
		Map<Id, SBQQ__Quote__c> quotes = quoteIds.isEmpty() ? new Map<Id, SBQQ__Quote__c>() : new Map<Id, SBQQ__Quote__c>([select Id,Name,Quote_Source__c,Payment_Terms__c,PO_Number__c,Payment_Method__c,SBQQ__PaymentTerms__c, Is_USFED__c, Business_Unit__c, (SELECT Id, SBQQ__StartDate__c, SBQQ__EndDate__c, SBQQ__SegmentIndex__c, SBQQ__SegmentKey__c, SBQQ__SegmentLabel__c FROM SBQQ__LineItems__r) from SBQQ__Quote__c where Id = :quoteIds]);
		for (Order myOrder : orders) {
			myOrder.Bypass_Validation__c = true;
			Order oldOrder = oldOrders != null && myOrder.Id != null ? oldOrders.get(myOrder.Id) : null;
            //Oracle requirement: Set all commercial multi year segmented orders as Hybrid type and OracleOrdertype should be SaaS Order
            Boolean setAsHybridOrderForOracle = false;
            SBQQ__Quote__c quote = String.isNotBlank(myOrder.SBQQ__Quote__c) ? quotes.get(myOrder.SBQQ__Quote__c) : null;
            if(quote != null && !quote.Is_USFED__c && quote.SBQQ__LineItems__r != null && myOrder.Order_Type__c != SBConstants.OrderTypeProfessionalService && 
              quote.Business_Unit__c == SBConstants.BusinessUnit_Quest){
                for(SBQQ__QuoteLine__c ql: quote.SBQQ__LineItems__r){
                    if (ql.SBQQ__SegmentIndex__c != null && ql.SBQQ__SegmentIndex__c > 1) {
                        setAsHybridOrderForOracle = true; break;
                    }
                    if (ql.SBQQ__StartDate__c != null && ql.SBQQ__EndDate__c != null) {
                        Integer monthsBetween = ql.SBQQ__StartDate__c.monthsBetween(ql.SBQQ__EndDate__c);
                        // More than 1 year => > 12 months
                        if (monthsBetween > 12) {
                            //setAsHybridOrderForOracle = true; break;
                        }
                    }
                }
            }
            if(setAsHybridOrderForOracle){
                myOrder.Type__c = 'Hybrid';
            }
			if(String.isBlank(myOrder.Type__c)){
				if(myOrder.PSOProductCount__c > 0){
					myOrder.Type__c=GlobalConstant.ORDER_TYPE_PROF_SERVICE;
				}
				else if(myOrder.LicenseProductCount__c > 0){
					myOrder.Type__c=GlobalConstant.ORDER_TYPE_LICENSE;
				}
			}
			
			//Default the oracle order type for web quotes and the other order types SHO, SAAS, Subscription
			if(myOrder.OracleOrderType__c == null || Test.isRunningTest()){
				Map<String, Legal_Entity__mdt> typeMap = Q2CUtility.getOracleOrderTypeMap();
				if (typeMap.containsKey(myOrder.ShipToLegalEntity__c)) {
					System.debug(LoggingLevel.DEBUG, 'OrderTriggerHandler.setOrderStatus : Oracle Order Type = ' + typeMap.get(myOrder.ShipToLegalEntity__c));
					if (myOrder.Type__c == 'Hybrid') {
						myOrder.OracleOrderType__c = typeMap.get(myOrder.ShipToLegalEntity__c).Hybrid_Oracle_Order_Type__c;
					} else {

						myOrder.OracleOrderType__c = typeMap.get(myOrder.ShipToLegalEntity__c).Default_Oracle_Order_Type__c;

						//. Rebills
						if (myOrder.Is_Rebill_Opportunity__c == true && myOrder.Type__c != GlobalConstant.ORDER_TYPE_PROF_SERVICE) {
							String tk = (myOrder.Is_Rebill_With_Delivery__c == true) ? 'Oracle_Order_Type_With_Delivery__c' : 'Oracle_Order_Type_Without_Delivery__c';
							myOrder.OracleOrderType__c = (String)typeMap.get(myOrder.ShipToLegalEntity__c).get(tk);
						}
						
					}
				}else{
					System.debug(LoggingLevel.DEBUG, 'OrderTriggerHandler.setOrderStatus : Default type used');
					myOrder.OracleOrderType__c = GlobalConstant.DEFAULT_ORACLE_ORDER_TYPE;
				}
			}
			
			if (isInsert) {
				myOrder.status = GlobalConstant.ORDER_STATUS_OPEN;
			}
			if (myOrder.Quote_Source__c == 'Web') {
				webQuoteIds.add(myOrder.SBQQ__Quote__c);
				accountIds.add(myOrder.Bill_To_Account__c);
				accountIds.add(myOrder.Ship_To_Account__c);
				accountIds.add(myOrder.End_User_Account__c);
			}
		}
		
		Map<Id, Account> accounts = new Map<Id, Account>();
		
		if (!accountIds.isEmpty()) {
			accounts = new Map<Id, Account>([select Id,Status__c from Account where Id = :accountIds]);
		}
		if (!webQuoteIds.isEmpty()) {
			for (Order myOrder : orders) {
				Account billToAccount = accounts.get(myOrder.Bill_To_Account__c);
				Account shipToAccount = accounts.get(myOrder.Ship_To_Account__c);
				Account endUserToAccount = accounts.get(myOrder.End_User_Account__c);
				
				SBQQ__Quote__c quote = quotes.get(myOrder.SBQQ__Quote__c);
				
				//Prasanti: what about updating standard salesforce fields for billing, ship to and other account details??
				
				if (myOrder.Quote_Source__c == 'Web' && billToAccount != null && quote != null && webOrderEligigbleForBackOffice(billToAccount,shipToAccount,endUserToAccount, myOrder, quote)) {
					myOrder.status = GlobalConstant.ORDER_STATUS_COMPLIANCE_HOLD;
					myOrder.OPOwner__c = Credentials__c.getOrgDefaults().Web_10K_User_Id__c;
					
					System.debug('\n myOrder.status=='+myOrder.status);
					System.debug('\n myOrder.OPOwner__c=='+myOrder.OPOwner__c);
				}
			}
			
		}
		
	}
	
	public static void updateWebQuoteStatus(List<Order> orders) {
		List<SBQQ__Quote__c> quotesToUpdate = new List<SBQQ__Quote__c>();
		Set<Id> quoteIds = new Set<Id>();
		for (Order myOrder : orders) {
			quoteIds.add(myOrder.SBQQ__Quote__c);
		}
		if (!quoteIds.isEmpty()) {
			Map<Id, SBQQ__Quote__c> quoteMap = new Map<Id, SBQQ__Quote__c>([select Id,Quote_Source__c,CurrencyIsoCode,OwnerId,SBQQ__Status__c,SBQQ__SalesRep__c,SBQQ__SalesRep__r.Email from SBQQ__Quote__c where Id = :quoteIds]);
			
			for (Order myOrder : orders) {
				
				SBQQ__Quote__c quote = quoteMap.get(myOrder.SBQQ__Quote__c);
				
				//This logic is for web quote
				if (quote != null && quote.SBQQ__Status__c == '3 - Sent to Customer' && quote.Quote_Source__c == 'Web') {
					quote.SBQQ__Status__c = GlobalConstant.QUOTE_STATUS_CREATED_ORDER;
					myOrder.IsWebOrder__c = true;
					quotesToUpdate.add(quote);
				}
			}
		}
		if (!quotesToUpdate.isEmpty()) {
			update quotesToUpdate;
		}
	}
	
	
	public static void setOpportunityToClosedWon(List<Order> orders) {
		set<Id> oppIds = new Set<Id>();
		for (Order myOrder : orders) {
			If(myOrder.OpportunityId != null){
				oppIds.add(myOrder.OpportunityId);
			}
		}
		List<Opportunity> opportunities = new List<Opportunity>();
		if (!oppIds.isEmpty()) {
			Opportunity opp;
			for (Id oppId : oppIds) {
				opp = new Opportunity(Id = oppId, StageName = '07 - Won & Submitted');
				opportunities.add(opp);
			}
			if (!Test.isRunningTest()) {
				update opportunities;
			}
		}
		
	}
	public static void setOpportunityToBooked(List<Order> orders, Map<Id, Order> oldOrders) {
		set<Id> oppIds = new Set<Id>();
		set<Id> orderIds = new Set<Id>();
		Set<Id> quoteIds = new Set<Id>();
		List<User> CreatedUser = [SELECT Id from user where Name='Quest Integration' LIMIT 1];
		for (Order myOrder : orders) {
			//LDW 7/24/20 Q2C2-1610 - Orders are skipping 10-Completed and going to activated, which isn't setting oppty to booked
			if ((myOrder.Status == '1-Prof. Services Approved' || myOrder.Status == '10-Completed' || myOrder.Status == 'Activated') && myOrder.CreatedById<> CreatedUser[0].Id) {
				oppIds.add(myOrder.OpportunityId);
				quoteIds.add(myOrder.SBQQ__Quote__c);
				orderIds.add(myOrder.Id);
			}
		}
		List<Opportunity> opps;
		if (!oppIds.isEmpty()) {
			opps = [select Id,StageName from Opportunity where ID = :oppIds AND StageName NOT IN ('08 - Closed-Won')];
		}
		
		
		if (opps != null && !opps.isEmpty()) {
			//
			Map<Id, Integer> quoteOrderCount = new Map<Id, Integer>();
			AggregateResult[] groupedResults = [SELECT SBQQ__Quote__c, Count(Id) orderCount FROM Order WHERE SBQQ__Quote__c = :quoteIds AND Status NOT IN('11-Cancelled','Returned') GROUP BY SBQQ__Quote__c];
			String quoteId;
			Integer orderCount;
			for (AggregateResult ar : groupedResults) {
				quoteId = (String) ar.get('SBQQ__Quote__c');
				orderCount = (Integer) ar.get('orderCount');
				
				System.debug('\n SBQQ__Quote__c == ' + ar.get('SBQQ__Quote__c'));
				System.debug('\n Order Count = ' + ar.get('orderCount'));
				quoteOrderCount.put(quoteId, orderCount);
			}
			
			
			//LDW 7/24/20 Q2C2-1610 - Orders are skipping 10-Completed and going to activated, which isn't setting oppty to booked
			Map<Id, Integer> quoteOrderPSOCompleteCount = new Map<Id, Integer>();
			groupedResults = [SELECT SBQQ__Quote__c, Count(Id) orderCount from Order where SBQQ__Quote__c = :quoteIds AND status in ('1-Prof. Services Approved', '10-Completed', 'Activated') GROUP BY SBQQ__Quote__c];
			
			for (AggregateResult ar : groupedResults) {
				quoteId = (String) ar.get('SBQQ__Quote__c');
				orderCount = (Integer) ar.get('orderCount');
				
				System.debug('\n SBQQ__Quote__c == ' + ar.get('SBQQ__Quote__c'));
				System.debug('\n Order Count = ' + ar.get('orderCount'));
				quoteOrderPSOCompleteCount.put(quoteId, orderCount);
			}
			
			Set<Id> quoteWithCompletedOrders = new Set<Id>();
			Set<Id> quoteWithOrders = new Set<Id>();
			
			Integer totalOrderCount = 0;
			Integer totalCompletedOrderCount = 0;
			for (String qId : quoteOrderCount.keySet()) {
				totalOrderCount = quoteOrderCount.get(qId);
				totalCompletedOrderCount = quoteOrderPSOCompleteCount.get(qId);
				if (totalCompletedOrderCount != null && totalOrderCount == totalCompletedOrderCount) {
					quoteWithCompletedOrders.add(qId);
				} else {
					quoteWithOrders.add(qId);
				}
			}
			
			List<Opportunity> opportunities = new List<Opportunity>();
			Opportunity opp;
			
			if (!quoteWithCompletedOrders.isEmpty()) {
				for (SBQQ__Quote__c tQuote : [select Id,SBQQ__Opportunity2__c from SBQQ__Quote__c where Id = :quoteWithCompletedOrders]) {
					opp = new Opportunity(Id = tQuote.SBQQ__Opportunity2__c, StageName = '08 - Closed-Won');
					opportunities.add(opp);
				}
				update opportunities;   
			}
		}
	}
	
	public static void tradeComplianceCheck(List<Order> orders, Map<Id, Order> oldOrders) {
		system.debug('\n tradeComplianceCheck');
		Set<Id> orderIds = new Set<Id>();
		for (Order myOrder : orders) {
			Order oldOrder = oldOrders != null ? oldOrders.get(myOrder.Id) : null;
			//Added the Quote Check to bypass compliance check for Migrated one's
			
			if (((oldOrder!=null && myOrder.status == GlobalConstant.ORDER_STATUS_COMPLIANCE_HOLD && oldOrder.status != GlobalConstant.ORDER_STATUS_COMPLIANCE_HOLD ) || 
				 (oldOrder==null && myOrder.status == GlobalConstant.ORDER_STATUS_COMPLIANCE_HOLD)) && myOrder.SBQQ__Quote__c != null) {
					 orderIds.add(myOrder.Id);
				 }
		}
		if (!orderIds.isEmpty()) {
			if (!System.isBatch() && !System.isFuture()) {
				sendForComplianceCheck(orderIds);
			}
		}
	}
	/*------Method for Auto Payment and Credit Card----------*/
	public static void checkAndUpdateBillingPaymentMethodAndStatusIfPossible(List<Order> orders)
	{   
		Set<Id> accId = new Set<Id>();
		Set<Id> conId = new Set<Id>();
		Set<Id> pmWithConId = new Set<Id>();
		Set<Id> quoteId = new Set<Id>();
		//get all quotes of an order
		for(Order od : orders)
		{
			if(String.isBlank(od.Billing_Payment_Method__c)){
				quoteId.add(od.SBQQ__Quote__c);
			}
		}
		//Get all quotes for which payment method is empty on order
		List<SBQQ__Quote__c> quotes = [Select Id,Bill_To_Account__c,Bill_To_Contact__c,Auto_Payment__c, Billing_Payment_Method__c from SBQQ__Quote__c where Id IN : quoteId AND Auto_Payment__c = true];
		for(SBQQ__Quote__c obQ : quotes)
		{
			accId.add(obQ.Bill_To_Account__c);
			conId.add(obQ.Bill_To_Contact__c);
		}
		//get all payment methods available for contacts and account list
		List<blng__PaymentMethod__c> lstPM = [Select id,Contact__c,blng__Account__c, Is_Default__c 
											  from blng__PaymentMethod__c where 
											  (Contact__c IN : conId AND blng__Account__c IN : accId) 
											  AND blng__PaymentType__c = :GlobalConstant.PAYMENT_METHOD_CREDIT_CARD AND blng__Active__c = true]; 
		Map<String, String> conAccToPMId = new Map<String, String>();
		if(lstPM.size() > 0)
		{
			for(blng__PaymentMethod__c obPM : lstPM)
			{
				if(!conAccToPMId.containsKey(obPM.Contact__c+''+obPM.blng__Account__c) || 
				   obPM.Is_Default__c == true){
					   conAccToPMId.put(obPM.Contact__c+''+obPM.blng__Account__c, obPM.Id);
				   }        
			}
		}
		//Popultae quote id to corresponding payment method, in case it's not empty on quote reuse it else assign from our above query if possible
		Map<String, String> quoteIdToPMId = new Map<String, String>();
		for(SBQQ__Quote__c obQ : quotes)
		{
			if(String.isNotBlank(obQ.Billing_Payment_Method__c)){
				quoteIdToPMId.put(obQ.Id, obQ.Billing_Payment_Method__c);
			}else if(conAccToPMId.containsKey(obQ.Bill_To_Contact__c+''+obQ.Bill_To_Account__c)){
				quoteIdToPMId.put(obQ.Id, conAccToPMId.get(obQ.Bill_To_Contact__c+''+obQ.Bill_To_Account__c));
			}
		}
		for(Order od : orders)
		{
			if(quoteIdToPMId.containsKey(od.SBQQ__Quote__c) && String.isBlank(od.Billing_Payment_Method__c)){
				od.Billing_Payment_Method__c = quoteIdToPMId.get(od.SBQQ__Quote__c);
			}
		}
		checkAndSetNoCCOnFileStatus(orders, null);
	}
	
	
	public static void checkAndSetNoCCOnFileStatus(List<Order> orders, Map<Id, Order> oldOrderMap){
		//Finally set status to No Credit Card on File in case no Payment Method found for Auto Pay orders
		Set<Id> quoteId = new Set<Id>();
		//get all quotes of an order
		for(Order od : orders)
		{
			if(String.isBlank(od.Billing_Payment_Method__c)){
				quoteId.add(od.SBQQ__Quote__c);
			}
		}
		
		for(Order od : orders)
		{
			if(GlobalConstant.ORDER_STATUS_OPEN.equalsIgnoreCase(od.Status) && (od.Type__c == GlobalConstant.ORDER_TYPE_SAAS || od.Type__c == GlobalConstant.ORDER_TYPE_SHO || 
																				od.Type__c == GlobalConstant.ORDER_TYPE_SUB ||  od.Type__c == GlobalConstant.ORDER_TYPE_HYBRID)){
																					if(String.isBlank(od.Billing_Payment_Method__c) && 
																					   od.Auto_Payment__c == true){
																						   od.Status = GlobalConstant.ORDER_STATUS_NO_CREDIT_CARD_ON_FILE;
																					   }else{
																						   //Setting status to compliance hold after couple mins 
																						   od.Set_To_Compliance_Hold_On__c = (DateTime.now()).addHours(-1).addMinutes(2);
																						   //od.Status = GlobalConstant.ORDER_STATUS_COMPLIANCE_HOLD;
																					   }
																				}
		}
	}
	
	/**
	 * Licence Order Activation
	 */
	public static void activateOrder(List<Order> orders, Map<Id, Order> oldOrders){
		set<Id> orderIdsToContract = new set<ID>();
		setOpportunityToBooked(orders,oldOrders);
		Map<ID,Schema.RecordTypeInfo> orderRtMap = Order.sObjectType.getDescribe().getRecordTypeInfosById();    
		System.debug('OrderTriggerHandler.activateOrder');
		for(Order newOrder : orders){
			Order oldorder = oldOrders.get(newOrder.Id);
			
			if (oldorder.Status != GlobalConstant.ORDER_STATUS_ACTIVATED) {
				if(orderRtMap.get(oldorder.recordtypeid).getName() == GlobalConstant.ORDER_RT_HYBRID && 
				   (newOrder.Status != oldorder.Status && newOrder.Status == GlobalConstant.ORDER_STATUS_SUBMISSION_COMPLETED)) {
				
					system.debug('OrderTriggerHandler.activateOrder hybrid :: '+newOrder);
					newOrder.Status=GlobalConstant.ORDER_STATUS_ACTIVATED;
					orderIdsToContract.add(newOrder.Id);
					   
				} else if(orderRtMap.get(oldorder.recordtypeid).getName() != GlobalConstant.ORDER_RT_SHO){
					if(newOrder.Status != oldorder.Status && newOrder.Status == GlobalConstant.ORDER_STATUS_COMPLETED){
						newOrder.Status=GlobalConstant.ORDER_STATUS_ACTIVATED;                
						newOrder.Fulfillment_complete_flag__c=true;
						system.debug('OrderTriggerHandler.activateOrder: On Prem Order Activation: '+newOrder);
						orderIdsToContract.add(newOrder.Id);
					}
				}
			}
			
			System.debug(LoggingLevel.DEBUG, 'OrderTriggerHandler.activateOrder :: order.status' + newOrder.Status);
		}
		
		// queue contracting jobs
		OrderTriggerHandler.queueContracting(orderIdsToContract);
	}

	public static void validateOracleOrderType(List<Order> orders, Map<Id, Order> oldOrders) {
		Set<Id> orderIds = new Set<Id>();
		Set<Id> quoteIds = new Set<Id>();
		for (Order myOrder : orders) {
			Order oldOrder = oldOrders.get(myOrder.Id);
			String newOrderType = myOrder.OracleOrderType__c;
			String oldOrderType = oldOrder.OracleOrderType__c;
			String newOrderTypePrefix = newOrderType != null ? newOrderType.substringBefore('-') : '';
			String oldOrderTypePrefix = oldOrderType != null ? oldOrderType.substringBefore('-') : '';
			
			if (oldOrder != null &&
				oldOrderTypePrefix != '' &&
				myOrder.OracleOrderType__c != oldOrder.OracleOrderType__c &&
				newOrderTypePrefix != oldOrderTypePrefix) {
					
					//quoteIds.add(myOrder.SBQQ__Quote__c);
					myOrder.addError(Label.Oracle_Order_Type_Valid);
				}
			if(myOrder.OracleOrderType__c == null && myOrder.Quote_Source__c != 'Web'){
				//myOrder.addError(Label.Oracle_Order_Type_Required_Submit_Oracle);
			}
			
		}
		
	}
	
	public static void populateFieldsFromQuote(List<Order> orders, Map<Id, Order> oldOrders) {
		
		System.debug(LoggingLevel.DEBUG, 'OrderTriggerHandler.populateFieldsFromQuote :: Trigger.IsUpdate' + Trigger.IsUpdate);
		
		Set<Id> quoteIds = new Set<Id>();
		Set<Id> allQuoteIds = new Set<Id>();
		for (Order myOrder : orders) {
			If(myOrder.OpportunityId != null) {  
				allQuoteIds.add(myOrder.SBQQ__Quote__c);
				if (myOrder.Sales_Rep_Email__c == null) {
					quoteIds.add(myOrder.SBQQ__Quote__c);
				}
			}
		}
		if (!allQuoteIds.isEmpty()) {
			Map<Id, SBQQ__Quote__c> quoteMap = new Map<Id, SBQQ__Quote__c>([select Id,Order_Fulfillment_Type__c,Billing_Payment_Method__c,Billing_Batch__c,SBQQ__Type__c,BillingDayOfMonth__c,Align_Bill_Date_with_Orig_Order__c,
																			Bill_To_Account__r.BillingState,Estimated_Tax__c,Internal_Comment__c,Total_with_Tax__c,Quote_Comments__c,
																			Business_Unit__c,OwnerId,SBQQ__PriceBook__c,SBQQ__SalesRep__c,SBQQ__SalesRep__r.Email,Bill_To_Contact__c,
																			Payment_Method__c,SBQQ__PaymentTerms__c,Ship_To_Account__c,SBQQ__BillingState__c,Auto_Payment__c 
																			FROM SBQQ__Quote__c WHERE Id = :allQuoteIds]);
			
			for (Order myOrder : orders) {
				
				Order oldOrder = oldOrders != null ? oldOrders.get(myOrder.Id) : null;
				if(oldOrder == null || (myOrder.Status != oldOrder.Status && (myOrder.Status==GlobalConstant.ORDER_STATUS_RECEIVED_BY_OP))) {
					system.debug('OrderTriggerHandler::populateFieldsFromQuote::OPOwner__c: '+myOrder.OPOwner__c);
					if(myOrder.OPOwner__c != Credentials__c.getOrgDefaults().Web_10K_User_Id__c)
						myOrder.OPOwner__c = UserInfo.getUserId();
				}
				
				SBQQ__Quote__c quote = quoteMap.get(myOrder.SBQQ__Quote__c);
				
				String billtoStateCode = (quote.Bill_To_Account__r.BillingState != null) ? quote.Bill_To_Account__r.BillingState.left(10) : '';
				
				if (quote != null) {
					myOrder.Total_Tax__c = quote.Estimated_Tax__c;
					myOrder.Total_with_Tax__c = quote.Total_with_Tax__c;
					
					if (Trigger.isInsert) 
						myOrder.Quote_Comments__c=  quote.Quote_Comments__c;
					
					myOrder.Bill_To_State_Code__c= billtoStateCode;
					myOrder.BillingState__c= quote.SBQQ__BillingState__c;
					myOrder.Payment_Method__c=  quote.Payment_Method__c;
					myOrder.PaymentTerms__c=  quote.SBQQ__PaymentTerms__c;
					myOrder.Business_Unit__c=  OrderTriggerHandler.mapQuoteBussinessUnit(quote.Business_Unit__c);
					myOrder.Ship_To_Account__c=  quote.Ship_To_Account__c;
					myOrder.Bill_To_Contact__c=  quote.Bill_To_Contact__c;
					myOrder.BillToContactId=quote.Bill_To_Contact__c;
					myOrder.Internal_Comment__c=quote.Internal_Comment__c;
					
					//Added To generate Bill To Address Invoices
					myOrder.blng__BillingAccount__c = quote.Bill_To_Account__c;
					myOrder.Type__c = quote.Order_Fulfillment_Type__c;
					
					if(quoteIds.contains(quote.Id)){
						myOrder.Sales_Rep_Email__c = quote.SBQQ__SalesRep__c != null ? quote.SBQQ__SalesRep__r.Email : myOrder.Sales_Rep_Email__c;
						myOrder.PriceBook__c = quote.SBQQ__PriceBook__c;
					}
					
				}
			}
		}
	}
	
	/**
* Transform business unit value to the values required by siebel/oracle
*/
	public static string mapQuoteBussinessUnit(String bu) {
		
		if (bu == 'One Identity')
			bu = 'OneIdentity';
		
		return bu;
	}
	
	@future(callout=true)
	public static void sendForComplianceCheck(Set<Id> orderIds) {
		
		List<Order> orders = [SELECT Id, TEC_Sent_Date__c, TEC_Screen_Date__c, Compliance_Checked__c, Customer_Interfaced__c, Status, Type__c 
							  FROM Order WHERE Id=:orderIds];
		
		TradeComplianceResponse tradeComplianceResponse;
		
		Set<Id> submitOrders = new Set<Id>();
		
		for (Order myOrder : orders) {
			myOrder.TEC_Sent_Date__c= system.now();
			
			tradeComplianceResponse = GetTradeComplianceInfo.GetTradeComplianceDetails(myOrder.Id);
			
			myOrder.TEC_Screen_Date__c = system.now();
			System.debug('\n tradeComplianceResponse==' + tradeComplianceResponse);
			
			Boolean isCompliancePassed = false;
			if (tradeComplianceResponse.statusCode == 200){
				JSONParser parser = JSON.createParser(tradeComplianceResponse.message);
				while (parser.nextToken() != null) {
					if ((parser.getCurrentToken() == JSONToken.FIELD_NAME) && (parser.getText() == 'OrderIsOpen')) {
						parser.nextToken();
						isCompliancePassed=parser.getBooleanValue();
						system.debug('-GK-OrderIsOpen from trade compliance check value is='+ isCompliancePassed);
					}
				}
			}
			
			if (isCompliancePassed) {
				System.debug('tradeComplianceResponse.statusCode== SUCCESS');
				
				myOrder.Compliance_Checked__c = true;
				System.debug('OrderTriggerHandler.sendForComplianceCheck :: Customer_Interfaced__c = '+myOrder.Customer_Interfaced__c);
				submitOrders.add(myOrder.Id);
			} else {
				myOrder.Status=GlobalConstant.ORDER_STATUS_COMPLIANCE_FAILED;
			}
			
			System.debug('myOrder.Customer_Interfaced__c = ' + myOrder.Customer_Interfaced__c);
			System.debug('myOrder.Compliance_Checked__c = ' + myOrder.Compliance_Checked__c);
		}
		
		try {
			System.debug('OrderTriggerHandler.sendForComplianceCheck :: update orders = ' + orders);
			update orders;
		} catch (DmlException ex) {
			System.debug(LoggingLevel.DEBUG, 'OrderTriggerHandler.sendForComplianceCheck :: DmlException ex = ' + ex.getMessage());
		}
		
	}
	
	/**
	 * Called when the order is in compliance hold/failed
	 * - ensure that the order waits for compliance and interface before moving forward
	 */
	public static void checkCompliancePassed(List<Order> orders, Map<Id, Order> oldOrders) {
		System.debug('\n checkCompliancePassed');
		Set<Id> orderIds = new Set<Id>();
		
		for (Order ord : orders) {
			Order old = oldOrders != null ? oldOrders.get(ord.Id) : null;
			
			Boolean passed = ord.Compliance_Checked__c;
			Boolean interfaced = ord.Customer_Interfaced__c;
			Boolean prevPassed = old.Compliance_Checked__c;
			Boolean prevInterfaced = old.Customer_Interfaced__c;
			
			System.debug('ord.Id = ' + ord.Customer_Interfaced__c);
			System.debug('ord.Customer_Interfaced__c = ' + ord.Customer_Interfaced__c);
			System.debug('ord.Compliance_Checked__c = ' + ord.Compliance_Checked__c);
			
			if ((ord.Status == GlobalConstant.ORDER_STATUS_COMPLIANCE_HOLD || ord.Status == GlobalConstant.ORDER_STATUS_COMPLIANCE_FAILED)){
				
				if((prevPassed==false && prevInterfaced == false && passed==true && interfaced==true) || 
					(passed==true && interfaced==true && prevInterfaced == false) || 
				   (interfaced==true && prevPassed==false && passed == true)){
					   ord.Status = OrderTriggerHandler.complianceHoldMapNextStatus(ord);
				   }
			}
		}
	}
	
	public static String complianceHoldMapNextStatus(Order o) {
		String status;
		System.debug('OrderTriggerHandler.complianceHoldMapNextStatus :: o.Hardware_Fulfillment_Required__c = ' + o.Hardware_Fulfillment_Required__c);

		if(o.Type__c == GlobalConstant.ORDER_TYPE_PROF_SERVICE) {
			status = GlobalConstant.ORDER_STATUS_PROF_SERV_APPROVED;
		} else if(o.Type__c == GlobalConstant.ORDER_TYPE_SAAS || o.Type__c == GlobalConstant.ORDER_TYPE_SHO || o.Type__c == GlobalConstant.ORDER_TYPE_SUB ||  o.Type__c == GlobalConstant.ORDER_TYPE_HYBRID) {
			status = GlobalConstant.ORDER_STATUS_READY_FOR_FULFILLMENT;
		} else {
			status = GlobalConstant.ORDER_STATUS_SUBMIT_TO_ORACLE;
		}
		System.debug('OrderTriggerHandler.complianceHoldMapNextStatus :: Status = ' + status);

		return status;
	}
	
	public static boolean isPaymentMethodCCOrBillMe(SBQQ__Quote__c quote) {
		boolean retVal = false;
		String wQuoteNumber = 'W'+quote.Name;
		if (quote.PO_Number__c != null && (quote.PO_Number__c.containsIgnoreCase('Bill Me') ||
										   (quote.SBQQ__PaymentTerms__c =='Credit Card' && quote.PO_Number__c.containsIgnoreCase(wQuoteNumber)))
		   ) {
			   retVal = true;
		   }
		return retVal;
	}
	public static boolean isPaymentMethodBillMe(SBQQ__Quote__c quote) {
		boolean retVal = false;
		String wQuoteNumber = 'W'+quote.Name;
		if (quote.PO_Number__c != null && quote.PO_Number__c.containsIgnoreCase('Bill Me')) {
			retVal = true;
		}
		return retVal;
	}
	public static boolean isPaymentMethodCC(SBQQ__Quote__c quote) {
		boolean retVal = false;
		String wQuoteNumber = 'W'+quote.Name;
		if (
			quote.PO_Number__c != null && (quote.SBQQ__PaymentTerms__c =='Credit Card' && quote.PO_Number__c.containsIgnoreCase(wQuoteNumber))
		) {
			retVal = true;
		}
		return retVal;
	}
	
	public static boolean isPaymentLt10000(SBQQ__Quote__c quote, Order order) {
		boolean retVal = false;
		System.debug('\n 11 order='+order);
		System.debug('\n 11 order.TotalAmount='+order.TotalAmount);
		if (order != null && order.TotalAmount <= 10000) {
			System.debug('\n order.TotalAmount='+order.TotalAmount);
			retVal = true;
		}
		return retVal;
	}
	
	/** 
	 * Quote is in Order Created status.
	 * Order(s) created from quote.
	 * 1. Accounts are approved by Data Quality
	 * 2. Payment method is not ‘Purchase Order’
	 * 3. Payment method is ‘Credit Card’ and order value is less than or equal to 10K USD.
	 * 4. There is no PSO required product on the order.
	 * 5. There are no professional services products on the order.
	 * 6. Payment terms are Net 30.
	 * 7. Payment terms are not Net 30 but are approved.
	*/
	public static boolean webOrderEligigbleForBackOffice(Account billToAccount,Account shipToAccount,Account endToAccount, Order order, SBQQ__Quote__c quote) {
		boolean retVal = false;
		
		boolean billToApproved = billToAccount != null &&  (billToAccount.Status__c =='Approved' || billToAccount.Status__c =='Interfaced') ? true: false;
		billToApproved = billToApproved == false && billToAccount == null ? true : billToApproved;
		
		boolean shipToApproved = shipToAccount != null && (shipToAccount.Status__c =='Approved' || shipToAccount.Status__c =='Interfaced') ? true: false;
		shipToApproved = shipToApproved == false && shipToAccount == null ? true : shipToApproved;
		
		boolean endToApproved = endToAccount != null && (endToAccount.Status__c =='Approved' || endToAccount.Status__c =='Interfaced') ? true: false;
		endToApproved = endToApproved == false && endToAccount == null ? true : endToApproved;
		System.debug('\n billToApproved='+billToApproved);
		System.debug('\n shipToApproved='+shipToApproved);
		System.debug('\n endToApproved='+endToApproved);
		System.debug('\n order.Quote_Source__c='+order.Quote_Source__c);
		System.debug('\n order.PSOProductCount__c='+order.PSOProductCount__c);
		System.debug('\n order.PSO_Required_Count__c='+order.PSO_Required_Count__c);
		System.debug('\n isPaymentMethodCCOrBillMe(quote)='+ isPaymentMethodCCOrBillMe(quote));
		System.debug('\n isPaymentLt10000='+isPaymentLt10000(quote, order));
		
		
		if ((billToApproved && shipToApproved && endToApproved) &&
			order.Quote_Source__c == 'Web' &&
			order.PSOProductCount__c < 1 &&
			isPaymentMethodCCOrBillMe(quote) &&
			isPaymentLt10000(quote, order) &&
			order.PSO_Required_Count__c < 1 &&
			((isPaymentMethodBillMe(quote) &&  quote.SBQQ__PaymentTerms__c =='Net 30') || isPaymentMethodCC(quote))) 
		{
			//TODO add logic for PSO and Payment method check
			
			retVal = true;
		}
		
		return retVal;
	}
	/**
	 * Create OE Order Case when license orders are created and run case assignment rules
	 */
	public static void createOEOrderCase(List<Order> orders, Map<Id, Order> oldOrder) {
		//Trigger.new[0].addError('nope');
		System.debug(LoggingLevel.DEBUG, 'OrderTriggerHandler.createOEOrderCase :: orders = ' + orders);
		
		Map<String, String> regionMap = new Map<String,String>{
			'APJ' => 'APAC',
				'EMEA' => 'EMEA',
				'LATAM' => 'LATAM',
				'NAM' => 'NOAM',
				'Unspecified' => 'NOAM'
				};
					
					RecordType rt = [SELECT Id FROM RecordType WHERE SobjectType='Case' AND DeveloperName='OE_Order'];
		
		// Get all new license orders
		List<Order> filtered = new List<Order>();
		
		for (Order o: orders) {
			if(o.Type__c == 'License' && oldOrder.get(o.Id) != null && oldOrder.get(o.Id).Type__c != 'License')
				filtered.add(o);
		}
		
		if (filtered.size() > 0) {
			
			List<Case> oeCases = new List<Case>();
			
			AssignmentRule ar = [SELECT Id FROM AssignmentRule WHERE SobjectType = 'Case' AND Active = true LIMIT 1];
			Database.DMLOptions ops = new Database.DMLOptions();
			ops.assignmentRuleHeader.assignmentRuleId= ar.id;
			
			
			for (Order o: filtered) {
				Case oeCase = new Case(
					Status = 'New',
					Subject = 'Order ' + o.OrderNumber + ' ready for processing',
					Region__c = regionMap.get((o.End_User_Region__c == null ? 'Unspecified' : o.End_User_Region__c)),
					Order__c = o.Id,
					Order_Number__c = o.OrderNumber,
					Order_Value__c = o.TotalAmount,
					Opportunity__c = o.OpportunityId,
					Quote__c = o.SBQQ__Quote__c,
					RecordTypeId=rt.Id
				);
				
				System.debug(LoggingLevel.DEBUG, 'OrderTriggerHandler.createOEOrderCase :: oeCase = ' + oeCase);
				
				oeCase.setOptions(ops);
				
				oeCases.add(oeCase);
			} 
			
			System.debug(LoggingLevel.DEBUG, 'OrderTriggerHandler.createOEOrderCase :: oeCases = ' + oeCases);
			
			if (oeCases.size() > 0) {
				insert oeCases;
			}   
		}
	}
	
	public static void setOrderStatusAfterInsert(List<Order> orders, Map<Id, Order> oldOrders) {
		Set<Id> webOrderIds = new Set<Id>();
		Set<Id> quoteIds = new Set<Id>();
		Set<Id> accountIds = new Set<Id>();
		
		for (Order myOrder : orders) {
			if (myOrder.Quote_Source__c == 'Web') {
				webOrderIds.add(myOrder.Id);
				quoteIds.add(myOrder.SBQQ__Quote__c);
				accountIds.add(myOrder.Bill_To_Account__c);
				accountIds.add(myOrder.Ship_To_Account__c);
				accountIds.add(myOrder.End_User_Account__c);
			}    
		}
		
		if(!webOrderIds.isEmpty()){
			System.debug('\n processWebOrder');
			processWebOrder(accountIds,quoteIds,webOrderIds);
		}
		
	}
	
	@future(callout=true)
	public static void processWebOrder(Set<Id> accountIds, Set<Id> quoteIds, Set<Id> orderIds){
		
		System.debug('\n after insert processWebOrder');
		Set<Id> submitOrders = new Set<Id>();
		Map<Id, Account> accounts = new Map<Id, Account>();
		List<Order> ordersToUpdate = new List<Order>();
		if (!accountIds.isEmpty()) {
			accounts = new Map<Id, Account>([select Id,Status__c from Account where Id = :accountIds]);
		}
		if (!quoteIds.isEmpty()) {
			Map<Id, SBQQ__Quote__c> quotes = new Map<Id, SBQQ__Quote__c>([select Id,Name,Quote_Source__c,Payment_Terms__c,PO_Number__c,Payment_Method__c,SBQQ__PaymentTerms__c from SBQQ__Quote__c where Id = :quoteIds]);
			List<Order> orders = [select Id,Type__c,SBQQ__Quote__c,status,Bill_To_Account__c,Ship_To_Account__c,End_User_Account__c,OPOwner__c,Quote_Source__c,PSOProductCount__c,PSO_Required_Count__c,TotalAmount from Order where Id=:orderIds];          
			for (Order myOrder : orders) {
				Account billToAccount = accounts.get(myOrder.Bill_To_Account__c);
				Account shipToAccount = accounts.get(myOrder.Ship_To_Account__c);
				Account endUserToAccount = accounts.get(myOrder.End_User_Account__c);
				
				SBQQ__Quote__c quote = quotes.get(myOrder.SBQQ__Quote__c);
				
				if (myOrder.Quote_Source__c == 'Web' && billToAccount != null && quote != null && webOrderEligigbleForBackOffice(billToAccount,shipToAccount,endUserToAccount, myOrder, quote)) {
					myOrder.status = GlobalConstant.ORDER_STATUS_COMPLIANCE_HOLD;
					myOrder.OPOwner__c = Credentials__c.getOrgDefaults().Web_10K_User_Id__c;
					
					System.debug('\n myOrder.status=='+myOrder.status);
					System.debug('\n myOrder.OPOwner__c=='+myOrder.OPOwner__c);
					
					Set<Id> corderId = new set<ID>();
					corderId.add(myOrder.Id);
					
					TradeComplianceResponse tradeComplianceResponse = GetTradeComplianceInfo.GetTradeComplianceDetails(myOrder.Id);
					System.debug('\n tradeComplianceResponse==' + tradeComplianceResponse);
					//GK code start
					
					Boolean isCompliancePassed = false;
					if (tradeComplianceResponse.statusCode == 200){
						JSONParser parser = JSON.createParser(tradeComplianceResponse.message);
						while (parser.nextToken() != null) {
							if ((parser.getCurrentToken() == JSONToken.FIELD_NAME) && (parser.getText() == 'OrderIsOpen')) {
								parser.nextToken();
								isCompliancePassed=parser.getBooleanValue();
								system.debug('-GK-OrderIsOpen from trade compliance check value is='+ isCompliancePassed);
							}
						}
					}
					//GK code end                    
					if (tradeComplianceResponse.statusCode == 200 && isCompliancePassed) {
						System.debug('\n tradeComplianceResponse.statusCode== SUCCESS');
						myOrder.Compliance_Checked__c = true;
						if(myOrder.Customer_Interfaced__c){
							if(myOrder.Type__c == GlobalConstant.ORDER_TYPE_PROF_SERVICE){
								myOrder.Status = GlobalConstant.ORDER_STATUS_PROF_SERV_APPROVED;
							}else if(myOrder.Type__c == GlobalConstant.ORDER_TYPE_SAAS || myOrder.Type__c == GlobalConstant.ORDER_TYPE_SHO || 
									 myOrder.Type__c == GlobalConstant.ORDER_TYPE_SUB ||  myOrder.Type__c == GlobalConstant.ORDER_TYPE_HYBRID){
										 myOrder.Status = GlobalConstant.ORDER_STATUS_READY_FOR_FULFILLMENT;
									 }else{
										 myOrder.Status = GlobalConstant.ORDER_STATUS_SUBMIT_TO_ORACLE;
									 }
						}else{
							myOrder.Status = GlobalConstant.ORDER_STATUS_OPEN;
						}
						submitOrders.add(myOrder.Id);
					} else {
						myOrder.status = GlobalConstant.ORDER_STATUS_COMPLIANCE_FAILED;
					}
					System.debug('\n myOrder.status==' + myOrder.status);
					
					ordersToUpdate.add(myOrder);
				}
			}
		}
		System.debug('\n ordersToUpdate=='+ordersToUpdate);
		if(!ordersToUpdate.isEmpty()){
			try {
				// dont call when in future
				update ordersToUpdate;
			} catch (DmlException ex) {
				System.debug(LoggingLevel.DEBUG, 'OrderTriggerHandler.processWebOrder :: DmlException ex = ' + ex.getMessage());
			}
		}
		
	}
	
	public static void updatechilditems(List<Order> orders, Map<Id, Order> oldOrders){
		set<Id> orderIds = new set<Id>();
		for(order oi: orders)
			orderIds.add(oi.Id);
		system.debug('GK: to be updated order:'+orderIds);
		if(orderIds.size()>0)
			updateOrderItemLineNumbers(orderIds);
	}
	
	@future(callout=true)
	public static void updateOrderItemLineNumbers(set<Id> ordIds) {
		Integer lnum =1; 
		List<OrderItem> ordItems = new List<OrderItem>();
		system.debug('GK: into updateOrderItemLineNumbers');
		for (Id myOrder : ordIds) {
			system.debug('GK: inside Order for loop'+myOrder);
			Id ordId = myOrder;
			for(OrderItem childs :[select id,Quote_Line_Type__c,Product2.ProductCode,PricebookEntry.Product2.Product_Type__c,PricebookEntry.Product2.Product_Type2__c, InterfaceToORacle__c,Order_Item_Number__c,Line_Number__c,Custom_Subscription_Term__c,SBQQ__RequiredBy__c,SBQQ__ContractAction__c,SBQQ__QuoteLine__r.SBQQ__Renewal__c from orderitem where orderId =:ordId Order by External_Line_Number__c ASC, SBQQ__QuoteLine__r.SBQQ__SegmentIndex__c ASC] )  {
				system.debug('GK: - id:'+ childs.Id +',Quote Line Type: '+ childs.Quote_Line_Type__c+', Product Type : '+ childs.PricebookEntry.Product2.Product_Type2__c +', subscription term: '+childs.Custom_Subscription_Term__c + ', SBQQ__ContractAction__c is: '+childs.SBQQ__ContractAction__c);   
				
				string oiProductType ='';
				if((childs.PricebookEntry.Product2.Product_Type2__c=='' || childs.PricebookEntry.Product2.Product_Type2__c== null) && (childs.PricebookEntry.Product2.Product_Type__c != NULL && childs.PricebookEntry.Product2.Product_Type__c != ''))
					oiProductType = childs.PricebookEntry.Product2.Product_Type__c;
				else
					oiProductType = childs.PricebookEntry.Product2.Product_Type2__c;
				
				if(!(childs.Quote_Line_Type__c == 'Maintenance' )&&
				   !(childs.SBQQ__ContractAction__c == 'Renew' && ((oiProductType=='LICENSE ONLY' || oiProductType=='LICENSE/PPM' || oiProductType=='LICENSE/MAINTENANCE' || oiProductType=='HARDWARE') && childs.SBQQ__QuoteLine__r.SBQQ__Renewal__c)) &&
				   !(childs.Product2.ProductCode == 'GENERIC-CONTRACT-SKU')
				  ){       
					  childs.Order_Item_Number__c = lnum;
					  lnum+=1;
					  ordItems.add(childs);
					  system.debug('GK: - id:'+ childs.Id + ', Product Type : '+ childs.PricebookEntry.Product2.Product_Type2__c +', Quote_Line_Type__c: '+childs.Quote_Line_Type__c +', Line number: '+childs.Order_Item_Number__c + ', SBQQ__ContractAction__c is: '+childs.SBQQ__ContractAction__c);
				  }
				else
				{
					childs.InterfaceToORacle__c=false;
					ordItems.add(childs);
				}
			}
			lnum =1;
		}
		
		system.debug('GK: order items to be updated: '+ ordItems);
		if(ordItems.size() > 0)
			update ordItems;
	}
	
	public static void createEntitlementsOnUpdate(List<Order> orders, Map<Id, Order> oldOrders) {
		Set<String> selectedOrders = new Set<String>();
		for(Order order: orders){
			Order oldOrder = oldOrders.get(order.Id);
			if(oldOrder != null && (
				(
					GlobalConstant.ORDER_STATUS_READY_FOR_FULFILLMENT.equalsIgnoreCase(order.Status) &&
					!GlobalConstant.ORDER_STATUS_READY_FOR_FULFILLMENT.equalsIgnoreCase(oldOrder.Status)
				)
			)){
				selectedOrders.add(order.Id);
			}
		}
		if (selectedOrders.size() > 0)
			provisionTenants(JSON.serialize(selectedOrders));
	}
	
	//created by Ram Induri for CRMEHMT-307
	public static void updateOrderOnProductSalesCred(List<Order> orders) {
		Map<Id,Id> quoteOrdersIdMaps = new Map<Id,Id>();
		for(Order ord : orders){
			if(ord.SBQQ__Quote__c != null){
				quoteOrdersIdMaps.put(ord.SBQQ__Quote__c,ord.Id);
			}
		}
		if(quoteOrdersIdMaps.size() > 0)
		{
			List<Product_Sales_Credit__c> productSalesCredits = [select id , Order__c, Quote__c  from Product_Sales_Credit__c where Quote__c in: quoteOrdersIdMaps.keyset()];
			
			for(Product_Sales_Credit__c productSalesCredit : productSalesCredits)
			{
				if(quoteOrdersIdMaps.containskey(productSalesCredit.Quote__C))
				{
					productSalesCredit.Order__c = quoteOrdersIdMaps.get(productSalesCredit.Quote__C);
				}
			}
			if(productSalesCredits.size()>0)
				database.update(productSalesCredits,false);
			
		}
		
		
	}
	public static void createEntitlements(List<Order> orders, Map<Id, Order> newOrders) {
		Set<String> selectedOrders = new Set<String>();
		for (Id newOrderId : newOrders.keySet()) {
			Order cOrder = (Order)newOrders.get(newOrderId);
			String poNumber = '';
			if (!String.isBlank(cOrder.PO_Number__c)) {
				poNumber = cOrder.PO_Number__c;                
			}
			System.debug('OrderTriggerHandler: createEntitlements: orderId ' + newOrderId + ' , PO # ' + poNumber);
			if (!poNumber.equalsIgnoreCase(SBSettingsHelper.fetchSBConstant(SBConstants.AUTO_RENEWAL_CUSTOM_METADATA_MODULE).get(SBConstants.AUTO_RENEWAL_QUOTE_PO))
				&& (!GlobalConstant.ORDER_TYPES_SAAS_HYBRID_SUB.contains(cOrder.Type__c) || GlobalConstant.ORDER_STATUS_READY_FOR_FULFILLMENT.equalsIgnoreCase(cOrder.Status))) {
					selectedOrders.add(newOrderId);
				}
		}
		if (selectedOrders.size() > 0) {
			provisionTenants(JSON.serialize(selectedOrders)); 
		}
	}
	
	//@future
	public static void provisionTenants(String jsonOrderIds) {
		Set<Id> orderIds = (Set<Id>) JSON.deserialize(jsonOrderIds, Set<Id>.class);
		String channelPlatform = SBEntitlementConstants.ENTITLEMENT_CHANNEL_PLATFORM_CPQ;
		for (Id orderId : orderIds) {
			System.debug('OrderTriggerHandler: createEntitlements: process order '+ orderId);
			try{
				List<Entitlement> entList = SBEntitlementService.createEntitlements(orderId, channelPlatform);
				System.debug('OrderTriggerHandler: createEntitlements: entitlements created '+ entList);
			}catch(Exception e){
				System.debug('OrderTriggerHandler: createEntitlements: exception '+ e.getMessage());
				System.debug('OrderTriggerHandler: createEntitlements: exception line '+ e.getLineNumber());
				System.enqueueJob(new SBEntitlementCreateTenantQueue(orderId, channelPlatform));
			}
		}
	}
	
	public static void sendNoCreditCardReminders(List<Order> orders, Map<Id, Order> oldOrders){
		List<String> finalOrders = new List<String>();
		for (Order cOrder : orders) {
			Order orderOld = null;
			if(oldOrders != null && oldOrders.containsKey(cOrder.Id)){
				orderOld = (Order)oldOrders.get(cOrder.Id);
			}
			if(cOrder.Status == GlobalConstant.ORDER_STATUS_NO_CREDIT_CARD_ON_FILE && 
			   (orderOld == null || cOrder.Status != orderOld.Status)){
				   finalOrders.add(cOrder.Id);
			   }
		}
		if(finalOrders.size() > 0){
			OrderEmailNotificationHelper.emailForNoPaymentMethod(finalOrders);
		}
	}
	
	public static void updateELASubsumedAssets(List<Order> orders) {
		for (Order myOrder : orders) {
			subsumeAssets(myOrder.Id);
		}
	}
	
	@future(callout=true)
	public static void subsumeAssets(String orderId) {
		System.debug('OrderTriggerHandler: subsumeAssets: process order '+ orderId);
		SBAssetService.subsumeAssets(orderId);
		System.debug('OrderTriggerHandler: subsumedAssets');
	}
	
	public static void updateOrderContractAmendmentStartDate(List<Order> orders){
		System.debug('OrderTriggerHandler: updateOrderContractAmendmentStartDate: orders: '+ orders);
		PRVEntitlementHelper.updateOrderContractAmendmentStartDate(orders);
	}
	
	public static void sendOrderConfirmationEmail(List<Order> orders){
		List<String> orderIds = new List<String>();
		for(Order order: orders){
			if(GlobalConstant.ORDER_STATUS_ACTIVATED.equalsIgnoreCase(order.Status))
			{
				orderIds.add(order.Id);
			}
		}
		sendOrderConfirmationEmailFuture(orderIds);
	}
	
	public static void sendOrderConfirmationEmailupdate(List<Order> orders,Map<id,Order> oldmap){
		List<String> orderIds = new List<String>();
		for(Order order: orders){
			system.debug('Quote'+order.Quote_Type__c);
			system.debug('Quote'+order.Status);
			system.debug('Quote'+oldmap.get(order.id).Status);
			if(GlobalConstant.ORDER_STATUS_ACTIVATED.equalsIgnoreCase(order.Status) && 
			   !GlobalConstant.ORDER_STATUS_ACTIVATED.equalsIgnoreCase(oldmap.get(order.id).Status))
			{
				orderIds.add(order.Id);
			}
		}
		if(system.isFuture() || system.isBatch()){
			sendOrderConfirmationEmailwithoutFuture(orderIds);        
		}else{
			sendOrderConfirmationEmailFuture(orderIds);
		}
	}
	
	@future(callout=true)
	public static void sendOrderConfirmationEmailFuture(List<String> orderIds){
		OrderConfirmationEmailNotification.emailSenderNotification(orderIds);
	}
	
	
	public static void sendOrderConfirmationEmailwithoutFuture(List<String> orderIds){
		OrderConfirmationEmailNotification.emailSenderNotification(orderIds);
	}
	
	/**
* Load all an objects record types into a map
* @param String obj
* @return Map<String, RecordType>
*/
	public static Map<String, RecordType> getRecordTypesByName(String obj) {
		List<RecordType> rtList = [SELECT Id, Name, DeveloperName
								   FROM RecordType
								   WHERE SobjectType = :obj];
		
		Map<String, RecordType> rtMap = new Map<String, RecordType>();
		for(RecordType rt : rtList)
			rtMap.put(rt.Name, rt);
		
		return rtMap;
	}
	
	public static void sendPaymentUpdateCal(List<Order> orders, Map<Id, Order> oldOrders){
		for (Order cOrder : orders) {
			Order orderOld = null;
			if(oldOrders != null && oldOrders.containsKey(cOrder.Id)){
				orderOld = (Order)oldOrders.get(cOrder.Id);
			}
			if((cOrder.Billing_Payment_Method__c !=  null && cOrder.Billing_Payment_Method__c != orderOld.Billing_Payment_Method__c) || (cOrder.Auto_Payment__c != orderOld.Auto_Payment__c)){
				string getOrgId = getOrgId(cOrder.Business_Unit__c, cOrder.Ship_To_Account_Type__c,cOrder.ShippingCountry);
				if(cOrder.Billing_Payment_Method__c != null){
					blng__PaymentMethod__c p =[SELECT ID,Name FROM 	blng__PaymentMethod__c WHERE Id=: cOrder.Billing_Payment_Method__c];
					SBOrderPaymentAPI.callorderPaymentAPI(cOrder.orderNumber, cOrder.Auto_Payment__c, p.Name,Integer.valueOf(getOrgId));
					System.debug('OrderTriggerHandler:sendPaymentUpdateCal:paymentCallSent');
				}
				
			}
		}
	}
	
	public static string getOrgId(String businessUnit, String shipToAccountType, String orgCountry){
		String orgResult = null;
		String organization = (businessUnit != null ? businessUnit: 'Quest'); 
		String publicSecFlag = (shipToAccountType == 'Federal/Central Government' || shipToAccountType == 'Government Contractor' || shipToAccountType == 'State/Local Government') ? 'TRUE' : 'FALSE';
		Set<String> orgNames = new Set<String>{organization};  
			List<Organization_to_OrgID_Mapping__c> mapping = [SELECT Org_Id__c, Org_Tax_Id__c, Organization__c, Public_Sector__c, Tax_Country_Code__c, Tax_Country__c 
															  FROM Organization_to_OrgID_Mapping__c WHERE Tax_Country__c = :orgCountry
															  AND Organization__c IN: orgNames AND Public_Sector__c = :publicSecFlag LIMIT 1];
		if (mapping.size() == 1) {
			orgResult = (mapping[0].Org_Tax_Id__c != null) ? mapping[0].Org_Tax_Id__c : mapping[0].Org_Id__c;
		}
		// default to quest org id
		orgResult = orgResult == null ? '84' : orgResult;
		System.debug('getOrgId:orgResult'+ orgResult);
		return orgResult;
	}
	
	

	
}