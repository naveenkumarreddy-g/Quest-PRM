global without sharing class SSAPIRequestHelper {
    
    global static String CREATE_TRIAL = 'CREATE_TRIAL';
    global static String GET_ENTITLEMENETS = 'GET_ENTITLEMENETS';
    global static String UPDATE_ENTITLEMENTS = 'UPDATE_ENTITLEMENTS';
    global static String GET_SUBSCRIPTIONS = 'GET_SUBSCRIPTIONS';
    global static String SEARCH_ACCOUNT = 'SEARCH_ACCOUNT';
    global static String ADD_PRODUCTS_TO_CART = 'ADD_PRODUCTS_TO_CART';
    global static String CART_CHECKOUT = 'CART_CHECKOUT';
    global static String USAGE_REPORTING = 'USAGE_REPORTING';
    global static String AMEND = 'AMEND';
    global static String RENEW = 'RENEW';

    
    global static SSBaseModel checkIfxRefIdExists(String xRefId){
        SSBaseModel returnObj = new SSBaseModel();
        returnObj.status = true;
        List<SS_API_Request__c> apiReq = [SELECT Id FROM SS_API_Request__c WHERE XRefId__c =: xRefId];
        if(apiReq.size() > 0){
            returnObj.status = false;
            returnObj.message = 'Duplicate XRefId Found. XRefId should be unique.';
        }
        return returnObj;
    }
    global static void insertAPIRequest(String xRefId, String requestURI, String requestName, String requestPayload){
        SS_API_Request__c req = new SS_API_Request__c(
        	API_Name__c = requestName,
            Request_Payload__c = requestPayload,
            Request_URI__c = requestURI,
            XRefId__c = xRefId
        );
        insert req;
    }
    global static void UpdateSSAPIRequestRecord(String xRefId, PRVBlngUsageModel response){
        List<SS_API_Request__c> apiReq = [SELECT Id FROM SS_API_Request__c WHERE XRefId__c =: xRefId LIMIT 1];
        if(apiReq.size() > 0){
        if(response.message!=''){
        apiReq[0].Error__c =response.message; 
        }
        if(response.UsageResult!=''){
         apiReq[0].Error__c = response.UsageResult; 
        }
         update apiReq;
    }
    }
    
}