global class LeadAPIModels {

    global class TrialLeadModel {
        global String leadId {set; get;}
        global String tacticCode {set; get;}
        global String assetCode {set; get;}
        global String assetComments {set; get;}
        global String leadPassThru {set; get;}
    }

    global class RequestModel{
        global String TransRefId {set; get;}
        global LeadApiContact Contact {set; get;}
        global LeadApiInfo LeadInfo {set; get;}
        global String SourcePlatform {set; get;}
    }
    
    global class ResponseModel{
        global String ContactId {get; set;}
        global String ResponseId {get; set;}
        global Integer Status {get; set;}
        global Boolean Success {get; set;}
        global List<LeadApiError> Errors {set; get;}
    }
    
    global class LeadApiContact{
        global LeadApiAddress Address {set; get;}
        global String CompanyName {set; get;}
        global String Email {set; get;}
        global String FirstName {set; get;}
        global String LastName {set; get;}
        global String JobTitle {set; get;}
        global Boolean OptIn {set; get;}
        global String Phone {set; get;}
        global String AccountId {set; get;}
    }
    
    global class LeadApiAddress{
        global String City {set; get;}
        global String Country {set; get;}
        global String PostalCode {set; get;}
        global String StateProvince {set; get;}
        global String Street {set; get;}
    }
    
    global class LeadApiInfo{
        global String AssetCode {set; get;}
        global String TacticCode {set; get;}
        global Integer TrialDuration {set; get;}
        global String LeadPassThru {set; get;}
    }
    
    global class LeadApiError{
        global String Type {set; get;}
        global String Message {set; get;}

        global LeadAPIError() { }
        
        global LeadAPIError(string t, string m) {
            this.Type = t;
            this.Message = m;
        }

    }
    
}