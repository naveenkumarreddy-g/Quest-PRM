@RestResource(urlMapping='/api/v1/amendContract')
global without sharing class SSAmendContractAPI {
	@HttpPost
    global static void amendContract() {
        RestResponse res = RestContext.response;
        if (res == null)
            res = new RestResponse();
        RestRequest req = RestContext.request;
        res.statusCode = 200;
        String requestBody = RestContext.request.requestBody.toString();
        System.debug('SSAmendContractAPI: amendContract: contractId: '+requestBody);
        SBQQ__Quote__c amendedQuote = SSQuoteManager.callAmenderAPI(requestBody);
        System.debug('SSAmendContractAPI: amendContract: contractId: '+amendedQuote.Id);
        res.responseBody = Blob.valueOf(amendedQuote.Id);
        res.addHeader('Content-Type', 'application/json');
    }
}