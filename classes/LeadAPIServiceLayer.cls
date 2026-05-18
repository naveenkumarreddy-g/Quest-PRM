global without sharing class LeadAPIServiceLayer {

    public class InvocableRequest {
        //@InvocableVariable(label='params' required=true)
        //public LeadAPIDomain.UpsertDto params;	<-- can't define this as a variable in flow.  aura enabled classes apparently have to be top level not sub-classes of a class.  
        @InvocableVariable(label='email' required=false)
        public string email;
        @InvocableVariable(label='firstName' required=false)
        public string firstName;
        @InvocableVariable(label='lastName' required=false)
        public string lastName;
        @InvocableVariable(label='phone' required=false)
        public string phone;
        @InvocableVariable(label='countryID' required=false)
        public string countryID;
        @InvocableVariable(label='countryCode' required=false)
        public string countryCode;
        @InvocableVariable(label='street' required=false)
        public string street;
        @InvocableVariable(label='city' required=false)
        public string city;
        @InvocableVariable(label='stateID' required=false)
        public string stateID;
        @InvocableVariable(label='stateName' required=false)
        public string stateName;
        @InvocableVariable(label='zip' required=false)
        public string zip;
        @InvocableVariable(label='company' required=false)
        public string company;
        @InvocableVariable(label='industry' required=false)
        public string industry;
        @InvocableVariable(label='cmsid' required=false)
        public string cmsid;
        @InvocableVariable(label='leadSource' required=false)
        public string leadSource;
        @InvocableVariable(label='campaignName' required=false)
        public string campaignName;
        @InvocableVariable(label='campaignId' required=false)
        public string campaignId;
        @InvocableVariable(label='productInterestID' required=false)
        public string productInterestID;
        @InvocableVariable(label='productGroupID' required=false)
        public string productGroupID;
        @InvocableVariable(label='productHierarchyID' required=false)
        public string productHierarchyID;
        @InvocableVariable(label='comments' required=false)
        public string comments;
        @InvocableVariable(label='recordType' required=false)
        public string recordType;
        @InvocableVariable(label='mdmAccountId' required=false)
        public string mdmAccountId;	
        @InvocableVariable(label='accountType' required=false)
        public string accountType;	
        @InvocableVariable(label='routingType' required=false)
        public string routingType;	
        @InvocableVariable(label='type' required=false)
		public string type;			
	}

	public class InvocableResponse {
		@InvocableVariable(label='Message')
		public String message;
		@InvocableVariable(label='Success')
		public Boolean success;
		@InvocableVariable(label='Lead Id')
		public String leadId;
	}

	@InvocableMethod(label='CreateLead')
	public static List<InvocableResponse> InvokeService(List<InvocableRequest> requests) {
		System.debug('LeadAssignmentHandler.InvokeService :: requests = ' + requests);
		InvocableRequest req = requests[0];
		
		List<InvocableResponse> responses = new List<InvocableResponse>();
		InvocableResponse response = new InvocableResponse();

        try {
        	LeadAPIDomain.UpsertDto params = convertFlowAPIRequest(req);        
			LeadAPIDomain.ResponseDto ret = upsertLead(params);
            response.leadId = ret.leadId;
            response.success = true;
        } catch (Exception ex) {
            response.leadid = '';
            response.message = ex.getTypeName() + ': ' + ex.getMessage();
            response.success = false;
        }

		responses.add(response);
		return responses;
	}

    private static LeadAPIDomain.UpsertDto convertFlowAPIRequest(InvocableRequest req) {
        LeadAPIDomain.UpsertDto ret = new LeadAPIDomain.UpsertDto();

        ret.registrationDate = System.today();
        ret.assetCode = 'Create from Case';
        ret.assetName = 'Create from Case';
        ret.skipDQ = true; 	//18130 TS leads should skip DQ since they're customers

        ret.email = req.email;
        ret.firstName = req.firstName;
        ret.lastName = req.lastName;
        ret.phone = req.phone;
        ret.countryID = req.countryID;
        ret.countryCode = req.countryCode;
        ret.street = req.street;
        ret.city = req.city;
        ret.stateID = req.stateID;
        ret.stateName = req.stateName;
        ret.zip = req.zip;
        ret.company = req.company;
        ret.industry = req.industry;
        ret.cmsid = req.cmsid;
        ret.leadSource = req.leadSource;
        ret.campaignName = req.campaignName;
        ret.campaignId = req.campaignId;
        ret.productInterestID = req.productInterestID;
        ret.productGroupID = req.productGroupID;
        ret.productHierarchyID = req.productHierarchyID;
        ret.comments = req.comments;
        ret.recordType = req.recordType;
        ret.mdmAccountId = req.mdmAccountId;	
        ret.accountType = req.accountType;	
        ret.routingType = req.routingType;	
		ret.type = req.type;	
        
        return ret;
    }

    @AuraEnabled(cacheable=false)
    public static LeadAPIDomain.ResponseDto searchForLeadById(Id leadId) {

        try {
            return LeadAPIDomain.getLeadById(leadId);
        }
        catch (Exception ex) {
            IntegrationLogService.createIntegrationLogRecordAsync(
                leadId, 
                null, 
                'Lead API Service Layer Error - ' + ex.getMessage(),
                '',
                '',
                'searchForLeadById',
                'Quest API: Leads', 
                true,					
                ex.getStackTraceString());
            
            throw new LeadAPIDomain.ApiException(ex.getMessage() + ' : ' + ex.getStackTraceString());
        }
    }

    @AuraEnabled(cacheable=false)
    public static LeadAPIDomain.ResponseDto searchForLeadByEmail(String emailAddr) {

        try {
            return LeadAPIDomain.getLeadByEmail(emailAddr);
        }
        catch (Exception ex) {
            IntegrationLogService.createIntegrationLogRecordAsync(
                null, 
                null, 
                'Lead API Service Layer Error - ' + ex.getMessage(),
                emailAddr,
                '',
                'searchForLeadByEmail',
                'Quest API: Leads', 
                true,					
                ex.getStackTraceString());
            
            throw new LeadAPIDomain.ApiException(ex.getMessage() + ' : ' + ex.getStackTraceString());
        }
    }

    @AuraEnabled(cacheable=false)
    public static LeadAPIDomain.ResponseDto upsertLead(LeadAPIDomain.UpsertDto params) {
        
        try {
            return LeadAPIDomain.upsertLead(params);
        }
        catch (Exception ex) {
            IntegrationLogService.createIntegrationLogRecordAsync(
                null, 
                null, 
                'Lead API Service Layer Error - ' + ex.getMessage(),
                JSON.serialize(params),
                '',
                'upsertLead',
                'Quest API: Leads', 
                true,					
                ex.getStackTraceString());
            
            throw new LeadAPIDomain.ApiException(ex.getMessage() + ' : ' + ex.getStackTraceString());
        }
    }
 
    //ADO 12143 convert trial api to use new single Lead API
    @AuraEnabled(cacheable=false)
    public static LeadAPIModels.ResponseModel createLeadForTrial(SSSubscriptionServiceModels.RequestModel trialSubsRequest, SSAccountModel accountInfo, List<product2> products) {

        LeadAPIModels.ResponseModel response = new LeadAPIModels.ResponseModel();

        try {
            LeadAPIDomain.UpsertDto params = convertTrialAPIRequest(trialSubsRequest, accountInfo, products);
            LeadAPIDomain.ResponseDto ret = upsertLead(params);
            response = convertTrailAPIResponse(ret);
        } catch (Exception ex)
        {
            IntegrationLogService.createIntegrationLogRecordAsync(
                null, 
                null, 
                'Lead API Service Layer Error - ' + ex.getMessage(),
                JSON.serialize(trialSubsRequest,true),
                '',
                'createLeadForTrial',
                'Quest API: Leads', 
                true,					
                ex.getStackTraceString());
            
            response.Status = 400;
            response.Errors = new List<LeadAPIModels.LeadApiError>();
            response.Errors.add(new LeadAPIModels.LeadApiError(ex.getTypeName(), ex.getMessage()));
            response.Success = false;
        }
        return response;
    }

    private static LeadAPIDomain.UpsertDto convertTrialAPIRequest(SSSubscriptionServiceModels.RequestModel trialSubsRequest, SSAccountModel accountInfo, List<product2> products){
        LeadAPIDomain.UpsertDto req = new LeadAPIDomain.UpsertDto();

        req.isTrialLead = true;
        req.recordType = LeadAPIDomain.TRIAL_LEAD_RT;
        req.leadSource = 'SaaS Trial';
        req.type = 'MQL';
		req.skipDQ = true;	//18080 Trial leads should skip DQ since they're customers
        req.routingType = 'Sales Rep';	//18688 forgot to default
        
        //req.TransRefId = trialSubsRequest.xRefId;
        //req.SourcePlatform = trialSubsRequest.sourcePlatform;                                                                             
                                                                                 
        if(accountInfo != null && accountInfo.address != null){
            req.city = accountInfo.address.city;
            req.countryCode = accountInfo.address.country;    
            req.zip = accountInfo.address.postalCode;
            req.stateName = accountInfo.address.stateProvince;    
            req.street = accountInfo.address.streetAddress;   
        }else if(trialSubsRequest.account != null && trialSubsRequest.account.address != null){
            req.city = trialSubsRequest.account.address.city;
            req.countryCode = trialSubsRequest.account.address.country;
            req.zip = trialSubsRequest.account.address.postalCode;
            req.stateName = trialSubsRequest.account.address.stateProvince;
            req.street = trialSubsRequest.account.address.streetAddress;   
        }                     
        if(trialSubsRequest.account != null && String.isNotBlank(trialSubsRequest.account.accountName)){
            req.company = trialSubsRequest.account.accountName;
        }else{
            req.company = trialSubsRequest.contact.companyName;
        }
        req.email = trialSubsRequest.contact.email;
        req.firstName = trialSubsRequest.contact.firstName;
        req.lastName = trialSubsRequest.contact.lastName;
        req.title = trialSubsRequest.contact.jobTitle;
        req.optIn = trialSubsRequest.contact.optIn;
        req.phone = trialSubsRequest.contact.phone;
        //req.AccountId = trialSubsRequest.account.accountId;
                                                            
        //ADO 18174 set registration date to today
        req.registrationDate = System.today();
        
        req.assetCode = trialSubsRequest.leadInfo.assetCode;
        req.campaignName = trialSubsRequest.leadInfo.tacticCode;
        if (string.isBlank(req.campaignName)) req.campaignName = 'No Referrer';
		//req.LeadPassThru = trialSubsRequest.leadInfo.leadPassThru; 
		
        if(trialSubsRequest.trialDuration == null){
            //req.TrialDuration = 30;
        }else{
            //req.TrialDuration = trialSubsRequest.trialDuration;
        }

        if (products != null && products.size() > 0)
        {
            req.productInterestID = null;
            req.productGroupID = products[0].Product_Hierarchy__r.Assignment_Sales_Team__c;
            req.productHierarchyID= products[0].Product_Hierarchy__c;
        }
        
        return req;
    }
    
    @testVisible                                                                                                                                                                                             
    private static LeadAPIModels.ResponseModel convertTrailAPIResponse(LeadAPIDomain.ResponseDto resp) {
        LeadAPIModels.ResponseModel response = new LeadAPIModels.ResponseModel();

        response.ContactId  = resp.leadId;   // ** DO **
        response.ResponseId = resp.leadId;  // ** DO **
        response.Status = 201;  //return 201 if successful, 200 if validation error, 400 if fatal error
        response.Success = true;
        response.errors = new List<LeadAPIModels.LeadAPIError>();

        return response;
    }

    //ADO 14309 lead for case hard fail from portal
    @AuraEnabled(cacheable=false)
    public static LeadAPIModels.ResponseModel createLeadForCaseAPI(Id caseId, SCP_CaseAPIDomain.CaseCreateDto caseRequest) {

        LeadAPIModels.ResponseModel response = new LeadAPIModels.ResponseModel();

        try {
            LeadAPIDomain.UpsertDto params = convertCaseAPIRequest(caseId, caseRequest);
            LeadAPIDomain.ResponseDto ret = upsertLead(params);
            response = convertTrailAPIResponse(ret);
        } catch (Exception ex)
        {
            IntegrationLogService.createIntegrationLogRecordAsync(
                null, 
                null, 
                'Lead API Service Layer Error - ' + ex.getMessage(),
                JSON.serialize(caseRequest,true),
                '',
                'createLeadForCaseAPI',
                'Quest API: Leads', 
                true,					
                ex.getStackTraceString());
            
            response.Status = 400;
            response.Errors = new List<LeadAPIModels.LeadApiError>();
            response.Errors.add(new LeadAPIModels.LeadApiError(ex.getTypeName(), ex.getMessage()));
            response.Success = false;
        }
        return response;
    }

    private static LeadAPIDomain.UpsertDto convertCaseAPIRequest(Id caseId, SCP_CaseAPIDomain.CaseCreateDto caseRequest){
        LeadAPIDomain.UpsertDto req = new LeadAPIDomain.UpsertDto();

        case cse = [select id, casenumber, accountId, account.name, account.industry__c, account.country__c, account.state__c, 
                    account.billingcity, account.billingCountry, account.billingpostalcode, account.billingState, account.billingstreet,
                    contactId, contact.firstname, contact.lastname, contact.email, contact.title, contact.email_opt_In__c, contact.phone, 
                    scp_support_product__c, scp_support_product__r.name, scp_support_product__r.Assignment_Sales_Team__c,
                    suppliedname, suppliedemail, suppliedcompany, suppliedphone
                    from case where id = :caseId limit 1];
        
        req.isTrialLead = true;
        req.recordType = LeadAPIDomain.DEFAULT_LEAD_RT;
        req.leadSource = 'Support - Hard Fail';
        req.type = 'MQL';
        req.campaignName = 'Hardfails';	
        req.comments = 'Case = ' + cse.caseNumber + '; Support Product = ' + cse.scp_support_product__r.Name;
		req.routingType = 'Renewals';
        req.skipDQ = true;	//18130 TS leads should skip DQ since they're customers
        
        //If case has an account, take info from the account
        if (cse.AccountId != null) {
            req.mdmAccountId = cse.AccountId;
            req.company = cse.account.name;
            req.industry = cse.account.industry__c;
            req.city = cse.account.billingCity;
            req.countryId = cse.account.country__c;
            if (string.isblank(req.countryId)) req.countryCode = cse.account.billingCountry;
            req.zip = cse.account.billingPostalCode;
            req.stateId = cse.account.state__c;
            if (string.isblank(req.stateId)) req.stateName = cse.account.billingstate;
            req.street = cse.account.billingstreet;
            
        //else all we have is the "supplied" fields
        } else {
            req.company = cse.suppliedCompany;
            req.city = 'Unknown';
            req.countryCode = 'United States';
            req.zip = '11111';
            req.stateName = 'California';
            req.street = 'Unknown';
        }                     

        //If case has a contact, take info from contact
        if (cse.ContactId != null) {
            req.matchedContactId = cse.contactId;
            req.email = cse.contact.email;
            req.firstName = cse.contact.firstName;
            req.lastName = cse.contact.lastName;
            req.title = cse.contact.title;
            req.optIn = cse.contact.Email_Opt_In__c;
            req.phone = cse.contact.phone;
            
            //Else all we have is the "supplied" fields
        } else {
            req.email = cse.suppliedEmail;
            req.firstName = 'Unknown';
            req.lastName = 'Unknown';
            if (!string.isblank(cse.suppliedName)) {
                req.lastName = cse.suppliedName;
                if (cse.suppliedName.contains(' '))
                {
                    Integer pos = cse.suppliedName.indexOf(' ');
                    req.firstName = cse.suppliedName.substring(0, pos).trim();
                    req.lastName = cse.suppliedName.substring(pos + 1).trim();
                }
            } 
            req.title = 'Unknown';
            req.optIn = false;
            req.phone = cse.suppliedPhone;            
        }
                                                                                 
        req.productInterestID = null;
        req.productGroupID = cse.scp_support_product__r.Assignment_Sales_Team__c;
        req.productHierarchyID = null;

        return req;
    }
}