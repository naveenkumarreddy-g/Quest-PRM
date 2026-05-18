global class CPQ_CloudAttachment_Mock implements HttpCalloutMock{
    
    
    global HTTPResponse respond(HTTPRequest req) {
        // Create a fake response
        HttpResponse response = new HttpResponse();
        response.setHeader('Content-Type', 'application/json');
        if(req.getEndpoint().endsWith('encryptionservice')){
            response.setBody(getTokenJSONResp());
        }else if(req.getEndpoint().containsIgnoreCase('upload/')){
            response.setBody(getCloudURLJSONResp());
        }else if(req.getEndpoint().containsIgnoreCase('amazonaws')){
            response.setBody(getUploadURLJSONResp());
        }
        response.setStatusCode(200);
        return response; 
    }
    
    private String getCloudURLJSONResp() {
		String json=		'['+
		'  {'+
		'    "CloudKey": "1ee2b4ac-4187-44af-a8cf-8e9fe20f305c",'+
		'    "DocId": "a4m3b000009wG2ZAAU",'+
		'    "DocType": "QUOTE",'+
		'    "File": {'+
		'      "CloudKey": "00000000-0000-0000-0000-000000000000",'+
		'      "CreatedBy": "testuser@quest.com.invalid",'+
		'      "CreatedDate": "2021-05-28T13:58:39.8365835Z",'+
		'      "ClientId": 0,'+
		'      "FileSize": 548698,'+
		'      "OnS3": false,'+
		'      "IsPublic": false,'+
		'      "Deleted": false,'+
		'      "FileExtension": "pdf",'+
		'      "FileMimeType": "application/pdf"'+
		'    },'+
		'    "MetadataCommon": {'+
		'      "CloudKey": false,'+
		'      "CDAdded": false,'+
		'      "Name": "Q-1000755-en_US-2021-03-04154701.pdf",'+
		'      "LastModifiedOn": "0001-01-01T00:00:00"'+
		'    },'+
		'    "UploadUrl": "https://stage-quoteorders-cfm.s3-us-west-1.amazonaws.com/1ee2b4ac-4187-44af-a8cf-8e9fe20f305c.pdf?AWSAccessKeyId=AKIAQF6VYTEUCRXMYLEP&Expires=1622210621&Signature=PV5DwwMEW5hIX4wkG5tI%2FzLRR4g%3D"'+
		'  }'+
		']';
		return json;
	}
    
    private String getTokenJSONResp() {
		return '1234ABC3456DEF';
	}
    
    private String getUploadURLJSONResp() {
		return '';
	}
}