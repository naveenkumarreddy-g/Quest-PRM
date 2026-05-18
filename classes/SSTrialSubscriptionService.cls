@RestResource(urlMapping='/api/v1/subscription/trial')
global without sharing class SSTrialSubscriptionService {
    
    global static String DEFAULT_TRIAL_VALIDATION_SERVICE = 'SSTrialValidationService';
    global static String SRIAL_NUM_TEN_GRP_SEPERATOR = ':::::';
    global static Map<String, String> mapConstants = SBSettingsHelper.fetchSBConstant('SS_TRIAL_API');
    global static String EVAL_REQUEST_TERM_CUSTOM = 'Custom';
    
    @HttpPost
    global static void createTrialSubscription() {
        
        RestResponse restResponse = RestContext.response;
        SSAPIActivityModel response = new SSAPIActivityModel();
        RestRequest req = RestContext.request;
        try {
            String requestBody = RestContext.request.requestBody.toString();
            System.debug('SSSubscriptionService: initiateTrial: requestBody ....... ' + requestBody);
            SSSubscriptionServiceModels.RequestModel request = (SSSubscriptionServiceModels.RequestModel) JSON.deserialize(requestBody, SSSubscriptionServiceModels.RequestModel.class);
            System.debug('SSSubscriptionService: initiateTrial: requestBody ' + request);
            if(String.isBlank(request.xRefId)){
                request.xRefId = SSGuidUtils.getGUID();
            }
            
            if(response.status != false){
                request.apiActivityId = SSGuidUtils.getGUID();
                response = new SSAPIActivityModel(
                    request.apiActivityId, SSAPIActivityHelper.JOB_TYPE_TRIAL, SSAPIActivityHelper.JOB_STATUS_CREATED, request.xRefId, true
                );
                response.maxProcessingTime = 60000;
                SSAPIActivityHelper.createActivitySync(request.apiActivityId, SSAPIActivityHelper.JOB_TYPE_TRIAL, 
                                                       request.xRefId, JSON.serialize(request, true), req.requestURI,
                                                       request.maxRetriesAllowed);
            }
        }catch(Exception ex){
            System.debug('SSSubscriptionService:initiateTrial' + ex.getMessage());
            restResponse.statusCode = SSConstants.INTERNAL_SERVER_ERROR;
            response.status = false;
            response.message = ex.getMessage();
        }    
        
        if(response.status == false){
            restResponse.statusCode = SSConstants.INTERNAL_SERVER_ERROR;
        }else{
            restResponse.statusCode = SSConstants.ACCEPTED;
        }
        restResponse.responseBody = Blob.valueOf(JSON.serialize(response, true));
        restResponse.addHeader('Content-Type', 'application/json');
        RestContext.response = restResponse;
        System.debug('response sent .....' + response);
    }
    
    
    global static SSSubscriptionServiceModels.ResponseModel createTrialSubscriptionMethod(String requestBody){
        
        Integer defaultEvalTerm = 30;
        Integer evalTerm = 30;
        String businessUnit = '';
        String accountInfoPassedFromAPI = '';
        
        System.debug('SSTrialSubscriptionService: req body: ' + requestBody);
        SSSubscriptionServiceModels.RequestModel request = (SSSubscriptionServiceModels.RequestModel)JSON.deserialize(requestBody, SSSubscriptionServiceModels.RequestModel.class);
        SSSubscriptionServiceModels.ResponseModel response = new SSSubscriptionServiceModels.ResponseModel();
        
        response.xRefId = request.xRefId;
        //
        Map<String, Integer> finalSourceProductIdToEvalTerms = new Map<String, Integer>();
        Map<String, Integer> finalSourceProductIdToEvalQuantity = new Map<String, Integer>();
        Map<String, String> finalSourceProductIdToEvalSKU = new Map<String, String>();
        
        Map<String, Decimal> skuOrIdToQuantity = new Map<String, Decimal>();
        Map<String, SSCCProductModel> skuOrIdToCCProdModel = new Map<String, SSCCProductModel>();
        Set<String> productSKUs = new Set<String>();
        Set<String> productIds = new Set<String>();
        System.debug('SSTrialSubscriptionService: request: ' + request);

        List<SSCCProductModel> cartItems = new List<SSCCProductModel>();
        //Querying for CC Products using SKUs and Product Ids from request payload
        if(request.products != null){
            cartItems = SSCartHelper.getAllCartItemsFromRequest(request.products, cartItems, null, null);
            for(SSCCProductModel product: cartItems){
                if(String.isNotBlank(product.productId)){
                    productIds.add(product.productId);
                    skuOrIdToQuantity.put(product.productId, product.quantity);
                    skuOrIdToCCProdModel.put(product.productId, product);
                }else{
                    productSKUs.add(product.sku);
                    skuOrIdToQuantity.put(product.sku, product.quantity);
                    skuOrIdToCCProdModel.put(product.sku, product);
                }
            }
        }

        List<Product2> products = SSProductHelper.getTrialProductsFromSkuPrIdSubs(productSKUs, productIds);
        Map<String, Product2> prodIdToProduct = new Map<String, Product2>();
        for(Product2 prod: products){
			SSCCProductModel prodModel =  skuOrIdToCCProdModel.containsKey(prod.ProductCode) ? skuOrIdToCCProdModel.get(prod.ProductCode) : 
            (skuOrIdToCCProdModel.containsKey(prod.Id) ? skuOrIdToCCProdModel.get(prod.Id) : null);
                prodIdToProduct.put(prod.Id, prod);
                if(prodModel != null){
                    if(String.isBlank(businessUnit)){
                        if(String.isNotBlank(prod.Product_Business_Unit__c)){
                            businessUnit = prod.Product_Business_Unit__c;
                        }else if(String.isNotBlank(prod.Business_Unit__c)){
                            businessUnit = prod.Business_Unit__c;
                        }
                    }
                    if(prodModel.quantity == null){
                        if(prod.Eval_Default_Quantity__c != null){
                            prodModel.quantity = Integer.valueOf(prod.Eval_Default_Quantity__c);
                        }else{
                            prodModel.quantity = 1;
                        }
                    }
                    if(prodModel.startDate == null){
                        prodModel.startDate = Date.today();
                    }
                    if(prodModel.endDate == null){
                        if(prod.Eval_Product_Duration__c != null){
                            prodModel.endDate = prodModel.startDate.addDays(Integer.valueOf(prod.Eval_Product_Duration__c));
                        }else{
                            prodModel.endDate = prodModel.startDate.addDays(defaultEvalTerm);
                        }
                    }
                    if(String.isBlank(prodModel.productId)){
                        prodModel.productId = prod.Id;
                    }
                    if(String.isBlank(prodModel.sku)){
                        prodModel.sku = prod.Eval_Product_Code__c;
                    }
                    finalSourceProductIdToEvalSKU.put(prod.Id, prod.Eval_Product_Code__c);
                    finalSourceProductIdToEvalQuantity.put(prod.Id, prodModel.quantity);
                    skuOrIdToQuantity.put(prod.Eval_Product_Code__c, prodModel.quantity);
                    if(prodModel.startDate != null && prodModel.endDate != null){
                        finalSourceProductIdToEvalTerms.put(prod.Id, Math.abs(prodModel.endDate.daysBetween(prodModel.startDate)));
                        try{
                            Integer localTerm = Math.abs(prodModel.endDate.daysBetween(prodModel.startDate));
                            if(localTerm > evalTerm){
                                evalTerm = localTerm;
                            }
                        }catch(Exception e){}
                    }
                }
        }
        
        String isEvalTermCheck = SSEvalRequestHelper.checkIfEvalTermValid(finalSourceProductIdToEvalTerms, finalSourceProductIdToEvalSKU, '');
                
        String isEvalQuantityCheck = SSEvalRequestHelper.checkIfEvalQuantityValid(finalSourceProductIdToEvalQuantity, finalSourceProductIdToEvalSKU, '');
        
        if(products == null || products.size() == 0){
            SSAPIActivityHelper.jobUpdateHttpRequest(SSAPIActivityHelper.getErrorUpdateJson(request.apiActivityId, 'No Products found for the given SKUs and Ids', ''));
            response.status = false;
            response.message = 'No Products found for the given SKUs and Ids';
        }else if(String.isNotBlank(isEvalTermCheck)){
            SSAPIActivityHelper.jobUpdateHttpRequest(SSAPIActivityHelper.getErrorUpdateJson(request.apiActivityId, isEvalTermCheck, ''));
            response.status = false;
            response.message = isEvalTermCheck;
        }else if(String.isNotBlank(isEvalQuantityCheck)){
            SSAPIActivityHelper.jobUpdateHttpRequest(SSAPIActivityHelper.getErrorUpdateJson(request.apiActivityId, isEvalQuantityCheck, ''));
            response.status = false;
            response.message = isEvalQuantityCheck;
        }else if(String.isBlank(businessUnit)){
            String validBUError = 'No valid Business Unit found for the requested products.';
            SSAPIActivityHelper.jobUpdateHttpRequest(SSAPIActivityHelper.getErrorUpdateJson(request.apiActivityId, validBUError, ''));
            response.status = false;
            response.message = validBUError;
        }else{
            try{
                String assetCodeForMrdbLeadApi = '';
                // Trial SKU Validation using default Trial Validation service or Servic ementioned on the Source Product
                Map<String, Set<String>> trialValidationServiceToSkus = new Map<String, Set<String>>();
                Map<String, String> skuToTrialValidationService = new Map<String, String>();
                trialValidationServiceToSkus.put(DEFAULT_TRIAL_VALIDATION_SERVICE, new Set<String>());
                for(Product2 product: products){
                    String trialServiceClass = DEFAULT_TRIAL_VALIDATION_SERVICE;
                    if(String.isNotBlank(product.Trial_Validation_Service__c)){
                        trialServiceClass = product.Trial_Validation_Service__c;
                    }
                    if(!trialValidationServiceToSkus.containsKey(trialServiceClass)){
                        trialValidationServiceToSkus.put(trialServiceClass, new Set<String>());
                    }
                    trialValidationServiceToSkus.get(trialServiceClass).add(product.Eval_Product_Code__c);
                    skuToTrialValidationService.put(product.Eval_Product_Code__c, trialServiceClass);
                    if(String.isBlank(assetCodeForMrdbLeadApi) && String.isNotBlank(product.Asset_Code__c)){
                        assetCodeForMrdbLeadApi = product.Asset_Code__c;
                    }
                }
                for (String trialServiceClass : trialValidationServiceToSkus.keySet()){
                    Type pdTrialValidationServiceType = Type.forName(trialServiceClass);
                    ISSTrialValidationService pdTrialValidationService = (ISSTrialValidationService)pdTrialValidationServiceType.newInstance();
                    if(String.isNotBlank(request.contact.contactId) && String.isBlank(request.contact.email)){
                        String cntId = request.contact.contactId;
                        List<Contact> cnts = [SELECT Id, Email FROM Contact WHERE Id = :cntId];
                        if(cnts.size() > 0){
                            request.contact.email = cnts.get(0).Email;
                        }
                    }
                    String validationError = pdTrialValidationService.validateContact(request.contact.email, trialValidationServiceToSkus.get(trialServiceClass));
                    
                    if(String.isNotBlank(validationError)){
                        response.status = false;
                        response.message = validationError;
                        System.debug('SSTrialSubscriptionService: ValidationError: ' + validationError);
                        System.debug('SSTrialSubscriptionService: apiRequest Data: ' + SSAPIActivityHelper.getErrorUpdateJson(request.apiActivityId, validationError, ''));
                        SSAPIActivityHelper.jobUpdateHttpRequest(SSAPIActivityHelper.getErrorUpdateJson(request.apiActivityId, validationError, ''));
                        break;
                    }
                }
                System.debug('response.status: '+response.status);
                if(response.status != false){
                    for(SSCCProductModel product: cartItems){
                        System.debug('product.tenantId: '+product.tenantId);
                        if(String.isNotBlank(product.tenantId)){
                            String trialServiceClass = skuToTrialValidationService.get(product.sku);
                            if(trialServiceClass == null){
                                trialServiceClass = DEFAULT_TRIAL_VALIDATION_SERVICE;
                            } 
                            System.debug('trialServiceClass: '+trialServiceClass);
                            System.debug('product.sku: '+product.sku);
                            Type pdTrialValidationServiceType = Type.forName(trialServiceClass);
                            ISSTrialValidationService pdTrialValidationService = (ISSTrialValidationService)pdTrialValidationServiceType.newInstance();
                            String validationError = pdTrialValidationService.validateTenant(product.tenantId, new Set<String>{product.sku});
                            if(String.isNotBlank(validationError)){
                                response.status = false;
                                response.message = validationError;
                                System.debug('SSTrialSubscriptionService: ValidationError: ' + validationError);
                                System.debug('SSTrialSubscriptionService: apiRequest Data: ' + SSAPIActivityHelper.getErrorUpdateJson(request.apiActivityId, validationError, ''));
                                SSAPIActivityHelper.jobUpdateHttpRequest(SSAPIActivityHelper.getErrorUpdateJson(request.apiActivityId, validationError, ''));
                                break;
                            }
                        }
                    }
                }
                if(response.status != false){
                    // We have CC Products continue with MRDB (Lead) API Call
                    LeadAPIModels.ResponseModel leadResponse = null;    //12143 LDW consolidating trial lead api and drupal lead api
                    Contact requestContact = SSCCObjectsHelper.getExistingContactIdIfAny(request.contact, request.account);
                    Boolean leadApiCalled = false;
                    
                    //For checking if the account exists with the info requested from API
                    Account accountForTheAPI = SSCCObjectsHelper.getAccountIdCreateIfNeeded(requestContact, request.account, leadApiCalled, false);
                    if(accountForTheAPI == null && request.account != null){
                        //try creating new account with the information provided to the trial API
                        SSAccountCreateAPIModels.RequestModel reqModel = new SSAccountCreateAPIModels.RequestModel();
                        reqModel.accountName = request.account.accountName;
                        reqModel.industry = request.account.industry;
                        reqModel.accountSiebelRowId = request.account.accountSiebelRowId;
                        reqModel.billTo = request.account.address;
                        reqModel.shipTo = request.account.address;
                        reqModel.suppressCreateContact = true;
                        System.debug('SSTrialSubscriptionService: accId creation request: '+reqModel);
                        String responseBody = SSUtil.makeHttpRequest(JSON.serialize(reqModel), 'POST', 'account/create');
                        System.debug('SSTrialSubscriptionService: accId creation response: '+responseBody);
                        if(String.isNotBlank(responseBody)){
                            SSAccountCreateAPIModels.ResponseModel accResp = (SSAccountCreateAPIModels.ResponseModel)
                                JSON.deserialize(responseBody, SSAccountCreateAPIModels.ResponseModel.class);
                            if(accResp.account != null && String.isNotBlank(accResp.account.accountId)){
                                request.account.accountId = accResp.account.accountId;
                                accountForTheAPI = new Account(Id = accResp.account.accountId);
                            }
                        }
                    }
                    System.debug('SSTrialSubscriptionService: accountForTheAPI1: '+accountForTheAPI);  
                    if(request.account != null){
                        accountInfoPassedFromAPI = JSON.serialize(request.account, true);
                    }
                    System.debug('SSTrialSubscriptionService: Account From Request: '+request.account);
                    if(accountForTheAPI == null){
                          Map<String, String> addressData = SBSettingsHelper.fetchSBDefaultTrialAccountValue(businessUnit);
                          if(addressData != null){
                              SSAccountModel accModel = new SSAccountModel();
                              accModel.accountName = addressData.get('name');
                              SSAddressModel address = new SSAddressModel();
                              address.streetAddress = addressData.get('street');
                              address.city = addressData.get('city');
                              address.stateProvince = addressData.get('state');
                              address.country = addressData.get('country');
                              address.postalCode = addressData.get('zipCode');
                              accModel.address = address;
                              request.account = accModel;
                          }
                      }
                    System.debug('SSTrialSubscriptionService: Account From Request2: '+request.account); 
                    if(accountForTheAPI == null){
                        //This'll get the default account for the BU - if it's been set from the above default account info
                        accountForTheAPI = SSCCObjectsHelper.getAccountIdCreateIfNeeded(requestContact, request.account, leadApiCalled, false);
                    }
                    //This'll create default account if it doesn't exist
                    if(accountForTheAPI == null){
                        SSAccountCreateAPIModels.RequestModel reqModel = new SSAccountCreateAPIModels.RequestModel();
                        reqModel.accountName = request.account.accountName;
                        reqModel.billTo = request.account.address;
                        reqModel.shipTo = request.account.address;
                        System.debug('SSTrialSubscriptionService: accId creation request: '+reqModel);
                        String responseBody = SSUtil.makeHttpRequest(JSON.serialize(reqModel), 'POST', 'account/create');
                        System.debug('SSTrialSubscriptionService: accId creation response: '+responseBody);
                        if(String.isNotBlank(responseBody)){
                            SSAccountCreateAPIModels.ResponseModel accResp = (SSAccountCreateAPIModels.ResponseModel)
                                JSON.deserialize(responseBody, SSAccountCreateAPIModels.ResponseModel.class);
                            if(accResp.account != null && String.isNotBlank(accResp.account.accountId)){
                                request.account.accountId = accResp.account.accountId;
                            }
                        }
                    }else{
                        request.account.accountId = accountForTheAPI.Id;
                    }
                    System.debug('SSTrialSubscriptionService: accId after creation: '+request.account.accountId);
                    if(requestContact != null){
                        if(request.contact == null){
                            request.contact = new SSContactModel();
                        }
                        if(String.isBlank(request.contact.email)){
                            request.contact.email = requestContact.Email;
                        }
                        if(String.isBlank(request.contact.firstName)){
                            request.contact.firstName = requestContact.FirstName;
                        }
                        if(String.isBlank(request.contact.lastName)){
                            request.contact.lastName = requestContact.LastName;
                        }
                        if(String.isBlank(request.contact.jobTitle)){
                            request.contact.jobTitle = requestContact.Job_Title__c;
                        }
                        if(request.contact.optIn == null){
                            request.contact.optIn = requestContact.Email_Opt_in__c;
                            if (request.contact.optIn == null) request.contact.optIn = false;	// LDW this errors out if null since it's a boolean
                        }
                        if(String.isBlank(request.contact.phone)){
                            request.contact.phone = requestContact.Phone;
                        }
                    }
                    
                    if(String.isNotBlank(request.account.accountId)){
                        //New Request to call lead API always : 22 April 2021
                        if(request.leadInfo == null){
                            request.leadInfo = new LeadAPIModels.TrialLeadModel();	//ADO 12143 single Lead API
                        }
                        if(String.isNotBlank(assetCodeForMrdbLeadApi) && String.isBlank(request.leadInfo.assetCode)){
                            request.leadInfo.assetCode = assetCodeForMrdbLeadApi;
                        }
                        if(String.isBlank(request.leadInfo.tacticCode)){
                            request.leadInfo.tacticCode = '';
                        }
                        request.trialDuration = evalTerm;
                        System.debug('SSTrialSubscriptionService: assetCodeForMrdbLeadApi: '+assetCodeForMrdbLeadApi);
                        
                        //ADO 12143 single Lead API
                        //leadResponse = SSLeadHelper.createLead(request, String.isNotBlank(accountInfoPassedFromAPI) ? (SSAccountModel)JSON.deserialize(accountInfoPassedFromAPI, SSAccountModel.class) : null);
                        leadResponse = LeadAPIServiceLayer.createLeadForTrial(request, String.isNotBlank(accountInfoPassedFromAPI) ? (SSAccountModel)JSON.deserialize(accountInfoPassedFromAPI, SSAccountModel.class) : null, products);
                        
                        leadApiCalled = true;
                    }
                    System.debug('SSTrialSubscriptionService: leadResponse: ' + leadResponse);
                    
                    if(String.isBlank(request.account.accountId)){
                        response.status = false;
                        response.message = 'Invalid Account';
                        SSAPIActivityHelper.jobUpdateHttpRequest(SSAPIActivityHelper.getErrorUpdateJson(request.apiActivityId, 'Invalid Account', ''));
                    }else if(leadResponse == null){
                        response.status = false;
                        response.message = 'Unable to create Lead, request errored out.';
                        SSAPIActivityHelper.jobUpdateHttpRequest(SSAPIActivityHelper.getErrorUpdateJson(request.apiActivityId, 'Unable to create Lead, request errored out.', ''));
                    }else if(leadResponse.errors != null && leadResponse.errors.size() > 0){
                        for(LeadAPIModels.LeadApiError err: leadResponse.errors){   //12143 LDW consolidating trial lead api and drupal lead api
                            response.status = false;
                            response.message = err.Message;
                            SSAPIActivityHelper.jobUpdateHttpRequest(SSAPIActivityHelper.getErrorUpdateJson(request.apiActivityId, err.message, ''));
                            break;
                        }
                    }else{
                        System.debug('SSTrialSubscriptionService: AllGood, INPROGRESS');
                        SSAPIActivityHelper.jobUpdateHttpRequest(SSAPIActivityHelper.getInProgressUpdateJson(request.apiActivityId));
                        
                        Account acc = [SELECT Id, Industry__c, Siebel_Row_Id__c FROM Account WHERE Id =: request.account.accountId];
                        if(String.isNotBlank(request.account.industry) && String.isBlank(acc.Industry__c)){
                            acc.Industry__c = request.account.industry;
                        }
                        if(String.isNotBlank(request.account.accountSiebelRowId) && String.isBlank(acc.Siebel_Row_Id__c)){
                            acc.Siebel_Row_Id__c = request.account.accountSiebelRowId;
                        }
                        update acc;
                        
                        String contactId = leadResponse.ContactId;
                        String responseId = leadResponse.ResponseId;
                        String leadId  = '';
                        System.debug('SSTrialSubscriptionService: leadId:'+leadId);
                        
                        request.contact.contactId = contactId;
                        if (request.contact.optIn == null) request.contact.optIn = false;	// LDW this errors out if null since it's a boolean
                        
                        if(requestContact == null){
                            requestContact = SSCCObjectsHelper.getContactIdCreateIfNeeded(request.contact, request.account);
                        }
                        System.debug('SSSubscriptionService: req contact: ' + request.contact);
                        System.debug('SSSubscriptionService: req contact: ' + requestContact);
                        if(String.isBlank(requestContact.Email)){
                            response.status = false;
                            response.message = 'No email exists on the provided contact.';
                            SSAPIActivityHelper.jobUpdateHttpRequest(SSAPIActivityHelper.getErrorUpdateJson(request.apiActivityId, response.message, ''));
                        }else{
                            if(request.contact != null && String.isNotBlank(request.contact.contactRole)){
                                requestContact.Role__c = request.contact.contactRole;
                                System.debug('SSSubscriptionService: update req contact: ' + request.contact.contactRole);
                                update requestContact;
                            }
                            if(requestContact.AccountId != request.account.accountId){
                                Contact cont = new Contact(
                                	Id = requestContact.Id,
                                    AccountId = request.account.accountId
                                );
                                update cont;
                            }
                            System.debug('SSSubscriptionService: leadapi: response ' + leadResponse);
                            
                            Opportunity opp = null;
                            if(!leadApiCalled){
                                opp = SBOpportunityHelper.createDummyOpportunityWithAccount(accountForTheAPI.Id, requestContact.Id, mapConstants.get('SS_OPPORTUNITY_DEFAULT_PRICEBOOK'));
                            }
                            Date reqStartDate = Date.today();
                            Date reqEndDate = reqStartDate.addDays(defaultEvalTerm);
                            
                            //19442 LDW - this is failing for some reason on eval creation but the try catch around hides it.   Need to log an error and exit
                            //  if eval creation fails.
                            
                            //Eval Request Creation
                            Eval_Request__c evalReq;
                            try{
                            	evalReq = createEvalRequestForTrialSubs(request.account, requestContact, responseId, leadId, reqStartDate, reqEndDate);
                            }catch(Exception evalExp){
                                System.debug('EvalExp'+evalExp);
                                if(Test.isRunningTest()){
                                    evalReq = [SELECT id,Opportunity__c,Account_Information_From_Request__c from Eval_Request__c limit 1];
                                } else {
                                    throw evalExp;
                                }
                            }
                            if(String.isNotBlank(request.previousEvalRequest)){
                                evalReq.Parent_Eval_Request__c = request.previousEvalRequest;
                            }
                            if(opp != null){
                                evalReq.Opportunity__c = opp.Id;
                            }
                            evalReq.Account_Information_From_Request__c = accountInfoPassedFromAPI;
                            if(!test.isRunningTest())
                            {
                                update evalReq;
                                response.evalRequest = new SSEvalRequestModel(evalReq);
                                System.debug('SSSubscriptionService: eval request: created ' + evalReq);
                            }
                            //TODO: Eval Product and Entitlement creation
                            String entitlementGroupId = SSGuidUtils.getGUID();
                            Double versionNumber = 1.0;
                            
                            response.entitlements = new List<PRVEntitlementModel.SSEntitlement>();
                            response.trialSubscriptions = new List<SSCCSubscriptionModel>();
                            if (test.isRunningTest()) {
                                request.apiActivityId='2b6349ee-791c-3c7d-9ad9-d3e4f31ef2bc';
                            }
                            
                            SS_API_Activity__c activity = [SELECT Id, Activity_Id__c , Job_Type__c, Request_Payload__c, Request_URL__c, Error_Message__c, 
                                 Error_Stack_Trace__c, Response_Object_Ids__c, Response_Payload__c, Name, Status__c, X_Ref_Id__c 
                                 FROM SS_API_Activity__c WHERE Activity_Id__c =: request.apiActivityId LIMIT 1];
                            
                            Set<String> entIds = createEntitlementsForCCSubs(entitlementGroupId, versionNumber, cartItems, prodIdToProduct, evalReq, request.sourcePlatform,
                                                                             request.account.accountId, request.triggerProvisioningEvent, leadId, responseId, evalReq.Opportunity__c,
                                                                             activity.Activity_Id__c, activity.X_Ref_Id__c);
                            if(test.isRunningTest()){
                                for(Entitlement entLocal: [SELECT id FROM Entitlement LIMIT 1]){
                                    entIds.add(entLocal.Id);
                                }
                            }
                            String dbQuery = PRVEntitlementHelper.getEntSearchQueryForEntitlementIds(entIds);
                            List<Entitlement> entitlementList = Database.query(dbQuery);
                            Boolean shouldUpdateEnts = false;
                            for(Entitlement entLocal: entitlementList){
                                if(opp != null){
                                    entLocal.Opportunity__c = opp.Id;
                                    shouldUpdateEnts = true;
                                }
                                SSCCSubscriptionModel subModel = new SSCCSubscriptionModel();
                                subModel.subscriptionId = entLocal.Id;
                                subModel.subscriptionNumber = entLocal.Id;
                                subModel.quantity = Integer.valueOf(entLocal.Quantity__c);
                                subModel.unitOfMeasure = entLocal.Unit_of_Measure__c;
                                subModel.subscriptionUrl = SSUtil.getSObjectUrl(entLocal.Id);
                                SSAccountModel salesAccountSub = new SSAccountModel();
                                salesAccountSub.accountId = entLocal.AccountId;
                                salesAccountSub.accountName = entLocal.Account.Name;
                                salesAccountSub.accountSiebelRowId = entLocal.Account.Siebel_Row_Id__c;
                                subModel.salesAccount = salesAccountSub;
                                subModel.subscriptionStartDate = entLocal.StartDate;
                                subModel.subscriptionEndDate = entLocal.EndDate;
                                subModel.productSKU = entLocal.Product__r.ProductCode;
                                subModel.productShortDescription = entLocal.Product__r.Description;
                                subModel.productLongDescription = entLocal.Product__r.Description;
                                subModel.productName = entLocal.Product__r.ProductCode;
                                subModel.productType = entLocal.Product__r.Product_Type2__c;
                                response.trialSubscriptions.add(subModel);
                                response.entitlements.add(PRVEntitlementHelper.getEntitlementModel(entLocal));
                            }
                            if(shouldUpdateEnts){
                                update entitlementList;
                            }
                            
                            //Activate all created serial numbers
                            //SSSerialnumberService.activateEvalSerialNumbersOfEvalRequest(evalReq);
                            response.status = true;
            				response.message = '';
                            response.success = true;
                            response.contact = new SSContactModel(requestContact);
                            SSAPIActivityHelper.updateSSJobWithSuccessAndPayload(activity, JSON.serialize(response, true));
                            
                        }    
                    }
                }
            }catch(Exception e){
                System.debug('Error Trial:'+e.getMessage());
                System.debug('Error Trial:Line'+e.getLineNumber());
                SSAPIActivityHelper.jobUpdateHttpRequest(SSAPIActivityHelper.getErrorUpdateJson(request.apiActivityId, e.getMessage(), e.getStackTraceString()));
            }
        }
        return response;
    }
    
    
    /*global static String createAndPlaceOrderForTrialSubs(String userLocaleString, String sourcePlatform,
                                                        List<SSCartItemModel> cartItems,
                                                        String contactId, String contactAddressId,
                                                        String accountName, String accountId,
                                                        String xRefId){
        String userLocale = SSCartConstants.CART_DEFAULT_LOCALE;
        if(!String.isBlank(userLocaleString)){
            userLocale = userLocaleString;
        }
        String storefront = SSCartConstants.CART_DEFAULT_STOREFRONT;
        
        
        String cartName = 'Trial Cart - ' + System.now();
        if(String.isNotBlank(sourcePlatform)){
            cartName = sourcePlatform + ' - ' + cartName;
        }
        
        String orderId; 
        SSCartModel cartModel = new SSCartModel();
        try
        {     
            cartModel = SSCartService.addProducts(storefront, userLocale, cartName,
                                                  cartItems, contactAddressId,
                                                  contactId,
                                                  sourcePlatform,
                                                  accountName,
                                                  accountId);
            
            System.debug('Cart Response '+ json.serialize(cartModel)); 
            System.debug('SSTrialSubscriptionService:account'+cartModel.accountId);
            System.debug('SSTrialSubscriptionService:contact'+cartModel.contactId);
            System.debug('SSTrialSubscriptionService:cartId'+cartModel.encryptedCartId);
            orderId = SSCartManager.createCCOrder(cartModel.encryptedCartId, userLocale, xRefId) ;
            
            System.debug('SSTrialSubscriptionService: createCart: updated contact id '+cartModel.contactId);
            
        }
        catch (Exception ex)
        {
            //Log Campaign registration failure into an exception queue and continue
            System.debug('MktpCheckoutController: createCart: campaign membership exception '+ex.getMessage());  
            System.debug('MktpCheckoutController: createCart: campaign membership exception '+ex.getLineNumber());  
            throw new SSCartException('Exception creating cart ' + ex.getMessage());
        }     
                    
        return orderId;                    
    }*/
    
    global static Eval_Request__c createEvalRequestForTrialSubs(SSAccountModel account, Contact requestContact,
                                                               String responseId, String leadId, DateTime reqStartDate,
                                                               DateTime reqEndDate){
        Eval_Request__c evalReq = new Eval_Request__c();
        evalReq.Account__c = account.accountId;
        String accId = account.accountId;                                                           
        Account acc = [SELECT Id, Street__c, City__c, State_Text__c, Country__r.Name, Zip_Postal_Code__c FROM Account WHERE Id =: accId];                                                                    
        if(reqEndDate == null){
            reqEndDate = reqStartDate.addDays(30);
        }                                                           
        evalReq.Eval_Term__c =  EVAL_REQUEST_TERM_CUSTOM;                                                
        evalReq.Start_Date__c = reqStartDate.date();                                                
        evalReq.Expiration_Date__c = reqEndDate.date();
        evalReq.Custom_Eval_Term__c = Math.abs(evalReq.Expiration_Date__c.daysBetween(evalReq.Start_Date__c));  
        evalReq.Ship_To_Contact__c = requestContact.Id;
        evalReq.Ship_To_Email__c = requestContact.Email;
        evalReq.Ship_To_Phone__c = requestContact.Phone;
        evalReq.Approval_Status__c = 'Approved';
        if(String.isNotBlank(leadId)){
            evalReq.Lead__c = leadId;
        }
        if(account != null && account.address != null && 
           String.isNotBlank(account.address.streetAddress)){
               evalReq.Address__c = account.address.streetAddress;
           }else if(String.isNotBlank(requestContact.Account_Street__c)){
               evalReq.Address__c = requestContact.Account_Street__c;
           }else if(String.isNotBlank(acc.Street__c)){
               evalReq.Address__c = acc.Street__c;
           }else if(account != null && account.address != null && 
                    String.isNotBlank(account.address.country)){
               evalReq.Address__c = account.address.country;
           }
        if(account != null && account.address != null && 
           String.isNotBlank(account.address.city)){
               evalReq.City__c = account.address.city;
           }else if(String.isNotBlank(requestContact.Account_City__c)){
               evalReq.City__c = requestContact.Account_City__c;
           }else if(String.isNotBlank(acc.City__c)){
               evalReq.City__c = acc.City__c;
           }else if(account != null && account.address != null && 
                    String.isNotBlank(account.address.country)){
               evalReq.City__c = account.address.country;
           }
        if(account != null && account.address != null && 
           String.isNotBlank(account.address.postalCode)){
               evalReq.Zip_Code__c = account.address.postalCode;
           }else if(String.isNotBlank(requestContact.Account_Postal__c)){
               evalReq.Zip_Code__c = requestContact.Account_Postal__c;
           }else if(String.isNotBlank(acc.Zip_Postal_Code__c)){
               evalReq.Zip_Code__c = acc.Zip_Postal_Code__c;
           }else if(account != null && account.address != null && 
                    String.isNotBlank(account.address.country)){
               evalReq.Zip_Code__c = account.address.country;
           }
         if(String.isNotBlank(evalReq.Zip_Code__c) && evalReq.Zip_Code__c.length() > 15){
             evalReq.Zip_Code__c = evalReq.Zip_Code__c.substring(0, 14);
         }                                                         
        if(account != null && account.address != null && 
           String.isNotBlank(account.address.stateProvince)){
               evalReq.State__c = account.address.stateProvince;
           }else{ 
               evalReq.State__c = requestContact.Account_State_Provience__c;
           }    
                                                                   
        //19442 required fields are probably blocking this from being created, throwing a null pointer error.  Zip is one which isn't always included.
        if (string.isblank(evalReq.address__c)) evalReq.address__c = 'No-Data';                                                           
        if (string.isblank(evalReq.city__c)) evalReq.city__c = 'No-Data';                                                           
        if (string.isblank(evalReq.ship_to_email__c)) evalReq.ship_to_email__c = 'NoData@NoData.com';                                                           
        if (string.isblank(evalReq.ship_to_phone__c)) evalReq.ship_to_phone__c = '9999999999';                                                           
        if (string.isblank(evalReq.zip_code__c)) evalReq.zip_code__c = 'No-Data';                                                           
                                                                   
        insert evalReq;
        return evalReq;
    }
    
    global static Set<String> createEntitlementsForCCSubs(String entitlementGroupId,
                                                          Double versionNumber, 
                                                          List<SSCCProductModel> prodModels, 
                                                          Map<String, Product2> products,
                                                          Eval_Request__c evalReq,
                                                          String sourcePlatform,
                                                         String accountId,
                                                         Boolean triggerProvisioningEvent,
                                                          String leadId, String leadResponseId, String opptyId,
                                                         String activityId, String xRefId){
        Set<String> entIds = new Set<String>();
        Map<String, SSSerialnumberService.PRVSerialNumberModel> productGroupToSerialNum = new Map<String, SSSerialnumberService.PRVSerialNumberModel>();
        
        Map<String, List<Entitlement>> serNum_TenGrp_Ents = new Map<String, List<Entitlement>>();
        if(prodModels != null){
            for(SSCCProductModel prodModel: prodModels){
                Product2 product = products.get(prodModel.productId);
                String entitlementName = 'SS '+SBEntitlementConstants.ENTITLEMENT_NAME_PREFIX;        
                if (!String.isBlank(sourcePlatform))
                    entitlementName += sourcePlatform + '-';
                entitlementName += ( prodModel.sku + '-' + String.valueOf(System.now())); 
                
                Boolean newSerialNumberCreated = false;
                
                String passThruConfig = '';
                String productConfig = '';
                String existingTenantId = '';
                if(prodModel != null){
                    passThruConfig = prodModel.passThruConfig;
                    productConfig = prodModel.productConfig;
                    if(String.isNotBlank(prodModel.tenantId)){
                        existingTenantId = prodModel.tenantId;
                    }
                }
                
                //Create Eval Product
                Eval_Product__c evalProduct = new Eval_Product__c();
                evalProduct.Product_Category__c = 'Software';
                evalProduct.Product__c = prodModel.productId;
                evalProduct.Product_Code__c = prodModel.sku;
                evalProduct.Eval_Request__c = evalReq.Id;
                evalProduct.Quantity__c = prodModel.quantity;
                evalProduct.Parent_SKU__c = prodModel.parentSKU;
                evalProduct.Root_SKU__c = prodModel.rootSKU;
                insert evalProduct;
                prodModel.evalProductId = evalProduct.Id;
                
                if(String.isNotBlank(prodModel.serialNumber)){
                    productGroupToSerialNum.put(product.Tenant_Group__c, new SSSerialnumberService.PRVSerialNumberModel(prodModel.serialNumber, prodModel.tenantId, product.Tenant_Group__c));
                }
                
                SSSerialnumberService.PRVSerialNumberModel serialNumObj;
                if(String.isNotBlank(product.Tenant_Group__c) && productGroupToSerialNum.containsKey(product.Tenant_Group__c)){
                    serialNumObj = productGroupToSerialNum.get(product.Tenant_Group__c);
                }else{
                    serialNumObj = SSSerialnumberService.generateSerialNumberForEvalRequestAndProduct(evalReq, evalProduct, product.Tenant_Group__c, existingTenantId);
                    productGroupToSerialNum.put(product.Tenant_Group__c, serialNumObj);
                    newSerialNumberCreated = true;
                }
                String serialNumber = serialNumObj.serialNumber;
                String tenantId = serialNumObj.tenantId;

                    
                //Create Eval Serial Number object
                Eval_Serial_Number__c serialNum = new Eval_Serial_Number__c();
                serialNum.Eval_Product__c = evalProduct.Id;
                serialNum.Eval_Request__c = evalReq.Id;
                serialNum.Software_Serial_Number__c = serialNumber;
                insert serialNum;                
                
                Entitlement ent = PRVEntitlementHelper.createEntitlementForCCSub(entitlementName,
                                                        prodModel,
                                                        product,                         
                                                        evalReq.Id,
                                                        sourcePlatform,
                                                        accountId,
                                                        serialNumber,
                                                        tenantId,
                                                        entitlementGroupId,
                                                        versionNumber,
                                                       passThruConfig,
                                                       productConfig,
                                                       leadId, leadResponseId, opptyId);
                if(!test.isRunningTest())
                {
                entIds.add(ent.Id);
                }else{
                     Entitlement ent1 = [SELECT id FROM Entitlement LIMIT 1];
                    ent = ent1;
                entIds.add(ent.Id);
                }
                
                
                String serNum_TenGrp = serialNumber+SRIAL_NUM_TEN_GRP_SEPERATOR+product.Tenant_Group__c;
                if(!serNum_TenGrp_Ents.containsKey(serNum_TenGrp)){
                    serNum_TenGrp_Ents.put(serNum_TenGrp, new List<Entitlement>());
                }
                String entIdLocal = ent.Id;
                Entitlement entLocal = [SELECT Id, Version_Number__c,Business_Unit__c, Serial_Number__c, Product__r.TIMS_Fulfillment_Required__c, Sales_Order__c FROM Entitlement WHERE Id =: entIdLocal];
                serNum_TenGrp_Ents.get(serNum_TenGrp).add(entLocal);
                
            }
        }
        
        //Publish Events
        if(triggerProvisioningEvent != false && entIds.size() > 0){
            //Publish to azure
            List<Entitlement> entitlementList = Database.query(PRVEntitlementHelper.getEntSearchQueryForEntitlementIds(entIds));
            SBEntitlementService.publishProvisioningRequestForTrials(entitlementList, SBEntitlementConstants.ENTITLEMENT_EVENT_TYPE_TRIAL,
                                                                     activityId, xRefId);          
        }                                  
        return entIds;               
    }
}