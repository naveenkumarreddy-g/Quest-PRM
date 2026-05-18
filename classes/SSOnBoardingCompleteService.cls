@RestResource(urlMapping='/api/v1/onboarding/*')
global without sharing class SSOnBoardingCompleteService {

    @HttpPost
    global static void setOnboading() {
        RestResponse res = RestContext.response;
        if (res == null)
            res = new RestResponse();
       
        PRVEntitlementModel response = new PRVEntitlementModel();
        RestRequest req = RestContext.request;

        String requestBody = RestContext.request.requestBody.toString();
        System.debug('SSOnBoardingCompleteService: setOnboading: requestBody ....... ' + requestBody);
        PRVEntitlementModel request = (PRVEntitlementModel) JSON.deserialize(requestBody, PRVEntitlementModel.class);
        if(String.isBlank(request.xRefId)){
            request.xRefId = SSGuidUtils.getGUID();
        }
        System.debug('SSOnBoardingCompleteService: setOnboading: requestBody ' + request);

        response = updateOnboarding(request);
        response.xRefId = request.xRefId;
        if(response.errors != null && response.errors.size() <= 0){
            setReponse(res, response, SSConstants.BAD_REQUEST);
        }else if(response.entitlements == null || response.entitlements.size() <= 0){
            setReponse(res, response, SSConstants.NOT_FOUND);
        }else{
            setReponse(res, response, SSConstants.SUCCESS);
        }
    }

    public static PRVEntitlementModel updateOnboarding(PRVEntitlementModel request){

        PRVEntitlementModel errorResponse = new PRVEntitlementModel();
        errorResponse.errors = new List<PRVEntitlementModel.EntitlementErrors>();

        List<String> entitlementIds = new List<String>();
        List<String> serialNoList = new List<String>();
        List<String> subscriptionIds = new List<String>();
        if(request.entitlements != null){
            for(PRVEntitlementModel.SSEntitlement SSEntObj : request.entitlements){
                if(String.isNotBlank(SSEntObj.subscriptionId)){
                    subscriptionIds.add(SSEntObj.subscriptionId);
                }else if(String.isNotBlank(SSEntObj.serialNumber)){
                    serialNoList.add(SSEntObj.serialNumber);
                }else if(String.isNotBlank(SSEntObj.entitlementId)){
                    entitlementIds.add(SSEntObj.entitlementId);
                }
            }
        }

        List<Entitlement> entitlementList = 
            [SELECT 
                Id,  
                Serial_Number__c, 
                Subscription__c,
                is_onboarding_completed__c 
            FROM Entitlement
            WHERE (Id IN: entitlementIds 
            OR Serial_Number__c IN: serialNoList 
            OR Subscription__c IN: subscriptionIds)];
        System.debug('SSOnBoardingCompleteService:updateOnboarding:entitlementList');
        if(!entitlementList.isEmpty()){
            Set<String> entIds = new Set<String>();
            for(PRVEntitlementModel.SSEntitlement SSEntObj : request.entitlements){
                String subscriptionId;
                String serialNo;
                String entitlementId; 
                if(String.isNotBlank(SSEntObj.subscriptionId)){
                    subscriptionId = SSEntObj.subscriptionId;
                }else if(String.isNotBlank(SSEntObj.serialNumber)){
                    serialNo = SSEntObj.serialNumber;
                }else if(String.isNotBlank(SSEntObj.entitlementId)){
                    entitlementId = SSEntObj.entitlementId;
                }
                for(Entitlement entitlementObj : entitlementList){
                    entIds.add(entitlementObj.Id);
                    if(String.isNotBlank(subscriptionId) && subscriptionId == entitlementObj.Subscription__c){
                        if(SSEntObj.isOnboardingCompleted != null)
                            entitlementObj.is_onboarding_completed__c = SSEntObj.isOnboardingCompleted;
                    } 
                    if(String.isNotBlank(serialNo) && serialNo == entitlementObj.Serial_Number__c){
                        if(SSEntObj.isOnboardingCompleted != null)
                            entitlementObj.is_onboarding_completed__c = SSEntObj.isOnboardingCompleted;
                    } 
                    if(String.isNotBlank(entitlementId) && entitlementId == entitlementObj.Id){
                        if(SSEntObj.isOnboardingCompleted != null)
                            entitlementObj.is_onboarding_completed__c = SSEntObj.isOnboardingCompleted;
                    } 
                }
            }
            try{
                update entitlementList;
                String dbQuery = PRVEntitlementHelper.getEntSearchQueryForEntitlementIds(entIds);
                List<Entitlement> updatableEntitlementList = Database.query(dbQuery);
                errorResponse = PRVEntitlementHelper.generateTotalSSEntitlementModel(updatableEntitlementList);
            }catch(Exception e){
                errorResponse.status = false;
                errorResponse.message = 'Error occured during Entitlements updation';
                errorResponse.entitlements = new List<PRVEntitlementModel.SSEntitlement>();
            }
        }else{
            errorResponse.status = false;
            errorResponse.message = 'No Entitlements Found';
            errorResponse.entitlements = new List<PRVEntitlementModel.SSEntitlement>();
        }
        return errorResponse;
    }

    @TestVisible
    private static void setReponse(RestResponse res, PRVEntitlementModel response, Integer statusCode) {
        res.responseBody = Blob.valueOf(JSON.serialize(response, true));
        res.statusCode = statusCode;
        res.addHeader('Content-Type', 'application/json');
    }
}