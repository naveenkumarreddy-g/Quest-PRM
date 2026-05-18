@isTest
public class CyberSourcePaymentMethodMock implements HttpCalloutMock {
    
    // Implement the HttpCalloutMock interface
    public HTTPResponse respond(HTTPRequest req) {
        // Create a fake response to simulate the web service response
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        
        // Example response, customize as needed for your test case
        res.setBody('{"message": "Payment method updated successfully"}');
        res.setStatusCode(200); // HTTP 200 OK response
        return res;
    }
}