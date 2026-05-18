global without sharing class SSEvalRequestHelper {
    
    global static Map<String, String> mapConstants = SBSettingsHelper.fetchSBConstant('EVAL_REQUEST');
    global static String EVAL_REQUEST_INITIAL_STATUS = 'Approved';
    global static String EVAL_REQUEST_TERM_CUSTOM = 'Custom';
    
    global class EvalReqModel{
        global String email {set; get;}
        global String firstName {set; get;}
        global String lastName {set; get;}
        global String phone {set; get;}
        global String jobTitle {set; get;}
        global String companyName {set; get;}
        global String street {set; get;}
        global String city {set; get;} 
        global String state {set; get;}
        global String country {set; get;}
        global String zipCode {set; get;}
        global List<SSEvalProductModel> products {set; get;}
    }
    
    global class EvalReqOffboardedProductModel{
        global String name {set; get;}
        global String productId {set; get;}
        global String productSKU {set; get;}
        global Double quantity {set; get;}
        global String opportunityId {set; get;}
        global String responseId {set; get;}
        global String leadId {set; get;}
        global String contactId {set; get;}
        global String contactName {set; get;}
        global String contactUrl {set; get;}
        global String accountId {set; get;}
        global String accountUrl {set; get;}
        global String accountName {set; get;}
        global String contactAddressId {set; get;}
        global String serialNumber {set; get;}
        global String tenantId {set; get;}
        global Date startDate {set; get;}
        global Date endDate {set; get;}
    }
    
    global class EvalReqOffboardedTrialSubsModel{
        global String sku {set; get;}
        global String subscriptionName {set; get;}
        global String subscriptionUrl {set; get;}
        global String subscriptionId {set; get;}
        global String entitlementName {set; get;}
        global String entitlementId {set; get;}
        global String entitlementUrl {set; get;}
        global String evalRequestName {set; get;}
        global String evalRequestId {set; get;}
        global String evalRequestUrl {set; get;}
    }
    
    global class SSEvalProductModel {
        global String sku {set; get;}
        global Integer quantity {set; get;}
    }
    
    global class SSEvalRequestResponse {
        global Boolean status {set; get;}
        global SSEvalRequestModel evalRequest {set; get;}
        global String error {set; get;}
    }
    
    global static SSEvalRequestResponse createEvalRequestAndTrialSubs(EvalReqModel request){
        SSEvalRequestResponse response = new SSEvalRequestResponse();
        SSSubscriptionServiceModels.RequestModel req = new SSSubscriptionServiceModels.RequestModel();
        
        String sourcePlatform = SSConstants.INTERNAL_PLATFORM_SOURCE;
        
        SSContactModel contact = new SSContactModel();
        contact.email = request.email;
        contact.firstName = request.firstName;
        contact.lastName = request.lastName;
        contact.jobTitle = request.jobTitle;
        contact.companyName = request.companyName;
        contact.phone = request.phone;
            
            
        SSAccountModel account = new SSAccountModel();
        SSAddressModel address = new SSAddressModel();
        address.city = request.city;
        address.streetAddress = request.street;
        address.stateProvince = request.state;
        address.country = request.country;
        address.postalCode = request.zipCode;
        
        account.address = address;
        account.accountName = request.companyName;
        
        
        LeadAPIModels.TrialLeadModel leadModel = new LeadAPIModels.TrialLeadModel();	//ADO 12143 single Lead API
        
        Map<String, String> leadApiConstants = SBSettingsHelper.fetchSBConstant('SB_RENEWAL_NOTIFICATIONS');
        
        if(leadApiConstants.containsKey('LEAD_API_ASSET_CODE')){
            leadModel.tacticCode = leadApiConstants.get('LEAD_API_ASSET_CODE');
            if(String.isBlank(leadModel.tacticCode)){
                leadModel.tacticCode = '';
            }
        }else{
            leadModel.tacticCode = '';
        }
        if(leadApiConstants.containsKey('LEAD_API_TACTIC_CODE')){
            leadModel.tacticCode = leadApiConstants.get('LEAD_API_TACTIC_CODE');
            if(String.isBlank(leadModel.assetCode)){
                leadModel.assetCode = '';
            }
        }else{
            leadModel.assetCode = '';
		}
        
        req.contact = contact;
        req.account = account;
        req.leadInfo = leadModel;
        req.sourcePlatform = sourcePlatform;
        Datetime currentDateTime =  Datetime.now();
        req.xRefId = 'Internal_'+String.valueOf(currentDateTime.millisecond());
        req.products = new List<SSCCProductModel>();
        
        if(request.products != null){
            for(SSEvalProductModel evalProd: request.products){
                SSCCProductModel ccProdModel = new SSCCProductModel();
                ccProdModel.sku = evalProd.sku;
                ccProdModel.quantity = evalProd.quantity;
                req.products.add(ccProdModel);
            }
        }
        
        SSSubscriptionServiceModels.ResponseModel res = SSTrialSubscriptionService.createTrialSubscriptionMethod(JSON.serialize(req));
        if(res != null && res.status == true){
            response.status = true;
			response.evalRequest = res.evalRequest;            
        }else if(res != null && String.isNotBlank(res.message)){
            response.status = false;
            response.error = res.message;
        }else{
            response.status = false;
            response.error = 'Unable to create eval request.';
		}
        return response;
    }
    
    
    global static List<EvalReqOffboardedTrialSubsModel> createTrialSubscriptionsForOffboarded
        (List<EvalReqOffboardedProductModel> products){
        List<EvalReqOffboardedTrialSubsModel> responseData = new List<EvalReqOffboardedTrialSubsModel>();
            
        Set<String> skus = new Set<String>();
        Map<String, Decimal> skuOrIdToQuantity = new Map<String, Decimal>();
        String contactId = '';
        String accountId = '';
        String accountName = '';
        String contactAddressId = '';
        String responseId = '';
        String leadId = '';
        String opportunityId = '';
        String sourcePlatform = SSConstants.INTERNAL_PLATFORM_SOURCE;
        DateTime reqStartDate;
        DateTime reqEndDate;
        Map<String, SSCCProductModel> skuToProdModel = new Map<String, SSCCProductModel>();
        List<SSCCProductModel> prodModels = new List<SSCCProductModel>();
        for(EvalReqOffboardedProductModel product: products){
           skus.add(product.productSKU);
           skuOrIdToQuantity.put(product.productSKU, product.quantity);
           SSCCProductModel prodModelLocal = new SSCCProductModel();
            prodModelLocal.tenantId = product.tenantId;
            prodModelLocal.sku = product.productSKU;
            prodModelLocal.productId = product.productId;
            prodModelLocal.quantity = Integer.valueOf(product.quantity);
            prodModelLocal.serialNumber = product.serialNumber;
            prodModelLocal.startDate = product.startDate;
            prodModelLocal.endDate = product.endDate;
           	skuToProdModel.put(product.productSKU, prodModelLocal);
            prodModels.add(prodModelLocal);
            if(String.isBlank(contactId)){
                contactId = product.contactId;
            }
            if(String.isBlank(accountId)){
                accountId = product.accountId;
            }
            if(String.isBlank(accountName)){
                accountName = product.accountName;
            }
            if(String.isBlank(contactAddressId)){
                contactAddressId = product.contactAddressId;
            }
            if(String.isBlank(responseId)){
                responseId = product.responseId;
            }
            if(String.isBlank(leadId)){
                leadId = product.leadId;
            }
            if(String.isBlank(opportunityId)){
                opportunityId = product.opportunityId;
            }
            if(reqStartDate == null || (product.startDate != null && product.startDate < reqStartDate)){
                reqStartDate = product.startDate;
            }
            if(reqEndDate == null || (product.endDate != null && product.endDate > reqEndDate)){
                reqEndDate = product.endDate;
            }
        }
        
        List<Product2> mainProducts = SSProductHelper.getTrialProductsFromSkuPrIdSubs(skus, new Set<String>{});
            
        List<SSCartItemModel> cartItemsLocal = new List<SSCartItemModel>();
            Map<String, Product2> prodIdToProduct = new Map<String, Product2>();
            for(Product2 product: mainProducts){
                prodIdToProduct.put(product.Id, product);
                SSCartItemModel cartItem = new SSCartItemModel();
                cartItem.productSku = product.Eval_Product_Code__c;
                if(skuOrIdToQuantity.containsKey(product.Eval_Product_Code__c)){
                    cartItem.quantity = skuOrIdToQuantity.get(product.Eval_Product_Code__c);
                }else if(skuOrIdToQuantity.containsKey(product.Id)){
                    cartItem.quantity = skuOrIdToQuantity.get(product.Id);
                }else{
                    cartItem.quantity = 1;
                }
                cartItem.productType = product.Product_Type2__c;
                cartItem.isTrial = true;
                cartItemsLocal.add(cartItem);  
                System.debug('SSTrialSubscriptionService: createCart: cartItem ' + cartItem);
            }
            if(reqStartDate == null){
                reqStartDate = DateTime.now();
            }
            //Eval Request Creation
            SSAccountModel accountModel = new SSAccountModel();
            accountModel.accountId = accountId;
            accountModel.accountName = accountName;
            
            SSAddressModel addressModel = new SSAddressModel();
            if(String.isNotBlank(contactAddressId)){
               List<ccrz__E_ContactAddr__c> contactAddr = [Select Id, ccrz__AddressFirstline__c, ccrz__City__c, ccrz__State__c, ccrz__Country__c, ccrz__PostalCode__c
                                                         FROM ccrz__E_ContactAddr__c WHERE Id =: contactAddressId];  
                if(contactAddr.size() > 0){
                    addressModel.addressId = contactAddr.get(0).Id;
                    addressModel.city = contactAddr.get(0).ccrz__City__c;
                    addressModel.streetAddress = contactAddr.get(0).ccrz__AddressFirstline__c;
                    addressModel.stateProvince = contactAddr.get(0).ccrz__State__c;
                    addressModel.country = contactAddr.get(0).ccrz__Country__c;
                    addressModel.postalCode = contactAddr.get(0).ccrz__PostalCode__c;
                }
            }
            accountModel.address = addressModel;
            
            Contact requestContact = null;
            if(String.isNotBlank(contactId)){
                SSContactModel contactModel = new SSContactModel();
                contactModel.contactId = contactId;
                requestContact = SSCCObjectsHelper.getContactIdCreateIfNeeded(contactModel, null);
            }
            
            Eval_Request__c evalReq = SSTrialSubscriptionService.createEvalRequestForTrialSubs(accountModel, requestContact, responseId, leadId, reqStartDate, reqEndDate);
            String entitlementGroupId = SSGuidUtils.getGUID();
            Double versionNumber = 1.0;
            
            Set<String> entIds = SSTrialSubscriptionService.createEntitlementsForCCSubs(entitlementGroupId, versionNumber, 
                                                                                        prodModels, prodIdToProduct, evalReq, sourcePlatform,
                                                                           accountId, null, '', '', '', '', '');
            
             String dbQuery = PRVEntitlementHelper.getEntSearchQueryForEntitlementIds(entIds);
             List<Entitlement> entitlementList = Database.query(dbQuery);
            
            //Updating Response, Opportunity and Lead
            for(Entitlement ent: entitlementList){
                ent.Opportunity__c = opportunityId;
                ent.Lead__c = leadId;
            }
            evalReq.Opportunity__c = opportunityId;
            evalReq.Lead__c = leadId;
            update entitlementList;
            update evalReq;
            
            for(Entitlement ent: entitlementList){
                EvalReqOffboardedTrialSubsModel modelLocal = new EvalReqOffboardedTrialSubsModel();
                modelLocal.sku = ent.Product__r.StockKeepingUnit;
                modelLocal.subscriptionName = ent.CC_Subscription__r.Name;
                modelLocal.subscriptionId = ent.CC_Subscription__c;
                modelLocal.subscriptionUrl = SSUtil.getSObjectUrl(ent.CC_Subscription__c);
                modelLocal.entitlementName = ent.Name;
                modelLocal.entitlementId = ent.Id;
                modelLocal.entitlementUrl = SSUtil.getSObjectUrl(ent.Id);
                modelLocal.evalRequestName = ent.Eval_Request__r.Name;
                modelLocal.evalRequestId = ent.Eval_Request__c;
                modelLocal.evalRequestUrl = SSUtil.getSObjectUrl(ent.Eval_Request__c);
                responseData.add(modelLocal);
            }
        return responseData;
    }
    
    global static Map<String, SSBaseModel> checkIfEvalExtensionAllowed(List<String> evalRequestIds){
        Map<String, SSBaseModel> response = new Map<String, SSBaseModel>();
        Integer maxNumOfExtensions = -1;
        Map<String, Decimal> evalReqToMaxCount = new Map<String, Decimal>();
        List<Eval_Product__c> evalProds = [SELECT Id, Eval_Request__c , Product__c FROM Eval_Product__c 
                                           WHERE Eval_Request__c IN : evalRequestIds];
        Map<String, Product2> idToProd = new Map<String, Product2>();
        Set<String> prodIds = new Set<String>();
        for(Eval_Product__c prod: evalProds){
            prodIds.add(prod.Product__c);
        }
        List<Product2> mainProds = [SELECT Id, Max_Eval_Extension_Count__c FROM Product2 WHERE Id IN :prodIds];
        for(Product2 prod: mainProds){
            idToProd.put(prod.Id, prod);
        }
        for(Eval_Product__c evalProd: evalProds){
            if(!evalReqToMaxCount.containsKey(evalProd.Eval_Request__c)){
                evalReqToMaxCount.put(evalProd.Eval_Request__c, Decimal.valueOf(maxNumOfExtensions));
            }
            if(idToProd.containsKey(evalProd.Product__c) && idToProd.get(evalProd.Product__c).Max_Eval_Extension_Count__c != null &&
               evalReqToMaxCount.get(evalProd.Eval_Request__c) < idToProd.get(evalProd.Product__c).Max_Eval_Extension_Count__c){
                   evalReqToMaxCount.put(evalProd.Eval_Request__c, idToProd.get(evalProd.Product__c).Max_Eval_Extension_Count__c);
               }
        }
        List<Eval_Request__c> evalRequests = [SELECT Id,Approved_Extensions__c FROM Eval_Request__c 
                                              WHERE Id IN : evalRequestIds];
        for(Eval_Request__c evalReq: evalRequests){
            SSBaseModel respLocal = new SSBaseModel();
            respLocal.status = true;
            Decimal localMaxNumOfExtensions = evalReqToMaxCount.get(evalReq.Id);
            if(localMaxNumOfExtensions != null && localMaxNumOfExtensions > 0 && 
               evalReq.Approved_Extensions__c >= localMaxNumOfExtensions){
                   respLocal.status = false;
                   respLocal.message = 'Maximum of '+localMaxNumOfExtensions+' eval extensions reached.';
               }
            response.put(evalReq.Id, respLocal);
        }
        
        return response;
    }
    
    global static String checkIfEvalTermValid(Map<String, Integer> finalSourceProductIdToEvalTerms, 
                                              Map<String, String> finalSourceProductIdToEvalSKU, 
                                              String evalReqId){
        String response = '';
        Set<String> prodIds = finalSourceProductIdToEvalTerms.keySet();
        if(prodIds.size() > 0){
            List<Product2> products = [SELECT Id, Eval_Max_Duration__c FROM Product2 WHERE Id IN :prodIds];
            Map<String, Integer> prodIdToMaxTerms = new Map<String, Integer>(); 
            for(Product2 prod: products){
                if(prod.Eval_Max_Duration__c != null){
                    prodIdToMaxTerms.put(prod.Id, Integer.valueOf(prod.Eval_Max_Duration__c));
                }
            }
            
            Map<String, Integer> prodIdToExistingTerm = new Map<String, Integer>();    
            if(String.isNotBlank(evalReqId)){
                List<Eval_Serial_Number__c> evalSerNums = [SELECT Id, Eval_Product__r.Product__c, License_Activated_Date__c, License_Expiry_Date__c 
                                                           FROM Eval_Serial_Number__c WHERE Eval_Request__c = :evalReqId];     
                for(Eval_Serial_Number__c serNum: evalSerNums){
                    if(serNum.License_Activated_Date__c != null && 
                      serNum.License_Expiry_Date__c != null){
                        prodIdToExistingTerm.put(serNum.Eval_Product__r.Product__c, 
                                                 Math.abs(serNum.License_Expiry_Date__c.daysBetween(serNum.License_Activated_Date__c)));
                    }
                }
            }

            for(String key: finalSourceProductIdToEvalTerms.keySet()){
                if(prodIdToMaxTerms.containsKey(key)){
                    Integer currTerm = prodIdToExistingTerm.containsKey(key) ? prodIdToExistingTerm.get(key) : 0;
                    currTerm += finalSourceProductIdToEvalTerms.get(key);
                    if(currTerm > prodIdToMaxTerms.get(key)){
                        response = finalSourceProductIdToEvalSKU.get(key)+' exceeds max allowed term of '+prodIdToMaxTerms.get(key)+' days.';
                        break;
                    }
                }
            }
            
        }
        return response;
    }
    
    global static String checkIfEvalQuantityValid(Map<String, Integer> finalSourceProductIdToEvalQuantity, 
                                              Map<String, String> finalSourceProductIdToEvalSKU, 
                                              String evalReqId){
        String response = '';
        Set<String> prodIds = finalSourceProductIdToEvalQuantity.keySet();
        if(prodIds.size() > 0){
            List<Product2> products = [SELECT Id, Eval_Max_Quantity__c FROM Product2 WHERE Id IN :prodIds];
            Map<String, Integer> prodIdToMaxQuantity = new Map<String, Integer>(); 
            for(Product2 prod: products){
                if(prod.Eval_Max_Quantity__c != null){
                    prodIdToMaxQuantity.put(prod.Id, Integer.valueOf(prod.Eval_Max_Quantity__c));
                }
            }
            
            Map<String, Integer> prodIdToExistingQuantity = new Map<String, Integer>();  
            if(String.isNotBlank(evalReqId)){
                List<Eval_Serial_Number__c> evalSerNums = [SELECT Id, Eval_Product__r.Product__c, License_Activated_Date__c, License_Expiry_Date__c 
                                                       FROM Eval_Serial_Number__c WHERE Eval_Request__c = :evalReqId];       
                for(Eval_Serial_Number__c serNum: evalSerNums){
                    if(serNum.License_Activated_Date__c != null && 
                      serNum.License_Expiry_Date__c != null){
                        prodIdToExistingQuantity.put(serNum.Eval_Product__r.Product__c, 
                                                 Math.abs(serNum.License_Expiry_Date__c.daysBetween(serNum.License_Activated_Date__c)));
                    }
                }
            }

            for(String key: finalSourceProductIdToEvalQuantity.keySet()){
                if(prodIdToMaxQuantity.containsKey(key)){
                    Integer currQuantity = prodIdToExistingQuantity.containsKey(key) ? prodIdToExistingQuantity.get(key) : 0;
                    currQuantity += finalSourceProductIdToEvalQuantity.get(key);
                    system.debug('currQuantity'+currQuantity+'--'+prodIdToMaxQuantity.get(key));
                    if(currQuantity > prodIdToMaxQuantity.get(key)){
                        response = finalSourceProductIdToEvalSKU.get(key)+' exceeds max allowed quantity of '+prodIdToMaxQuantity.get(key)+' .';
                        break;
                    }
                }
            }
            
        }
        return response;
    }
}