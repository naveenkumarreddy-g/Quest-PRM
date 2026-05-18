@isTest(seeAllData=false)
public class CloudAttachmentUtil_Test {
    @isTest    
    static void testCloudUtil() {
        HttpResponse res=CloudAttachmentUtil.sendTestSuccessResponse();
        System.assertEquals(200, res.getStatusCode(),'A success response is expected.');
        
        AWSCloudAttachURLRequest request = CloudAttachmentUtil.createURLRequest(null,null);
        System.assert(request != null,'A success request is received.');
        String retStr = CloudAttachmentUtil.getTokenBetQuotes('\"Test\"');
        System.assertEquals('Test',retStr,'String matched');
    }
}