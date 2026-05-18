global without sharing class SSLeadHelper {
    
    global static SSLeadApiModels.ResponseModel createLead(SSSubscriptionServiceModels.RequestModel trialSubsRequest, SSAccountModel accountInfo){
        SSLeadApiModels.ResponseModel response = new SSLeadApiModels.ResponseModel();
        SSLeadApiModels.RequestModel leadApiRequest = generateLeadCreationApiRequest(trialSubsRequest, accountInfo);
        List<SB_Rest_Service_Setting__mdt> sbRestServices = [SELECT End_Point__c, HttpMethod__c, Access_Key_Name__c, Access_Key__c, 
            Base_Domain__c FROM SB_Rest_Service_Setting__mdt WHERE MasterLabel = 'Lead API'];
        SB_Rest_Service_Setting__mdt sbRestService = sbRestServices.get(0);
        HttpRequest req = new HttpRequest();
        req.setMethod(sbRestService.HttpMethod__c);
        req.setEndpoint(sbRestService.End_Point__c);
        req.setHeader('content-type', 'application/json');
        req.setHeader('X-ApiKey', sbRestService.Access_Key__c);
        
        String body = JSON.serialize(leadApiRequest);
        System.debug('SSLeadHelper: createLead: requestBody '+body);
        req.setBody(body);
        req.setTimeout(120000);
        
        Http http = new Http();
        HTTPResponse res = http.send(req);
        Integer statusCode = res.getStatusCode();
        System.debug('SSLeadHelper: createLead: response Status '+statusCode);
        if (statusCode == 200) {
            String jsonresponse = res.getBody();
            System.debug('SSLeadHelper: createLead: responseBody '+jsonresponse);
            response = (SSLeadApiModels.ResponseModel)JSON.deserialize(jsonresponse, SSLeadApiModels.ResponseModel.class);
            if(String.isNotBlank(response.ContactId) && String.isNotBlank(response.ResponseId)){
                response.errors = null;
            } 
        }else{
            SSLeadApiModels.SSLeadApiError error = new SSLeadApiModels.SSLeadApiError();
            error.Type = 'Error';
            List<String> errorStrings = new List<String>();
            try{
                SSLeadApiModels.ResponseModel resp = (SSLeadApiModels.ResponseModel)JSON.deserialize(res.getBody(), SSLeadApiModels.ResponseModel.class);
                if(resp.Errors != null && resp.Errors.size() > 0){ 
                    for(SSLeadApiModels.SSLeadApiError err: resp.Errors){
                        errorStrings.add(err.Message);
                    }
                }
            }catch(Exception e){
                
            }
            error.Message = 'Lead creation api errored out with status code: '+statusCode;
            if(errorStrings.size() > 0){
                error.Message +=  ' and errors: '+String.join(errorStrings, ', ');
            }
            response.errors = new List<SSLeadApiModels.SSLeadApiError>();
            response.errors.add(error);
        }
                
        return response;
    }
    
    @AuraEnabled
    global static SSLeadApiModels.RequestModel generateLeadCreationApiRequest(SSSubscriptionServiceModels.RequestModel trialSubsRequest, SSAccountModel accountInfo){
        SSLeadApiModels.RequestModel req = new SSLeadApiModels.RequestModel();
        req.TransRefId = trialSubsRequest.xRefId;
        req.SourcePlatform = trialSubsRequest.sourcePlatform;                                                                            
                                                                                 
        SSLeadApiModels.SSLeadApiContact contact = new SSLeadApiModels.SSLeadApiContact();
        if(accountInfo != null && accountInfo.address != null){
            SSLeadApiModels.SSLeadApiAddress address = new SSLeadApiModels.SSLeadApiAddress();
            address.City = accountInfo.address.city;
            address.Country = accountInfo.address.country;
            address.PostalCode = accountInfo.address.postalCode;
            address.StateProvince = accountInfo.address.stateProvince;
            address.Street = accountInfo.address.streetAddress;   
            contact.address = address;
        }else if(trialSubsRequest.account != null && trialSubsRequest.account.address != null){
            SSLeadApiModels.SSLeadApiAddress address = new SSLeadApiModels.SSLeadApiAddress();
            address.City = trialSubsRequest.account.address.city;
            address.Country = trialSubsRequest.account.address.country;
            address.PostalCode = trialSubsRequest.account.address.postalCode;
            address.StateProvince = trialSubsRequest.account.address.stateProvince;
            address.Street = trialSubsRequest.account.address.streetAddress;   
            contact.address = address;
        }                     
        if(trialSubsRequest.account != null && String.isNotBlank(trialSubsRequest.account.accountName)){
            contact.CompanyName = trialSubsRequest.account.accountName;
        }else{
            contact.CompanyName = trialSubsRequest.contact.companyName;
        }
        contact.Email = trialSubsRequest.contact.email;
        contact.FirstName = trialSubsRequest.contact.firstName;
        contact.LastName = trialSubsRequest.contact.lastName;
        contact.JobTitle = trialSubsRequest.contact.jobTitle;
        contact.OptIn = trialSubsRequest.contact.optIn;
        contact.Phone = trialSubsRequest.contact.phone;
        contact.AccountId = trialSubsRequest.account.accountId;
        req.Contact = contact;
                                                                                 
        SSLeadApiModels.SSLeadApiInfo leadApiInfo = new SSLeadApiModels.SSLeadApiInfo();
        leadApiInfo.AssetCode = trialSubsRequest.leadInfo.assetCode;
        leadApiInfo.TacticCode = trialSubsRequest.leadInfo.tacticCode;                                     
        leadApiInfo.LeadPassThru = trialSubsRequest.leadInfo.leadPassThru; 
        if(trialSubsRequest.trialDuration == null){
            leadApiInfo.TrialDuration = 30;
        }else{
            leadApiInfo.TrialDuration = trialSubsRequest.trialDuration;
        }
        req.LeadInfo = leadApiInfo;
		System.debug('Request Lead API: '+JSON.serialize(req));                                                                                                       
        return req;
    }
}