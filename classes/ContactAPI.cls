@RestResource(urlMapping='/api/v1/support/contact/*')

global class ContactAPI {
	
	@httpGet
	global static void getContact() {

		RestRequest request = RestContext.request;
		RestResponse response = RestContext.response;

		try {
			
			String email = request.params.get('email');
			String contactId = request.params.get('contactId');

			if (String.isBlank(email) && String.isBlank(contactId)) 
				throw new ContactAPIDomain.ApiException('ContactId and/or email params must be sent in the request');

			List<String> params = new List<String>();
			if(!String.isBlank(email))
				params.add('email=\'' + email + '\'');
			if (!String.isBlank(contactId))
				params.add('SFDC_Contact_Id__c=\'' + contactId + '\'');

			response.statusCode = 200;
			response.responseBody = Blob.valueOf(JSON.serializePretty(ContactAPIDomain.getContact(params), true));

		} catch (Exception ex) {
			response.statusCode = 400;
			response.responseBody = Blob.valueOf(ex.getMessage());
			IntegrationLogService.createIntegrationLogRecordAsync(
				null, 
				response.statusCode, 
				'ContactAPI.getContacts - ' + ex.getMessage(), 
				String.valueOf(request.requestBody), 
				String.valueOf(response.responseBody), 
				'Quest API: Customer Support', 
				request.requestURI, 
				true,
				ex.getStackTraceString()
			);
		}

	}


	@httpPost
	global static void upsertContact() {

		RestRequest request = RestContext.request;
		RestResponse response = RestContext.response;

		try {

			String email = request.params.get('email');
			String contactId = request.params.get('contactId');

			//if (String.isBlank(email) && String.isBlank(contactId)) 
			//	throw new ContactAPIDomain.ApiException('ContactId and/or email params must be sent in the request');

			String requestBody = request.requestBody.toString();
			ContactAPIDomain.UpsertDto objReq = (ContactAPIDomain.UpsertDto) JSON.deserialize(requestBody, ContactAPIDomain.UpsertDto.class);

			ContactAPIDomain.ResponseDto res = ContactAPIDomain.upsertContact(objReq);
			System.debug('ContactAPI.UpsertContact :: res = ');
			System.debug(res);
			response.statusCode = 200;
			response.responseBody = Blob.valueOf(res.ContactId);


		}catch (Exception objExp) {
			response.statusCode = 400;
			response.responseBody = Blob.valueOf(JSON.serializePretty(objExp.getMessage()));
			IntegrationLogService.createIntegrationLogRecordAsync
				(
					null, 
					response.statusCode, 
					'ContactAPI.upsertContact - ' + objExp.getMessage(), 
					String.valueOf(request.requestBody), 
					String.valueOf(response.responseBody), 
					'Quest API: Customer Support', 
					request.requestURI, 
					true,
					objExp.getStackTraceString()
				);
		}
	}

	@HttpDelete
	global static void deleteContact() {
		
		RestRequest request = RestContext.request;
		RestResponse response = RestContext.response;

		try {

			String contactId = request.params.get('contact');
			if (String.isBlank(contactId))
				throw new ContactAPIDomain.ApiException('"contact" is required for contact delete');
		
			String updatedBy = request.params.get('updatedBy');
			if (String.isBlank(updatedBy))
				throw new ContactAPIDomain.ApiException('"updatedBy" is required for contact delete');

			ContactAPIDomain.deleteContact(contactId, updatedBy);
			response.statusCode = 200;
			response.responseBody = Blob.valueOf('Completed');

		} catch (Exception ex) {
			response.statusCode = 400;
			response.responseBody = Blob.valueOf(JSON.serializePretty(ex.getMessage()));
			IntegrationLogService.createIntegrationLogRecordAsync
				(
					null, 
					response.statusCode, 
					'ContactAPI.deleteContacts - ' + ex.getMessage(), 
					String.valueOf(request.requestBody), 
					String.valueOf(response.responseBody), 
					'Quest API: Customer Support', 
					request.requestURI, 
					true,
					ex.getStackTraceString()
				);
		}

	}
}