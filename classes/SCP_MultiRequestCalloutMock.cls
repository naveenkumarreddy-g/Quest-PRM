@isTest
public class SCP_MultiRequestCalloutMock implements HttpCalloutMock {

    public class MockException extends Exception{}

    Map<String, HttpCalloutMock> requests;

    public SCP_MultiRequestCalloutMock(Map<String, HttpCalloutMock> requests) {
        this.requests = requests;
    }

    public HttpResponse respond(HttpRequest request) {
        HttpCalloutMock mock = requests.get(request.getEndpoint());
        if(mock != null) {
            return mock.respond(request);
        }
        else {
            throw new MockException('Http Callout not supported for test method');
        }
    }

    public void addRequestMock(String url, HttpCalloutMock mock) {
        requests.put(url,mock);
    }
}