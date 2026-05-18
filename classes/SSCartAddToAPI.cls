@RestResource(urlMapping='/api/v1/cart/add')
global without sharing class SSCartAddToAPI {
	@HttpPost
    global static void addToCart() {
        RestResponse res = RestContext.response;
        if (res == null)
            res = new RestResponse();
        RestRequest req = RestContext.request;
        
        SSCartAddToServiceModels.ResponseModel response = new SSCartAddToServiceModels.ResponseModel();
		response.errors = new List<SSErrorModel>();
        
        String requestBody = RestContext.request.requestBody.toString();
        System.debug('SSCartAddToService: addToCart: RequestBody: '+requestBody);
        SSCartAddToServiceModels.RequestModel request = (SSCartAddToServiceModels.RequestModel)JSON.deserialize(requestBody, SSCartAddToServiceModels.RequestModel.class);
        if(String.isBlank(request.xRefId)){
            request.xRefId = SSGuidUtils.getGUID();
        }
		response.xRefId = request.xRefId;
        res.statusCode = 200;
        Map<String, SSCCProductModel> skuOrIdToCCProdModel = new Map<String, SSCCProductModel>();
        Set<String> productSKUs = new Set<String>();
        Set<String> productIds = new Set<String>();
        List<SSCCProductModel> ssCCproductModels = new List<SSCCProductModel>();
        
        //Querying for CC Products using SKUs and Product Ids from request payload
        if(request.cartItems != null){
            ssCCproductModels = SSCartHelper.getAllCartItemsFromRequest(request.cartItems, ssCCproductModels, null, null);
        }
        for(SSCCProductModel prodModel: ssCCproductModels){
            productSKUs.add(prodModel.sku);
        }
        System.debug('productSKUs: '+productSKUs);
        
        List<ccrz__E_Product__c> ccProducts = SSCartHelper.getCCProductsFromSkuPrIdSubs(productSKUs, productIds);
        if(ccProducts == null || ccProducts.size() == 0){
            response.errors.add(
                new SSErrorModel(
                    String.valueOf(SSConstants.INTERNAL_SERVER_ERROR),
                    'CART_ADDTO_SERVICE', '',
                    'No Products found for the given SKUs'
                )
            );
            res.statusCode = 500;
        }else{
            Contact requestContact = SSCCObjectsHelper.getContactIdCreateIfNeeded(request.contact, request.account);
            request.contact.contactId = requestContact.Id;
            System.debug('SSCartAddToService: contact: '+requestContact);
            Account accountForTheAPI = SSCCObjectsHelper.getAccountIdCreateIfNeeded(requestContact, request.account, false);
            SSAccountModel accountModel = new SSAccountModel(accountForTheAPI);
            System.debug('SSCartAddToService: account: '+accountForTheAPI);
            ccrz__E_ContactAddr__c contactAddress = SSCCObjectsHelper.createAndGetContactAddress(accountModel);
            
            System.debug('SSCartAddToService: contact Address: '+contactAddress);
            String userLocale = SSCartConstants.CART_DEFAULT_LOCALE;
            if(!String.isBlank(request.userLocale)){
                userLocale = request.userLocale;
            }
            String storefront = SSCartConstants.CART_DEFAULT_STOREFRONT;
            
            
            String cartName = 'SS Cart - ' + System.now();
            
            List<SSCartItemModel> cartItems = new List<SSCartItemModel>();
            if(String.isNotBlank(request.cartEncryptedId)){
                String encId = request.cartEncryptedId;
                List<ccrz__E_Cart__c> existingCarts = [SELECT Id, Name, ccrz__CartStatus__c FROM ccrz__E_Cart__c WHERE ccrz__EncryptedId__c = :encId];
                if(existingCarts.size() > 0){
                    request.cartId = existingCarts.get(0).Id;
                }
            }
            cartItems = SSCartHelper.getAllCartItemModelsFromRequest(request.cartItems, cartItems, request.cartId, null, null);
            Set<String> cartIds = new Set<String>();
            for(SSCartItemModel cartItem: cartItems){
                if(cartIds.size() == 0 && String.isNotBlank(cartItem.cartId)){
                    cartIds.add(cartItem.cartId);
                    break;
                }
            }
            List<SSCartItemModel> finalCartItems = SSCartHelper.getAllCartItemsFromNestedLists(cartItems, new List<SSCartItemModel>());
            SSCartModel cartModel = new SSCartModel();
            List<ccrz__E_Cart__c> existingCarts = [SELECT Id, Name, ccrz__CartStatus__c FROM ccrz__E_Cart__c WHERE Id IN :cartIds];
            Boolean hasClosedCart = false;
            for(ccrz__E_Cart__c cart: existingCarts){
                if(String.isNotBlank(cart.ccrz__CartStatus__c) && cart.ccrz__CartStatus__c.equalsIgnoreCase('closed')){
                    hasClosedCart = true;
                    response.errors.add(
                        new SSErrorModel(
                            String.valueOf(SSConstants.INTERNAL_SERVER_ERROR),
                            'CART_ADDTO_SERVICE', '',
                            'Cart '+cart.Name+' ('+cart.Id+')'+' is already closed'
                        )
                    );
                }
            }
            if(!hasClosedCart){
                try
                {     
                    String contactAddressId = null;
                    if(contactAddress != null){
                        contactAddressId = contactAddress.Id;
                    }
                    cartModel = SSCartService.addProducts(storefront, userLocale,request.userCurrency, cartName,
                                                          finalCartItems, contactAddressId,
                                                          requestContact.Id,
                                                          'SS API',
                                                          accountForTheAPI.Name,
                                                          accountForTheAPI.Id);
                    
                    System.debug('Cart Response '+ json.serialize(cartModel)); 
                    System.debug('SSCartAddToService:account'+cartModel.accountId);
                    System.debug('SSCartAddToService:contact'+cartModel.contactId);
                    System.debug('SSCartAddToService:cartId'+cartModel.encryptedCartId);       
                    
                    response.message = 'Products added to Cart successfully';
                    ccrz__E_Cart__c cart = SSCartHelper.getCartByEncryptedId(cartModel.encryptedCartId);
                    cart.X_Ref_Id__c = request.xRefId;
                    update cart;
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
                            if(cartItemModel.isBundle == true ||
                              (cartItemModel.selectedBundleComponentList != null &&
                              cartItemModel.selectedBundleComponentList.size() > 0)){
                                cartItem.Is_Bundle__c = true;
                            }
                        }else if(cartItem.ccrz__ParentCartItem__c != null){
                            cartItem.Parent_SKU__c = cartItem.ccrz__ParentCartItem__r.ccrz__Product__r.ccrz__SKU__c;
                            cartItem.Root_SKU__c = cartItem.ccrz__ParentCartItem__r.ccrz__Product__r.ccrz__SKU__c;
                            cartItem.Start_Date__c = cartItem.ccrz__ParentCartItem__r.Start_Date__c;
                            cartItem.End_Date__c = cartItem.ccrz__ParentCartItem__r.End_Date__c;
                        }
                    }
                    update cartItemsFinal;
                    Boolean priceUpdated = SSCartManager.triggerCartPriceCalculation(cart.ccrz__EncryptedId__c);
                    ccrz__E_Cart__c cartResponse = SSCartHelper.getCartByEncryptedId(cartModel.encryptedCartId);
                    List<ccrz__E_CartItem__c> cartItemsResponse = SSCartHelper.getCartItemsByEncryptedCartId(cartModel.encryptedCartId);
                    response.cart = new SSCartModel(cartResponse);
                    for(ccrz__E_CartItem__c cartItem: cartItemsResponse){
                        response.cart.addCartItem(cartItem);
                    }
                }
                catch (Exception ex)
                {
                    //Log Campaign registration failure into an exception queue and continue
                    System.debug('SSCartAddToService: createCart: exception '+ex.getMessage());
                    System.debug('SSCartAddToService: createCart: exception '+ex.getLineNumber());
                    response.errors.add(
                        new SSErrorModel(
                            String.valueOf(SSConstants.INTERNAL_SERVER_ERROR),
                            'CART_ADDTO_SERVICE', '',
                            ex.getMessage()
                        )
                    );
                    throw ex;
                }     
            }
            
        }
        res.responseBody = Blob.valueOf(JSON.serialize(response, true));
        res.addHeader('Content-Type', 'application/json');
    }
}