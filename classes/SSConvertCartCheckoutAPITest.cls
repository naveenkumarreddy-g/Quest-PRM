@isTest
public class SSConvertCartCheckoutAPITest {
     @isTest
    static void testmodel(){
        SS_API_Activity__c ss_api_activityObj = new SS_API_Activity__c(
            CurrencyIsoCode = 'USD',
            Activity_Id__c = '2b6349ee-791c-3c7d-9ad9-d3e4f31ef2bc',
            Error_Message__c = 'No Products found for the given SKUs and Ids',
            Job_Type__c = 'TRIAL',
            Request_Payload__c = '{"xRefId":"d71a371b-3d17-47bb-9ef6-a2aff49cd0cb","userLocale":"en_US","userCountry":"US","sourcePlatform":"Quest Website","products":[{"sku":"CON-OIS-SAAS-247-TRIAL","quantity":2,"productConfig":"{\"testKey\": \"testValue\"}","passThruConfig":"{\"organizationId\": \"e1e44567-b126-4a4a-bfa4-94543376a891\",\"subscriptionId\": \"53f568a7-7418-432d-bc90-12b9a4ac9877\"}"}],"leadInfo":{"tacticCode":"","assetCode":"SDT-Quest_On_Demand_Audit"},"contact":{"phone":"8527098661","optIn":true,"lastName":"Doe1600202409","jobTitle":"Software Developer","firstName":"John","email":"JohnDoe1600202409@quest.com","contactRole":"Customer","companyName":"Coffee Maker 1600202409"},"apiActivityId":"2b6349ee-791c-3c7d-9ad9-d3e4f31ef2bc","account":{"address":{"streetAddress":"990 Drummond Street 1600202409","stateProvince":"CA","postalCode":"07102","country":"US","city":"Fremont"},"accountName":"Coffee Maker 1600202409"}}',
            Request_URL__c = '/api/v1/subscription/trial',
            Status__c = 'ERROR',
            X_Ref_Id__c = 'd71a371b-3d17-47bb-9ef6-a2aff49cd0cb');
        insert ss_api_activityObj;
        
       // ccrz__E_Order__c ccorder =[SELECT id from ccrz__E_Order__c limit 1];
        SSCartCheckoutAPIModels.RequestModel wrap =new SSCartCheckoutAPIModels.RequestModel();
        SSCartCheckoutAPIModels.PaymentData PaymentData =new SSCartCheckoutAPIModels.PaymentData();
        PaymentData.ccNumber ='123';
        PaymentData.paymentMethod ='Visa';
        PaymentData.ccExpirationDate = string.valueof(system.today().month()+'-'+system.today().year()); 
        PaymentData.ccRequestId ='123';
        PaymentData.totalAmount =500;
        PaymentData.ccToken = '1223';
        PaymentData.ccMerchantReferenceCode = 'Test';
        PaymentData.ccAccountHolderName = 'Test Quest';
        PaymentData.paymentGatewayName = 'Test Account';
        wrap.paymentInfo = PaymentData;
        
        SSAddressModel addresss = new SSAddressModel();
        addresss.addressId ='Test123';
        addresss.locationId ='Test123';
        addresss.city ='California';
        addresss.streetAddress ='UT';
        addresss.stateProvince ='3640  Austin Secret Lane';
        addresss.country ='USA';
        addresss.postalCode ='84104';
        addresss.name ='Sherrie B Shepherd';
        
        wrap.billTo = addresss;
        wrap.shipTo = addresss;
        wrap.apiActivityId = ss_api_activityObj.Activity_Id__c;
        wrap.xRefId = ss_api_activityObj.id;
        wrap.cartId = ss_api_activityObj.id;
      //  wrap.ccOrderId = ccorder.id;
        wrap.transactionType = ss_api_activityObj.id;
        wrap.entitlementGroupId = ss_api_activityObj.id;
        wrap.cartEncryptedId = '27919fd4-076a-4ad0-a73d-15820ecbabcf';
        wrap.userLocale = ss_api_activityObj.id;
        wrap.trialEntitlementId = ss_api_activityObj.id;
        wrap.maxRetriesAllowed = 3;
          Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/api/v1/cart/convert';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(wrap));
        RestContext.request = req;
        RestContext.response = res;
        
        SS_Activity_Event__e eve =new SS_Activity_Event__e(Activity_Id__c='test',Extra_Data__c='test');
        try{
           SSConvertCartCheckoutAPI n= new SSConvertCartCheckoutAPI();
        SSConvertCartCheckoutAPI.convertCart();
            SSActivityEventService.publishActivityEvent(eve);
        }
        catch(Exception ex){}
        Test.stopTest();
    
        
        
        
    }

}