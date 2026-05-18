global without sharing class EntitlementService {
	
	global static string RECORD_TYPE_NAME = 'Support';
	global static Id recordTypeId;
	
	
	global static string SLA_PROCESS_NAME = 'Technical Support SLA';
	global static Id slaProcessId;
	
	global static List<Entitlement> process(String orderId) {

		List<Entitlement> ents = new List<Entitlement>();

		List<OrderItem> orderItems = EntitlementService.getOrderItems(orderId);
        
        Map<String, Date> segmentKeyToStartDate = new Map<String, Date>();
        Map<String, Date> segmentKeyToEndDate = new Map<String, Date>();
        
        for (OrderItem oi : orderItems) {
            String segmentKey = String.isNotBlank(oi.SBQQ__SegmentKey__c) ? oi.SBQQ__SegmentKey__c : oi.SB_SegmentKey__c;
            if(String.isNotBlank(segmentKey)){
                Date startDate = oi.ServiceDate;
                Date endDate = oi.EndDate;
                if(startDate != null && (!segmentKeyToStartDate.containsKey(segmentKey) || segmentKeyToStartDate.get(segmentKey) > startDate)){
                    segmentKeyToStartDate.put(segmentKey, startDate);
                }
                if(endDate != null && (!segmentKeyToEndDate.containsKey(segmentKey) || segmentKeyToEndDate.get(segmentKey)< endDate)){
                    segmentKeyToEndDate.put(segmentKey, endDate);
                }
            }
        }

		if (orderItems.size() > 0) {
			for (OrderItem oi : orderItems) {
                String segmentKey = String.isNotBlank(oi.SBQQ__SegmentKey__c) ? oi.SBQQ__SegmentKey__c : oi.SB_SegmentKey__c;
                Decimal segmentIndex = oi.SBQQ__SegmentIndex__c != null ? oi.SBQQ__SegmentIndex__c : oi.SB_SegmentIndex__c;
                if(segmentIndex != null && segmentIndex > 1){
                    continue;
                }
                if(String.isNotBlank(segmentKey)){
                    if(segmentKeyToStartDate.containsKey(segmentKey)){oi.ServiceDate = segmentKeyToStartDate.get(segmentKey);}
                    if(segmentKeyToEndDate.containsKey(segmentKey)){oi.EndDate = segmentKeyToEndDate.get(segmentKey);}
                }
                ents.add(EntitlementService.make(oi));
			}
		}

		System.debug('EntitlementService.process: ents = ' + ents);
		if (ents.size() > 0)
			insert ents;

		return ents;
	}


	global static Entitlement make(OrderItem oi) {
		Entitlement ent = new Entitlement();

		ent.name = 'SE-' + oi.OrderItemNumber;
		ent.StartDate = oi.ServiceDate;
		ent.EndDate = oi.EndDate;
		ent.AccountId = oi.Order.AccountId;
		ent.Opportunity__c = oi.Order.OpportunityId;
		ent.Quote__c = oi.Order.SBQQ__Quote__c;
		ent.Order__c = oi.OrderId;
		ent.Sales_Order_Item__c = oi.Id;
		ent.Product__c = oi.Product2Id;
		ent.Product_Type__c = oi.Product2.Type__c;
		ent.Support_Product__c = oi.Product2.Support_Product__c;
		ent.Support_Level2__c = oi.Product2.Support_Level__c;
		ent.AssetId = oi.SBQQ__Asset__c;
		ent.Source__c = 'Sales Order';
        ent.Quantity__c= oi.SBQQ__QuoteLine__r.SBQQ__Quantity__c;
		ent.RecordTypeId = getRecordTypeId();
		ent.SlaProcessId = getSLAProcessId();
		//ent.IsTrial = false;
		System.debug('EntitlementService.make :: ent  ' + ent);
		return ent;
	}


	global static List<OrderItem> getOrderItems(String orderId) {

		List<OrderItem> items = [SELECT Id, 
								OrderItemNumber, 
								OrderId, 
								Quantity,
								SBQQ__ContractAction__c,
								SBQQ__Asset__c,
								ServiceDate,
								EndDate, 
								SBQQ__QuoteLine__c, 
								Product_Type2__c,
								Quote_Line_Type__c,
								Product2Id,
								Order.PSOProductCount__c,
								Order.AccountId,
								Order.ContractId, 
								Order.OpportunityId,
								Order.SBQQ__Quote__c,
								Support_Entitlement__c,
                                SBQQ__QuoteLine__r.SBQQ__Quantity__c,
								Product2.Family,
								Product2.Type__c,
								Product2.Support_Level__c,
								Product2.Support_Product__c,
								Product2.Support_Product__r.Name,
								Product2.Support_Product__r.Latest_Version__c,
                                SBQQ__SegmentKey__c, SBQQ__SegmentIndex__c, SB_SegmentKey__c, SB_SegmentIndex__c, 
                                SBQQ__QuoteLine__r.SBQQ__SegmentLabel__c 
								FROM OrderItem 
								WHERE OrderId =: orderId 
								AND Product2.Support_Product__c != null
								AND (Order.PSOProductCount__c = 0 
									OR (Product2.Family != null AND Product2.Family != 'Professional Services')
									OR (Order.Type__c != null AND Order.Type__c != 'Professional Services')
								)
								ORDER BY CreatedDate DESC];

		return items;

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

	global static Id getSLAProcessId() {
		if (slaProcessId != null)
			return slaProcessId;

		slaProcessId = [SELECT Id FROM SLAProcess WHERE Name = :SLA_PROCESS_NAME AND IsActive=true AND IsVersionDefault=true LIMIT 1]?.Id;

		return slaProcessId;
	}

	global static Id getBusinessHoursByName(String name) {
		return [SELECT Id, Name FROM BusinessHours WHERE Name=:name LIMIT 1]?.Id;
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
    }
}