global class LightningFlowHelper {
    
	global class InvocableRequest {
		@InvocableVariable(label='Service Action' required=true)
		global string action; 
        
        //For mass email
		@InvocableVariable(label='Case Id')
		global Id caseId;
        @InvocableVariable(label='Collection of Contact or User Ids')
        public Id[] contactIdSet;
        @InvocableVariable(label='Email Template Name')
        public string emailTemplate;
        @InvocableVariable(label='From Email Address (Org Wide Address)')
        public string fromEmail;    
        
        //For sales credits & forecast groups
        @InvocableVariable(label='Quote Id')
        global id quoteId;
        @InvocableVariable(label='Quote Line Id')
        global id quoteLineId;
        @InvocableVariable(label='Quote Line Id List')
        global string quoteLineIdList;
        @InvocableVariable(label='Opportunity Id')
        global id opptyId;
        @InvocableVariable(label='Queue Id')
        global id queueId;
    }

	global class InvocableResponse {
		@InvocableVariable(label='Message')
		global String message;
		@InvocableVariable(label='Success')
		global Boolean success;
		@InvocableVariable(label='Data')
		global String data;
	}
    
	@InvocableMethod(label='InvokeService')
	global static List<InvocableResponse> InvokeService(List<InvocableRequest> requests) {
		System.debug('LightningFlowHelper.InvokeService :: requests = ' + requests);
		InvocableRequest req = requests[0];
		
		List<InvocableResponse> responses = new List<InvocableResponse>();
		InvocableResponse response = new InvocableResponse();

        system.debug('LightningFlowHelper.InovkeService: ' + req.action);
        
		if (req.action == 'SendMassEmail') {
			return LightningFlowHelper.SendMassEmail(req);
        } else if (req.action == QuoteLineQueueHelper.EVENT_CREATE_SALES_CREDIT) {
			return LightningFlowHelper.QuoteLineEventCreateSalesCredit(requests);	// bulk
        //} else if (req.action == QuoteLineQueueHelper.EVENT_CREATE_FORECAST_GROUPS) {
		//	return LightningFlowHelper.QuoteLineEventProcessSalesCredits(requests);	// not a flow, changed to a trigger.
        } else if (req.action == 'RefreshSalesCreditsButton') {
			return LightningFlowHelper.RefreshSalesCreditsButton(requests);	
        } else if (req.action == 'ValidateSalesCredits') {	//21808 validation on quote submit for processing
			return LightningFlowHelper.ValidateSalesCredits(requests);	
        } else {		
			response.success = false;
			response.message = 'The selected action does not exist';
		}

        system.debug('LightningFlowHelper.InovkeService: leaving with message ' + response.message);

		responses.add(response);
		return responses;
	}
    
        
    global static List<InvocableResponse> RefreshSalesCreditsButton(List<InvocableRequest> requests)
    {
        system.debug('LightningFlowHelper.RefreshSalesCreditsButton: start, req = ' + requests);
        
        List<InvocableResponse> responses = new List<InvocableResponse>();
        list<id> quoteIdSet = new list<id>();
        
        for (InvocableRequest req : requests) {
            InvocableResponse response = new InvocableResponse();
            response.success = false;
            
            system.debug('quote id ' + req.quoteid);
            
            if (req.quoteId == null)
            {
                response.message = 'Quote Id is null, cannot process record.';
            } else {
                
                try {
                    
                    system.debug('LightningFlowHelper.RefreshSalesCreditsButton: processing quote line ' + req.quoteLineId);
                    
                    quoteIdSet.add(req.quoteId);
                    
                    response.success = true;
                    response.message = '';
                    
                } catch (Exception ex)
                {
                    //Flow updates the queue table
                    response.message = 'Unexpected error in LightningFlowHelper.RefreshSalesCreditsButton: ' + ex.getmessage() + ' - ' + ex.getstacktracestring();
                    
                    system.debug('LightningFlowHelper.RefreshSalesCreditsButton: error: ' + response.message);
                }
                
            }
            responses.add(response);
        }
        
        //Add events to process for the successful quotes
        if (quoteIdSet != null)
        {
            //executionFlowutility.RenewalCreationIsRunning = true;  <-- don't set when from the button
			QuoteLineTriggerHandler.doRenewalQuoteAssignments(quoteIdSet, true);           
        }
        
		return responses; 
		
	}
    
    global static List<InvocableResponse> ValidateSalesCredits(List<InvocableRequest> requests)
    {
        system.debug('LightningFlowHelper.ValidateSalesCredits: start, req = ' + requests);
        
        List<InvocableResponse> responses = new List<InvocableResponse>();
        list<id> quoteIdSet = new list<id>();
        
        for (InvocableRequest req : requests) {
            system.debug('quote id ' + req.quoteid);
            
            //Get quote IDs
            if (req.quoteId != null)
                quoteIdSet.add(req.quoteId);
        }

        //Get quote lines for quotes
        map<id, string> quoteLineIdMap = new map<id, string>();
        map<id, set<id>> qIdtoqlIdMap = new map<id, set<id>>();
        for(sbqq__quoteline__c ql : [select id, name, sbqq__quote__c from sbqq__quoteline__c where sbqq__quote__c in :quoteIdSet])
        {
            system.debug('LightningFlowHelper.ValidateSalesCredits: have quote line ' + ql.name);
            
            if (!qIdtoqlIdMap.containskey(ql.SBQQ__Quote__c))
                qIdToqlIdMap.put(ql.sbqq__quote__c, new set<id>());
            qIdToQLIdMap.get(ql.sbqq__quote__c).add(ql.id);
                
            quoteLineIdMap.put(ql.id, ql.name);
        }
        
        //Validate sales credits for quotes, need to return errors by quote line not by sales credit
        map<id, string> errorlist = new map<id, string>();
        try {
            
            system.debug('LightningFlowHelper.ValidateSalesCredits: call validate with lines ' + quoteLineIdMap);
            
            errorList = ProductSalesCreditTriggerHelper.validate(quoteLineIdMap.keyset(), false);
            
        } catch (Exception ex)
        {
            //Flow updates the queue table
            InvocableResponse response = new InvocableResponse();
            response.message = 'Unexpected error in LightningFlowHelper.ValidateSalesCredits: ' + ex.getmessage() + ' - ' + ex.getstacktracestring();
            
            system.debug('LightningFlowHelper.ValidateSalesCredits: error: ' + response.message);
            responses.add(response);
            return responses;
        }

        system.debug('LightningFlowHelper.ValidateSalesCredits: checking for errors ' + errorList);

        //Return status by quote
        for (InvocableRequest req : requests)
        {
            InvocableResponse response = new InvocableResponse();
            response.success = true;
            response.message = '';

            id quoteId = req.quoteId;

            system.debug('LightningFlowHelper.ValidateSalesCredits: working on quote ' + quoteId);

			//Get quote lines            
            if(qIdToQLIdMap.containskey(quoteId))
            {
                for (id qlId : qIdToQLIdMap.get(quoteId))
                {
                    system.debug('LightningFlowHelper.ValidateSalesCredits: working on quote line ' + qlId);

                    string qlName = quoteLineIdMap.get(qlId);
                    string qlMsg = '';
                    
                    if(errorList.containskey(qlId))
                    {
                        //Get quote line name to be more user friendly
						qlMsg = errorList.get(qlId) + '\r\n';
                        system.debug('LightningFlowHelper.ValidateSalesCredits: have error ' + qlMsg);
                        response.success = false;
                        response.message += qlName + ': ' + qlMsg + '\r\n';
                    }
                }
            }
            system.debug('LightningFlowHelper.ValidateSalesCredits: adding response for quote ' + quoteId + ' - ' + response);
            responses.add(response);
        }
        
        system.debug('LightningFlowHelper.ValidateSalesCredits: returning ' + responses);

		return responses; 
	}
    
    global static List<InvocableResponse> QuoteLineEventCreateSalesCredit(List<InvocableRequest> requests)
    {
        system.debug('LightningFlowHelper.QuoteLineEventCreateSalesCredit: start, req = ' + requests);
        
        List<InvocableResponse> responses = new List<InvocableResponse>();
               map<id, sbqq__quoteline__c> quoteLines = new map<id, sbqq__quoteline__c>();
        set<id> quoteIdSet = new set<id>();
        
        for (InvocableRequest req : requests) {
            InvocableResponse response = new InvocableResponse();
            response.success = false;
            
            system.debug('quote line list ' + req.quoteLineIdList);
            system.debug('queue id ' + req.queueId);
            
            if (req.quoteLineIdList == null || req.quoteLineIdList == '' || req.queueId == null)
            {
                response.message = 'Quote Line Id List or Queue Id is null, cannot process record.';
            } else {
                
                try {
                    
                    system.debug('LightningFlowHelper.QuoteLineEventCreateSalesCredit: processing quote line ' + req.quoteLineId);
                    
                    for (id ql : (Set<Id>) JSON.deserialize(req.quoteLineIdList, Set<Id>.class))
                    {
                        quoteLines.put(ql, null);
                    }
                    
                    QuoteLineTriggerHandler.createProductSalesCredits(quoteLines);
                    
                    quoteIdSet.add(req.quoteId);
                    
                    response.success = true;
                    response.message = '';
                    
                } catch (Exception ex)
                {
                    //Flow updates the queue table
                    response.message = 'Unexpected error in LightningFlowHelper.QuoteLineEventCreateSalesCredit: ' + ex.getmessage() + ' - ' + ex.getstacktracestring();
                    
                    system.debug('LightningFlowHelper.QuoteLineEventCreateSalesCredit: error: ' + response.message);
                }
                
            }
            responses.add(response);
        }
        
        //Add events to process for the successful quotes
        if (quoteIdSet != null)
        {
			QuoteLineQueueHelper.handleForecastGroupCreationAsync(quoteIdSet, 'PE-CreateSC');           
        }
        
		return responses;        
    }
    
    /*
    global static List<InvocableResponse> QuoteLineEventProcessSalesCredits(List<InvocableRequest> requests)
    {
        system.debug('LightningFlowHelper.QuoteLineEventProcessSalesCredits: start, requests: ' + requests);
        
		List<InvocableResponse> responses = new List<InvocableResponse>();
        for (InvocableRequest req : requests) 
        {
            InvocableResponse response = new InvocableResponse();
            response.success = false;
            
            if (req.quoteId == null || req.queueId == null)
            {
                response.message = 'Quote Id or Queue Id is null, cannot process record.';
            } else {
                try {
                    system.debug('LightningFlowHelper.QuoteLineEventProcessSalesCredits: processing quote line ' + req.quoteLineId);
                    
                    ProductSalesCreditTriggerHelper.handleSalesCreditPlatformEvent(new list<Id>{ req.quoteId });
                    
                    response.success = true;
                    response.message = '';
                    
                } catch (Exception ex)
                {
                    //Flow updates the queue table
                    response.message = 'Unexpected error in LightningFlowHelper.QuoteLineEventProcessSalesCredits: ' + ex.getmessage() + ' - ' + ex.getstacktracestring();
                    
                    system.debug('LightningFlowHelper.QuoteLineEventProcessSalesCredits: error: ' + response.message);
                }
            }
            
            responses.add(response);
        }
		return responses;       
    }
    */
    
	global static List<InvocableResponse> SendMassEmail(InvocableRequest req) {
		
		List<InvocableResponse> responses = new List<InvocableResponse>();
		InvocableResponse response = new InvocableResponse();
		response.success = false;

        system.debug('LightningFlowHelper.SendMassEmail: ' + req);
        
        if (req == null || req.caseId == null || req.contactIdSet == null || string.isblank(req.emailTemplate) || string.isblank(req.fromEmail))
        {
			response.message = 'Request is null, case Id is missing, contact Id Set is missing, Template is missing, or From Email is missing.';
        } else 
        {
            id caseId = req.caseId;
            id[] contactIdSet = req.contactIdSet;
            string template = req.emailTemplate;
            string fromEmail = req.fromEmail;
            
            List<OrgWideEmailAddress> owa = [select id from OrgWideEmailAddress where address = :fromEmail limit 1];
            List<EmailTemplate> t = [select id from EmailTemplate where name = :template limit 1];
            if (owa == null || owa.size() == 0)
            {
                response.message = 'Cannot find org wide email address ' + fromEmail;
            }
            else if (t == null || t.size() == 0) 
            {
                response.message = 'Cannot find email template with name = ' + template;
            }
            else
            {
		        system.debug('LightningFlowHelper.SendMassEmail - sending email');
                
                try {
                    /*  <-- CANNOT USE VISUAL FORCE WITH MASS EMAIL MESSAGE
                    Messaging.MassEmailMessage message = new Messaging.MassEmailMessage();
                    message.setTemplateId(t.Id);
                    
                    // Send mass email to contacts of account associated with each updated case.  Same case ID
                    //   for each Contact Id
                    Id[] targetObjectIds = new Id[] {};
                    Id[] whatIds = new Id[] {};
                    
                    for (id c : contactIdSet) {
                        targetObjectIds.add(c);
                        whatIds.add(caseId);
                    }

                    message.saveAsActivity = false;
                    message.setTargetObjectIds(targetObjectIds);
                    message.setWhatIds(whatIds);
                    Messaging.sendEmail(new Messaging.Email[] {message});
                    */
                         
                    List<Messaging.SingleEmailMessage> emailList = new List<Messaging.SingleEmailMessage>();
                    for (id c : contactIdSet)
                    {
                        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                        email.saveAsActivity = false;
                        email.setTemplateId(t[0].id);
                        email.setTargetObjectId(c);
                        email.setWhatId(req.caseId);
                        email.setOrgWideEmailAddressId(owa[0].id);
                        emailList.add(email);
                    }
                    
                    if((!Test.isRunningTest() || throwError_Test == true) && emailList != null && emailList.size() > 0) {
                      Messaging.SendEmailResult[] r = Messaging.sendEmail(emailList);
                    }
                    
                    response.message = 'Email sent successfully';
                    response.success = true;
                } catch (Exception ex)
                {
                    ErrorLog__c err = new ErrorLog__c();
                    err.Description__c = ex.getMessage() + '\r\n\r\n' + ex.getStackTraceString();
                    err.Source__c = 'LightningFlowHelper.SendMassEmail';
                    err.Source_Record_Id__c = req.caseId;
                    err.Severity__c = 'High';
                    err.SCP_Additional_Info__c = req.tostring();
                    insert err; 
                    
                    system.debug('LightningFlowHelper.SendMassEmail: created error log ' + err);
                    
                    response.message = 'Unexpected error in LightningFlowHelper.SendMassEmail: ' + ex.getmessage() + ' - ' + ex.getstacktracestring();
                }
            }
        }
        
        system.debug('LightningFlowHelper.SendMassEmail: leaving with message ' + response.message);
        
		responses.add(response);
		return responses;
	}

    
    
    //Below:  called by PicklistFilteredByRecordType aura component, used in New Compliance Audit/Moratrium flows

    public static integer responseCode_Test = 0;
	public static boolean throwError_Test = false;
    
    @AuraEnabled 
    public static String getPicklistValueBasedonRecordType(String objectAPIName, String fieldAPIName, String recordTypeDeveloperName){
        List<picklistValue> picklistValues = getvalues(objectAPIName, fieldAPIName, recordTypeDeveloperName);
        return JSON.serialize(picklistValues);
    }

    public static List<picklistValue> getValues(String objectAPIName, String fieldAPIName, String recordTypeDeveloperName)
    {
        list<PicklistValue> picklistValues = new list<PicklistValue>();
        
        system.debug('object ' + objectAPIName);
        system.debug('field ' + fieldAPIName);
        system.debug('recordtype ' + recordTypeDeveloperName);
        
        //get record type Id
        list<RecordType> recordTypes = [Select Id, Name From RecordType  Where SobjectType = :objectAPIName and DeveloperName = :recordTypeDeveloperName limit 1];
        Id recordTypeId = (!recordTypes.isEmpty()) ? recordTypes.get(0).Id : null;
        
        if(recordTypeId != null){
            
            String method = 'GET';
            String endpoint = String.format('/services/data/v47.0/ui-api/object-info/{0}/picklist-values/{1}/{2}', new String[]{ objectAPIName, recordTypeId, fieldAPIName });
            
            system.debug(endpoint);
            
            HttpRequest request = new HttpRequest();
            
            request.setEndpoint('callout:UI_API_Named_Credentials'+endPoint);
            request.setMethod(method);
            
            HTTPResponse response;
            integer code = 0;
            string status = '';
            string retString = '';
            
            if (test.isRunningTest())
            {
                code = responseCode_Test;
                status = 'some bogus status';
                retString = '{"controllerValues":{},"defaultValue":null,"eTag":"3383f2b0c12aed62e295bebe463f2f6b","url":"/services/data/v47.0/ui-api/object-info/Compliance__c/picklist-values/0121O000001hhAhQAI/Primary_Nominating_BU__c",' +
                            '"values":[{"attributes":null,"label":"DP/KACE","validFor":[],"value":"DP/KACE"},' +
                            '{"attributes":null,"label":"IM","validFor":[],"value":"IM"},' +
                            '{"attributes":null,"label":"OI","validFor":[],"value":"OI"},' +
                            '{"attributes":null,"label":"MPM","validFor":[],"value":"MPM"},' +
                            '{"attributes":null,"label":"ALL","validFor":[],"value":"ALL"}]}';
                    }
            else
            {
                response = (new Http()).send(request);
                code = response.getStatusCode();
                status = response.getStatus();
                retString = response.getBody();
            }
            
            if(code == 200){

                system.debug('body = ' + retString);
                
                Map<String,Object> root = (Map<String,Object>) JSON.deserializeUntyped(retString);
                if(root.containsKey('values')){ 
                    List<Object> picklistVals = (List<Object>)root.get('values');
                    for(Object picklistVal : picklistVals){
                        Map<String,Object> picklistValMap = (Map<String,Object>) picklistVal;
                        picklistValue pickVal = new picklistValue();
                        pickVal.value = (String) picklistValMap.get('value');
                        pickVal.label = (String) picklistValMap.get('label');
                        
                        system.debug('label = ' + pickVal.label + ', value = ' + pickVal.value);
                        
                        picklistValues.add(pickVal);
                    }
                }
                
            } 
            else 
            {
                System.debug('The status code returned was not expected: ' + code + ' ' + status);
                
                picklistValue pickVal = new picklistValue();
                pickVal.value = 'Callout was not successful, creating dummy Value1';
                pickVal.label = 'Callout was not successful, creating dummy Label1';
                picklistValues.add(pickVal);
                pickVal = new picklistValue();
                pickVal.value = 'Callout was not successful, creating dummy Value2';
                pickVal.label = 'Callout was not successful, creating dummy Label2';
                picklistValues.add(pickVal);
            }
            
        }
        
        return picklistValues;
    }
    
    public class PicklistValue{
        public String value {get;set;}
        public String label {get;set;}
    }
    
    
}