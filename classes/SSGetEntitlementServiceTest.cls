@isTest
global class SSGetEntitlementServiceTest {
    
    @isTest
    static void getEntitlementLicenseTest(){
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/api/v1/entitlement/12345678912/1.0';
        req.httpMethod = 'GET';
        RestContext.request = req;
        RestContext.response = res;
        
        try{
            SSGetEntitlementService.getEntitlementLicense();
        }
        catch(Exception ex){}
        Test.stopTest();
    }
    
    @isTest
    static void getEntitlementLicenseTimsTest(){
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/api/v1/entitlement/?timsLicenseNumber=111';
        req.httpMethod = 'GET';
        RestContext.request = req;
        RestContext.response = res;
        
        try{
            SSGetEntitlementService.getEntitlementLicense();
        }
        catch(Exception ex){}
        Test.stopTest();
    }

     @isTest
    static void getEntitlementLicenseByEntIdTest(){
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/api/v1/entitlement/?entitlementId=111';
        req.httpMethod = 'GET';
        RestContext.request = req;
        RestContext.response = res;
        
        try{
            SSGetEntitlementService.getEntitlementLicense();
        }
        catch(Exception ex){}
        Test.stopTest();
    }

    @isTest
    static void updateEntitlementServiceTest(){
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        PRVEntitlementModel entModel = new PRVEntitlementModel();
        //entModel.transRefId = 'Test';
        entModel.eventType = 'PROVISIONING';
        entModel.provisioningStatus = 'Completed';
        entModel.responseMessage = '';
        entModel.tenantId = '';
        entModel.instanceUrl = '';
       // entModel.licenseConfig = '';
        entModel.processedDate = (DateTime.now()).date();
        
        List<PRVEntitlementModel.SSEntitlement> entitlements = new List<PRVEntitlementModel.SSEntitlement>();
        PRVEntitlementModel.SSEntitlement ent = new PRVEntitlementModel.SSEntitlement();
        ent.entitlementId = '';
        entitlements.add(ent);
        entModel.entitlements = entitlements;
        
        req.requestURI = '/api/v1/entitlement/12345678912/1.0';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(entModel));
        RestContext.request = req;
        RestContext.response = res;
        
        
        try{
            SSGetEntitlementService.updateEntitlementService();
        }
        catch(Exception ex){}
        Test.stopTest();
    }
    
    
    @isTest
    static void getErrorsTest(){
        Test.startTest();
        SSGetEntitlementService.getErrors('', '', '','');
        Test.stopTest();
    }

}