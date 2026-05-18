global class SSAmendAPIModels {
	global class RequestModel extends SSBaseModel{
        global String apiActivityId {set; get;}
        global String xRefId {set; get;}
        global String userLocale {set; get;}
        global String userCurrency {set; get;}
        global String transactionType {set; get;}
        global String notes {set; get;}
        global List<SSCCProductModel> add {set; get;}
        global Integer maxRetriesAllowed {set; get;}
    }
    global class ResponseModel extends SSBaseModel{
        global String apiActivityId {set; get;}
        global String xRefId {set; get;}
        global SSCartModel cart {set; get;}
        global String ccOrder {set; get;} 
        global String quote {set; get;}
        global String ccOrderId {set; get;}
        global String quoteId {set; get;}
        global String orderId {set; get;}
        global String order {set; get;}
    }
}