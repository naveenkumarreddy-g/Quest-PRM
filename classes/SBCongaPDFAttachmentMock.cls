@istest
global class SBCongaPDFAttachmentMock implements HttpCalloutMock {
    
     global HttpResponse respond(HTTPRequest req){
        HttpResponse res = new HttpResponse();
        res.setStatus('OK');
        res.setStatusCode(200);
        String responseBody = '00P2i000001xYYOEA2';
        res.setBody(responseBody);
        return res;
    }

}