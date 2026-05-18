global class SSCartCheckoutAPIModels {
	global class RequestModel extends SSBaseModel{
        global String xRefId {set; get;}
        global String cartId {set; get;}
        global String ccOrderId {set; get;}
        global String quoteId {set; get;}
        global String transactionType {set; get;}
        global String entitlementGroupId {set; get;}
        global String apiActivityId {set; get;}
        global String cartEncryptedId {set; get;}
        global String userLocale {set; get;}
        global String trialEntitlementId {set; get;}
        global SSAddressModel billTo {set; get;}
        global SSAddressModel shipTo {set; get;}
        global PaymentData paymentInfo {set; get;}
        global Integer maxRetriesAllowed {set; get;}
    }
    global class ResponseModel extends SSBaseModel{
        global String xRefId {set; get;}
        global String ccOrder {set; get;}
        global String quote {set; get;}
        global String ccOrderId {set; get;}
        global String order {set; get;}
        global String orderId {set; get;}
        global String quoteId {set; get;}
    }
    
    global class PaymentData{
		global String ccNumber {set; get;} 
        global String paymentMethod {set; get;} 
        global String ccExpirationDate {set; get;}
        global String ccRequestId {set; get;}
        global Decimal totalAmount {set; get;}
        global String ccToken {set; get;} 
        global String ccType {set; get;} 
        global String ccMerchantReferenceCode {set; get;} 
        global String ccAccountHolderName {set; get;}
        global String paymentGatewayName {set; get;}
    }
}