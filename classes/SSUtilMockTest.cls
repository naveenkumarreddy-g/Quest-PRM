@istest
global class SSUtilMockTest implements HttpCalloutMock {
    // Implement this interface method
    global HTTPResponse respond(HTTPRequest req) {
        
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        SBPriceBatchAPI.SBPriceBatchAPIResponse Jsonrscr = new SBPriceBatchAPI.SBPriceBatchAPIResponse();
        Jsonrscr.price = 2000;
        Jsonrscr.isExcluded = false;
        Jsonrscr.xRefId = 'recordidgen';
        Jsonrscr.pricingStackTrace = 'pricingStackTrace';
        res.setBody(JSON.serialize(Jsonrscr));
        res.setStatusCode(200);
        res.setStatus('Success');
        return res;
    }

}