@isTest
public class SSAmendAPITest {
     @isTest
    static void testmodel(){
         SSAmendAPIModels.RequestModel request = new SSAmendAPIModels.RequestModel();
        request.xRefId ='';
        request.apiActivityId ='';
        SSCCProductModel ssmodel = new SSCCProductModel();
        ssmodel.sku = 'OGM-QOD-SAAS-TRIAL';
       // ssmodel.amendedSubscriptionId = sub.id;
        ssmodel.quantity = 2;
        ssmodel.startDate = system.today();
        ssmodel.endDate = system.today().addyears(1);
       // ssmodel.amendedAssetId = asset.id;
        
        List<SSCCProductModel> ssmodelList = new List<SSCCProductModel>();
        ssmodelList.add(ssmodel);
        request.add=ssmodelList;
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/api/v1/amend';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(request));
        RestContext.request = req;
        RestContext.response = res;
        
        
        try{
           SSAmendAPI.amend();
        }
        catch(Exception ex){}
        Test.stopTest();
    }

}