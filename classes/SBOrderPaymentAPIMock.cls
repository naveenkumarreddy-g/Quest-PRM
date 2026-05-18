@isTest
global class SBOrderPaymentAPIMock implements HttpCalloutMock{
    global HttpResponse respond(HTTPRequest req){
        HttpResponse res = new HttpResponse();
        res.setStatus('OK');
        res.setStatusCode(200);
        res.setBody('SBOrderPaymentAPIResponse');
        return res;
    }
}