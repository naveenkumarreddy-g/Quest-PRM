@isTest(seeAllData=false)
global class CloudAttachmentService_Test{
    
    @isTest    
    static void testPostCallout() {
		HttpResponse resp = CloudAttachmentService.sendRequest(CloudAttachmentService.method.GET, null, 'http://google.com');    
        System.assertEquals(200,resp.getStatusCode(),'A success request is sent.');
        String tokenRes = CloudAttachmentService.createTokenBody(null);
        System.assert(tokenRes.startsWith('{'),'A success token is received.');

        AWSCloudAttachURLRequest request2 =  AWSCloudAttachURLRequest.parse(AWSCloudAttachURLRequest.myString);
        System.assert(request2 != null,'A request is created.');
        
        AWSCloudAttachURLResponse resp2 =  AWSCloudAttachURLResponse.parse(AWSCloudAttachURLResponse.myString);
        System.assert(resp2 != null,'A response is created.');
        
        TestingFramework.testSetup();
        TestingFramework.loadData();
        SBQQ__QuoteDocument__c qDoc = TestingFramework.quoteDoc != null ? TestingFramework.quoteDoc : new SBQQ__QuoteDocument__c();
        System.debug('\n qDoc=='+qDoc.Id);
        Set<Id> quoteDocIds = new Set<Id>{qDoc.Id};
            CloudAttachmentService.processQuoteDocument(quoteDocIds);
        
    }
}