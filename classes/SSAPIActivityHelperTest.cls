@isTest
public class SSAPIActivityHelperTest
{
    public static testMethod void test1()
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
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new ExampleCalloutMock());
        SS_API_Activity__c obJob = SSAPIActivityHelper.createNewActivity(ss_api_activityObj.Job_Type__c, ss_api_activityObj.Request_URL__c, ss_api_activityObj.Request_Payload__c, ss_api_activityObj.X_Ref_Id__c, ss_api_activityObj.Activity_Id__c, 2);
        SSAPIActivityHelper.updateSSJobWithNewObjectId(ss_api_activityObj,'SS_API_Activity__c',String.valueOf(ss_api_activityObj.Id));
        SSAPIActivityHelper.updateSSJobWithError(ss_api_activityObj,'Error','EEr');
        SSAPIActivityHelper.updateSSJobStatusToInProgress(ss_api_activityObj);
        SSAPIActivityHelper.updateSSJobWithSuccessAndPayload(ss_api_activityObj,'response');
        SSAPIActivityHelper.updateSSJobWithOrderProcessAndPayload(ss_api_activityObj,'response');
        SSAPIActivityHelper.jobUpdateHttpRequest('Boddydydydy');
        SSAPIActivityHelper.getErrorUpdateJson(String.valueOf(ss_api_activityObj.Id),'EMEM','ETTT');
        SSAPIActivityHelper.getInProgressUpdateJson(String.valueOf(ss_api_activityObj.Id));
        SSAPIActivityHelper.getObjectIdUpdateJson(String.valueOf(ss_api_activityObj.Id),'SS_API_Activity__c',String.valueOf(ss_api_activityObj.Id));
        SSAPIActivityHelper.getSuccessUpdateJson(String.valueOf(ss_api_activityObj.Id),'EMEM');
        SSAPIActivityHelper.createActivitySync(String.valueOf(ss_api_activityObj.Id),ss_api_activityObj.Job_Type__c, ss_api_activityObj.X_Ref_Id__c,ss_api_activityObj.Request_Payload__c,ss_api_activityObj.Request_URL__c, 2);
        SSAPIActivityHelper.createAndPublishEventAsync(String.valueOf(ss_api_activityObj.Id));
        SSAPIActivityHelper.createActivityFuture(String.valueOf(ss_api_activityObj.Id),ss_api_activityObj.Job_Type__c, ss_api_activityObj.X_Ref_Id__c,ss_api_activityObj.Request_Payload__c,ss_api_activityObj.Request_URL__c, 2);
        Test.stopTest();
    }
}