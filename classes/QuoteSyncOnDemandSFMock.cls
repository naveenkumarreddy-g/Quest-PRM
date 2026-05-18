@isTest
public class QuoteSyncOnDemandSFMock implements WebServiceMock {
public void doInvoke(Object mock, Object request, Map<String, Object> responseMap, String endpoint, String soapAction, String requestElementName, String responseElementName, String requestNamespace, String responseNamespace) {
        
        // Create a mock response element
        QuoteSyncSFResponse.Create_QuoteResponse_element mockResponse = new QuoteSyncSFResponse.Create_QuoteResponse_element();
        
        // Set a mock value for QuoteId (adjust this based on your expected response structure)
        mockResponse.QuoteId = 'MockQuoteId123';
        
        // Put the mock response into the responseMap
        responseMap.put('response_x', mockResponse);
    }
}