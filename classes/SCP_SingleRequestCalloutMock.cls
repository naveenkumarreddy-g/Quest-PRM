@isTest
public class SCP_SingleRequestCalloutMock implements HttpCalloutMock{
    protected Integer statusCode;
    protected String status;
    protected String stringBody;
    protected Blob blobBody;
    protected Map<String,String> responseHeaders;

    public SCP_SingleRequestCalloutMock(Integer statusCode, String status, String body, Map<String, String> responseHeaders) {

        this.statusCode = statusCode;
        this.status = status;
        this.stringBody = body;
        this.responseHeaders = responseHeaders;
    }

    public SCP_SingleRequestCalloutMock(Integer statusCode, String status, Blob body, Map<String, String> responseHeaders) {

        this.statusCode = statusCode;
        this.status = status;
        this.blobBody = body;
        this.responseHeaders = responseHeaders;
    }

    public HttpResponse respond(HttpRequest request) {

        HttpResponse response = new HttpResponse();
        response.setStatusCode(statusCode);
        response.setStatus(status);

        if(responseHeaders!=null) {
            for(String key : responseHeaders.keySet()) {
                response.setHeader(key, responseHeaders.get(key));
            }
        }

        if(blobBody!=null) {
            response.setBodyAsBlob(blobBody);
        }
        else if(String.isNotBlank(stringBody)) {
            response.setBody(stringBody);
        }

        return response;
    }
}