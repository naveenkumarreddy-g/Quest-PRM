/* 
####################################
Developer Name : Quest
Description: Utility class for the cloud attachment service
Test Class Name: CloudAttachmentUtil_Test
####################################
*/
public class CloudAttachmentUtil {
    //Test token to use for test classes
    public static String tokenResponse = '4ahHf-9ltGRSU3kUh5UZXdCflmadRduT40aanlRmuxo1';
    /**
     * Method to provide success response for testing
     * 
     **/     
    public static HttpResponse sendTestSuccessResponse(){
        HttpResponse response  = new HttpResponse();
        response.setStatus('Ok');
        response.setStatusCode(200);
        response.setBody('');
        return response;
    }  
    /**
* Method to create filled instance of object AWSCloudAttachURLRequest from quote and attachment record
* 
**/ 
    public static AWSCloudAttachURLRequest createURLRequest(SBQQ__Quote__c myQuote, Attachment attach){
        
        
        AWSCloudAttachURLRequest cmfDocReq = new AWSCloudAttachURLRequest();
        cmfDocReq.ClientId=Label.CMF_Cloud_Attachment_ClientId;
        //cmfDocReq.ClientId='AKIAJPFAR4MXF6NEU5IQ';
        cmfDocReq.Level= 'Admin';
        
        AWSCloudAttachURLRequest.MetadataQuoteOrder mqo=new AWSCloudAttachURLRequest.MetadataQuoteOrder();
        mqo.DocId =myQuote != null ? myQuote.Siebel_Row_Id__c : '';
        mqo.DocType='QUOTE';
        mqo.DocIds='';
        mqo.DocTypes='';
        
        cmfDocReq.MetadataQuoteOrder = mqo;
        String fileName;
        AWSCloudAttachURLRequest.file file1=new AWSCloudAttachURLRequest.file();
        file1.FileName =attach != null ? attach.Name : 'Test';
        fileName = file1.FileName;
        file1.FileSize = attach != null ? ''+attach.BodyLength : null;
        file1.FileType=  fileName.substringAfterLast('.');
        file1.IsPublic=false;
        file1.CreatedBy = Test.isRunningTest() ? 'Test User': myQuote.CreatedBy.Name;
        cmfDocReq.File = file1;
        
        AWSCloudAttachURLRequest.MetadataCommon mdc = new AWSCloudAttachURLRequest.MetadataCommon();
        //mdc.Description= attach != null ? attach.Description : 'Test';
        mdc.Description='';
        mdc.Name= attach != null ? attach.name : null;
        cmfDocReq.MetadataCommon = mdc;
        
        return cmfDocReq;
    }
        /**
* Method to get token value retrieved between two double quotes
* 
**/
     public static String getTokenBetQuotes(String source) {
        String token  =source.substringAfter('\"');
        token = token.substringBefore('\"');
        return token;
    }
}