global class SSAccountCreateAPIModels {
	global class RequestModel{
        global String userLocale {set; get;}
        global String userCurrency {set; get;}
        global String accountName {set; get;}
        global String industry {set; get;}
        global String accountSiebelRowId {set; get;}
        global SSContactModel contact {set; get;}
        global SSAddressModel billTo {set; get;}
        global SSAddressModel shipTo {set; get;}
        global Boolean suppressCreateContact {set; get;}
    }
    global class ResponseModel extends SSBaseModel{
        global String userLocale {set; get;}
        global String userCurrency {set; get;}
        global SSAccountModel account {set; get;}
        global SSContactModel contact {set; get;}
        global SSAddressModel billTo {set; get;}
        global SSAddressModel shipTo {set; get;}
    }
}