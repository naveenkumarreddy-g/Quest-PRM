global class SSRenewAPIHelper {
    
    global static void renewContract(SSRenewAPIModels.RequestModel request){
        SSRenewAPIModels.ResponseModel response = new SSRenewAPIModels.ResponseModel();
		try{
            String quoteId = '';
            SBContractRenewService renewer = new SBContractRenewService();
            SBContractRenewService.RenewalContext renewalContext = new SBContractRenewService.RenewalContext();
            renewalContext.renewedContracts = [SELECT Id FROM Contract WHERE Id =:request.contractId];
            String renewalContextJson = JSON.serialize(renewalContext);
            System.debug('SSRenewAPIHelper:renewContract' + renewalContextJson);
            if(!test.isRunningTest())
            {
            QuoteModel[] quote = renewer.createRenewQuote(null,renewalContextJson);
            for(QuoteModel qt: quote){
                quoteId = qt.record.Id;
            }
            System.debug('SSRenewAPIHelper:renewContract:quote: ' + quote); 
            System.debug('SSRenewAPIHelper:renewContract:quote: ' + quoteId);
            }
            if(test.isRunningTest())
            {
                SBQQ__Quote__c renewQuote = [SELECT Id FROM SBQQ__Quote__c Limit 1];
                quoteId = renewQuote.id;
            }
            SBQQ__Quote__c renewQuote = [SELECT Id, CC_Cart__c, SS_API_Activity_Id__c,
                                         SS_Place_Order_Process_Builder_Time__c 
                                         FROM SBQQ__Quote__c WHERE Id =: quoteId LIMIT 1];
            
            response.quoteId = quoteId;
            response.quote = SSUtil.getSObjectUrl(quoteId);
            
            SSAPIActivityHelper.jobUpdateHttpRequest(SSAPIActivityHelper.getObjectIdUpdateJson(request.apiActivityId, SSAPIActivityHelper.RENEW_QUOTE_ID, quoteId));
            
            Contract originalContract = [SELECT Id, SBQQ__Quote__c, SBQQ__Quote__r.CC_Cart__c, 
                                         SBQQ__Quote__r.CC_Cart__r.ccrz__Storefront__c, SBQQ__Quote__r.CC_Cart__r.ccrz__BillTo__c,
                                         SBQQ__Quote__r.CC_Cart__r.ccrz__ShipTo__c, SBQQ__Quote__r.CC_Cart__r.ccrz__Contact__c,
                                         SBQQ__Quote__r.CC_Cart__r.ccrz__Account__c, SBQQ__Quote__r.CC_Cart__r.ccrz__Account__r.Name,
                                         SBQQ__Quote__r.SBQQ__Account__c, SBQQ__Quote__r.SBQQ__Account__r.Name,
                                         SBQQ__Quote__r.CurrencyIsoCode, SBQQ__Quote__r.Bill_To_Contact__c   
                                         FROM Contract WHERE Id =: request.contractId LIMIT 1];
            
            List<SBQQ__QuoteLine__c> renewedQuoteLines = [SELECT Id, SBQQ__Quantity__c , SBQQ__Product__r.StockKeepingUnit, SBQQ__Product__r.ProductCode,
                                            SBQQ__ProductOption__r.SBQQ__ConfiguredSKU__r.StockKeepingUnit, SBQQ__ProductOption__c,
                                            SBQQ__ProductOption__r.SBQQ__ConfiguredSKU__r.ProductCode, SBQQ__NetPrice__c, SBQQ__Quote__c,
                                            SBQQ__ProductOption__r.SBQQ__ConfiguredSKU__c, SBQQ__EffectiveStartDate__c, SBQQ__EffectiveEndDate__c  
                                            FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c  =: renewQuote.Id];
            List<SSCartItemModel> finalCartItems = new List<SSCartItemModel>();
            for(SBQQ__QuoteLine__c quoteLine: renewedQuoteLines){
                SSCartItemModel cartItem = new SSCartItemModel();
                cartItem.productSku = quoteLine.SBQQ__Product__r.ProductCode;
                if(String.isBlank(cartItem.productSku)){
                    cartItem.productSku = quoteLine.SBQQ__Product__r.StockKeepingUnit;
                }
                cartItem.quantity = quoteLine.SBQQ__Quantity__c;
                if(String.isNotBlank(quoteLine.SBQQ__ProductOption__c)){
                    cartItem.parentSKU = quoteLine.SBQQ__ProductOption__r.SBQQ__ConfiguredSKU__r.ProductCode;
                    if(String.isBlank(cartItem.parentSKU)){
                        cartItem.parentSKU = quoteLine.SBQQ__ProductOption__r.SBQQ__ConfiguredSKU__r.StockKeepingUnit;
                    }
                    cartItem.parentSourceProductId = quoteLine.SBQQ__ProductOption__r.SBQQ__ConfiguredSKU__c;
                }
                cartItem.isTrial = false;
                cartItem.startDate = quoteLine.SBQQ__EffectiveStartDate__c;
                cartItem.endDate = quoteLine.SBQQ__EffectiveEndDate__c;
                finalCartItems.add(cartItem);
            }
            String storefront = SSCartConstants.CART_DEFAULT_STOREFRONT;
            if(String.isNotBlank(originalContract.SBQQ__Quote__r.CC_Cart__r.ccrz__Storefront__c)){
                storeFront = originalContract.SBQQ__Quote__r.CC_Cart__r.ccrz__Storefront__c;
            }
            String userLocale = SSCartConstants.CART_DEFAULT_LOCALE;
            String userCurrency = originalContract.SBQQ__Quote__r.CurrencyIsoCode;
            String contactAddressId = originalContract.SBQQ__Quote__r.CC_Cart__r.ccrz__BillTo__c;
            String contactId = originalContract.SBQQ__Quote__r.Bill_To_Contact__c;
            if(String.isBlank(contactId)){
                contactId = originalContract.SBQQ__Quote__r.CC_Cart__r.ccrz__Contact__c;
            }
            String accountId = originalContract.SBQQ__Quote__r.SBQQ__Account__c;
            if(String.isBlank(accountId)){
                accountId = originalContract.SBQQ__Quote__r.CC_Cart__r.ccrz__Account__c;
            }
            String accountName = originalContract.SBQQ__Quote__r.SBQQ__Account__r.Name;
            if(String.isBlank(accountName)){
                accountName = originalContract.SBQQ__Quote__r.CC_Cart__r.ccrz__Account__r.Name;
            }
            String cartName = 'SS Renew Cart - ' + System.now();
            SSCartModel cartModel = SSCartService.addProducts(storefront, userLocale,userCurrency, cartName,
                                                          finalCartItems, contactAddressId,
                                                          contactId,
                                                          'SS API',
                                                          accountName,
                                                          accountId);
            ccrz__E_Cart__c cart = SSCartHelper.getCartByEncryptedId(cartModel.encryptedCartId);
            cart.SS_Cart_Type__c = SSConstants.CART_TYPE_RENEW;
            cart.X_Ref_Id__c = request.xRefId;
            update cart;
            
            SSAPIActivityHelper.jobUpdateHttpRequest(SSAPIActivityHelper.getObjectIdUpdateJson(request.apiActivityId, SSAPIActivityHelper.CART_ID, cart.Id));
            
            response.cart = new SSCartModel(cart);
            
            List<ccrz__E_CartItem__c> cartItemsFinal = SSCartHelper.getCartItemsByEncryptedCartId(cartModel.encryptedCartId);
            
            Map<String, SSCartItemModel> skuToSSCartItemModel = new Map<String, SSCartItemModel>();
            for(SSCartItemModel cartItemModel: finalCartItems){
                skuToSSCartItemModel.put(cartItemModel.productSku, cartItemModel);
            }
            
            for(ccrz__E_CartItem__c cartItem: cartItemsFinal){
                SSCartItemModel cartItemModel = skuToSSCartItemModel.get(cartItem.ccrz__Product__r.ccrz__SKU__c);
                System.debug('CartItemModel: '+JSON.serialize(cartItemModel, true));
                System.debug('CartItem: Parent: '+cartItem.ccrz__ParentCartItem__c);
                if(cartItemModel != null){
                    if(cartItemModel.startDate != null){
                        cartItem.Start_Date__c = cartItemModel.startDate;
                    }else{
                        cartItem.Start_Date__c = Date.today();
                    }
                    if(cartItemModel.endDate != null){
                        cartItem.End_Date__c = cartItemModel.endDate;
                    }else{
                        cartItem.End_Date__c = (cartItem.Start_Date__c).addMonths(12);
                    }
                    if(String.isNotBlank(cartItemModel.parentSKU)){
                        cartItem.Parent_SKU__c = cartItemModel.parentSKU;
                    }
                    if(String.isNotBlank(cartItemModel.rootSKU)){
                        cartItem.Root_SKU__c = cartItemModel.rootSKU;
                    }
                }
            }
            update cartItemsFinal;
            
            for(ccrz__E_CartItem__c cartItem: cartItemsFinal){
                response.cart.addCartItem(cartItem);
            }
            
            String orderId = SSCartManager.createCCOrder(cart.ccrz__EncryptedId__c, userLocale, request.xRefId);
            
            
            response.ccOrderId = orderId;
            response.ccOrder = SSUtil.getSObjectUrl(orderId);
            
            SSAPIActivityHelper.jobUpdateHttpRequest(SSAPIActivityHelper.getObjectIdUpdateJson(request.apiActivityId, SSAPIActivityHelper.CC_ORDER_ID, orderId));
            
            renewQuote.CC_Cart__c = cart.Id;
            renewQuote.X_Ref_Id__c = request.xRefId;
            renewQuote.SS_API_Activity_Id__c = request.apiActivityId;
            renewQuote.SS_Place_Order_Process_Builder_Time__c = (DateTime.now()).addHours(-1).addMinutes(1);
            
            update renewQuote;
            SS_API_Activity__c activity = [SELECT Id, Activity_Id__c , Job_Type__c, Request_Payload__c, Request_URL__c, Error_Message__c, 
                         Error_Stack_Trace__c, Response_Object_Ids__c, Response_Payload__c, Name, Status__c, X_Ref_Id__c 
                         FROM SS_API_Activity__c WHERE Activity_Id__c =: request.apiActivityId LIMIT 1];
            SSAPIActivityHelper.updateSSJobWithNewObjectId(activity, SSAPIActivityHelper.CART_ID, cart.Id);
            SSAPIActivityHelper.updateSSJobWithNewObjectId(activity, SSAPIActivityHelper.CC_ORDER_ID, orderId);
            SSAPIActivityHelper.updateSSJobWithOrderProcessAndPayload(activity, JSON.serialize(response, true));
        }catch(Exception e){
            System.debug('SSRenewAPI: renewError: '+e.getMessage());
            System.debug('SSRenewAPI: renewError: '+e.getStackTraceString());
            SSAPIActivityHelper.jobUpdateHttpRequest(SSAPIActivityHelper.getErrorUpdateJson(request.apiActivityId, e.getMessage(), e.getStackTraceString()));
        }
    }

}