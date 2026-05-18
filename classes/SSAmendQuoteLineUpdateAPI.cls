@RestResource(urlMapping='/api/v1/amendQuoteLineUpdate')
global without sharing class SSAmendQuoteLineUpdateAPI {
    
    global class RequestModel {
        global String cartEncryptedId {set; get;}
        global String apiActivityId {set; get;}
        global String amendedQuoteId {set; get;}
        global String currencyCode {set; get;}
        global SSAmendAPIModels.ResponseModel response {set; get;}
        global String userLocale {set; get;}
        global Set<String> cartIds {set; get;}
        global List<SSCCProductModel> ssCCproductModels {set; get;}
    }
    
	@HttpPost
    global static void amendContract() {
        RestResponse res = RestContext.response;
        if (res == null)
            res = new RestResponse();
        RestRequest req = RestContext.request;
        res.statusCode = 200;
        String requestBody = RestContext.request.requestBody.toString();
        System.debug('SSAmendContractAPI: amendContract: contractId: '+requestBody);
        SSAmendQuoteLineUpdateAPI.RequestModel requestModel = (SSAmendQuoteLineUpdateAPI.RequestModel)JSON.deserialize(requestBody, SSAmendQuoteLineUpdateAPI.RequestModel.class);
        SS_API_Activity__c activity = [SELECT Id, Activity_Id__c , Job_Type__c, Request_Payload__c, Request_URL__c, Error_Message__c, 
                         Error_Stack_Trace__c, Response_Object_Ids__c, Response_Payload__c, Name, Status__c, X_Ref_Id__c 
                         FROM SS_API_Activity__c WHERE Activity_Id__c =: requestModel.apiActivityId LIMIT 1];
        try{
            SSAmendAPIModels.ResponseModel response = requestModel.response;
            
            
            ccrz__E_Cart__c cartObj =[SELECT Id,ccrz__Account__r.Name,ccrz__Account__r.Id,Opportunity__c, ccrz__Contact__c,ccrz__PaymentMethod__c,
                                      CurrencyIsoCode, ccrz__CurrencyISOCode__c, X_Ref_Id__c, ccrz__EncryptedId__c 
                                      FROM  ccrz__E_Cart__c WHERE ccrz__EncryptedId__c=:requestModel.cartEncryptedId LIMIT 1];
            System.debug('requestModel.cartEncryptedId: '+requestModel.cartEncryptedId);
            
            //Do Stuff With Amended Quote
            SBQQ__Quote__c amendedQuote = [SELECT ID, NAME, SBQQ__Opportunity2__c, SBQQ__SubscriptionTerm__c, SBQQ__PricebookId__c,
                                           SS_Place_Order_Process_Builder_Time__c, CC_Cart__c, SS_API_Activity_Id__c, SBQQ__Status__c  
                                           FROM SBQQ__Quote__c WHERE ID =: requestModel.amendedQuoteId LIMIT 1];
            
            Set<String> productSKUs = new Set<String>();
            Map<String, SSCCProductModel> subAssetIdToModel = new Map<String, SSCCProductModel>();
            for(SSCCProductModel prodModel: requestModel.ssCCproductModels){
                productSKUs.add(prodModel.sku);
                if(String.isNotBlank(prodModel.amendedAssetId)){
                    subAssetIdToModel.put(prodModel.amendedAssetId, prodModel);
                }else if(String.isNotBlank(prodModel.amendedSubscriptionId)){
                    subAssetIdToModel.put(prodModel.amendedSubscriptionId, prodModel);
                }
            }
            System.debug('subAssetIdToModel: '+subAssetIdToModel);
            //update Quote lines with quantity n end dates
            List<SBQQ__QuoteLine__c> lines = [SELECT Id, Name, SBQQ__PricebookEntryId__c, SBQQ__Product__c, SBQQ__UpgradedSubscription__c, SBQQ__UpgradedAsset__c,
                                              SBQQ__Quantity__c, Start_Date__c, SBQQ__StartDate__c, SBQQ__EndDate__c  FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c =: amendedQuote.Id];
            for (SBQQ__QuoteLine__c line : lines) {
                SSCCProductModel prodModel;
                if(String.isNotBlank(line.SBQQ__UpgradedSubscription__c) && subAssetIdToModel.containsKey(line.SBQQ__UpgradedSubscription__c)){
                    prodModel = subAssetIdToModel.get(line.SBQQ__UpgradedSubscription__c);
                }else if(String.isNotBlank(line.SBQQ__UpgradedSubscription__c) && subAssetIdToModel.containsKey(line.SBQQ__UpgradedAsset__c)){
                    prodModel = subAssetIdToModel.get(line.SBQQ__UpgradedAsset__c);
                }
                if(prodModel != null){
                    if(prodModel.quantity != null && prodModel.quantity > 0){
                        line.SBQQ__Quantity__c += prodModel.quantity;
                    }
                    if(prodModel.startDate != null){
                        line.SBQQ__StartDate__c = prodModel.startDate;
                        line.Start_Date__c = prodModel.startDate;
                    }
                    if(prodModel.endDate != null){
                        line.SBQQ__EndDate__c = prodModel.endDate;
                    }
                }
                System.debug('Prod Model: '+JSON.serialize(prodModel, true));
                System.debug('line. Name ' + line.Name);
                System.debug('line. SBQQ__Quantity__c ' + line.SBQQ__Quantity__c);
                System.debug('line. SBQQ__StartDate__c ' + line.SBQQ__StartDate__c);
                System.debug('line. SBQQ__EndDate__c ' + line.SBQQ__EndDate__c);
            }
            update lines;
            // Create New CC Order
            String orderId = SSCartManager.createCCOrder(cartObj.ccrz__EncryptedId__c, requestModel.userLocale, cartObj.X_Ref_Id__c);
            
            SSAPIActivityHelper.updateSSJobWithNewObjectId(activity, SSAPIActivityHelper.CC_ORDER_ID, orderId);
            
            // Update dates to end CC SUbscriptions
            List<ccrz__E_Subscription__c> ccSubscriptions = [SELECT Id, ccrz__CCOrder__c, ccrz__CCOrder__r.ccrz__OriginatedCart__c, ccrz__CCOrderItem__c, ccrz__Quantity__c,
                                                             ccrz__CCOrderItem__r.ccrz__Product__r.ccrz__SKU__c, ccrz__CCOrderItem__r.ccrz__Product__r.Source_Product__c,
                                                             ccrz__InstallmentCountRemaining__c, ccrz__OrderCountRemaining__c, ccrz__InstallmentNextDate__c,
                                                             ccrz__InstallmentLastDate__c, ccrz__OrderLastDate__c, ccrz__OrderNextDate__c 
                                                             FROM ccrz__E_Subscription__c WHERE ccrz__CCOrder__r.ccrz__OriginatedCart__c IN :requestModel.cartIds AND 
                                                             ccrz__CCOrderItem__r.ccrz__Product__r.ccrz__SKU__c IN :productSKUs];
            for(ccrz__E_Subscription__c sub: ccSubscriptions){
                sub.ccrz__InstallmentCountRemaining__c = 0;
                sub.ccrz__OrderCountRemaining__c = 0;
                sub.ccrz__InstallmentNextDate__c = Date.today();
                sub.ccrz__InstallmentLastDate__c = Date.today();
                sub.ccrz__OrderLastDate__c = Date.today();
                sub.ccrz__OrderNextDate__c = Date.today();
            }
            update ccSubscriptions;
            //update quote to order
            System.debug('SSAmendQuoteLineUpdateAPI: ccSubscriptions: '+ccSubscriptions);
            
            response.xRefId = null;
            response.ccOrderId = orderId;
            response.quoteId = amendedQuote.Id;
            response.ccOrder = SSUtil.getSObjectUrl(orderId);
            response.quote = SSUtil.getSObjectUrl(amendedQuote.Id);
            
            System.debug('SSAmendQuoteLineUpdateAPI: Amend Quote Ordered: '+amendedQuote);
                
            amendedQuote.CC_Cart__c = cartObj.Id;
            amendedQuote.SS_API_Activity_Id__c = activity.Activity_Id__c;
            amendedQuote.SS_Place_Order_Process_Builder_Time__c = (DateTime.now()).addHours(-1).addMinutes(1); 
            
            update amendedQuote;
                        
            SSAPIActivityHelper.updateSSJobWithOrderProcessAndPayload(activity, JSON.serialize(response, true));
            
            res.responseBody = Blob.valueOf(JSON.serialize(requestModel));
            res.addHeader('Content-Type', 'application/json');
        }catch(Exception e){
            System.debug('SSAmendQuoteLineUpdateAPI: amendError: '+e.getMessage());
            System.debug('SSAmendQuoteLineUpdateAPI: amendError: '+e.getStackTraceString());
            SSAPIActivityHelper.updateSSJobWithError(activity, e.getMessage(), e.getStackTraceString());
        }
    }
}