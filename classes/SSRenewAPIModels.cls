global class SSRenewAPIModels {
	global class RequestModel extends SSBaseModel{
        global String apiActivityId {set; get;}
        global String xRefId {set; get;}
        global String contractId {set; get;}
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