/**
 * @description       : Apex Rest Web Service class for Service Cloud project.
 *                      Endpoint methods for dealing with multiple cases.
**/
@RestResource(urlmapping='/support/v1/cases/*')

global with sharing class SCP_CasesApi {
    /** 
     * @description @HttpGet exposes the method returning the cases for a contact
     * @params contactId in querystring
     * @return List of SCP_CaseApiDomain.CaseListDto as List of generic Objects
     **/
    @HttpGet
    global static void search() {

        RestRequest request = RestContext.request;
        RestResponse response = RestContext.response;
        try {
            //Parse params into request object
            SCP_CaseApiDomain.CaseSearchRequestDto csrDTO = new SCP_CaseApiDomain.CaseSearchRequestDto(request.Params);
            csrDTO.validate();
            
            List<SCP_CaseApiDomain.CaseListDto> caseDtos = new List<SCP_CaseApiDomain.CaseListDto>();
            caseDtos = SCP_CaseApiServiceLayer.searchForCases(csrDTO);
            response.statusCode = 200;
            response.responseBody = Blob.valueOf(JSON.serializePretty(caseDtos,true));
        }
        catch (Exception e) {

            IntegrationLogService.createIntegrationLogRecordAsync(null, response.statusCode, 'SCP_CasesApi.search - ' + e.getMessage(), 
                                                                  String.valueOf(request.requestBody), String.valueOf(response.responseBody), 
                                                                  'Quest API: Customer Support', request.requestURI, true, e.getStackTraceString());

            response.statusCode = 400;
            response.responseBody = Blob.valueOf(e.getMessage());
        }
    }

}