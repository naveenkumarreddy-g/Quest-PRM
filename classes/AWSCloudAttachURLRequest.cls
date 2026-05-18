public class AWSCloudAttachURLRequest {
    public static String myString = '{'+
        '  \"ClientId\" : \"AKIAJPFAR4MXF6NEU5IQ\",'+
        '  \"Level\" : \"Admin\",'+
        '  \"File\" : {'+
        '    \"IsPublic\" : false,'+
        '    \"FileType\" : \"\",'+
        '    \"FileSize\" : \"217186\",'+
        '    \"FileName\" : \"Q-04468-20161121-1251 - signed.pdf\",'+
        '    \"CreatedBy\" : \"a.m\"'+
        '  },'+
        '  \"MetadataCommon\" : {'+
        '    \"Name\" : \"\",'+
        '    \"Description\" : \"\"'+
        '  },'+
        '  \"MetadataQuoteOrder\" : {'+
        '    \"DocTypes\" : \"\",'+
        '    \"DocType\" : \"Quote\",'+
        '    \"DocIds\" : \"\",'+
        '    \"DocId\" : \"1-32PKS5D\"'+
        '  }'+
        '}';
    public class MetadataQuoteOrder {
        public String DocTypes;
        public String DocType;
        public String DocIds;
        public String DocId;
    }
    
    public String ClientId;
    public String Level;
    public File File;
    public MetadataCommon MetadataCommon;
    public MetadataQuoteOrder MetadataQuoteOrder;
    
    public class File {
        public Boolean IsPublic;
        public String FileType;
        public String FileSize;
        public String FileName;
        public String CreatedBy;
    }
    
    public class MetadataCommon {
        public String Name;
        public String Description;
    }
    
    
    public static AWSCloudAttachURLRequest parse(String json) {
        return (AWSCloudAttachURLRequest) System.JSON.deserialize(json, AWSCloudAttachURLRequest.class);
    }
}