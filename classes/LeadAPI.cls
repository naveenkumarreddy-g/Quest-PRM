@RestResource(urlMapping='/support/v1/lead/*')

global class LeadAPI {
	
	@httpGet
	global static void getLead() {

		RestRequest request = RestContext.request;
		RestResponse response = RestContext.response;

		try {
			
			String email = request.params.get('email');
			String leadId = request.params.get('leadId');

			if (String.isBlank(email) && String.isBlank(leadId)) 
				throw new LeadAPIDomain.ApiException('LeadId and/or email params must be sent in the request');

			List<String> params = new List<String>();
			if(!String.isBlank(email))
				params.add('email=\'' + email + '\'');
			if (!String.isBlank(leadId))
				params.add('id =\'' + leadId + '\'');

			response.statusCode = 201;	//return 201 if successful, 200 if validation error, 400 if fatal error
			response.responseBody = Blob.valueOf(JSON.serializePretty(LeadAPIDomain.getLead(params), true));

		} catch (Exception objExp) {
            response.statusCode=400;
            response.responseBody=Blob.valueOf(JSON.serializePretty(objExp.getMessage() + ' : ' + objExp.getStackTraceString()));	
			IntegrationLogService.createIntegrationLogRecordAsync(

				null, 
				response.statusCode, 
				'LeadAPI.getLeads - ' + objExp.getMessage(), 
				String.valueOf(request.requestBody), 
				String.valueOf(response.responseBody), 
				'Quest API: Leads', 
				request.requestURI, 
				true,
				objExp.getStackTraceString()
			);
		}

	}


	@httpPost
	global static void upsertLead() {

		RestRequest request = RestContext.request;
		RestResponse response = RestContext.response;

		try {

			String requestBody=request.requestBody.toString();
            if(String.isBlank(requestBody)) {
                throw new LeadAPIDomain.ApiException('Request body is missing for lead upsert');
            }

			LeadAPIDomain.UpsertDto objReq = (LeadAPIDomain.UpsertDto) JSON.deserialize(requestBody, LeadAPIDomain.UpsertDto.class);

			LeadAPIDomain.ResponseDto res = LeadAPIDomain.upsertLead(objReq);
			System.debug('LeadAPI.UpsertLead :: res = ');
			System.debug(res);
			response.statusCode = 201;	//return 201 if successful, 200 if validation error, 400 if fatal error
			response.responseBody = Blob.valueOf(JSON.serializePretty(res, true));


		}catch (LeadAPIDomain.BadDataException ex) {
			//Bad Data error
			response.statusCode=200;
            response.responseBody=Blob.valueOf(JSON.serializePretty(ex.getMessage()));	
		}catch (Exception objExp) {
            response.statusCode=400;
            response.responseBody=Blob.valueOf(JSON.serializePretty(objExp.getMessage() + ' : ' + objExp.getStackTraceString()));	

			IntegrationLogService.createIntegrationLogRecordAsync
				(
					null, 
					response.statusCode, 
					'LeadAPI.upsertLead - ' + objExp.getMessage(), 
					String.valueOf(request.requestBody), 
					String.valueOf(response.responseBody), 
					'Quest API: Leads', 
					request.requestURI, 
					true,
					objExp.getStackTraceString()
				);
		}
	}


}