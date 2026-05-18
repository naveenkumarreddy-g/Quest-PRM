@IsTest
public class AWSCloudAttachURLResponse_Test {
	
	static testMethod void testParse() {
		String json = '{'+
		'  \"CloudKey\" : \"AKIAJLAZ7SO6FLLDRZ2Q\",'+
		'  \"DocId\" : \"Admin\",'+
		'  \"DocType\" : \"Admin\",'+
		'  \"UploadUrl\" : \"Admin\",'+
		'  \"File\" : {'+
		'    \"CloudKey\" : \"\",'+
		'    \"CreatedBy\" : \"\",'+
		'    \"CreatedDate\" : \"\",'+
		'    \"ClientId\" : 0,'+
		'    \"FileSize\" : 0,'+
		'    \"OnS3\" : true,'+
		'    \"IsPublic\" : true,'+
		'    \"Deleted\" : false'+
		'  },'+
		'  \"MetadataCommon\" : {'+
		'    \"CloudKey\" : true,'+
		'    \"CDAdded\" : true,'+
		'    \"Name\" : \"\",'+
		'    \"LastModifiedOn\" : \"\"'+
		'  }'+
		'}';
		AWSCloudAttachURLResponse obj = AWSCloudAttachURLResponse.parse(json);
		System.assert(obj != null);
        
        String jString = AWSCloudAttachURLResponse.myString;
        System.assert(jString != null);
        
        HttpResponse testResp = AWSCloudAttachURLResponse.testResponse();
        System.assert(testResp != null);
	}
}