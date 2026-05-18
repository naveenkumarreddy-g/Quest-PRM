@RestResource(urlMapping='/api/v1/quote/generateDocumentForRequest')
global class SBQuoteDocumentGeneratorService { 
	@HttpGet
    global static void quoteGenerateDocumentForReqId() {
        RestResponse res = RestContext.response;
        if (res == null)
            res = new RestResponse();

        SSBaseModel response = new SSBaseModel();
        RestRequest req = RestContext.request;
        String quoteDocGenerateRequestId = req.params.get('quoteDocGenerateRequestId');
        if(String.isNotBlank(quoteDocGenerateRequestId)){
            SBQuoteDocumentGeneratorHelper.generateQuoteDocumentForReqs(new List<String>{quoteDocGenerateRequestId});
            response.status = true;
            res.responseBody = Blob.valueOf(JSON.serialize(response, true));
            res.statusCode = SSConstants.SUCCESS;
            res.addHeader('Content-Type', 'application/json');
        }else{
            response.status = false;
            res.responseBody = Blob.valueOf(JSON.serialize(response, true));
            res.statusCode = SSConstants.INTERNAL_SERVER_ERROR;
            res.addHeader('Content-Type', 'application/json');
        }
    }
}