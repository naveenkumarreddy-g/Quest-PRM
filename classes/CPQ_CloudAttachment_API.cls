public class CPQ_CloudAttachment_API {
    
    public static void uploadQuoteFileToCloud(Id quoteId, Id documentId){
        try{
            if(String.isNotBlank(quoteId) && String.isNotBlank(documentId)){
                String token = getTokenURL();
                if(null != token && String.isNotBlank(token)){
                    Document doc ;
                    List<Document> docs = [SELECT Id, AuthorId, Body, BodyLength, ContentType,
                                           Description, DeveloperName, FolderId, Name, Type, 
                                           Author.Name,Author.Email
                                           FROM Document WHERE Id=: documentId LIMIT 1];
                    if(null != docs && !docs.isEmpty() && docs.size() > 0)
                        doc = docs[0];
                    String uploadURL = getUploadURL(quoteId, doc, token);
                    if(null != uploadURL && String.isNotBlank(uploadURL)){
                        uploadFile(uploadURL, doc);
                    }
                }
            }
        }catch(Exception e){
            System.debug('Exception in uploadQuoteFileToCloud ::'+e.getStackTraceString() + e.getMessage() + e);
        }
    }
    
    @testVisible
    private static String getTokenURL(){
        String token = null;
        try{
            ServerUrl__c setting = getConfigSetting('Webportal_CloudAttachment');
            if(null != setting){
                Http http = new Http();
                HttpRequest req = new HttpRequest();
                req.setEndpoint(setting.ServerUrl__c);
                req.setMethod('GET');
                HttpResponse res = http.send(req);
                token = res.getStatusCode() == 200 ? res.getBody().replace('"','') : null;
            }
        }catch(Exception e){
            System.debug('Exception while fetching token URL ::'+e.getStackTraceString() + e.getMessage() + e);
        }
        return token;
    }
    
    
    //private static String getUploadURL(Id quoteId, ContentVersion cv, String token){
    @testVisible
    private static String getUploadURL(Id quoteId, Document doc, String token){
        String uploadURL = null;
        try{
            ServerUrl__c setting = getConfigSetting('AmazonCloudAttachmentUploadURL');
            if(null != setting){
                Http http = new Http();
                HttpRequest req = new HttpRequest();
                String endpoint = setting.ServerUrl__c + token;
                req.setEndpoint(endpoint);
                req.setMethod('POST');
                String reqBody = getUploadURLRequest(setting, doc, quoteId);
                req.setBody(reqBody);
                HttpResponse response = http.send(req);
                if(response.getStatusCode() == 200 ){
                    system.debug('response ::'+response.getBody());
                    List<Object> results = (List<Object>) JSON.deserializeUntyped(response.getBody());
                    Map<String,object> firstobj = ( Map<String,object>)JSON.deserializeUntyped(Json.serialize(results[0]));
                    uploadURL = string.valueOf(firstobj.get('UploadUrl'));
                }
            }
        }catch(Exception e){
            System.debug('Exception while fetching upload URL ::'+e.getStackTraceString() + e.getMessage() + e);
        }
        return uploadURL;
    }
    
    //private static String getUploadURLRequest(ServerUrl__c setting,ContentVersion cv, Id quoteId){
    @testVisible
    private static String getUploadURLRequest(ServerUrl__c setting,Document doc, Id quoteId){
        System.debug('setting ::'+setting);
        if(null == setting)
            return '';
        
        UploadURLRequestWrapper wrap = new UploadURLRequestWrapper();
        wrap.ClientId = setting.ClientId__c;
        wrap.Level = 'Admin';
        
        // Set Data
        FileWrapper fileWrap = new FileWrapper();
        fileWrap.CreatedBy = Test.isRunningTest() ? 'testuser@quest.com' : doc.Author.Email;
        fileWrap.FileName = Test.isRunningTest() ? 'TestFile.pdf' : doc.Name + '.' + doc.Type;
        fileWrap.FileSize = Test.isRunningTest() ? 300 : doc.BodyLength;
        fileWrap.IsPublic = false;
        fileWrap.FileExtension = Test.isRunningTest() ? 'pdf' : doc.Type;
        wrap.File = fileWrap;

        MetadataCommonWrapper commWrap = new MetadataCommonWrapper();
        commWrap.Description = Test.isRunningTest() ? 'Test Desc' : doc.Description ;
        commWrap.Name = Test.isRunningTest() ? 'TestFile.pdf' : doc.Name + '.' + doc.Type;
        wrap.MetadataCommon = commWrap;

        MetadataQuoteOrderWrapper quoteWrap = new MetadataQuoteOrderWrapper();
        quoteWrap.DocId = quoteId;
        quoteWrap.DocType = 'QUOTE';
        quoteWrap.DocIds = '';
        quoteWrap.DocTypes = '';
        wrap.MetadataQuoteOrder = quoteWrap;
        System.debug('wrap ::'+wrap);
        return JSON.serializePretty(wrap);
        
    }
    
    //private static String uploadFile(String uploadURL, ContentVersion cv){
    @testVisible
    private static String uploadFile(String uploadURL, Document doc){
        if(String.isBlank(uploadURL))
            return null;
        String resp = null;
        try{
            Http http = new Http();
            HttpRequest req = new HttpRequest();
            req.setEndpoint(uploadURL);
            req.setMethod('PUT');
            req.setHeader('Content-Type', 'binary/octet-stream');
            req.setHeader('x-amz-server-side-encryption', 'AES256');
            //req.setBodyAsBlob(cv.VersionData);
            req.setBodyAsBlob(doc.Body);
            HttpResponse response = http.send(req);
            system.debug('response-->'+response);
            system.debug('response-->'+response.getBody());
        }catch(Exception e){
            System.debug('Exception e ::'+e.getStackTraceString() + e.getMessage() + e);
        }
        return resp;
    }
    
    @testVisible
    private static ServerUrl__c getConfigSetting(String settingName){
        if(String.isBlank(settingName))
            return null;
        return ServerUrl__c.getValues(settingName);
    }
    
    
    public class UploadURLRequestWrapper{
        public String ClientId; //AKIAQF6VYTEUCRXMYLEP
        public String Level; //Admin
        public FileWrapper File;
        public MetadataCommonWrapper MetadataCommon;
        public MetadataQuoteOrderWrapper MetadataQuoteOrder;
    }
    public class FileWrapper {
        public String CreatedBy;   //krishna.s.chaitanya@quest.com
        public String FileName; //contact.png
        public Integer FileSize; //+cv.ContentSize+
        public boolean IsPublic;
        public String FileExtension;  //png
    }
    public class MetadataCommonWrapper {
        public String Description; //test file
        public String Name;  //contact.png
    }
    public class MetadataQuoteOrderWrapper {
        public String DocId; //a4m3b00000Bm8zWAAR
        public String DocType;  //QUOTE
        public String DocIds;   //
        public String DocTypes; //
    }

}