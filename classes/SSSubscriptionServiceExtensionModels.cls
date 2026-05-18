global class SSSubscriptionServiceExtensionModels {

    global class RequestModel extends SSBaseModel{
        global String xRefId {set; get;}
        global String apiActivityId {set; get;}
        global List<SSCCProductModel> products {set; get;}
        global String evalReqId {get;set;}
        global String reason{get;set;}
        global Integer extensionTerm {get;set;}
        global String transactionType {set; get;}
        global Integer quantity {set; get;}
        global Integer maxRetriesAllowed {set; get;}

        global String extnTerm {
            get{
                if(this.extensionTerm != null){
                   extnTerm = String.valueOf(this.extensionTerm);
                }
                return extnTerm;
            }
            set;
        } 
        global String extnReason {
            get{
                if(String.isNotBlank(this.reason)){
                    extnReason = this.reason;
                }else{
                    extnReason = '';
                }
                return extnReason;
            }
            set;
        } 
    }
    
}