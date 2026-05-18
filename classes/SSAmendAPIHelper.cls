global class SSAmendAPIHelper {
    
    global static void proceedWithAmend(SSAmendAPIModels.RequestModel request){
        SSAmendAPIModels.ResponseModel response = new SSAmendAPIModels.ResponseModel();
        response.xRefId = request.xRefId;
        try{
           Map<String, SSCCProductModel> skuOrIdToCCProdModel = new Map<String, SSCCProductModel>();
            Set<String> productSKUs = new Set<String>();
            Set<String> productIds = new Set<String>();
            List<SSCCProductModel> ssCCproductModels = new List<SSCCProductModel>();
            
            //Querying for CC Products using SKUs and Product Ids from request payload
            if(request.add != null){
                ssCCproductModels = SSCartHelper.getAllCartItemsFromRequest(request.add, ssCCproductModels, null, null);
            }
            for(SSCCProductModel prodModel: ssCCproductModels){
                productSKUs.add(prodModel.sku);
            }
            System.debug('productSKUs: '+productSKUs);
            
            List<ccrz__E_Product__c> ccProducts = SSCartHelper.getCCProductsFromSkuPrIdSubs(productSKUs, productIds);
            if(ccProducts == null || ccProducts.size() == 0){
                SSAPIActivityHelper.jobUpdateHttpRequest(SSAPIActivityHelper.getErrorUpdateJson(request.apiActivityId, 'No Products found for the given SKUs', ''));
            }else{
                Set<String> subIds = new Set<String>(); 
                Set<String> assetIds = new Set<String>(); 
                for(SSCCProductModel prodModel: ssCCproductModels){
                    if(String.isNotBlank(prodModel.amendedAssetId)){
                        assetIds.add(prodModel.amendedAssetId);
                    }
                    if(String.isNotBlank(prodModel.amendedSubscriptionId)){
                        subIds.add(prodModel.amendedSubscriptionId);
                    }
                }
                String userLocale = SSCartConstants.CART_DEFAULT_LOCALE;
                if(!String.isBlank(request.userLocale)){
                    userLocale = request.userLocale;
                }
                // Get all assets and subscriptions to get the cartIds
                List<Asset> assets = [SELECT Id, SBQQ__QuoteLine__r.SBQQ__Quote__c, SBQQ__QuoteLine__r.SBQQ__Quote__r.CC_Cart__c  
                                             FROM Asset WHERE Id IN :assetIds];
                List<SBQQ__Subscription__c> subscriptions = [SELECT Id, SBQQ__QuoteLine__r.SBQQ__Quote__c, SBQQ__QuoteLine__r.SBQQ__Quote__r.CC_Cart__c 
                                                             FROM SBQQ__Subscription__c WHERE Id IN :subIds];
                Set<String> cartIds = new Set<String>();
                for(Asset asset : assets){
                    if(String.isNotBlank(asset.SBQQ__QuoteLine__r.SBQQ__Quote__r.CC_Cart__c)){
                        cartIds.add(asset.SBQQ__QuoteLine__r.SBQQ__Quote__r.CC_Cart__c);
                    }
                }
                for(SBQQ__Subscription__c subscription : subscriptions){
                    if(String.isNotBlank(subscription.SBQQ__QuoteLine__r.SBQQ__Quote__r.CC_Cart__c)){
                        cartIds.add(subscription.SBQQ__QuoteLine__r.SBQQ__Quote__r.CC_Cart__c);
                    }
                }
                System.debug('SSAmendAPI: amend: cartIds: '+cartIds);
                // Get all cc subscriptions from the carts
                List<ccrz__E_Subscription__c> ccSubscriptions = [SELECT Id, ccrz__CCOrder__c, ccrz__CCOrder__r.ccrz__OriginatedCart__c, ccrz__CCOrderItem__c, ccrz__Quantity__c,
                                                                 ccrz__CCOrderItem__r.ccrz__Product__r.ccrz__SKU__c, ccrz__CCOrderItem__r.ccrz__Product__r.Source_Product__c,
                                                                 ccrz__InstallmentCountRemaining__c, ccrz__OrderCountRemaining__c, ccrz__InstallmentNextDate__c,
                                                                 ccrz__InstallmentLastDate__c, ccrz__OrderLastDate__c, ccrz__OrderNextDate__c 
                                                                 FROM ccrz__E_Subscription__c WHERE ccrz__CCOrder__r.ccrz__OriginatedCart__c IN :cartIds AND 
                                                                ccrz__CCOrderItem__r.ccrz__Product__r.ccrz__SKU__c IN :productSKUs];
                Map<String, Double> skuToOldQuantity = new Map<String, Double>();
                for(ccrz__E_Subscription__c subscription: ccSubscriptions){
                    skuToOldQuantity.put(subscription.ccrz__CCOrderItem__r.ccrz__Product__r.ccrz__SKU__c, subscription.ccrz__Quantity__c);
                }
                String mainCartid = new List<String> ( cartIds )[0];
                // Get Cart Items of the main Cart Id we are amending
                ccrz__E_Cart__c mainCart =[SELECT Id,ccrz__Account__r.Name,ccrz__Account__r.Id,Opportunity__c, ccrz__Contact__c,ccrz__PaymentMethod__c,
                                                 CurrencyIsoCode, ccrz__CurrencyISOCode__c, ccrz__Storefront__c,
                                                ccrz__BillTo__c, ccrz__ShipTo__c, ccrz__Account__c, 
                                                 (SELECT Id, ccrz__cartItemType__c,ccrz__Quantity__c, ccrz__Price__c,
                                                  ccrz__SubProdTerm__c, ccrz__Product__r.Source_Product__c, CurrencyIsoCode,
                                                  ccrz__Product__r.Source_Product__r.SBQQ__BillingFrequency__c,
                                                  ccrz__Product__r.Source_Product__r.Billing_Frequency__c, 
                                                  Parent_SKU__c,
                                                  ccrz__Product__c, ccrz__Product__r.ccrz__SKU__c,ccrz__SubProdTerm__r.ccrz__InstallmentCount__c, 
                                                  ccrz__Product__r.Source_Product__r.ProductCode, Start_Date__c, End_Date__c 
                                                  FROM ccrz__E_CartItems__r WHERE ccrz__Product__r.ccrz__SKU__c != null)
                                                 FROM  ccrz__E_Cart__c WHERE Id=:mainCartId LIMIT 1];
                
                //Get quote n contract to create Amend Quote From Main Cart
                //Doing this here because of amender API callout complaining about having not saved data
                SBQQ__Quote__c quote = [SELECT Id FROM SBQQ__Quote__c WHERE CC_Cart__c = :mainCart.Id LIMIT 1];
                Contract contract = [SELECT Id FROM Contract WHERE SBQQ__Quote__c = :quote.Id LIMIT 1];
                System.debug('SSAmendAPI: amend: '+contract.Id);
                String amendedQuoteId;
                if(!test.isRunningTest())
                {
                SBQQ__Quote__c amendedQuoteNew = SSQuoteManager.callAmenderAPI(contract.Id);
                 amendedQuoteId = amendedQuoteNew.Id; //SSQuoteManager.amendApiCall(contract.Id, 'amendContract');
                System.debug('SSAmendAPI: amendedQuoteId: '+amendedQuoteId);
                }
               
                if(test.isRunningTest())
                {
                    amendedQuoteId = quote.Id;
                }
                SSAPIActivityHelper.jobUpdateHttpRequest(SSAPIActivityHelper.getInProgressUpdateJson(request.apiActivityId));
                
                SBQQ__Quote__c amendedQuote = [SELECT ID, NAME, SBQQ__Opportunity2__c, SBQQ__SubscriptionTerm__c, SBQQ__PricebookId__c,
                                               SBQQ__Status__c FROM SBQQ__Quote__c WHERE ID =: amendedQuoteId LIMIT 1];
                Opportunity opp = SBOpportunityHelper.createDummyOpportunityWithAccount(mainCart.ccrz__Account__c, mainCart.ccrz__Contact__c);
                
                SSAPIActivityHelper.jobUpdateHttpRequest(SSAPIActivityHelper.getObjectIdUpdateJson(request.apiActivityId, SSAPIActivityHelper.OPPORTUNITY_ID, opp.Id));
                
                String amendmentOptyId = amendedQuote.SBQQ__Opportunity2__c;
                System.debug('SSAmendAPIHelper: callAmenderAPI: amendmentOptyId' + amendmentOptyId);
                amendedQuote.SBQQ__Opportunity2__c = opp.Id;
                //amendedQuote.SBQQ__Status__c = SSConstants.CPQ_QUOTE_APPROVED;
                update amendedQuote;
                // retrieve the amend Opportunity results
                If(String.isNotBlank(amendmentOptyId)){
                    Opportunity amendmentOpty = new Opportunity(Id = amendmentOptyId);
                    if(!test.isRunningTest())
                    {
                        delete amendmentOpty;
                    }
                    
                }
                
                SSAPIActivityHelper.jobUpdateHttpRequest(SSAPIActivityHelper.getObjectIdUpdateJson(request.apiActivityId, SSAPIActivityHelper.AMEND_QUOTE_ID, amendedQuote.Id));
                
                Map<String, String> skuToOrigCartItem = new Map<String, String>();
                for(ccrz__E_CartItem__c cartItem :mainCart.ccrz__E_CartItems__r){
                    skuToOrigCartItem.put(cartItem.ccrz__Product__r.ccrz__SKU__c, cartItem.Id);
                }
                String currencyCode = request.userCurrency;
                if(String.isBlank(currencyCode) && String.isNotBlank(mainCart.ccrz__CurrencyISOCode__c)){
                    currencyCode = mainCart.ccrz__CurrencyISOCode__c;
                }
                if(String.isBlank(currencyCode) && String.isNotBlank(mainCart.CurrencyIsoCode)){
                    currencyCode = mainCart.CurrencyIsoCode;
                }
                String cartName = 'SS Amend Cart - ' + System.now();
                
                List<SSCartItemModel> cartItems = new List<SSCartItemModel>();
                cartItems = SSCartHelper.getAllCartItemModelsFromRequest(request.add, cartItems, null, null, null);
                // Update Quantities of cart items to include old cart items
                for(SSCartItemModel cartItem: cartItems){
                    if(skuToOldQuantity.containsKey(cartItem.productSku)){
                        cartItem.quantity += skuToOldQuantity.get(cartItem.productSku);
                    }
                }
                List<SSCartItemModel> finalCartItems = SSCartHelper.getAllCartItemsFromNestedLists(cartItems, new List<SSCartItemModel>());
                SSCartModel cartModel = SSCartService.addProducts(mainCart.ccrz__Storefront__c , userLocale,currencyCode, cartName,
                                                              finalCartItems, mainCart.ccrz__BillTo__c,
                                                              mainCart.ccrz__Contact__c ,
                                                              'SS API',
                                                              mainCart.ccrz__Account__r.Name,
                                                              mainCart.ccrz__Account__c);
                System.debug('Cart Response '+ json.serialize(cartModel)); 
                System.debug('SSCartAddToService:account'+cartModel.accountId);
                System.debug('SSCartAddToService:contact'+cartModel.contactId);
                System.debug('SSCartAddToService:cartId'+cartModel.encryptedCartId);       
                
                response.message = 'Products added to Cart successfully';
                ccrz__E_Cart__c cart = SSCartHelper.getCartByEncryptedId(cartModel.encryptedCartId);
                
                SSAPIActivityHelper.jobUpdateHttpRequest(SSAPIActivityHelper.getObjectIdUpdateJson(request.apiActivityId, SSAPIActivityHelper.CART_ID, cart.Id));
                
                cart.X_Ref_Id__c = request.xRefId;
                
                cart.Opportunity__c = opp.Id;
                cart.ccrz__ShipTo__c = mainCart.ccrz__ShipTo__c;
                cart.ccrz__BillTo__c = mainCart.ccrz__BillTo__c;
                update cart;
                List<ccrz__E_CartItem__c> cartItemsFinal = SSCartHelper.getCartItemsByEncryptedCartId(cartModel.encryptedCartId);
                
                Map<String, SSCartItemModel> skuToSSCartItemModel = new Map<String, SSCartItemModel>();
                for(SSCartItemModel cartItemModel: finalCartItems){
                    skuToSSCartItemModel.put(cartItemModel.productSku, cartItemModel);
                }
                
                for(ccrz__E_CartItem__c cartItem: cartItemsFinal){
                    SSCartItemModel cartItemModel = skuToSSCartItemModel.get(cartItem.ccrz__Product__r.ccrz__SKU__c);
                    System.debug('CartItemModel: '+JSON.serialize(cartItemModel, true));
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
                        if(cartItemModel.isBundle == true){
                            cartItem.Is_Bundle__c = cartItemModel.isBundle;
                        }
                        if(skuToOrigCartItem.containsKey(cartItem.ccrz__Product__r.ccrz__SKU__c)){
                            cartItem.Original_Cart_Item__c = skuToOrigCartItem.get(cartItem.ccrz__Product__r.ccrz__SKU__c);
                        }
                    }
                }
                // Final update on new cart items with dates n all from request
                if(!test.isRunningTest())
                update cartItemsFinal;
                Boolean priceUpdated = SSCartManager.triggerCartPriceCalculation(cart.ccrz__EncryptedId__c);
                ccrz__E_Cart__c cartResponse = SSCartHelper.getCartByEncryptedId(cart.ccrz__EncryptedId__c);
                response.cart = new SSCartModel(cartResponse);
                List<ccrz__E_CartItem__c> cartItemsResponse = SSCartHelper.getCartItemsByEncryptedCartId(cart.ccrz__EncryptedId__c);
                for(ccrz__E_CartItem__c cartItem: cartItemsResponse){
                    response.cart.addCartItem(cartItem);
                }
                //CPQ:
                //Create temp opp, MktpAmendRenewContractCtrlAE > callAmenderAPI, creates amend quote, set temp opportunity on that quote
                //add All Data as quote lines and return the quote
                SS_API_Activity__c activity = [SELECT Id, Activity_Id__c , Job_Type__c, Request_Payload__c, Request_URL__c, Error_Message__c, 
                         Error_Stack_Trace__c, Response_Object_Ids__c, Response_Payload__c, Name, Status__c, X_Ref_Id__c 
                         FROM SS_API_Activity__c WHERE Activity_Id__c =: request.apiActivityId LIMIT 1];
                SSAPIActivityHelper.updateSSJobWithNewObjectId(activity, SSAPIActivityHelper.OPPORTUNITY_ID, opp.Id);
                SSAPIActivityHelper.updateSSJobWithNewObjectId(activity, SSAPIActivityHelper.AMEND_QUOTE_ID, amendedQuote.Id);
                SSAPIActivityHelper.updateSSJobWithNewObjectId(activity, SSAPIActivityHelper.CART_ID, cart.Id);
                
                SSAmendQuoteLineUpdateAPI.RequestModel quoteLinesUpdateModel = new SSAmendQuoteLineUpdateAPI.RequestModel();
                quoteLinesUpdateModel.cartEncryptedId = cart.ccrz__EncryptedId__c;
                quoteLinesUpdateModel.amendedQuoteId = amendedQuote.Id;
                quoteLinesUpdateModel.currencyCode = currencyCode;
                quoteLinesUpdateModel.response = response;
                quoteLinesUpdateModel.userLocale = userLocale;
                quoteLinesUpdateModel.apiActivityId = request.apiActivityId;
                quoteLinesUpdateModel.cartIds = cartIds;
                quoteLinesUpdateModel.ssCCproductModels = ssCCproductModels;
                SSActivityEventService.createAndPublishEvent(request.apiActivityId, 1, JSON.serialize(quoteLinesUpdateModel));
                //ID jobID = System.enqueueJob(new SSAmendAPIQueue(JSON.serialize(quoteLinesUpdateModel), 'amendQuoteLineUpdate'));
            } 
        }catch(Exception e){
            System.debug('SSAmendAPI: amendError: '+e.getMessage());
            System.debug('SSAmendAPI: amendError: '+e.getStackTraceString());
            SSAPIActivityHelper.jobUpdateHttpRequest(SSAPIActivityHelper.getErrorUpdateJson(request.apiActivityId, e.getMessage(), e.getStackTraceString()));
        }
    }
    
}