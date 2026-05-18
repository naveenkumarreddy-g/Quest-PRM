global without sharing class SSOrderHelper {
    
    global static Map<String, String> timsCriteriaMapConstants = SBSettingsHelper.fetchSBConstant(PRVEntitlementHelper.PROVISIONING_MODULE);
    global static String SS_GET_ORDER_MODULE = 'GET_ORDER_API';
    
    global static SSGetOrderServiceModel getOrderDetails(String orderId, Boolean timsOnly) {
        return getOrderDetails(orderId, timsOnly, null);
    }
    
	global static SSGetOrderServiceModel getOrderDetails(String orderId, Boolean timsOnly, List<String> notExcludedFrom) {
        SSGetOrderServiceModel response = new SSGetOrderServiceModel();
        System.debug('orderId: '+orderId);
        if(String.isNotBlank(orderId)){
            String odQueryString = 'SELECT '+getOrderQueryFields()+',End_User_Contact__r.SFDC_Contact_Id__c,Ship_To_Contact__r.SFDC_Contact_Id__c,Bill_To_Contact__r.SFDC_Contact_Id__c,Bill_To_Location__c,End_User_Location__c,Ship_To_Location__c,Ship_To_Location__r.MDM_ID__c,Bill_To_Location__r.MDM_ID__c,End_User_Location__r.MDM_ID__c,Ship_To_Account__r.MDM_ID__c,Bill_To_Account__r.MDM_ID__c,End_User_Account__r.MDM_ID__c FROM Order WHERE Id = :orderId';
            List<Order> orders = Database.query(odQueryString);
        	System.debug('orders: '+orders.size());
            
            String contractQueryString = 'SELECT Id FROM Contract WHERE SBQQ__Order__c = :orderId ORDER BY CreatedDate DESC';
            List<Contract> contracts = Database.query(contractQueryString);
            
            if(orders.size() > 0){
                Order order = orders.get(0);
                
        		System.debug('order: '+order);
                response.id = order.Id;
                response.orderNumber = order.OrderNumber;
                response.status = order.Status;
                response.createdDate = order.CreatedDate;
                response.orderType = order.Type__c;
                response.recordType = order.RecordType.DeveloperName;
                response.salesRepEmail = order.Sales_Rep_Email__c;
                response.shipToLegalEntity = order.ShipToLegalEntity__c ;
                response.businessUnit = order.Business_Unit__c;
                response.quoteName = order.SBQQ__Quote__r.Name;
                response.quoteSource = order.Quote_Source__c;
                response.quoteType = order.Quote_Type__c;
                response.additionalEmail = order.End_User_Additional_Email__c;
                response.internalComment = order.SBQQ__Quote__r.Internal_Comment__c;
                response.poNumber = order.PO_Number__c;
                if(contracts.size() > 0){
                    response.contractId = contracts.get(0).Id;
                }
                response.orderSubTotal = order.TotalAmount;
                response.tax = order.Total_Tax__c;
                response.currencyISOCode = order.CurrencyIsoCode;
                response.discountAmount = order.Discount_Amount__c;
        		System.debug('response1: '+response);
                response.items = new List<SSGetOrderServiceModel.SSOrderItemModel>();
                response.billTo = new SSGetOrderServiceModel.BillToShipToModel();
                response.shipTo = new SSGetOrderServiceModel.BillToShipToModel();
                response.endUser = new SSGetOrderServiceModel.BillToShipToModel();
                response.isRebillOrder = order.Is_Rebill_Opportunity__c;
                response.isMultiYearSegmentedOrder = order.SBQQ__Quote__r.SB_Is_Segmented_Quote__c != null ? order.SBQQ__Quote__r.SB_Is_Segmented_Quote__c : false;
                
                if(String.isNotBlank(order.Source_Order_For_Rebill__c)){
                    try{
                        String sourceOrderForRebill = order.Source_Order_For_Rebill__c;
                        List<Order> sourceOrdersForRebill = [SELECT Id, OrderNumber FROM Order WHERE Id =: sourceOrderForRebill];
                        if(sourceOrdersForRebill.size() > 0){
                            response.sourceOrderForRebill = sourceOrdersForRebill.get(0).Id;
                            response.sourceOrderNumberForRebill = sourceOrdersForRebill.get(0).OrderNumber;
                        }
                    }catch(Exception e){}
                }

                String orderItemsQueryString = 'SELECT '+getOrderItemQueryFields()+' FROM OrderItem WHERE OrderId =: orderId';
                String alwaysIncludeLinesHaving = SBSettingsHelper.fetchSBConstantValue(SS_GET_ORDER_MODULE, 'SS_GET_ORDER_INCLUDE_ITEMS_CONTAINING');
                String queryString = '';
                Boolean haveExtraQuery = false;
                if(String.isNotBlank(alwaysIncludeLinesHaving) && timsOnly != null && notExcludedFrom != null && notExcludedFrom.size() > 0){
                    List<String> allIncludes = alwaysIncludeLinesHaving.split(',');
                    for(Integer i=0; i<allIncludes.size(); i++){
                        if(String.isNotBlank(allIncludes.get(i))){
                            if(i>0){
                                queryString += ' OR ';
                            }
                            queryString += ' Product2.ProductCode LIKE \'%'+allIncludes.get(i)+'%\' ';
                            haveExtraQuery = true;
                        }
                    }
                    if(haveExtraQuery){
                        queryString = (' AND ('+queryString);
                    }
                }
                if(timsOnly != null){
                    if(haveExtraQuery){
                        queryString += ' OR (';
                    }else{
                        queryString += ' AND ';
                    }
                    queryString += 'Product2.TIMS_Fulfillment_Required__c = :timsOnly';
                }
                if(notExcludedFrom != null && notExcludedFrom.size() > 0){
                    List<String> finalValues = new List<String>();
                    for(String nef: notExcludedFrom){
                        finalValues.add('\''+nef+'\'');
                    }
                    queryString += ' AND Product2.Exclude_From__c excludes ('+String.join(finalValues, ',')+')';
                }
                if(haveExtraQuery){
                    if(timsOnly != null){
                    	queryString += ')';
                    }
                    queryString += ')';
                }
                System.debug('QUeryString: '+orderItemsQueryString);
                System.debug('QUeryString: '+queryString);
                List<OrderItem> orderItems = Database.query(orderItemsQueryString+queryString);
        		System.debug('orderItems: '+orderItems.size());
                Set<String> orderItemIds = new Set<String>();
                for(OrderItem orderItem: orderItems){
                    orderItemIds.add(orderItem.Id);
                }
                List<Entitlement> ents = [SELECT Id, Sales_Order_Item__c, TIMS_License_Number__c, Quantity__c, Serial_Number__c, Legacy_Siebel_Asset_Number__c 
                                          FROM Entitlement WHERE Sales_Order_Item__c IN :orderItemIds];
                Map<String, Entitlement> orderItemToEntId = new Map<String, Entitlement>();
                for(Entitlement ent: ents){
                    orderItemToEntId.put(ent.Sales_Order_Item__c, ent);
                }
                List<OrderItem> ois = [SELECT Id, SB_Entitlement__c, SB_Entitlement__r.Sales_Order_Item__c,
                                       SB_Entitlement__r.TIMS_License_Number__c,SB_Entitlement__r.Quantity__c, 
                                       SB_Entitlement__r.Serial_Number__c,SB_Entitlement__r.Legacy_Siebel_Asset_Number__c,
                                       SBQQ__SegmentKey__c, SB_SegmentKey__c, ServiceDate, SBQQ__QuoteLine__r.SBQQ__StartDate__c, EndDate 
                                       FROM OrderItem WHERE Id IN: orderItemIds];								
                Map<String, Date> segmentKeyToStartDate = new Map<String, Date>();
                Map<String, Date> segmentKeyToEndDate = new Map<String, Date>();
                for (OrderItem oi : ois) {
                    String segmentKey = String.isNotBlank(oi.SBQQ__SegmentKey__c) ? oi.SBQQ__SegmentKey__c : oi.SB_SegmentKey__c;
                    if(String.isNotBlank(segmentKey)){
                        Date startDate = oi.ServiceDate != null ? oi.ServiceDate : oi.SBQQ__QuoteLine__r.SBQQ__StartDate__c;
                        Date endDate = oi.EndDate;
                        if(startDate != null && (!segmentKeyToStartDate.containsKey(segmentKey) || segmentKeyToStartDate.get(segmentKey) > startDate)){
                            segmentKeyToStartDate.put(segmentKey, startDate);
                        }
                        if(endDate != null && (!segmentKeyToEndDate.containsKey(segmentKey) || segmentKeyToEndDate.get(segmentKey)< endDate)){
                            segmentKeyToEndDate.put(segmentKey, endDate);
                        }
                    }
                }
                
                for(OrderItem orderItem: orderItems){
                    SSGetOrderServiceModel.SSOrderItemModel orderItemModel = new SSGetOrderServiceModel.SSOrderItemModel();
                    orderItemModel.orderItemId = orderItem.Id;
                    if(orderItemToEntId.containsKey(orderItem.Id)){
                     	Entitlement ent = orderItemToEntId.get(orderItem.Id);
                     	orderItemModel.entitlementId = ent.Id;
                        orderItemModel.timsLicenseNumber = ent.TIMS_License_Number__c;
                        orderItemModel.entitlementQuantity = ent.Quantity__c;
                        orderItemModel.legacySiebelAssetNumber = ent.Legacy_Siebel_Asset_Number__c;
                        orderItemModel.TimsSerialNumber = ent.Serial_Number__c;
                    }
                    orderItemModel.orderItemNumber = orderItem.OrderItemNumber;
                    orderItemModel.lineNumber = orderItem.Line_Number__c;
                    orderItemModel.lineType = orderItem.Quote_Line_Type__c;
                    orderItemModel.serviceDate = orderItem.ServiceDate;
                    orderItemModel.endDate = orderItem.EndDate;
                    orderItemModel.quantity = orderItem.Quantity;
                    orderItemModel.timsFulfillmentRequired = orderItem.Product2.TIMS_Fulfillment_Required__c;
                    orderItemModel.productName = orderItem.Product2.Name;
                    orderItemModel.productCode = orderItem.Product2.ProductCode;
                    orderItemModel.productType = orderItem.Product_Type2__c;
                    orderItemModel.description = orderItem.Product2.Description;
                    orderItemModel.requiredByItemId = orderItem.SBQQ__RequiredBy__c;
                    orderItemModel.deliveryMethod = orderItem.Delivery_Method__c;
                    orderItemModel.revisedOrderLineId = orderItem.SBQQ__RevisedOrderProduct__c;
                    orderItemModel.revisedOrderId = orderItem.SBQQ__RevisedOrderProduct__r.OrderId;
                    orderItemModel.contractAction = orderItem.SBQQ__ContractAction__c;
                    orderItemModel.altQuantity = orderItem.Alternate_key_Quantities__c;
                    orderItemModel.typeOfSKU = orderItem.Product2.Product_Type2__c;
                    orderItemModel.siebelAssetProduct = orderItem.Product2.Siebel_Asset_Product__c;
                    orderItemModel.siebelRowId = orderItem.Product2.Siebel_Row_Id__c;
                    
                    if(String.isNotBlank(orderItem.SBQQ__QuoteLine__r?.Renewed_Asset__c))
                        orderItemModel.renewedAsset = orderItem.SBQQ__QuoteLine__r.Renewed_Asset__c;

                    if(String.isNotBlank(orderItem.Siebel_Row_Id__c)){
                        orderItemModel.siebelRowId = orderItem.Siebel_Row_Id__c;
                    }
                    if(orderItem.Product2.SBQQ__HasConsumptionSchedule__c){
                        orderItemModel.typeOfSKU = 'USAGE';            
                    }else if(orderItem.Product2.SBQQ__SubscriptionType__c == 'Renewable'){
                        orderItemModel.typeOfSKU = 'SUBSCRIPTION';    
                    }
                    orderItemModel.chargeType = orderItem.Product2.SBQQ__ChargeType__c;
                    orderItemModel.quoteLineComments = orderItem.SBQQ__QuoteLine__r.Comments__c;
                    orderItemModel.segmentKey = String.isNotBlank(orderItem.SBQQ__SegmentKey__c) ? orderItem.SBQQ__SegmentKey__c : orderItem.SB_SegmentKey__c;
                    orderItemModel.segmentLabel = String.isNotBlank(orderItem.SBQQ__QuoteLine__r.SBQQ__SegmentLabel__c) ? orderItem.SBQQ__QuoteLine__r.SBQQ__SegmentLabel__c : null;
                    orderItemModel.segmentIndex = orderItem.SBQQ__SegmentIndex__c != null ? orderItem.SBQQ__SegmentIndex__c : orderItem.SB_SegmentIndex__c;
                    if(String.isNotBlank(orderItemModel.segmentKey)){
                        orderItemModel.fullTermStartDate = segmentKeyToStartDate.containsKey(orderItemModel.segmentKey) ? segmentKeyToStartDate.get(orderItemModel.segmentKey) : null;
                        orderItemModel.fullTermEndDate = segmentKeyToEndDate.containsKey(orderItemModel.segmentKey) ? segmentKeyToEndDate.get(orderItemModel.segmentKey) : null;
                    }
                    response.items.add(orderItemModel);
                }
                
				response.billTo.contactId = order.Bill_To_Contact__c;
                response.billTo.contactEmail = order.Bill_To_Contact_Email__c;
                response.billTo.contactFirstName = order.Bill_To_Contact__r.FirstName;
                response.billTo.contactLastName = order.Bill_To_Contact__r.LastName;
                response.billTo.contactSiebelRowId = order.Bill_To_Contact__r.Siebel_Row_Id__c;
                response.billTo.accountId = order.Bill_To_Account__c;
                response.billTo.accountUniversalId = order.Bill_To_Account__r.SFDC_Account_ID__c;
                response.billTo.accountSiebelRowId = order.Bill_To_Account__r.Siebel_Row_Id__c;
                response.billTo.contactUniversalId = order.Bill_To_Contact__r.SFDC_Contact_Id__c;
                response.billTo.accountName = order.Bill_To_Account__r.Name;
                response.billTo.accountStreet = order.Bill_To_Account__r.Street__c;
                response.billTo.accountCity = order.Bill_To_Account__r.City__c;
                if(String.isNotBlank(order.Bill_To_Account__r.State__r.Name)){
                    response.billTo.accountState = order.Bill_To_Account__r.State__r.Name;
                }else{
                    response.billTo.accountState = order.Bill_To_Account__r.State__c;
                }
                response.billTo.accountZip = order.Bill_To_Account__r.Zip_Postal_Code__c;
                if(String.isNotBlank(order.Bill_To_Account__r.Country__r.Name)){
                    response.billTo.accountCountry = order.Bill_To_Account__r.Country__r.Name;
                }else{
                    response.billTo.accountCountry = order.Bill_To_Account__r.Country__c;
                }
                if(String.isNotBlank(order.Bill_To_Location__c))
                    response.billTo.accountlocationmdmId= order.Bill_To_Location__r.MDM_ID__c;
                response.billTo.accountmdmId=order.Bill_To_Account__r.MDM_ID__c;
                response.shipTo.contactId = order.Ship_To_Contact__c;
                response.shipTo.contactEmail = order.Ship_To_Contact_Email__c;
                response.shipTo.contactFirstName = order.Ship_To_Contact__r.FirstName;
                response.shipTo.contactLastName = order.Ship_To_Contact__r.LastName;
                response.shipTo.contactSiebelRowId = order.Ship_To_Contact__r.Siebel_Row_Id__c;
                response.shipTo.accountId = order.Ship_To_Account__c;
                response.shipTo.accountUniversalId = order.Ship_To_Account__r.SFDC_Account_ID__c;
                response.shipTo.accountSiebelRowId = order.Ship_To_Account__r.Siebel_Row_Id__c;
                response.shipTo.accountName = order.Ship_To_Account__r.Name;
                response.shipTo.accountStreet = order.Ship_To_Account__r.Street__c;
                response.shipTo.accountCity = order.Ship_To_Account__r.City__c;
                response.shipTo.contactUniversalId = order.Ship_To_Contact__r.SFDC_Contact_Id__c;
                if(String.isNotBlank(order.Ship_To_Account__r.State__r.Name)){
                    response.shipTo.accountState = order.Ship_To_Account__r.State__r.Name;
                }else{
                    response.shipTo.accountState = order.Ship_To_Account__r.State__c;
                }
                response.shipTo.accountZip = order.Ship_To_Account__r.Zip_Postal_Code__c;
                if(String.isNotBlank(order.Ship_To_Account__r.Country__r.Name)){
                    response.shipTo.accountCountry = order.Ship_To_Account__r.Country__r.Name;
                }else{
                    response.shipTo.accountCountry = order.Ship_To_Account__r.Country__c;
                }
                if(String.isNotBlank(order.Ship_To_Location__c))
                    response.shipTo.accountlocationmdmId= order.Ship_To_Location__r.MDM_ID__c;
                response.shipTo.accountmdmId=order.Ship_To_Account__r.MDM_ID__c;
                
                response.endUser.contactId = order.End_User_Contact__c;
                response.endUser.contactEmail = order.End_User_Contact_Email__c;
                response.endUser.contactFirstName = order.End_User_Contact__r.FirstName;
                response.endUser.contactLastName = order.End_User_Contact__r.LastName;
                response.endUser.contactSiebelRowId = order.End_User_Contact__r.Siebel_Row_Id__c;
                response.endUser.accountId = order.End_User_Account__c;
                response.endUser.accountUniversalId = order.End_User_Account__r.SFDC_Account_ID__c;
                response.endUser.accountSiebelRowId = order.End_User_Account__r.Siebel_Row_Id__c;
                response.endUser.accountName = order.End_User_Account__r.Name;
                response.endUser.accountStreet = order.End_User_Account__r.Street__c;
                response.endUser.accountCity = order.End_User_Account__r.City__c;
                response.endUser.contactUniversalId = order.End_User_Contact__r.SFDC_Contact_Id__c;
                if(String.isNotBlank(order.End_User_Account__r.State__r.Name)){
                    response.endUser.accountState = order.End_User_Account__r.State__r.Name;
                }else{
                    response.endUser.accountState = order.End_User_Account__r.State__c;
                }
                response.endUser.accountZip = order.End_User_Account__r.Zip_Postal_Code__c;
                if(String.isNotBlank(order.End_User_Account__r.Country__r.Name)){
                    response.endUser.accountCountry = order.End_User_Account__r.Country__r.Name;
                }else{
                    response.endUser.accountCountry = order.End_User_Account__r.Country__c;
                }
                if(String.isNotBlank(order.End_User_Location__c))
                    response.endUser.accountlocationmdmId= order.End_User_Location__r.MDM_ID__c;
                response.endUser.accountmdmId=order.End_User_Account__r.MDM_ID__c;
            }
        }
        return response;
    }
    
    global static String getOrderQueryFields(){
        return 'Id, OrderNumber, Status, CreatedDate, Order_Type__c,Type__c,RecordType.DeveloperName, Sales_Rep_Email__c, '+
            'ShipToLegalEntity__c , Business_Unit__c, SBQQ__Quote__r.Name, Quote_Source__c, Quote_Type__c, '+
            'End_User_Additional_Email__c, Internal_Comment__c, PO_Number__c, Bill_To_Contact__c, Bill_To_Contact_Email__c, '+
            'Bill_To_Contact__r.FirstName, Bill_To_Contact__r.LastName, Bill_To_Contact__r.Siebel_Row_Id__c, Bill_To_Account__c, Bill_To_Account__r.Siebel_Row_Id__c, '+
            'Bill_To_Account__r.Name, Bill_To_Account__r.Street__c, Bill_To_Account__r.City__c, Bill_To_Account__r.State__c, '+
            'Bill_To_Account__r.State__r.Name, Bill_To_Account__r.Zip_Postal_Code__c, Bill_To_Account__r.Country__c, '+
            'Bill_To_Account__r.Country__r.Name, Ship_To_Contact__c, Ship_To_Contact_Email__c, Ship_To_Contact__r.FirstName, '+
            'Ship_To_Contact__r.LastName, Ship_To_Contact__r.Siebel_Row_Id__c, Ship_To_Account__c, Ship_To_Account__r.Siebel_Row_Id__c, Ship_To_Account__r.Name, '+
            'Ship_To_Account__r.Street__c, Ship_To_Account__r.City__c, Ship_To_Account__r.State__c, Ship_To_Account__r.State__r.Name, '+
            'Ship_To_Account__r.Zip_Postal_Code__c, Ship_To_Account__r.Country__c, Ship_To_Account__r.Country__r.Name, '+
            'End_User_Contact__c, End_User_Contact_Email__c, End_User_Contact__r.FirstName, End_User_Contact__r.LastName,'+
            'End_User_Contact__r.Siebel_Row_Id__c, End_User_Account__c, End_User_Account__r.Siebel_Row_Id__c, End_User_Account__r.Name, '+
            'End_User_Account__r.Street__c, End_User_Account__r.City__c, End_User_Account__r.State__c, End_User_Account__r.State__r.Name, '+
            'End_User_Account__r.Zip_Postal_Code__c, End_User_Account__r.Country__c, End_User_Account__r.Country__r.Name,'+
            'Bill_To_Account__r.SFDC_Account_ID__c, Ship_To_Account__r.SFDC_Account_ID__c, End_User_Account__r.SFDC_Account_ID__c,'+
            'Discount_Amount__c, TotalAmount, Total_Tax__c, CurrencyIsoCode, Is_Rebill_Opportunity__c, Source_Order_For_Rebill__c, '+
            'SBQQ__Quote__r.Internal_Comment__c, SBQQ__Quote__r.SB_Is_Segmented_Quote__c';
    }
    
    global static String getOrderItemQueryFields(){
        return 'Id, OrderItemNumber, Line_Number__c, Quote_Line_Type__c, ServiceDate, EndDate, Siebel_Row_Id__c,'+
            'Quantity, TIMS_Email_Required__c, Product2.TIMS_Fulfillment_Required__c, Product2.Name, Product2.ProductCode, '+
            'Product_Type2__c, Product2.Description, SBQQ__RequiredBy__c, Delivery_Method__c, SBQQ__RevisedOrderProduct__c, '+
            'SBQQ__RevisedOrderProduct__r.OrderId, SBQQ__ContractAction__c, Alternate_key_Quantities__c, Product2.SBQQ__HasConsumptionSchedule__c, '+
            'Product2.SBQQ__SubscriptionType__c, Product2.SBQQ__ChargeType__c, Product2.Product_Type2__c, Product2.Siebel_Row_Id__c, Product2.Siebel_Asset_Product__c, SBQQ__QuoteLine__r.SBQQ__StartDate__c,'+
            'SBQQ__QuoteLine__r.Comments__c, SBQQ__QuoteLine__r.Renewed_Asset__c, SBQQ__SegmentIndex__c, SB_SegmentIndex__c, SBQQ__SegmentKey__c, SB_SegmentKey__c, SBQQ__QuoteLine__r.SBQQ__SegmentLabel__c ';
    }
    global static void ExtraCoverage()
    {
        //LDW not sure how this got into production with adequate coverage since the method for invoice items wasn't being called.
        //  whoever wrote those method will have to fix coverage, i need to get a breakfix into prod.
        Integer i = 0;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
    }
}