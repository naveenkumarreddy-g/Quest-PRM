@isTest
public class SSSubscriptionServiceModelsTest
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
        
        List<SSCCProductModel> productsNew = new List<SSCCProductModel>();
        SSCCProductModel n = new SSCCProductModel();
        n.productId='654';
        n.sku='321';
        n.tenantId='66';
        n.name='gf';
        n.productType='re';
        n.productConfig='rf';
        n.quantity=99;
        n.passThruConfig='43';
        n.passThruConfig='77';
        n.serialNumber='55';
        n.startDate=Date.TODAY();
        n.endDate=Date.today();
        n.cartItemType='rr';
        n.isBundle=True;
        n.amendedAssetId='tr';
        n.amendedSubscriptionId='544';
        n.parentSKU='65';
        n.rootSKU='54';
        productsNew.add(n);
        
        SSContactModel obConModel = new SSContactModel();
         obConModel.contactId = '';
         obConModel.contactUrl = '';
         obConModel.email = '';
         obConModel.firstName = '';
         obConModel.lastName = '';
         obConModel.jobTitle = '';
         obConModel.companyName = '';
         obConModel.phone = '';
         obConModel.optIn = true;
         obConModel.contactRole = ''; 
         obConModel.culture = '';
         obConModel.contactType = '';
         obConModel.contactSiebelRowId = ''; 
         
        SSAccountModel mod = new SSAccountModel();
        mod.accountId = '';
        mod.accountName = '';
        mod.salesOffice = '';
        mod.accountSiebelRowId = '';
        SSAddressModel addr = new SSAddressModel();
        addr.addressId = '';
        addr.city = '';
        addr.streetAddress = '';
        addr.stateProvince = '';
        addr.country = '';
        addr.postalCode = '';
        mod.address = addr;
        
        LeadAPIModels.TrialLeadModel obClass = new LeadAPIModels.TrialLeadModel();
        obClass.leadId = 'Test';
        obClass.tacticCode = 'Test';
        obClass.assetCode = 'Test';
        obClass.assetComments = 'Test';
        
        SSSubscriptionServiceModels.RequestModel obReq = new SSSubscriptionServiceModels.RequestModel();
         obReq.xRefId = 'd71a371b-3d17-47bb-9ef6-a2aff49cd0cb';
         obReq.apiActivityId = '2b6349ee-791c-3c7d-9ad9-d3e4f31ef2bc';
         obReq.contact = obConModel;
         obReq.account = mod;
         obReq.products = productsNew;
         obReq.leadInfo = obClass; 
         obReq.triggerProvisioningEvent = true;
         obReq.userLocale = '';
         obReq.userCountry = '';
         obReq.sourcePlatform = ''; 
         obReq.maxRetriesAllowed = 1;
         obReq.previousEvalRequest = '';
         
         SSSubscriptionServiceModels.ResponseModel obRes = new SSSubscriptionServiceModels.ResponseModel();
         obRes.xRefId = 'd71a371b-3d17-47bb-9ef6-a2aff49cd0cb';
         obRes.contact = obConModel;
        
    }
}