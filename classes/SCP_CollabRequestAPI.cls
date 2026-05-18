/**
 * @description       : Apex Rest Web Service class for Service Cloud project.
 *                      Endpoint methods for dealing with a collaboration request.
**/
@RestResource(urlmapping='/support/v1/collaborationcase/*')

global with sharing class SCP_CollabRequestAPI {
    /**
     * @description @HttpGet exposes the method returning the collaboration request detail
     * for a crId.
     * @params crId in querystring
     * @return SCP_CollabRequestApiDomain.CRDetailDto as generic Object
     **/
    @HttpGet
    global static void view() {

        RestRequest request = RestContext.request;
        RestResponse response = RestContext.response;
        SCP_CollabRequestApiDomain.CRDetailDto dto = new SCP_CollabRequestApiDomain.CRDetailDto();

        try {
            
            system.debug('SCP_CollabRequestAPI.view - request.params : ' + request.params);
            
            //get the param out of the query string
            String crIdParam = request.params.get('requestId');
            String crNumParam = request.params.get('requestNumber');

            system.debug('SCP_CollabRequestAPI.view - crIdParam : ' + crIdParam);
            system.debug('SCP_CollabRequestAPI.view - crNumParam : ' + crNumParam);

            if(String.isBlank(crIdParam) && String.isBlank(crNumParam)) {
                throw new SCP_CollabRequestApiDomain.ApiException('Must pass either the requestId or requestNumber.');
            }

            //cast string as Id to verify it is a valid SF ID
            Id crId = null;
            if (!string.isBlank(crIdParam)) crId = Id.valueOf(crIdParam);

            system.debug('SCP_CollabRequestAPI.view - crId : ' + crId);

            dto = SCP_CollabRequestApiServiceLayer.searchForCollabRequest(crId, crNumParam);
            
            response.statusCode = 200;
            response.responseBody = Blob.valueOf(JSON.serializePretty(dto,true));
        }
        catch (SCP_CollabRequestApiDomain.ApiException apiExc) {

            Id objectId = String.isNotBlank(dto.crId) ? Id.valueOf(dto.crId) : null;

            IntegrationLogService.createIntegrationLogRecordAsync(objectId, response.statusCode, 'SCP_CollabRequestAPI.view - ' + apiExc.getMessage(), 
                                                                  String.valueOf(request.requestBody), String.valueOf(response.responseBody), 
                                                                  'Quest API: Customer Support', request.requestURI, true, null);

            response.statusCode = 400;
            response.responseBody = Blob.valueOf(JSON.serializePretty(apiExc.getMessage()));
        }
        catch (SCP_CollabRequestApiDomain.ApiNoRecordFoundException noRecordExc) {

            system.debug('SCP_CollabRequestAPI - statusCode : ' + response.statusCode);
            
            IntegrationLogService.createIntegrationLogRecordAsync(null, response.statusCode, 'SCP_CollabRequestAPI.view - ' + noRecordExc.getMessage(), 
                                                                  String.valueOf(request.requestBody), null, 
                                                                  'Quest API: Customer Support', null, true, null);

            response.statusCode = 404;
            response.responseBody = Blob.valueOf(JSON.serializePretty(noRecordExc.getMessage()));

            system.debug('SCP_CollabRequestAPI - statusCode : ' + response.statusCode);
            system.debug('SCP_CollabRequestAPI - responseBody : ' + response.responseBody);

        }
        catch (Exception e) {
            system.debug('exception ' + e.getMessage());
            system.debug('exception ' + e.getStackTraceString());
            
            Id objectId = String.isNotBlank(dto.crId) ? Id.valueOf(dto.crId) : null;
            IntegrationLogService.createIntegrationLogRecordAsync(objectId, response.statusCode, 'SCP_CollabRequestAPI.view - ' + e.getMessage() + ' - ' + e.getStackTraceString(), 
                                                                  String.valueOf(request.requestBody), String.valueOf(response.responseBody), 
                                                                  'Quest API: Customer Support', request.requestURI, true, e.getStackTraceString());

            response.statusCode = 400;
            response.responseBody = Blob.valueOf(JSON.serializePretty(e.getMessage()));
        }
    }


}