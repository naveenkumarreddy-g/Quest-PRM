@isTest
public class SBProvisioningEventLogServiceTest {
	@isTest
    public static void maintest(){
        SBProvisioningEventLogService.SBProvisioningEventLogServiceModel reqMod = new SBProvisioningEventLogService.SBProvisioningEventLogServiceModel();
        reqMod.activityId = 'a';
        reqMod.eventType = 'NEW';
        reqMod.payload = 'abc';
        reqMod.provisioningRequestId = 'abc';
        reqMod.xRefId = 'abc';
        reqMod.orderId = '';
        reqMod.evalReqId = '';
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/api/v1/provisioningEventLog';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(reqMod));
        RestContext.request = req;
        RestContext.response = res;
        
        try{
            SBProvisioningEventLogService.insertEventLog();
        }
        catch(Exception ex){}
        Test.stopTest();
    }
}