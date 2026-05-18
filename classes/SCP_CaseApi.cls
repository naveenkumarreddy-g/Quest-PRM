/**
 * @description       : Apex Rest Web Service class for Service Cloud project.
 *                      Endpoint methods for dealing with a single case.
**/
@RestResource(urlmapping='/support/v1/case/*')

global with sharing class SCP_CaseApi {
    /**
     * @description @HttpGet exposes the method returning the case and activity detail
     * for a caseId.
     * @params CaseId in querystring
     * @return SCP_CaseApiDomain.CaseDetailDto as generic Object
     **/
    @HttpGet
    global static void view() {

        RestRequest request = RestContext.request;
        RestResponse response = RestContext.response;
        SCP_CaseApiDomain.CaseDetailDto dto = new SCP_CaseApiDomain.CaseDetailDto();

        try {
            
            //get the param out of the query string
            String caseIdParam = request.params.get('caseId');
            if(String.isBlank(caseIdParam)) {
                throw new SCP_CaseApiDomain.ApiException('Case Id is missing');
            }

            //cast string as Id to verify it is a valid SF ID
            Id caseId = Id.valueOf(caseIdParam);
            dto = SCP_CaseApiServiceLayer.searchForCase(caseId);
            
            response.statusCode = 200;
            response.responseBody = Blob.valueOf(JSON.serializePretty(dto,true));
        }
        catch (SCP_CaseApiDomain.ApiException apiExc) {

            Id objectId = String.isNotBlank(dto.caseId) ? Id.valueOf(dto.caseId) : null;

            IntegrationLogService.createIntegrationLogRecordAsync(objectId, response.statusCode, 'SCP_CaseAPI.view - ' + apiExc.getMessage(), 
                                                                  String.valueOf(request.requestBody), String.valueOf(response.responseBody), 
                                                                  'Quest API: Customer Support', request.requestURI, true, null);

            response.statusCode = 400;
            response.responseBody = Blob.valueOf(JSON.serializePretty(apiExc.getMessage()));
        }
        catch (SCP_CaseApiDomain.ApiNoRecordFoundException noRecordExc) {

            IntegrationLogService.createIntegrationLogRecordAsync(null, response.statusCode, 'SCP_CaseAPI.view - ' + noRecordExc.getMessage(), 
                                                                  String.valueOf(request.requestBody), null, 
                                                                  'Quest API: Customer Support', null, true, null);

            response.statusCode = 404;
            response.responseBody = Blob.valueOf(JSON.serializePretty(noRecordExc.getMessage()));
        }
        catch (Exception e) {
            Id objectId = String.isNotBlank(dto.caseId) ? Id.valueOf(dto.caseId) : null;
            IntegrationLogService.createIntegrationLogRecordAsync(objectId, response.statusCode, 'SCP_CaseAPI.view - ' + e.getMessage() + ' - ' + e.getStackTraceString(), 
                                                                  String.valueOf(request.requestBody), String.valueOf(response.responseBody), 
                                                                  'Quest API: Customer Support', request.requestURI, true, e.getStackTraceString());

            response.statusCode = 400;
            response.responseBody = Blob.valueOf(JSON.serializePretty(e.getMessage()));
        }
    }

    /**
     * @description @HttpPost for creating a case from the portal
     * 
     **/
    @HttpPost
    global static void create() {

        RestRequest request = RestContext.request;
        RestResponse response = RestContext.response;

        try {

            String requestBody=request.requestBody.toString();
            if(String.isBlank(requestBody)) {
                throw new SCP_CaseApiDomain.ApiException('Request body is missing for case create');
            }
            
            SCP_CaseApiDomain.CaseCreateResponseDto responseDto=SCP_CaseApiServiceLayer.createNewCase(requestBody);
            
            response.statusCode = 200;
            response.responseBody = Blob.valueOf(JSON.serializePretty(responseDto,true));
        }
        catch (Exception e) {
            IntegrationLogService.createIntegrationLogRecordAsync(null, response.statusCode, 'SCP_CaseAPI.create - ' + e.getMessage(), 
                                                                  String.valueOf(request.requestBody), String.valueOf(response.responseBody), 
                                                                  'Quest API: Customer Support', request.requestURI, true, e.getStackTraceString());
            response.statusCode=400;
            response.responseBody=Blob.valueOf(JSON.serializePretty(e.getMessage() + ' : ' + e.getStackTraceString()));	//LDW
        }
    }

    /**
     * @description @HttpPatch for updating a case from the portal
     *              for status changes and new activities
     * 
     **/
    @HttpPatch
    global static void updateCase() {

        RestRequest request=RestContext.request;
        RestResponse response=RestContext.response;

        try {

            String requestBody=request.requestBody.toString();
            if(String.isBlank(requestBody)) {
                throw new SCP_CaseApiDomain.ApiException('Request body is missing for case update');
            }

            System.debug('SCP_CaseAPI.updatecase request body=' + requestBody);
            
            SCP_CaseApiServiceLayer.updateCase(requestBody);
            response.statusCode=200;
            response.responseBody=Blob.valueOf('Completed');
        }
        catch (SCP_CaseApiDomain.ApiNoRecordFoundException noRecord) {
            IntegrationLogService.createIntegrationLogRecordAsync(null, null, noRecord.getMessage(), String.valueOf(request.requestBody), null, 
                                                                  'Quest API: Customer Support', null, true, null);
            response.statusCode=404;
            response.responseBody=Blob.valueOf(JSON.serializePretty(noRecord.getMessage()));
        }
        catch (Exception e) {
            IntegrationLogService.createIntegrationLogRecordAsync(null, response.statusCode,'SCP_CaseAPI.updatecase - '+ e.getMessage(), 
                                                                  String.valueOf(request.requestBody),String.valueOf(response.responseBody), 
                                                                  'Quest API: Customer Support',request.requestURI,true, e.getStackTraceString());
            response.statusCode=400;
            response.responseBody=Blob.valueOf(JSON.serializePretty(e.getMessage()));
        }
    
    }

}