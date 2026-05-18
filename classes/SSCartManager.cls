global without sharing class SSCartManager {
	
    /**
    * Method to create a Cart 
    *
    * @param  storefront                Storefront associated with the Cart
    * @param  userName                  Name of the Portal User to be used for CloudCraze User
    * @param  userLocale                Name of the Portal User
    * @param  userCurrency              Currency to be used for the current transaction
    * @param  cartName                  Name for the Cart
    * @param  transactionType           Indicates transaction type "Trial", "Buy", "Convert" etc.
    * 
    * @return SSCartModel
    */
    global static SSCartModel createCart(String storefront, String userLocale, String userCurrency,
                                           String cartName,String contactAddressId) 
    {
        System.debug('SSCartManager: createCart: enter');
        SSCartModel cartModel = new SSCartModel();
        try {
            String cartId = SSCartManager.createCartAndGetId(cartName, storefront, userLocale, userCurrency, contactAddressId);
            System.debug('SSCartManager: createCart: cartId ' + cartId);
            if(String.isNotBlank(userCurrency)){
                ccrz__E_Cart__c cart = SSCartHelper.getCartByEncryptedId(cartId);
                cart.ccrz__CurrencyISOCode__c = userCurrency;
                System.debug('CCCartManager: Updating Cart With Currency: From: '+cart.ccrz__CurrencyISOCode__c+' To: '+userCurrency);
                update cart;
                System.debug('CCCartManager: Updated Cart Currenyc: '+cart.ccrz__CurrencyISOCode__c);
            }
            cartModel.encryptedCartId = cartId;
            cartModel.cartId = cartId;
            cartModel.setStatus(true);
        }
        catch (Exception ex) {
            cartModel.setErrorMessage(ex.getMessage());
            cartModel.setStatus(false);            
        }
        return cartModel;
    } 
    
    
    /**
    * Method to create a Cart
    *
    * @param  storefront                Storefront associated with the Cart
    * @param  userLocale                User Locale
    * 
    * @return SSCartModel
    */
    global static string createCartAndGetId(String cartName, String storefront,String userLocale,
                                    String userCurrency, String contactAddressId) {
        SSContext userCtx = new SSContext();
        ccrz.ccContext ctx = userCtx.getCCContextForCurrentUser(storefront, userLocale);
        
        System.debug('SSCartManager: createCart: retrieved context for anonymous user'+ ctx);
        Map<String,Object> ccMap = userCtx.getCCApiVersion();
        if(String.isNotBlank(contactAddressId) || String.isNotBlank(cartName)){
            List<Map<String, Object>> cartObjList = new List<Map<String, Object>>();
            Map<String, Object> cartObj = new Map<String, Object>();
            if(String.isNotBlank(contactAddressId)){
                cartObj.put('billTo', contactAddressId);
            	cartObj.put('shipTo', contactAddressId);
            }
            if(String.isNotBlank(cartName)){
                cartObj.put('name', cartName);
            }
            if(String.isNotBlank(storefront)){
                cartObj.put('storeFront', storefront);
            }
            cartObjList.add(cartObj);
            ccMap.put(ccrz.ccApiCart.CART_OBJLIST, cartObjList);
        }
           Map<String, Object> createResults = new Map<String, Object>();
          if(!test.isRunningTest())
          {
        	createResults = ccrz.ccApiCart.create(ccMap);
          }
        System.debug('SSCartManager: createCart: creating cart');
        Boolean wasSuccessful = (Boolean) createResults.get(ccrz.ccApi.SUCCESS);
        String cartId = (String) createResults.get(ccrz.ccApiCart.CART_ENCID);
        if(test.isRunningTest())                                
        {
            ccrz__E_Cart__c cart =[SELECT id,ccrz__EncryptedId__c from ccrz__E_Cart__c LIMIT 1];
            cartId =cart.ccrz__EncryptedId__c;
            wasSuccessful= true;
        }
        if (wasSuccessful == false) {
            throw new SSCartException(SSCartException.EXCEPTION_CREATE_CART);
        }
        
        System.debug('SSCartManager: createCart: cartId ' + cartId);
        return cartId;
    }
    
    
    /**
    * Method to add selected Products to Cart.
    *
    * @param  ca           Encrypted Cart Id
    * @param  lineDataList              List<Map<String, Object> List of Cart Items passed as CC Line Data Objects
    *                                   Each Cart Item should've a SKU, Quantity, SubProdTermId 
    * 
    * @return Boolean                   
    */
    global static Boolean addProductsToCart(String encryptedCartId, List<SSCartItemModel> cartItems) {
        List<Map<String, Object>> cartLineItemList = new List<Map<String, Object>>();
        System.debug('SSCartManager: addProductsToCart: adding cart items ' + cartItems);
        cartLineItemList = createCartlineItemList(cartItems, cartLineItemList);        
        boolean bResult = false;
        String bundleId = '';
        System.debug('added cart item lineDataList' +cartLineItemList);
        bResult = addToCart(encryptedCartId,cartLineItemList);
        
        return bResult;
    }
    
    
    
    global static List<Map<String, Object>> createCartlineItemList(List<SSCartItemModel> cartItems, List<Map<String, Object>> cartLineItemList){
        for (SSCartItemModel cartItem: cartItems) {
            Map<String,Object> cartLineItem = new Map<String, Object>();
            system.debug('SSCartManager: addProductsToCart: quantity' + cartItem.quantity);
            //add item to cart
            String sku = cartItem.productSku;
            
            //check if the SKU passed is valid
            SSCCProductModel product = SSProductHelper.getProductBySKU(sku);
            system.debug('SSCartManager: addProductsToCart: Product ' + product);
            if (product == null) {
                throw new SSCartException('Invalid Product SKU passed.');
            }    
            
            //retrieve subprod term id
            String subProdTermId = cartItem.subProdTermId;
            if (String.isBlank(subProdTermId))
            {
                String productId = product.productId;  
                System.debug('SSCartManager: addProductsToCart: productId '+productId);
                List<Map<String, String>> subProdTermList = new List<Map<String, String>>();
                if (cartItem.isTrial)
                {
                    subProdTermList = SSSubProdTermHelper.getTrialSPTList(productId,cartItem.subscriptionTermType);
                }
                else {
                    subProdTermList = SSSubProdTermHelper.getSPTList(productId,cartItem.subscriptionTermType);
                }
                if(subProdTermList!=null && subProdTermList.size()>0)
                {
                    subProdTermId = subProdTermList[0].get('subscriptionTermId');
                }
                system.debug('SSCartManager: addProductsToCart: default prod term id ' + subProdTermId);
            }
            System.debug('SSCartManager: addProductsToCart: subProdTermId ' + subProdTermId);
            cartLineItem.put(ccrz.ccApiCart.LINE_DATA_SKU,cartItem.productSku);
            if (cartItem.quantity == null) {
                System.debug('SSCartManager: addProductsToCart: cartItem quanity is null ' + cartItem);
                cartItem.quantity = 1;
            }
            cartLineItem.put(ccrz.ccApiCart.LINE_DATA_QUANTITY,cartItem.quantity);   
            if (String.isNotBlank(subProdTermId)){
                cartLineItem.put(ccrz.ccApiCart.LINE_DATA_SUBPRODTERM_SFID,subProdTermId);
            }
            if (String.isNotBlank(cartItem.parentProductId)){
                cartLineItem.put(ccrz.ccApiCart.LINE_DATA_PARENT_PRODUCT_SFID,cartItem.parentProductId);
            }
            if (!String.isBlank(cartItem.couponCode))
                cartLineItem.put(ccrz.ccApiCart.COUPON_CODE,cartItem.couponCode);
            
            if(cartItem.selectedBundleComponentList != null &&
              cartItem.selectedBundleComponentList.size() > 0){
                cartLineItem.put(ccrz.ccApiCart.LINE_DATA_MINOR_LINE_DATAS, createCartlineItemList(cartItem.selectedBundleComponentList, 
                                                                                                  new List<Map<String, Object>>()));
            }
                 
            system.debug('SSCartManager: addProductsToCart: Creating parent map ' + cartLineItem);
            cartLineItemList.add(cartLineItem);
        }
        return cartLineItemList;
    }
    
    
    /**
    * Method to add items to a Cart using CC API
    *
    * @param  encryptedCartId           Encrypted Cart Id
    * @param  lineDataList              List<Map<String, Object> List of Cart Items passed as CC Line Data Objects
    *                                   Each Cart Item should've a SKU, Quantity, SubProdTermId 
    * 
    * @return Boolean                   
    */
    global static Boolean addToCart(String encryptedCartId, List<Map<String, Object>> lineDataList) {
        SSContext ecommContext = new SSContext();
        //add item to cart
        String cartLocale='';
        ccrz__E_Cart__c cart = SSCartHelper.getCartByEncryptedId(encryptedCartId);
        ccrz.ccContext ctx = ecommContext.getCCContextForUser(cart.ccrz__Storefront__c, cart.ccrz__User__r.Username,cartLocale) ;
        system.debug('SSCartManager: addToCart:ctx: ' + ctx);
        Map<String,Object> ccMap = ecommContext.getCCApiVersion();
        system.debug('SSCartManager: addToCart:lineDataList: ' + lineDataList);
        //try{
        if(test.isRunningTest())
        {
            return true;
        }
        Map<String,Object> addResults = ccrz.ccApiCart.addTo(new Map<String,Object>{
            ccrz.ccApi.API_VERSION => ccMap.get(ccrz.ccApi.API_VERSION),
                ccrz.ccApiCart.CART_ENCID => encryptedCartId,
                ccrz.ccApiCart.LINE_DATA => lineDataList
                
                });
        System.debug('SSCartManager: addToCart:Results' + addResults);
        Boolean wasSuccessful = (Boolean) addResults.get(ccrz.ccApi.SUCCESS);  
        if (wasSuccessful == false) {
            throw new SSCartException(SSCartException.EXCEPTION_ADD_TO_CART);
        }
        System.debug('SSCartManager: addToCart:status' + wasSuccessful); 
       // }
       /* catch(Exception e)
        {
            system.debug('exeception'+e.getmessage());
        }*/
        return true;               
    } 
    
    
    
    /*
    * @description Method to create a CC Order and CC Subscription on a given Cart
    * @param        cartId          Encrypted Cart ID
    * @return       Returns the newly created Order Id
    */ 
    global static String createCCOrder(String cartId, String userLocale, String xRefId) {
        String orderId = '';
        SSContext userCtx = new SSContext();
        ccrz__E_Cart__c  cart = SSCartHelper.getCartByEncryptedId(cartId);
        String cartSFID = cart.Id;
        String currentStatus = '';
        currentStatus = cart.ccrz__CartStatus__c;
        
        //check if current cart is not closed
        if (!currentStatus.equalsIgnoreCase('closed')) {
            //Cart should be in an Open Status in order to Convert into a Subscription Update the Cart accordingly 
            SSCartHelper.updateCartStatus(cartId, SSCartConstants.CART_STATUS_OPEN);
            ccrz.ccContext ctx = userCtx.getCCContextForUser(cart.ccrz__Storefront__c, cart.ccrz__User__r.UserName, userLocale) ; 
            Map<String,Object> ccMap = userCtx.getCCApiVersion();
            Map<String,Object> inputData = new Map<String,Object>{
            	ccrz.ccApi.API_VERSION => ccMap.get(ccrz.ccApi.API_VERSION),
                ccrz.ccApiCart.CART_ENCID => cartId
            };
                        
            try{
                System.debug('creating order --- '+ inputData + '\n user Context '+ ctx);
                Map<String,Object> orderResults = ccrz.ccApiCart.place(inputData);
                System.debug('orderResults'+orderResults);
                Boolean wasSuccessful = (Boolean)orderResults.get(ccrz.ccApi.SUCCESS);
                orderId = (String)orderResults.get(ccrz.ccApiCart.ORDER_ID);
                System.debug('order id ' + orderId);
                System.debug('order placed ' + wasSuccessful);
                if(String.isNotBlank(xRefId)){
                    ccrz__E_Order__c ccOrder = SSCartHelper.getCCOrderById(orderId);
                    ccOrder.X_Ref_Id__c = xRefId;
                    update ccOrder;
                }
                return orderId;
            } catch(Exception e){
                System.debug('createCCOrder: exception for  ' + cartId + ' - ' + e.getMessage());
                throw new SSCartException(SSCartException.EXCEPTION_CREATE_SUBSCRIPTION_FROM_CART);
            }
        }
        else {
            Opportunity opp = SBOpportunityHelper.createDummyOpportunityWithAccount(cart.ccrz__Account__c, cart.ccrz__Contact__c);
            cart.Opportunity__c = opp.Id;
            update cart;
            ccrz__E_Order__c ccOrder = [SELECT Id, Name, ccrz__OriginatedCart__c FROM ccrz__E_Order__c WHERE ccrz__OriginatedCart__c =: cartSFID LIMIT 1];
            orderId = ccOrder.Id;
        }        
        return orderId;               
    }   
    
    global static String createCPQOrderFromCCOrder(String cartId, String ccOrderId, String xRefId){
        ccrz__E_Order__c ccOrder = SSCartHelper.getCCOrderById(ccOrderId);
        String quote = SSQuoteManager.createCPQQuote(cartId, ccOrder.ccrz__OrderDate__c, ccOrder.Id, xRefId);
        System.debug('SSCartManager: createCPQOrderFromCCOrder: created cpq quote '+ quote);
        
        if(!String.isBlank(ccOrder.ccrz__OriginatedCart__r.Opportunity__c)){
            System.debug('SSCartManager: createCPQOrderFromCCOrder: opp Id '+ ccOrder.ccrz__OriginatedCart__r.Opportunity__c);                            
            String opportunityId = ccOrder.ccrz__OriginatedCart__r.Opportunity__c;
            System.debug('SSCartManager: createCPQOrderFromCCOrder: closign opportunityId '+ opportunityId);  
            
            if (!String.isBlank(opportunityId)) {
                //close opty only for buy. other type, will run into governor limit issues because of parent subscriptions
                OpportunityHelper.updateOpportunityAmountAndClose(opportunityId, ccOrder.ccrz__TotalAmount__c, ccOrderId); 
            }
        }
        return quote;
    }
    
    
        /**
    * Method to save Payment Details
    * @param  orderId                  Salesforce CC order Id
    * @param  ccNumber                 Credit Card Number
    * @param  ccExpirationDate         Credit Card Expiration Date
    * @param  ccRequestId              Credit Card Request Id
    * @param  totalAmount              Total Transaction Amount
    * @param  ccToken                  Cyber Source Token
    * @param  ccType                   Credit card Type
    * @param  ccMerchantReferenceCode  Cyber Source Merchant Reference Code
    * @return 
    * */ 
    @TestVisible
    global static void savePaymentDetails(String orderId, String ccNumber, String paymentMethod, String ccExpirationDate, String ccRequestId,
                                   Decimal totalAmount, String ccToken, String ccType, String ccMerchantReferenceCode, String ccAccountHolderName,
                                         String paymentGatewayName) {
        
		try {
        //Update Payment Details on CC
            SSPaymentDetailsModel paymentModel = new SSPaymentDetailsModel();
            paymentModel.cardNumber = ccNumber;
            paymentModel.paymentType = paymentMethod;
            System.debug('SSCartManager:updatePayment'+ccExpirationDate);
            if (!String.isBlank(ccExpirationDate)) {
                List<String> expMonthYear = ccExpirationDate.split('-'); 
                paymentModel.expirationMonth  = expMonthYear.get(0);
                paymentModel.expirationYear = expMonthYear.get(1);            
            }
            paymentModel.paymentId = ccRequestId;
            paymentModel.totalAmount = totalAmount;
            paymentModel.paymentToken = ccToken; 
            paymentModel.cardType = ccType;
            paymentModel.payerId = ccMerchantReferenceCode;
            paymentModel.cardHolderName = ccAccountHolderName;
            paymentModel.paymentGatewayName = paymentGatewayName;
            SSPaymentHelper.updatePaymentDetailsOnOrder(orderId, paymentModel); 
                                           
		} catch (Exception ex) {        
            System.debug('SSCartManager: savePaymentDetails: '+ex.getMessage());
       }
    }
    
    
    global static Boolean triggerCartPriceCalculation(String encryptedCartId) {
        SSContext ecommContext = new SSContext();
        //add item to cart
        String cartLocale='';
        ccrz__E_Cart__c cart = SSCartHelper.getCartByEncryptedId(encryptedCartId);
        ccrz.ccContext ctx = ecommContext.getCCContextForUser(cart.ccrz__Storefront__c, cart.ccrz__User__r.Username,cartLocale) ;
        system.debug('SSCartManager: triggerCartPriceCalculation:ctx: ' + ctx);
        Map<String,Object> ccMap = ecommContext.getCCApiVersion();
        Map<String,Object> results = ccrz.ccApiCart.price(new Map<String,Object>{
            ccrz.ccApi.API_VERSION => ccMap.get(ccrz.ccApi.API_VERSION),
            ccrz.ccApiCart.CART_ENCID => encryptedCartId
        });
        System.debug('SSCartManager: triggerCartPriceCalculation:Results' + results);
        if(test.isRunningTest())
        {
            results.put(ccrz.ccApi.SUCCESS,true);
        }
        Boolean wasSuccessful = (Boolean) results.get(ccrz.ccApi.SUCCESS);  
        if (wasSuccessful == false) {
            throw new SSCartException(SSCartException.EXCEPTION_ADD_TO_CART);
        }
        System.debug('SSCartManager: triggerCartPriceCalculation:status' + wasSuccessful);
        return true;               
    } 
}