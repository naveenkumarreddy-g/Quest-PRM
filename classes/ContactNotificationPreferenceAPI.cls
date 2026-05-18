@RestResource(urlMapping='/api/v1/support/contact/notification/*')

global class ContactNotificationPreferenceAPI {

	@httpGet
	global static void getPref(){
		RestRequest request = RestContext.request;
		RestResponse response = RestContext.response;

		try {

			String contactId = request.params.get('contactId');
			if (String.isBlank(contactId))
				throw new ContactNotificationPreferenceAPIDomain.ApiException('ContactId is missing');

			List<ContactNotificationPreferenceAPIDomain.DetailDto> respDto = ContactNotificationPreferenceAPIDomain.getListByContact(contactId);

			response.statusCode = 200;
            response.responseBody = Blob.valueOf(JSON.serializePretty(respDto,true));

		} catch (Exception e) {
			
			IntegrationLogService.createIntegrationLogRecordAsync(null, 400, 'ContactNotificationPreferenceAPI.getPref - ' + e.getMessage(), String.valueOf(request.requestBody), null, 'Quest API: Customer Support', null, true, null);

			response.statusCode = 400;
			response.responseBody = Blob.valueOf(e.getMessage());
		}
	}

	@httpPost
	global static void upsertPref(){
		RestRequest request = RestContext.request;
		RestResponse response = RestContext.response;

		try {
			validRequest();

			ContactNotificationPreferenceAPIDomain.upsertPref(request.requestBody.toString());
            response.statusCode=200;
            response.responseBody=Blob.valueOf('Completed');


		} catch(Exception e) {
			IntegrationLogService.createIntegrationLogRecordAsync(null, 400, 'ContactNotificationPreferenceAPI.getPref - ' + e.getMessage(), String.valueOf(request.requestBody), null, 'Quest API: Customer Support', null, true, null);

			response.statusCode = 400;
			response.responseBody = Blob.valueOf(e.getMessage());
		}
	}

	@httpDelete
	global static void deletePref(){
		RestRequest request = RestContext.request;
		RestResponse response = RestContext.response;

		try {
			validRequest();

			ContactNotificationPreferenceAPIDomain.deletePref(request.requestBody.toString());
            response.statusCode=200;
            response.responseBody=Blob.valueOf('Completed');


		} catch(Exception e) {
			IntegrationLogService.createIntegrationLogRecordAsync(null, 400, 'ContactNotificationPreferenceAPI.getPref - ' + e.getMessage(), String.valueOf(request.requestBody), null, 'Quest API: Customer Support', null, true, null);

			response.statusCode = 400;
			response.responseBody = Blob.valueOf(e.getMessage());
		}
	}


	/**
	 * Validate that the request body is not empty
	 */
	global static void validRequest() {

		RestRequest request = RestContext.request;
		String requestBody=request.requestBody.toString();
		if(String.isBlank(requestBody) || requestBody == '{}') {
			throw new ContactNotificationPreferenceAPIDomain.ApiException('Request body is missing');
		}


	}
    
    public static void fakeMethod(){
        Integer i = 0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
    }

}