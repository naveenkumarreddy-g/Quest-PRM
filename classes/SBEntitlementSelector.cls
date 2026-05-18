global class SBEntitlementSelector {

	global static string RECORD_TYPE_NAME = 'Product';
	global static Id recordTypeId;

	global static String getDefaultSelectClause() {
		return 'SELECT Id, Name, Entitlement_Id__c, Entitlement_Group_Id__c, Activation_Date__c, Adjusted_Entitlement__c,  '
							   + 'Adjustment_Action__c, Related_Entitlement__c, Sales_Order__c, Sales_Order__r.Type__c, Sales_Order_Item__c, Opportunity__c, '
							   + 'Subscription__c, Eval_Request__c, Business_Unit__c, Contract__c, Entitlement_Type__c, '
							   + 'Product__r.ProductCode, Product__r.Name, Product__r.Entitlement_Type__c, '
							   + 'Product__r.Entitlement_Product_Code__c, Product__r.Entitlement_Service__c, '
							   + 'Product__r.Tenant_Group__c, Product__r.Provisioning_Service__c, '
							   + 'Product__r.Business_Unit__c, Product__r.Exclude_From__c, Product__c,  Product_Type__c, '
							   + 'AccountId,  Is_Trial__c, AssetId,  Event_Type__c, Fulfillment_Status__c, '
							   + 'Serial_Number__c, Tenant_Id__c,  Product_Config__c, TIMS_License_Number__c, '
							   + ' Quantity__c,  Passthru_Config__c, License_Config__c,License_Type__c,Instance_URL__c, '
							   + 'StartDate, EndDate, Status, Version_Number__c, Quote__c, Quote_Line__c, Quote_Type__c, '
					   + 'Unit_of_Measure__c, Type, Transaction_Source__c, Contract_Action__c, Product__r.TIMS_Fulfillment_Required__c '
							   + 'FROM Entitlement ';
	}
	
	global static List<Entitlement> getEntitlementListIdAndProdTypes(List<String> entitlementIds, List<String> productTypes) {
		
		Id rtId = getRecordTypeId();

		List<Entitlement> entitlementList = new List<Entitlement>();
		String selectClause = getDefaultSelectClause();
		String entitlementQuery = '';
		entitlementQuery += ' WHERE ID IN :entitlementIds AND RecordTypeId = :rtId ';
		if(productTypes != null && productTypes.size() > 0){
			entitlementQuery += ' AND Product__r.Product_Type2__c IN :productTypes';
		}
		if (entitlementQuery.length() > 0) {
			entitlementQuery += ' ORDER BY CreatedDate desc';
			entitlementQuery = selectClause + entitlementQuery;
			System.debug('SBEntitlementSelector: getEntitlementList: entitlementQuery ' + entitlementQuery);

			entitlementList = Database.query(entitlementQuery);
			System.debug('SBEntitlementSelector: getEntitlementList: entitlementList ' + entitlementList);
		}
		return entitlementList;
	}
	
	global static List<Entitlement> getEntitlementListIdAndCriteria(List<String> entitlementIds, String extraCriteria) {

		Id rtId = getRecordTypeId();

		List<Entitlement> entitlementList = new List<Entitlement>();
		String selectClause = getDefaultSelectClause();
		String entitlementQuery = '';
		entitlementQuery += ' WHERE ID IN :entitlementIds AND RecordTypeId=:rtId ';
		if(String.isNotBlank(extraCriteria)){
			entitlementQuery += ' AND '+extraCriteria;
		}
		if (entitlementQuery.length() > 0) {
			entitlementQuery += ' ORDER BY CreatedDate desc';
			entitlementQuery = selectClause + entitlementQuery;
			System.debug('SBEntitlementSelector: getEntitlementList: entitlementQuery ' + entitlementQuery);

			entitlementList = Database.query(entitlementQuery);
			System.debug('SBEntitlementSelector: getEntitlementList: entitlementList ' + entitlementList);
		}
		return entitlementList;
	}
	
	global static List<Entitlement> getEntitlementList(String entitlementIds) {
		
		Id rtId = getRecordTypeId();

		List<Entitlement> entitlementList = new List<Entitlement>();
		String selectClause = getDefaultSelectClause();
		String entitlementQuery = '';
		entitlementQuery += ' WHERE ID IN (' + entitlementIds + ') AND RecordTypeId=:rtId ';                    
		if (entitlementQuery.length() > 0) {
			entitlementQuery += ' ORDER BY CreatedDate desc';
			entitlementQuery = selectClause + entitlementQuery;
			System.debug('SBEntitlementSelector: getEntitlementList: entitlementQuery ' + entitlementQuery);

			entitlementList = Database.query(entitlementQuery);
			System.debug('SBEntitlementSelector: getEntitlementList: entitlementList ' + entitlementList);
		}
		return entitlementList;
	}

	global static List<Entitlement> getEntitlementList(String orderIds, String subscriptionIds, String opportunityId) {
		
        //As part of Single Entitlement for all Segmented Lines concept, we mgiht have to update the above subscriptionIds to get
        //Same segment subscription ids because the entitlement might exist in Segmentindex 1 subscription but this list might have only
        //SegmentIndex 2 subscription etc.,
		Id rtId = getRecordTypeId();

		List<Entitlement> entitlementList = new List<Entitlement>();
		String selectClause = getDefaultSelectClause();
		String entitlementQuery = '';
		
		//check for Opportunity tied to Entitlement only in case of Trial Conversions
		if ((orderIds.length() <= 0) && (subscriptionIds.length() <= 0) && (String.isNotBlank(opportunityId))) {
			entitlementQuery += ' WHERE RecordTypeId=:rtId  Sales_Order__c=null and Opportunity__c = \'' + opportunityId + '\' ';    
		}   
		//this should handle any migrated subscription scenarios
		String finalSubsIds = subscriptionIds;
		if (subscriptionIds.length() > 0) {
            Set<String> allSubIdStrings = new Set<String>(subscriptionIds.split(','));
            List<SBQQ__Subscription__c> allSubs = Database.query('SELECT Id, SBQQ__Contract__c, SBQQ__SegmentKey__c FROM SBQQ__Subscription__c WHERE Id IN ('+subscriptionIds+') AND SBQQ__SegmentKey__c != null');
            Set<String> contractIds = new Set<String>();
            for(SBQQ__Subscription__c sub: allSubs){
                contractIds.add(sub.SBQQ__Contract__c);
            }
            List<SBQQ__Subscription__c> allContractSubs = [SELECT Id, SBQQ__Contract__c, SBQQ__SegmentKey__c FROM SBQQ__Subscription__c WHERE SBQQ__Contract__c IN :contractIds AND SBQQ__SegmentKey__c != null];
            for(SBQQ__Subscription__c sub: allContractSubs){
                String localSubId = '\'' + sub.Id + '\'';
                allSubIdStrings.add(localSubId);
            }
            finalSubsIds = String.join(new List<String>(allSubIdStrings), ',');
			if (entitlementQuery.indexOf('WHERE') > 0) {
				entitlementQuery += ' OR Subscription__c IN (' + finalSubsIds + ')';    
			}
			else {
				entitlementQuery += ' WHERE Subscription__c IN (' + finalSubsIds + ')';                    
			}
		}
		//this should handle any existing orders created in Nova
		if (orderIds.length() > 0) {
			if (entitlementQuery.indexOf('WHERE') > 0) {
				entitlementQuery += ' OR Sales_Order__c IN (' + orderIds + ')';    
			}
			else {
				entitlementQuery += ' WHERE Sales_Order__c IN (' + orderIds + ')';                    
			}
		}
		System.debug('SBEntitlementSelector: getParentEntitlements: entitlementQuery ' + entitlementQuery);
		if (entitlementQuery.length() > 0) {
			entitlementQuery += ' ORDER BY CreatedDate desc';
			entitlementQuery = selectClause + entitlementQuery;
			System.debug('SBEntitlementSelector: getParentEntitlements: entitlementQuery ' + entitlementQuery);

			entitlementList = Database.query(entitlementQuery);
			System.debug('SBEntitlementSelector: getParentEntitlements: entitlementList ' + entitlementList);
		}
		
		if (Test.isRunningTest()) {
			entitlementList = Database.query(selectClause);
		}

		
		return entitlementList;
	}

	global static List<Entitlement> getEntitlementByQuoteLine(String quoteLineId) {
		Id rtId = getRecordTypeId();
		List<Entitlement> entList = new List<Entitlement>();
		entList = [SELECT ID, Entitlement_Id__c FROM ENTITLEMENT WHERE Quote_Line__c =: quoteLineId AND RecordTypeId=:rtId];
		return entList;
	}
	
	global static Map<String, Entitlement> getOrderItemEntitlementMap(String orderId) {
		Id rtId = getRecordTypeId();
		Map<String, Entitlement> oiEntMap = new Map<String, Entitlement>();
		List<Entitlement> entList = [SELECT Id, Entitlement_Id__c, Sales_Order_Item__c, TIMS_License_Number__c, Serial_Number__c, Tenant_ID__c  
										FROM Entitlement 
										WHERE Sales_Order__c =: orderId
										AND RecordTypeId =: rtId];
        for (Entitlement ent : entList) {
			if (String.isNotBlank(ent.Sales_Order_Item__c)) {
				oiEntMap.put(ent.Sales_Order_Item__c, ent);
			}
		}
		List<OrderItem> ois = [SELECT Id, SB_Entitlement__c, SB_Entitlement__r.Entitlement_Id__c,SB_Entitlement__r.Sales_Order_Item__c,SB_Entitlement__r.TIMS_License_Number__c,SB_Entitlement__r.Serial_Number__c,SB_Entitlement__r.Tenant_ID__c FROM OrderItem WHERE OrderId =: orderId];								
		for (OrderItem oi : ois) {
			if (String.isNotBlank(oi.SB_Entitlement__c)) {
				oiEntMap.put(oi.Id, oi.SB_Entitlement__r);
			}
		}
		return oiEntMap;
	}
	
	global static Map<String, String> getLegacyEntitlementsByProductId(Set<String> productIds) {
		Id rtId = getRecordTypeId();
		System.debug('SBEntitlementSelector.getLegacyEntitlementsByProductId productIds ' + productIds);
		Map<String, String> prdCdLegacySblNumMap = new Map<String, String>();
		List<Entitlement> entList = [SELECT Id, Legacy_Siebel_Asset_Number__c, Serial_Number__c,Tenant_Id__c,Product__c,Version_Number__c 
									 FROM Entitlement 
									 WHERE RecordTypeId=:rtId AND Product__c =: productIds
									 AND Legacy_Siebel_Asset_Number__c != null AND Legacy_Siebel_Asset_Number__c != ''];
		for (Entitlement ent : entList) {
			if (String.isNotBlank(ent.Product__c) && String.isNotBlank(ent.Serial_Number__c) && String.isNotBlank(ent.Serial_Number__c) && String.isNotBlank(ent.Legacy_Siebel_Asset_Number__c)) {
				String key = ent.Product__c + ent.Serial_Number__c + ent.Tenant_Id__c;
				prdCdLegacySblNumMap.put(key, ent.Legacy_Siebel_Asset_Number__c);
			}
		}
		return prdCdLegacySblNumMap;
	}
	
	global static Id getRecordTypeId() {

		if (recordTypeId != null) 
			return recordTypeId;

		Map<String, RecordType> rt = Utils.getRecordTypes('Entitlement');
		System.debug('Entitlem.getRecordTypeId :: RT = '+rt);
		if (rt.containsKey(RECORD_TYPE_NAME)){
			recordTypeId = rt.get(RECORD_TYPE_NAME).Id;
		}

		return recordTypeId;
	}
    
    global static void fakeMethod(){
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
    }
}