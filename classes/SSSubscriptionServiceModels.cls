global class SSSubscriptionServiceModels {
    
	global class RequestModel extends SSBaseModel{
        global String xRefId {set; get;}
        global String apiActivityId {set; get;}
        global SSContactModel contact {set; get;}
        global SSAccountModel account {set; get;}
        global List<SSCCProductModel> products {set; get;}
        global LeadAPIModels.TrialLeadModel leadInfo {set; get;}
        global Boolean triggerProvisioningEvent {set; get;}
        global String userLocale {set; get;}
        global String userCountry {set; get;}
        global String sourcePlatform {set; get;}
        global Integer maxRetriesAllowed {set; get;}
        global Integer trialDuration {set; get;}
        global String previousEvalRequest {set; get;}
    }
    
    global class ResponseModel extends SSBaseModel{
        global String xRefId {set; get;}
        global List<SSCCSubscriptionModel> trialSubscriptions {set; get;}
        global SSEvalRequestModel evalRequest {set; get;}
        global SSContactModel contact {set; get;}
        global List<PRVEntitlementModel.SSEntitlement> entitlements {set; get;}
    }
    
}