global class SSLeadApiModels {
    
    global class RequestModel{
        global String TransRefId {set; get;}
        global SSLeadApiContact Contact {set; get;}
        global SSLeadApiInfo LeadInfo {set; get;}
        global String SourcePlatform {set; get;}
    }
    
    global class ResponseModel{
        global String ContactId {get; set;}
        global String ResponseId {get; set;}
        global Integer Status {get; set;}
        global Boolean Success {get; set;}
        global List<SSLeadApiError> Errors {set; get;}
    }
    
    global class SSLeadApiContact{
        global SSLeadApiAddress Address {set; get;}
        global String CompanyName {set; get;}
        global String Email {set; get;}
        global String FirstName {set; get;}
        global String LastName {set; get;}
        global String JobTitle {set; get;}
        global Boolean OptIn {set; get;}
        global String Phone {set; get;}
        global String AccountId {set; get;}
    }
    
    global class SSLeadApiAddress{
        global String City {set; get;}
        global String Country {set; get;}
        global String PostalCode {set; get;}
        global String StateProvince {set; get;}
        global String Street {set; get;}
    }
    
    global class SSLeadApiInfo{
        global String AssetCode {set; get;}
        global String TacticCode {set; get;}
        global Integer TrialDuration {set; get;}
        global String LeadPassThru {set; get;}
    }
    
    global class SSLeadApiError{
        global String Type {set; get;}
        global String Message {set; get;}
    }
}