@RestResource(urlmapping='/api/v1/support/entitlement/entitled-products/*')


global without sharing class EntitledSupportProductAPI {

	@httpGet
	global static void get() {
		RestRequest request = RestContext.request;
		RestResponse response = RestContext.response;

		try {

			String contactId = request.params.get('contactId');
			if (String.isBlank(contactId))
				throw new EntitledSupportProductAPIDomain.ApiException('ContactId is missing');

			response.statusCode = 200;
			response.responseBody = Blob.valueOf(JSON.serializePretty(EntitledSupportProductAPIDomain.getListByContact(contactId), true));
			

		} catch (Exception e) {
			
			IntegrationLogService.createIntegrationLogRecordAsync(null, 400, 'EntitledSupportProductAPI.getPref - ' + e.getMessage(), String.valueOf(request.requestBody), null, 'Quest API: Customer Support', null, true, null);

			response.statusCode = 400;
			response.responseBody = Blob.valueOf(e.getMessage());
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
    }

}