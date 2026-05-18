global class SSCartAddToServiceModels {
    global class RequestModel extends SSBaseModel{
        global String xRefId {set; get;}
        global String userLocale {set; get;}
        global String userCurrency {set; get;}
        global String cartId {set; get;}
        global String cartEncryptedId {set; get;}
        global SSContactModel contact {set; get;}
        global SSAccountModel account {set; get;}
        global List<SSCCProductModel> cartItems {set; get;}
    }
    global class ResponseModel extends SSBaseModel{
        global String xRefId {set; get;}
        global List<SSErrorModel> errors {set; get;}
        global SSCartModel cart {set; get;}
    }
}