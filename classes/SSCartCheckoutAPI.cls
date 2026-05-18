@RestResource(urlMapping='/api/v1/cart/checkout')
global without sharing class SSCartCheckoutAPI {
    @HttpPost
    global static void checkoutCart() {
        RestResponse res = RestContext.response;
        if (res == null)
            res = new RestResponse();
        RestRequest req = RestContext.request;
        
        
        String requestBody = RestContext.request.requestBody.toString();
        System.debug('SSCartAddToService: checkoutCart: RequestBody: '+requestBody);
        SSCartCheckoutAPIModels.RequestModel request = (SSCartCheckoutAPIModels.RequestModel)JSON.deserialize(requestBody, SSCartCheckoutAPIModels.RequestModel.class);
        if(String.isBlank(request.xRefId)){
            request.xRefId = SSGuidUtils.getGUID();
        }
        String xRefId = request.xRefId;
        
        String jumpToCPQ = req.params.get('jumpToCPQ');
        if(String.isNotBlank(jumpToCPQ)){
            SS_API_Activity__c activity = [SELECT Id, Activity_Id__c , Job_Type__c, Request_Payload__c, Request_URL__c, Error_Message__c, 
                                           Error_Stack_Trace__c, Response_Object_Ids__c, Response_Payload__c, Name, Status__c, X_Ref_Id__c 
                                           FROM SS_API_Activity__c WHERE Activity_Id__c =: request.apiActivityId LIMIT 1];
            try{
                SSCartCheckoutAPIModels.ResponseModel response = new SSCartCheckoutAPIModels.ResponseModel();
                String quoteId = SSCartManager.createCPQOrderFromCCOrder(request.cartEncryptedId, request.ccOrderId, request.xRefId);
                SBQQ__Quote__c quote = [SELECT Id, SBQQ__NetAmount__c, 
                                        SS_API_Activity_Id__c, SS_Place_Order_Process_Builder_Time__c,
                                        Eval_Entitlement_Group_Id__c, Eval_Entitlement_Id__c, Eval_Product_Code__c, 
                                        Eval_Serial_Number__c, Eval_Tenant_Group__c, Eval_Tenant_Id__c 
                                        FROM SBQQ__Quote__c WHERE Id =: quoteId LIMIT 1];
                
                if(String.isNotBlank(request.entitlementGroupId)){
                    /*Entitlement entTrial = [SELECT Id, Entitlement_Group_Id__c, Product__c, Product__r.ProductCode,
                                            Serial_Number__c, Tenant_ID__c, Product__r.Tenant_Group__c FROM Entitlement WHERE Entitlement_Group_Id__c =: request.entitlementGroupId
                                            AND Is_Trial__c  = true];*/
                    quote.Eval_Entitlement_Group_Id__c = request.entitlementGroupId;
                    /*quote.Eval_Entitlement_Id__c = entTrial.Id;
                    quote.Eval_Product_Code__c = entTrial.Product__r.ProductCode;
                    quote.Eval_Serial_Number__c = entTrial.Serial_Number__c;
                    quote.Eval_Tenant_Group__c = entTrial.Product__r.Tenant_Group__c;
                    quote.Eval_Tenant_Id__c = entTrial.Tenant_ID__c;*/
                }
                
                //For Process Builder to kick in and place order
                quote.SBQQ__Primary__c = true;
                quote.SS_API_Activity_Id__c = activity.Activity_Id__c;
            	quote.SS_Place_Order_Process_Builder_Time__c = (DateTime.now()).addHours(-1).addMinutes(1);
                update quote;
                if(request.paymentInfo != null && !String.isBlank(request.paymentInfo.ccNumber)) {
                    String ccRequestId = request.paymentInfo.ccRequestId;
                    if(String.isBlank(ccRequestId)){
                        ccRequestId = SSGuidUtils.generateRandomNumber(16);
                    }
                    SSCartManager.savePaymentDetails(request.ccOrderId, request.paymentInfo.ccNumber, 
                                                     request.paymentInfo.paymentMethod, 
                                                     request.paymentInfo.ccExpirationDate, 
                                                     ccRequestId,
                                                     quote.SBQQ__NetAmount__c, 
                                                     request.paymentInfo.ccToken, request.paymentInfo.ccType, 
                                                     request.paymentInfo.ccMerchantReferenceCode, 
                                                     request.paymentInfo.ccRequestId, 
                                                     request.paymentInfo.paymentGatewayName);
                }
                response.status = null;
                response.ccOrderId = request.ccOrderId;
                response.quoteId = quoteId;
                response.ccOrder = SSUtil.getSObjectUrl(request.ccOrderId);
                response.quote = SSUtil.getSObjectUrl(quoteId);
                SSAPIActivityHelper.updateSSJobWithOrderProcessAndPayload(activity, JSON.serialize(response, true));
            }catch(Exception e){
                SSAPIActivityHelper.updateSSJobWithError(activity, e.getMessage(), e.getStackTraceString());
            }
            res.responseBody = Blob.valueOf('{}');
        }else{
            SSAPIActivityModel response = new SSAPIActivityModel();
            //SSCartCheckoutAPIModels.ResponseModel response = new SSCartCheckoutAPIModels.ResponseModel();
            response.status = false;
            response.xRefId = xRefId;
            if(String.isNotBlank(request.cartEncryptedId)){
                /*List<ccrz__E_Cart__c> carts;
                if(request.cartId != null){
                    carts =[SELECT Id, ccrz__BillTo__c, ccrz__ShipTo__c, ccrz__EncryptedId__c, 
                            Opportunity__c, Opportunity__r.CloseDate, ccrz__Account__r.Id,
                            ccrz__Contact__r.FirstName, ccrz__Contact__r.LastName, ccrz__Contact__r.Email,
                            ccrz__Contact__r.Phone, ccrz__Contact__r.MobilePhone, ccrz__Contact__r.ccrz__CompanyName__c,
                            ccrz__BuyerFirstName__c, ccrz__BuyerLastName__c, ccrz__BuyerEmail__c, ccrz__BuyerPhone__c, 
                            ccrz__BuyerMobilePhone__c, ccrz__BuyerCompanyName__c 
                            FROM ccrz__E_Cart__c WHERE Id =: request.cartId];
                }else{
                    carts =[SELECT Id, ccrz__BillTo__c, ccrz__ShipTo__c, ccrz__EncryptedId__c, 
                            Opportunity__c, Opportunity__r.CloseDate, ccrz__Account__r.Id,
                            ccrz__Contact__r.FirstName, ccrz__Contact__r.LastName, ccrz__Contact__r.Email,
                            ccrz__Contact__r.Phone, ccrz__Contact__r.MobilePhone, ccrz__Contact__r.ccrz__CompanyName__c,
                            ccrz__BuyerFirstName__c, ccrz__BuyerLastName__c, ccrz__BuyerEmail__c, ccrz__BuyerPhone__c, 
                            ccrz__BuyerMobilePhone__c, ccrz__BuyerCompanyName__c 
                            FROM ccrz__E_Cart__c WHERE ccrz__EncryptedId__c =: request.cartEncryptedId];
                }
                if(carts != null && carts.size() > 0){
                    ccrz__E_Cart__c cart;
                    for(ccrz__E_Cart__c cartObj: carts){
                        if(cartObj.Id == request.cartId || cartObj.ccrz__EncryptedId__c == request.cartEncryptedId){
                               cart = cartObj;
                           }
                    }
                    if(cart != null){*/
                        //request.cartEncryptedId = cart.ccrz__EncryptedId__c;
                        response.maxProcessingTime = 60000;
                        request.apiActivityId = SSGuidUtils.getGUID();
                        response = new SSAPIActivityModel(
                            request.apiActivityId, SSAPIActivityHelper.JOB_TYPE_CART_CHECKOUT, SSAPIActivityHelper.JOB_STATUS_CREATED, request.xRefId, true
                        );
                        response.maxProcessingTime = 60000;
                        SSAPIActivityHelper.createActivitySync(request.apiActivityId, SSAPIActivityHelper.JOB_TYPE_CART_CHECKOUT, 
                                                               request.xRefId, JSON.serialize(request, true), req.requestURI,
                                                              request.maxRetriesAllowed);
                        //ID jobID = System.enqueueJob(new SSCartCheckoutAPIQueue(request));
                    /*}else{
                        response.status = false;
                        response.message = 'No cart exists with given id';
                    }
                }else{
                    response.status = false;
                    response.message = 'No cart exists with given id';
                }*/
            }else{
                response.status = true;
                response.message = 'Missing cart id';
            }
            if(response.status == false){
                res.statusCode = SSConstants.INTERNAL_SERVER_ERROR;
            }else{
                res.statusCode = SSConstants.ACCEPTED;
            }
        	res.responseBody = Blob.valueOf(JSON.serialize(response, true));
		}
        res.addHeader('Content-Type', 'application/json');
    }
    
    global static SSCartCheckoutAPIModels.ResponseModel continueWithCheckout(SSCartCheckoutAPIModels.RequestModel request){
        SSCartCheckoutAPIModels.ResponseModel response = new SSCartCheckoutAPIModels.ResponseModel();
        try{
            //SSAPIActivityHelper.jobUpdateHttpRequest(SSAPIActivityHelper.getInProgressUpdateJson(request.apiActivityId));
            String xRefId = request.xRefId;
            response.xRefId = xRefId;
            ccrz__E_Cart__c cart = [SELECT Id, ccrz__BillTo__c, ccrz__ShipTo__c, ccrz__EncryptedId__c, 
                            Opportunity__c, Opportunity__r.CloseDate, ccrz__Account__r.Id,
                            ccrz__Contact__r.FirstName, ccrz__Contact__r.LastName, ccrz__Contact__r.Email, ccrz__Contact__c ,
                            ccrz__Contact__r.Phone, ccrz__Contact__r.MobilePhone, ccrz__Contact__r.ccrz__CompanyName__c,
                            ccrz__BuyerFirstName__c, ccrz__BuyerLastName__c, ccrz__BuyerEmail__c, ccrz__BuyerPhone__c, 
                            ccrz__BuyerMobilePhone__c, ccrz__BuyerCompanyName__c 
                            FROM ccrz__E_Cart__c WHERE ccrz__EncryptedId__c =: request.cartEncryptedId LIMIT 1];
            String cartLocale = request.userLocale;
            if(cartLocale == null){
                cartLocale = SSCartConstants.CART_DEFAULT_LOCALE;
            }
            Opportunity mainOpp;
            Set<String> productIds = new Set<String>();
            System.debug('Entitlement Group Id: '+request.entitlementGroupId);
            if(String.isNotBlank(request.entitlementGroupId)){
                List<ccrz__E_CartItem__c> cartItms = SSCartHelper.getCartItemsByEncryptedCartId(request.cartEncryptedId);
                for(ccrz__E_CartItem__c ci: cartItms){
                    if(String.isNotBlank(ci.ccrz__Product__r.Source_Product__c)){
                        productIds.add(ci.ccrz__Product__r.Source_Product__c);
                    }
                }
            	System.debug('Entitlement Group Id: productIds: '+productIds);
                List<Entitlement> trialEnts = [SELECT Id, Opportunity__c, Product__c, EndDate  FROM Entitlement WHERE 
                                               Product__c IN :productIds AND Is_Trial__c = true AND Opportunity__c != null AND 
                                               Entitlement_Group_Id__c =: request.entitlementGroupId];
                Map<String, Date> productToTrialEndDate = new Map<String, Date>();
                System.debug('Entitlement Group Id: trialEnts: '+trialEnts);
                if(trialEnts.size() > 0){
                    for(Entitlement ent: trialEnts){
                        productToTrialEndDate.put(ent.Product__c, ent.EndDate);
                        request.trialEntitlementId = ent.Id;
                        if(String.isNotBlank(ent.Opportunity__c) && mainOpp == null){
                            mainOpp = [SELECT Id, CloseDate, AccountId, Ship_To_Location__c, Bill_To_Location__c FROM Opportunity WHERE Id =: ent.Opportunity__c];
                        }
                    }
                }
                /*System.debug('Entitlement Group Id: productTo, TrialEndDate: '+productToTrialEndDate);
                for(ccrz__E_CartItem__c ci: cartItms){
                    if(String.isNotBlank(ci.ccrz__Product__r.Source_Product__c) &&
                      productToTrialEndDate.containsKey(ci.ccrz__Product__r.Source_Product__c)){
                        Date trialEndDate = productToTrialEndDate.get(ci.ccrz__Product__r.Source_Product__c);
                		System.debug('Entitlement Group Id: Product Code: '+ci.ccrz__Product__r.Source_Product__c);
                		System.debug('Entitlement Group Id: trialEndDate: '+trialEndDate);
                        if(ci.Start_Date__c < trialEndDate){
                            Integer diffInDays = ci.Start_Date__c.daysBetween(trialEndDate.addDays(1));
                			System.debug('Entitlement Group Id: diffInDays: '+diffInDays);
                			System.debug('Entitlement Group Id: startDate: '+ci.Start_Date__c);
                			System.debug('Entitlement Group Id: endDate: '+ci.End_Date__c);
                            ci.Start_Date__c = trialEndDate.addDays(1);
                            ci.End_Date__c = ci.End_Date__c.addDays(diffInDays);
                			System.debug('Entitlement Group Id: new startDate: '+ci.Start_Date__c);
                			System.debug('Entitlement Group Id: new endDate: '+ci.End_Date__c);
                        }
                    }
                }
                update cartItms;*/
            }
            if(mainOpp == null){
                if(cart.Opportunity__c == null){
                    Opportunity opp = SBOpportunityHelper.createDummyOpportunityWithAccount(cart.ccrz__Account__r.Id, cart.ccrz__Contact__c);
                    cart.Opportunity__c = opp.Id;
                    mainOpp = opp;
                    update cart;
                    
                    SSAPIActivityHelper.jobUpdateHttpRequest(SSAPIActivityHelper.getObjectIdUpdateJson(request.apiActivityId, SSAPIActivityHelper.OPPORTUNITY_ID, opp.Id));
                    
                }else{
                    Opportunity opp = [SELECT Id, CloseDate, AccountId, Ship_To_Location__c, Bill_To_Location__c FROM Opportunity WHERE Id =: cart.Opportunity__c LIMIT 1];
                    if(System.today() < cart.Opportunity__r.CloseDate){
                        opp.CloseDate = System.today();
                        update opp;
                    }
                    mainOpp = opp;
                }
            }else if(cart.Opportunity__c == null){
                cart.Opportunity__c = mainOpp.Id;
                update cart;
            }
            updateOpportunityWithAddresses(request.shipTo, request.billTo, mainOpp);
            updateCartWithAddresses(request.shipTo, request.billTo, cart, mainOpp);
            String orderId = SSCartManager.createCCOrder(cart.ccrz__EncryptedId__c, cartLocale, xRefId);
            
            SSAPIActivityHelper.jobUpdateHttpRequest(SSAPIActivityHelper.getObjectIdUpdateJson(request.apiActivityId, SSAPIActivityHelper.CC_ORDER_ID, orderId));
            request.ccOrderId = orderId;
            SSUtil.makeFutureHttpRequest(JSON.serialize(request), 'POST', 'cart/checkout?jumpToCPQ=true');
        }catch(Exception e){
            response.status = false;
            response.message = e.getMessage();
            SSAPIActivityHelper.jobUpdateHttpRequest(SSAPIActivityHelper.getErrorUpdateJson(request.apiActivityId, e.getMessage(), e.getStackTraceString()));
        }
        return response;
    }
    
    global static void updateOpportunityWithAddresses(SSAddressModel shipTo, SSAddressModel billTo, Opportunity opp){
        LocationHelper.locationTriggerFlag = true;
        String shipToId = '';
        if(shipTo != null){
            shipToId = SSCCObjectsHelper.getOrCreateLocationFromAddress(shipTo, opp.AccountId, 'Shipping');
        }
        String billToId = '';
        if(billTo != null){
            billToId = SSCCObjectsHelper.getOrCreateLocationFromAddress(billTo, opp.AccountId, 'Billing');
        }
        Boolean shouldUpdate = false;
        if(String.isNotBlank(shipToId)){
            opp.Ship_To_Location__c = shipToId;
            shouldUpdate = true;
        }
        if(String.isNotBlank(billToId)){
            opp.Bill_To_Location__c = billToId;
            shouldUpdate = true;
        }
        LocationHelper.locationTriggerFlag = false;
        if(shouldUpdate){
            update opp;
        }
    }
    
    global static void updateCartWithAddresses(SSAddressModel shipTo, SSAddressModel billTo, ccrz__E_Cart__c cart, Opportunity opp){
        String shipToContactAddr = '';
        if(shipTo != null){
            shipToContactAddr = SSCCObjectsHelper.getOrCreateCCRZContactAddrFromAddress(shipTo);
        }
        String billToContactAddr = '';
        if(billTo != null){
            billToContactAddr = SSCCObjectsHelper.getOrCreateCCRZContactAddrFromAddress(billTo);
        }
        Boolean shouldUpdateCartAddress = false;
        if(String.isNotBlank(shipToContactAddr)){
            cart.ccrz__ShipTo__c = shipToContactAddr;
            shouldUpdateCartAddress = true;
        }
        if(String.isNotBlank(billToContactAddr)){
            cart.ccrz__BillTo__c = billToContactAddr;
            shouldUpdateCartAddress = true;
        }
        system.debug('cart.ccrz__ShipTo__c'+cart.ccrz__ShipTo__c);
        if(String.isBlank(cart.ccrz__ShipTo__c)){
            String locationId = opp.Ship_To_Location__c;
            List<Location__c> locations = [SELECT Id, Street__c, City__c, State__c, Country__r.Name, Zip_Postal_Code__c FROM Location__c WHERE Id =: locationId];
            if(locations.size() > 0){
                Location__c location = locations.get(0);
                ccrz__E_ContactAddr__c contactAddress = new ccrz__E_ContactAddr__c(
                    ccrz__AddressFirstline__c = location.Street__c,
                    ccrz__City__c = location.City__c,
                    ccrz__State__c = location.State__c,
                    ccrz__Country__c = location.Country__r.Name,
                    ccrz__PostalCode__c = location.Zip_Postal_Code__c
                );
                insert contactAddress;
                cart.ccrz__ShipTo__c = contactAddress.Id;
            }
        }
         system.debug('cart.ccrz__ShipTo__c'+cart.ccrz__BillTo__c);
        if(String.isBlank(cart.ccrz__BillTo__c)){
            String locationId = opp.Bill_To_Location__c;
            List<Location__c> locations = [SELECT Id, Street__c, City__c, State__c, Country__r.Name, Zip_Postal_Code__c FROM Location__c WHERE Id =: locationId];
            if(locations.size() > 0){
                Location__c location = locations.get(0);
                ccrz__E_ContactAddr__c contactAddress = new ccrz__E_ContactAddr__c(
                    ccrz__AddressFirstline__c = location.Street__c,
                    ccrz__City__c = location.City__c,
                    ccrz__State__c = location.State__c,
                    ccrz__Country__c = location.Country__r.Name,
                    ccrz__PostalCode__c = location.Zip_Postal_Code__c
                );
                insert contactAddress;
                cart.ccrz__BillTo__c = contactAddress.Id;
            }
        }
        cart.ccrz__BuyerFirstName__c = cart.ccrz__Contact__r.FirstName;
        cart.ccrz__BuyerLastName__c = cart.ccrz__Contact__r.LastName;
        cart.ccrz__BuyerEmail__c = cart.ccrz__Contact__r.Email;
        cart.ccrz__BuyerPhone__c = cart.ccrz__Contact__r.Phone;
        cart.ccrz__BuyerMobilePhone__c = cart.ccrz__Contact__r.MobilePhone;
        cart.ccrz__BuyerCompanyName__c = cart.ccrz__Contact__r.ccrz__CompanyName__c;
        if(shouldUpdateCartAddress){
            update cart;
        }
    }
}