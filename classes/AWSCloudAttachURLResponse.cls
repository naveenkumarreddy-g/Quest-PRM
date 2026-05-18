public class AWSCloudAttachURLResponse {
    
    public static String myString = '{'+
        '  \"UploadUrl\": \"https://stage-quoteorders-cfm.s3-us-west-1.amazonaws.com/7be0670f-bf75-4bf9-b92c-8e204a366942.pdf?AWSAccessKeyId=AKIAJPFAR4MXF6NEU5IQ&Expires=1530284072&Signature=%2BL3gG3jSiikWWVuRvMeSaErlTCE%3D\",' +
        '  \"CloudKey\" : \"AKIAJLAZ7SO6FLLDRZ2Q\",'+
        '  \"DocId\" : \"1-32PKS5D\",'+
        '  \"DocType\" : \"Quote\",'+
        '  \"File\" : {'+
        '    \"CloudKey\" : \"00000000-0000-0000-0000-000000000000\",'+
        '    \"CreatedBy\" : \"am\",'+
        '    \"CreatedDate\" : \"2018-07-02T04:08:56.1578721Z\",'+
        '    \"ClientId\" : 0,'+
        '    \"FileSize\" : 1001,'+
        '    \"OnS3\" : false,'+
        '    \"IsPublic\" : false,'+
        '    \"Deleted\" :false'+
        '  },'+
        '  \"MetadataCommon\" : {'+
        '    \"CloudKey\" : false,'+
        '    \"CDAdded\" : false,'+
        '    \"Name\" : \"Q-04468-20161121-1251 - signed\",'+
        '    \"LastModifiedOn\" : \"0001-01-01T00:00:00\"'+
        '  }'+
        '}';
    public String CloudKey;
    public String DocId;
    public String DocType;
    public String UploadUrl;
    public File File;
    public MetadataCommon MetadataCommon;
    
    public class File {
        public String CloudKey;
        public String CreatedBy;
        public String CreatedDate;
        public Integer ClientId;
        public Integer FileSize;
        public Boolean OnS3;
        public Boolean IsPublic;
        public Boolean Deleted;
    }
    
    public class MetadataCommon {
        public Boolean CloudKey;
        public Boolean CDAdded;
        public String Name;
        public String Description;
        public String LastModifiedOn;
    }
    
    
    public static AWSCloudAttachURLResponse parse(String json) {
        return (AWSCloudAttachURLResponse) System.JSON.deserialize(json, AWSCloudAttachURLResponse.class);
    }
    public static HttpResponse testResponse(){
        HttpResponse testRep = new HttpResponse();
        testRep.setStatus('Ok');
        testRep.setStatusCode(200);
        testRep.setBody(myString);
        return testRep;
    }
}