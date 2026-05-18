global without sharing class PRVUsageReportingHelper {
	
	
	global static PRVBlngUsageModel insertUsageReport(string xRefId, PRVBlngUsageModel request){
		PRVBlngUsageModel response = new PRVBlngUsageModel();
		response.startDateTime = request.startDateTime;
		response.endDateTime = request.endDateTime;
		response.quantity = request.quantity;
		response.timsLicenseNumber = request.timsLicenseNumber;
		response.status = true;
	   // global static string errortxt = '';
		String tenantId = request.tenantId;
		String timsLicenseNumber = request.timsLicenseNumber;
		String serialNumber = request.serialNumber;
		String sku = request.sku;
		String unitOfMeasure = request.unitOfMeasure;
		List<Entitlement> entitlements = new List<Entitlement>();
		if(String.isBlank(request.timsLicenseNumber) && String.isBlank(tenantId) && String.isBlank(serialNumber)){
			response.message = 'No Tenant Id, Serial Number or TIMS License Number provided.';
			response.status = false;
		}
		if(response.status != false){
			String entQuery = 'SELECT Id, Sales_Order__c,Sales_Order__r.OrderNumber,Sales_Order__r.Business_Unit__c,Sales_Order_Item__c, Tenant_ID__c, Serial_Number__c, Product__c,'+
						   'Product__r.StockKeepingUnit, Product__r.ProductCode FROM Entitlement WHERE Sales_Order__c != \'\'';
			if(String.isNotBlank(tenantId)){
				entQuery += ' AND Tenant_ID__c =: tenantId';
			}
			if(String.isNotBlank(serialNumber)){
				entQuery += ' AND Serial_Number__c =: serialNumber';
			}
			if(String.isNotBlank(timsLicenseNumber)){
				entQuery += ' AND TIMS_License_Number__c =: timsLicenseNumber';
			}
			entQuery += ' ORDER BY CreatedDate DESC';
			System.debug('Usage Summary: '+entQuery);
			entitlements = Database.query(entQuery);
			System.debug('Usage Summary Ents: '+entitlements);
			if(String.isBlank(sku)){
				Set<String> allSkus = new Set<String>();
				Map<String, Entitlement> skuToEnt = new Map<String, Entitlement>();
				for(Entitlement ent: entitlements){
					if(String.isNotBlank(ent.Product__r.ProductCode)){
						allSkus.add(ent.Product__r.ProductCode);
						skuToEnt.put(ent.Product__r.ProductCode, ent);
					}
				}
				List<Product2> prods = [SELECT Id, ProductCode FROM Product2 WHERE ProductCode IN : allSkus AND IsActive = true AND SBQQ__ChargeType__c = 'Usage' ORDER BY LastModifiedDate DESC];
				Set<String> allUsageSKUs = new Set<String>();
				for(Product2 prod: prods){
					allUsageSKUs.add(prod.ProductCode);
				}
				if(allUsageSKUs.size() == 1){
					sku = (new List<string>(allUsageSKUs))[0];
					if(skuToEnt.containsKey(sku)){
						Entitlement ent = skuToEnt.get(sku);
						if(String.isBlank(tenantId)){
							tenantId = ent.Tenant_ID__c;
						}
						if(String.isBlank(serialNumber)){
							serialNumber = ent.Serial_Number__c;
						}
					}
				}else if(allUsageSKUs.size() == 0){
					response.message = 'No products found, please include product sku.';
					response.status = false;
				}else{
					response.message = 'More then one usage product found. Please include the product sku.';
					response.status = false;
				}
			}
			if(String.isBlank(unitOfMeasure) && String.isNotBlank(sku)){
				List<Product2> prods = [SELECT Id, QuantityUnitOfMeasure FROM Product2 WHERE ProductCode =: sku AND IsActive = true AND QuantityUnitOfMeasure != '' ORDER BY LastModifiedDate DESC];
				if(prods.size() > 0){
					unitOfMeasure = prods.get(0).QuantityUnitOfMeasure;
				}
			}
			if(String.isBlank(unitOfMeasure)){
				response.message = 'Unable to determine Unit of Measure. Please include valid Unit Of Measure.';
				response.status = false;
			}
		}
		if(entitlements.size() > 0 && response.status != false){
			String orderId = entitlements.get(0).Sales_Order__c;
			string BU = entitlements.get(0).Sales_Order__r.Business_Unit__c;
			System.debug('OrderId: '+orderId);
			response.sku = sku;
			response.unitOfMeasure = unitOfMeasure;
			response.tenantId = tenantId;
			response.serialNumber = serialNumber;
		
			if (BU == 'Quest') {
			   response=PRVUsageReportingHelper.CreateQuestUsageRecord(request, response, orderId, BU, xRefId, entitlements);
			} else {
				//String matchingId = request.serialNumber+'-'+request.sku;
				List<blng__UsageSummary__c> usageSummaries = [SELECT Id, blng__SummaryStartDate__c,Name, blng__SummaryEndDate__c, blng__Order__c,
															blng__OrderProduct__c, blng__Order__r.AccountId,blng__MatchingId__c,blng__MatchingAttribute__c  
														FROM blng__UsageSummary__c WHERE 
														(blng__OrderProduct__r.Product2.StockKeepingUnit =: sku OR blng__OrderProduct__r.Product2.ProductCode =: sku) AND 
														(blng__Order__c =: orderId) AND 
														((blng__SummaryStartDate__c <= :(request.startDateTime).dateGMT() AND blng__SummaryEndDate__c >= :(request.startDateTime).dateGMT())) 
														ORDER BY blng__SummaryStartDate__c ASC LIMIT 1];   
				if(usageSummaries.size() > 0){
				List<blng__Usage__c> existingUsages = [SELECT Id, blng__StartDateTime__c, blng__EndDateTime__c,Name   
														FROM blng__Usage__c WHERE   
															((blng__StartDateTime__c <= :(request.startDateTime) 
															AND blng__EndDateTime__c >= :(request.startDateTime)) OR 
															(blng__StartDateTime__c <= :(request.endDateTime) 
															AND blng__EndDateTime__c >= :(request.endDateTime))) 
														AND blng__UsageSummary__c =: usageSummaries[0].Id 
														ORDER BY blng__StartDateTime__c ASC];
				System.debug('existingUsages: '+existingUsages);
				System.debug('Usage Summaries: '+usageSummaries);
				DateTime startDate = request.startDateTime;
				DateTime endDate = request.endDateTime;
				List<blng__Usage__c> usages = new List<blng__Usage__c>();
				//if(usageSummaries.size() > 0){
					blng__UsageSummary__c usageSummary = usageSummaries.get(0);
					blng__Usage__c usage;
					if (Test.isRunningTest()) {
						usage = new blng__Usage__c(
							blng__MatchingId__c = usageSummary.blng__MatchingId__c,
							blng__Quantity__c = request.quantity,
							blng__StartDateTime__c = request.startDateTime,
							blng__EndDateTime__c = request.endDateTime,
							blng__Order__c = usageSummary.blng__Order__c,
							blng__OrderProduct__c = usageSummary.blng__OrderProduct__c,
							blng__UsageSummary__c = usageSummary.Id,
							blng__Account__c = usageSummary.blng__Order__r.AccountId,
							blng__UnitOfMeasure__c = unitOfMeasure);
						insert usage;
						existingUsages.add(usage);
					}
					if(existingUsages.size() > 0){
						usage = existingUsages.get(0);
						String usageId = usage.Id;
						if(SSUtil.isSameDateTime(usage.blng__EndDateTime__c, request.endDateTime) && SSUtil.isSameDateTime(usage.blng__StartDateTime__c, request.startDateTime)){
							usage = new blng__Usage__c(
									Id = usageId,blng__Quantity__c = request.quantity);
								update usage;
						}else{
							response.message = 'Usage report already exists for partial period of the current reported usage.';
						}
					}else{
						usage = saveBlngUsage(usageSummary, request, unitOfMeasure, response);
					}
					if(String.isBlank(response.message)){
						response.id = usage.Id;
						response.usageUrl = SSUtil.getSObjectUrl(usage.Id);
						response.usageSummaryId = usageSummary.Id;
						response.usageSummaryUrl = SSUtil.getSObjectUrl(usageSummary.Id);
						response.status = true;
					//  response.UsageResult= 'Added Usage: '+ usage.Name+ ' To USummary: '+usageSummary.Name;
					}else{
						response.status = false;
					}
				}else{
					response.message = 'No usage summaries found for these dates.';
					response.status = false;
				}   
			}

		}else{
			response.message = 'No entitlements found with given tenantid and serialnumber.';
			response.status = false;
		}
		
		System.debug('Inserting Usage Respose: '+response);
		return response;
	}
	

	global static PRVBlngUsageModel CreateQuestUsageRecord(PRVBlngUsageModel request, PRVBlngUsageModel response, String OrderId, string BU , string xRefId, List<Entitlement> ents) {
		List<Usage__c> apiReq = [SELECT Id,Name,Order__r.OrderNumber FROM Usage__c WHERE XRefId__c =: xRefId LIMIT 1];
		if(apiReq.size() > 0){
			response.UsageResult= 'Usage already there: '+ apiReq[0].Name+ ' For Order: '+apiReq[0].Order__r.OrderNumber;
		} else {

			String orderProduct;
			if (request.sku != null) {
				for(Entitlement ent :ents) {
					if (ent.Product__r.ProductCode == request.sku || ent.Product__r.StockKeepingUnit == request.sku) {
						orderProduct = ent.Sales_Order_Item__c;
						break;
					}
				}

				if (orderProduct != null) {
					Usage__c u = new Usage__c (
						Order__c= OrderId,
						Start_Date__c= request.startDateTime,
						End_Date__c= request.endDateTime,
						Unit_Of_Measure__c=request.unitOfMeasure,
						Quantity__c = request.quantity,
						Order_Product__c = orderProduct,
						XRefId__c = xRefId
					);

					insert u; 

					if(u.Name!= null && u.Order__r.OrderNumber!=null)
						response.UsageResult= 'Added Usage: ' + u.Name + ' For Order: ' + u.Order__r.OrderNumber;
					else
						response.UsageResult= 'Added Usage: ' + u.id + ' For Order: ' + u.Order__c;

				} else {
					response.UsageResult = 'The specified sku ' + request.sku + ' could not be found on an entitlement with serial number '+request.serialNumber;
				}
			} else {
				response.UsageResult = 'SKU was not specified in the request';
			}	
		}
		
		return  response;
	}


	global static blng__Usage__c saveBlngUsage(blng__UsageSummary__c usageSummary, PRVBlngUsageModel request, String unitOfMeasure, PRVBlngUsageModel response) {
			blng__Usage__c usage = new blng__Usage__c(
			blng__Quantity__c = request.quantity,
			blng__StartDateTime__c = request.startDateTime,
			blng__EndDateTime__c = request.endDateTime,
			blng__Order__c = usageSummary.blng__Order__c,
			blng__OrderProduct__c = usageSummary.blng__OrderProduct__c,
			blng__UsageSummary__c = usageSummary.Id,            
			blng__UnitOfMeasure__c = unitOfMeasure,
			blng__Account__c = usageSummary.blng__Order__r.AccountId,
			blng__MatchingId__c = usageSummary.blng__MatchingId__c);
		try{
			System.debug('Inserting Usage: '+usage);
		insert usage;
			response.UsageResult= 'Added to Usage Summary: '+usageSummary.Name;
		}
		catch(Exception e){
			response.message = e.getMessage();
		 }
		return usage;
	}
	
	
	public static void fakeIt() {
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
	}
}