global class SSGetOrderServiceModel extends SSBaseModel{
	global String xRefId { set; get; }
    global String id { set; get; }
    global String orderNumber { set; get; }
    global String status { set; get; }
    global DateTime createdDate {set; get;}
    global String orderType { set; get; }
    global String recordType { set; get; }
    global String salesRepEmail { set; get; }
    global String shipToLegalEntity { set; get; }
    global String businessUnit { set; get; }
    global String quoteName { set; get; }
    global String quoteSource { set; get; }
    global String quoteType { set; get; }
    global String additionalEmail { set; get; }
    global String internalComment { set; get; }
    global String poNumber { set; get; }
    global String contractId { set; get; }
    global Decimal orderSubTotal { set; get; }
    global Decimal tax { set; get; }
    global decimal discountAmount {set; get;}
    global String currencyISOCode {set; get;}
    global List<SSOrderItemModel> items {set; get;}
    global BillToShipToModel billTo {set; get;}
    global BillToShipToModel shipTo {set; get;}
    global BillToShipToModel endUser {set; get;}
    global Boolean isRebillOrder {set; get;}
    global String sourceOrderForRebill {set; get;}
    global String sourceOrderNumberForRebill {set; get;}
    global Boolean isMultiYearSegmentedOrder {set; get;}
    
    global class SSOrderItemModel{
        global String orderItemId { set; get; }
        global String entitlementId { set; get; }
        global String orderItemNumber { set; get; }
        global Decimal lineNumber { set; get; }
        global String lineType { set; get; }
        global DateTime serviceDate { set; get; }
        global DateTime endDate { set; get; }
        global Double quantity { set; get; }
        global Double entitlementQuantity { set; get; }
        global String altQuantity { set; get; }
        global Boolean timsEmailRequired { set; get; }
        global Boolean timsFulfillmentRequired { set; get; }
        global String productName { set; get; }
        global String productCode { set; get; }
        global String productType { set; get; }
        global String description { set; get; }
        global String requiredByItemId { set; get; }
        global String deliveryMethod { set; get; }
        global String revisedOrderLineId { set; get; }
        global String revisedOrderId { set; get; }
        global String contractAction { set; get; }
        global String timsLicenseNumber { set; get; }
        global String typeOfSKU {set; get;}
        global String chargeType {set; get;}
        global String siebelAssetProduct {set; get;}
        global String siebelRowId {set; get;}
        global String legacySiebelAssetNumber { set; get; }
        global String quoteLineComments { set; get; }
        global String TimsSerialNumber { set; get; }
        global String renewedAsset { set; get; }
        global String segmentKey { set; get; }
        global String segmentLabel { set; get; }
        global Decimal segmentIndex { set; get; }
        global DateTime fullTermStartDate { set; get; }
        global DateTime fullTermEndDate { set; get; }
    }
    
    global class BillToShipToModel{
    	global String contactId { set; get; }
    	global String contactUniversalId { set; get; }
    	global String contactEmail { set; get; }
    	global String contactFirstName { set; get; }
    	global String contactLastName { set; get; }
        global String contactSiebelRowId { set; get; }
    	global String accountId { set; get; }
    	global String accountUniversalId { set; get; }
    	global String accountName { set; get; }
    	global String accountStreet { set; get; }
    	global String accountCity { set; get; }
    	global String accountState { set; get; }
    	global String accountZip { set; get; }
    	global String accountCountry { set; get; }
        global String accountSiebelRowId { set; get; }
        global String accountmdmId { set; get; }
        global String accountlocationmdmId { set; get; }
    }
    
}