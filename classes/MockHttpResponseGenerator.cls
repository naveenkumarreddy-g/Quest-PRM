@isTest
global class MockHttpResponseGenerator implements HttpCalloutMock {
    // Implement this interface method
    global HTTPResponse respond(HTTPRequest req) {
        // Optionally, only send a mock response for a specific endpoint
        // and method.
         
        HttpResponse res = new HttpResponse();
        
        system.debug('MockHttpResonseGenerator: endpoint = ' + req.getEndpoint());
        
        if(req.getEndpoint().containsIgnoreCase('syncassets/')){
        	System.assertEquals('https://stage-api.quest.com/api/sfdc/SyncAssets', req.getEndpoint());
        	System.assertEquals('POST', req.getMethod());
        
            // Create a fake response
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"SiebelResponse":"Sync process completed"}');
            res.setStatusCode(200);
        }
        else if(req.getEndpoint().containsIgnoreCase('sfqx-warden')){ //LeadAPIBadDataCheck
        	System.assertEquals('POST', req.getMethod());
        
            system.debug('MockHttpResonseGenerator: body = ' + req.getBody());
            
            // Create a fake response
            res.setHeader('Content-Type', 'application/json');
        
            //success or failure
            if (req.getBody().containsIgnoreCase('yopmail')) {
                res.setBody('{"status": "FAIL","field": "EmailDomain","code": "BAD_DOMAIN"}');
                res.setStatusCode(200);
            } else {
                res.setBody('{"status": "OK"}');
                res.setStatusCode(201);
            }
        }
        
        system.debug('MockHttpResonseGenerator: res = ' + res);
        return res;
    }
}