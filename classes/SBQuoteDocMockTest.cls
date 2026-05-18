@istest
public class SBQuoteDocMockTest implements HttpCalloutMock {
    // Implement this interface method
    public HTTPResponse respond(HTTPRequest req) {
        
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
       
        res.setBody(JSON.serialize('test'));
        res.setStatusCode(200);
        res.setStatus('Success');
        return res;
    }

}