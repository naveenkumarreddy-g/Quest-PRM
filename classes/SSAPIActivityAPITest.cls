@isTest
public class SSAPIActivityAPITest
{
   
    public static testMethod void test1()
    {
        SSAPIActivityModel obClass = new SSAPIActivityModel();
        obClass.maxProcessingTime = 2;
        obClass.errorStackTrace = '';
        obClass.requestPayload = '';
        obClass.requestURL = '';
        obClass.responseObjectIds = '';
        obClass.responsePayload = '';
        obClass.activityId = '2b6349ee-791c-3c7d-9ad9-d3e4f31ef2bc';
        obClass.activityURL = '';
        SSAPIActivityModel obClass1 = new SSAPIActivityModel('2b6349ee-791c-3c7d-9ad9-d3e4f31ef2bc','TRIAL','ERROR','d71a371b-3d17-47bb-9ef6-a2aff49cd0cb',true);
        
        SSAPIActivityAPI.RequestModel obMod = new SSAPIActivityAPI.RequestModel();
        obMod.updateType = 'INPROGRESS';
        obMod.apiActivityModel = obClass;
        
        System.debug('@@@@@'+obMod.apiActivityModel);
        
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
        SSAPIActivityModel ssap = new SSAPIActivityModel();
        ssap.activityId = ss_api_activityObj.Activity_Id__c;
        
        
        SSAPIActivityAPI.RequestModel reqs = new SSAPIActivityAPI.RequestModel();
        reqs.updateType='INPROGRESS';
        reqs.apiActivityModel=ssap;
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();             
        req.requestURI = '/services/apexrest/api/v1/jobUpdate/';
        req.requestBody = Blob.valueof(JSON.serialize(reqs));
        req.httpMethod = 'POST';
        req.addHeader('Content-Type', 'application/json'); 
        RestContext.request = req;
        //RestContext.response= res;
        
        System.debug(ss_api_activityObj.Activity_Id__c+'@@@@@'+obMod.apiActivityModel);
        
        SSAPIActivityAPI.updateApiActivity();
        
    }
    
    
     public static testMethod void test2()
    {
        
        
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
        SSAPIActivityModel ssap = new SSAPIActivityModel();
        ssap.activityId = ss_api_activityObj.Activity_Id__c;
        ssap.errorStackTrace='No Products found for the given SKUs and Ids';
        ssap.responseObjectIds=ss_api_activityObj.id+':'+ss_api_activityObj.id;
        
        SSAPIActivityAPI.RequestModel reqs = new SSAPIActivityAPI.RequestModel();
        reqs.updateType='OBJECTID_UPDATE';
        reqs.apiActivityModel=ssap;
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();             
        req.requestURI = '/services/apexrest/api/v1/jobUpdate/';
        req.requestBody = Blob.valueof(JSON.serialize(reqs));
        req.httpMethod = 'POST';
        req.addHeader('Content-Type', 'application/json'); 
        RestContext.request = req;
        //RestContext.response= res;
        
        SSAPIActivityAPI.updateApiActivity();
        
    }
   
     public static testMethod void test3()
    {
        
        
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
        SSAPIActivityModel ssap = new SSAPIActivityModel();
        ssap.activityId = ss_api_activityObj.Activity_Id__c;
        
        
        SSAPIActivityAPI.RequestModel reqs = new SSAPIActivityAPI.RequestModel();
        reqs.updateType='SUCCESS';
        reqs.apiActivityModel=ssap;
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();             
        req.requestURI = '/services/apexrest/api/v1/jobUpdate/';
        req.requestBody = Blob.valueof(JSON.serialize(reqs));
        req.httpMethod = 'POST';
        req.addHeader('Content-Type', 'application/json'); 
        RestContext.request = req;
        //RestContext.response= res;
        
        SSAPIActivityAPI.updateApiActivity();
        
    }
}