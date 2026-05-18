global class SSCartHelper {

    
    /**
    * Method to transform the CC Cart into a Cart Model
    *
    * @param  ccrz__E_Cart__c       Cart
    * 
    * @return SSCartModel
    */
    global static SSCartModel getCartModel(ccrz__E_Cart__c cart, Boolean includeCartItems) {
        SSCartModel cartInfo = new SSCartModel();
        cartInfo.encryptedCartId = cart.ccrz__EncryptedId__c;
        cartInfo.cartId = cart.Id;
        cartInfo.storefront = cart.ccrz__Storefront__c;   
        cartInfo.cartNumber = cart.Name;   
        cartInfo.cartStatus = cart.ccrz__CartStatus__c;
        cartInfo.activeCart = cart.ccrz__ActiveCart__c;
        cartInfo.cartType = cart.ccrz__CartType__c;
        cartInfo.accountId = cart.ccrz__Account__c;
        cartInfo.contactId = cart.ccrz__Contact__c;
        cartInfo.userId = cart.ccrz__User__c;
        cartInfo.paymentMethod = cart.ccrz__PaymentMethod__c;
        cartInfo.currencyCode = cart.ccrz__CurrencyISOCode__c;
        if ((cart.ccrz__TotalAmount__c != null) && (cart.ccrz__TotalAmount__c > 0))
            cartInfo.totalAmount = cart.ccrz__TotalAmount__c.setScale(2);
        else
            cartInfo.totalAmount = cart.ccrz__TotalAmount__c;
        
        if ((cart.ccrz__SubtotalAmount__c != null) && (cart.ccrz__SubtotalAmount__c > 0))
            cartInfo.subTotalAmount = cart.ccrz__SubtotalAmount__c.setScale(2);
        else
            cartInfo.subTotalAmount = cart.ccrz__SubtotalAmount__c;
        
        cartInfo.adjustmentAmount = cart.ccrz__AdjustmentAmount__c;
        cartInfo.adjustmentReason = cart.ccrz__AdjustmentReason__c;
        if ((cart.ccrz__TaxAmount__c != null) && (cart.ccrz__TaxAmount__c > 0))
            cartInfo.taxAmount = cart.ccrz__TaxAmount__c.setScale(2);
        else
            cartInfo.taxAmount = cart.ccrz__TaxAmount__c;
        
        cartInfo.taxExemptFlag = cart.ccrz__TaxExemptFlag__c;
        
        if ((cart.ccrz__TaxSubTotalAmount__c != null) && (cart.ccrz__TaxSubTotalAmount__c > 0))
            cartInfo.taxSubtotalAmount = cart.ccrz__TaxSubTotalAmount__c.setScale(2);
        else
            cartInfo.taxSubtotalAmount = cart.ccrz__TaxSubTotalAmount__c;
        
        if ((cart.ccrz__TotalDiscount__c != null) && (cart.ccrz__TotalDiscount__c > 0))
            cartInfo.totalDiscount = cart.ccrz__TotalDiscount__c.setScale(2);
        else
            cartInfo.totalDiscount = cart.ccrz__TotalDiscount__c;
        
        cartInfo.totalQuantiy = cart.ccrz__TotalQuantity__c;
        cartInfo.totalSurcharge = cart.ccrz__TotalSurcharge__c;
        cartInfo.poNumber = cart.ccrz__PONumber__c;
        cartInfo.billTo = cart.ccrz__BillTo__c;
        cartInfo.buyerCompanyName = cart.ccrz__BuyerCompanyName__c;
        cartInfo.buyerEmail = cart.ccrz__BuyerEmail__c;
        cartInfo.buyerFirstName = cart.ccrz__BuyerFirstName__c;
        cartInfo.buyerLastName = cart.ccrz__BuyerLastName__c;
        cartInfo.buyerMobile = cart.ccrz__BuyerMobilePhone__c;
        cartInfo.buyerPhone = cart.ccrz__BuyerPhone__c;
        
        
        //additional data
        cartInfo.portalUserName = cart.ccrz__User__r.Name;
        
        //retrieve Cart items
        if (includeCartItems)
            cartInfo.cartItems = SSCartHelper.getCartItems(cart.ccrz__EncryptedId__c);
        
        return cartInfo;
    }
    
    
    /**
    * Method to return CC Cart by SFDC Id
    *
    * @param  encryptedId           Encrypted ID associated with the Cart
    * 
    * @return ccrz__E_Cart__c                   
    */
    global static ccrz__E_Cart__c getCartByEncryptedId(String encryptedId) {
        try {       
            return [SELECT Id, Name, ccrz__EncryptedId__c, ccrz__CartId__c,ccrz__Account__c, ccrz__ActiveCart__c,  
                    ccrz__AdjustmentReason__c, ccrz__BillTo__c, ccrz__CartStatus__c, ccrz__CartType__c, 
                    ccrz__BuyerCompanyName__c, ccrz__Contact__c, ccrz__ContractId__c, 
                    ccrz__CurrencyISOCode__c, ccrz__EffectiveAccountID__c,
                    ccrz__BuyerEmail__c, ccrz__BuyerFirstName__c, ccrz__BuyerLastName__c, ccrz__AdjustmentAmount__c,
                    ccrz__BuyerMobilePhone__c, ccrz__Name__c, ccrz__PaymentMethod__c,
                    ccrz__BuyerPhone__c, ccrz__PONumber__c, ccrz__RequestDate__c, 
                    ccrz__Storefront__c, ccrz__SubtotalAmount__c, ccrz__TaxAmount__c, 
                    ccrz__TaxSubTotalAmount__c, ccrz__TaxExemptFlag__c, ccrz__TotalAmount__c, ccrz__TotalDiscount__c, 
                    ccrz__TotalQuantity__c, ccrz__TotalSurcharge__c, ccrz__User__c, 
                    Transaction_Source__c, SS_Cart_Type__c, 
                    ccrz__User__r.Username,ccrz__User__r.Name, ccrz__ShipTo__c  
                    FROM ccrz__E_Cart__c
                    WHERE ccrz__EncryptedId__c =: encryptedId LIMIT 1]; 
        }
        catch (System.QueryException ex) {
            throw new SSCartException(SSCartException.EXCEPTION_INVALID_CART_ID);
        }
    }
    
    
    /**
    * Method to return CC Cart by SFDC Id
    *
    * @param  cartId  ID associated with the Cart
    * 
    * @return ccrz__E_Cart__c                   
    */
    global static ccrz__E_Cart__c getCartById(String cartId) {
        try {       
            return [SELECT Id, Name, ccrz__EncryptedId__c, ccrz__CartId__c,ccrz__Account__c, ccrz__ActiveCart__c,  
                    ccrz__AdjustmentReason__c, ccrz__BillTo__c, ccrz__CartStatus__c, ccrz__CartType__c, 
                    ccrz__BuyerCompanyName__c, ccrz__Contact__c, ccrz__ContractId__c, ccrz__Account__r.Name,
                    ccrz__CurrencyISOCode__c, CurrencyIsoCode, ccrz__EffectiveAccountID__c,
                    ccrz__BuyerEmail__c, ccrz__BuyerFirstName__c, ccrz__BuyerLastName__c, ccrz__AdjustmentAmount__c,
                    ccrz__BuyerMobilePhone__c, ccrz__Name__c, ccrz__PaymentMethod__c,
                    ccrz__BuyerPhone__c, ccrz__PONumber__c, ccrz__RequestDate__c, 
                    ccrz__Storefront__c, ccrz__SubtotalAmount__c, ccrz__TaxAmount__c, 
                    ccrz__TaxSubTotalAmount__c, ccrz__TaxExemptFlag__c, ccrz__TotalAmount__c, ccrz__TotalDiscount__c, 
                    ccrz__TotalQuantity__c, ccrz__TotalSurcharge__c, ccrz__User__c, 
                    Transaction_Source__c, ccrz__User__r.Name, ccrz__ShipTo__c      
                    FROM ccrz__E_Cart__c 
                    WHERE Id =: cartId LIMIT 1];
        }
        catch (System.QueryException ex) {
            throw new SSCartException(SSCartException.EXCEPTION_INVALID_CART_ID);
        }
    }
        
    /**
    * Method to return Cart Model based on IDs passed   
    *
    * @param  cartId                    SFDC ID associated with the Cart
    * @param  encryptedCartId           Encrypted ID associated with the Cart
    * @param  includeCartItems          Boolean flag indicating if Cart Items needs to be returned
    * 
    * @return SSCartModel
    */
    global static SSCartModel getCart(String cartId, String encryptedCartId, Boolean includeCartItems) {
        Boolean validInputs = false;
        ccrz__E_Cart__c cart = null;
        if (!String.isBlank(cartId)) {
            cart = getCartById(cartId);
            validInputs = true;
        }
        if (!String.isBlank(encryptedCartId)) {
            cart = getCartByEncryptedId(encryptedCartId);
            validInputs = true;
        }
        if (!validInputs)
            throw new SSCartException(SSCartException.EXCEPTION_INVALID_CART_ID);
        
        return getCartModel(cart, includeCartItems);     
    }
    
    
    
    /**
    * Method to transform the CC Cart into a Cart Model
    *
    * @param  ccrz__E_Cart__c       Cart
    * 
    * @return List<ccrz__E_CartItem__c>                 
    */
    global static List<ccrz__E_CartItem__c> getCartItemsByEncryptedCartId(String cartId){
        try {   
            return [SELECT Id, Name, ccrz__CartItemId__c, ccrz__AbsoluteDiscount__c, ccrz__AdjustmentAmount__c, 
                    ccrz__Cart__c, ccrz__cartItemType__c, ccrz__Category__c, ccrz__Coupon__c, ccrz__DisplayProduct__c, 
                    ccrz__Is_Subscription_Selected__c, ccrz__ItemLabel__c, ccrz__ItemStatus__c, 
                    ccrz__ItemTotal__c, ccrz__OriginalItemPrice__c, ccrz__OriginalQuantity__c, ccrz__Comments__c, 
                    ccrz__ParentCartItem__c, ccrz__ParentProduct__c, ccrz__PercentDiscount__c, ccrz__Price__c, ccrz__PricingModifierTypes__c,
                    ccrz__PricingType__c, ccrz__Product__c, ccrz__ProductType__c, ccrz__Quantity__c, ccrz__RecurringPrice__c, ccrz__RecurringPriceSubAmt__c, 
                    ccrz__RequestDate__c, ccrz__Seller__c, ccrz__SubAmount__c,  ccrz__SubProdTerm__c, ccrz__Subscription_Duration__c, 
                    ccrz__Subscription_Frequency__c, ccrz__UnitOfMeasure__c, End_Date__c, Start_Date__c ,
                    ccrz__Product__r.Name, ccrz__Product__r.Id, ccrz__Product__r.ccrz__TaxRateId__c, Parent_SKU__c, Root_SKU__c,
                    ccrz__Product__r.ccrz__SKU__c, ccrz__Product__r.Source_Product__r.SBQQ__ChargeType__c, ccrz__Product__r.Source_Product__c,
                    ccrz__Category__r.Name,ccrz__Product__r.Source_Product__r.SBQQ__SubscriptionPricing__c ,
                    ccrz__Product__r.Source_Product__r.SBQQ__SubscriptionTerm__c , ccrz__Product__r.Source_Product__r.SBQQ__SubscriptionType__c,
                    ccrz__Product__r.ccrz__ShortDesc__c, ccrz__Product__r.ccrz__LongDesc__c ,ccrz__Coupon__r.ccrz__CouponCode__c,
                    ccrz__ParentCartItem__r.ccrz__Product__r.ccrz__SKU__c,ccrz__Cart__r.ccrz__EncryptedId__c,
                    ccrz__ParentCartItem__r.End_Date__c, ccrz__ParentCartItem__r.Start_Date__c, Is_Bundle__c,
                    Original_Cart_Item__c,Original_Cart_Item__r.ccrz__Product__r.ccrz__SKU__c,
                    Original_Cart_Item__r.End_Date__c, Original_Cart_Item__r.Start_Date__c,
                    ccrz__SubProdTerm__r.ccrz__InstallmentFrequencyUOM__c,ccrz__SubProdTerm__r.ccrz__InstallmentCount__c,ccrz__SubProdTerm__r.ccrz__InstallmentFrequency__c
                    FROM ccrz__E_CartItem__c WHERE ccrz__Cart__r.ccrz__EncryptedId__c =: cartId order by ccrz__SubAmount__c desc];
        }
        catch (System.QueryException ex) {
            throw new SSCartException(SSCartException.EXCEPTION_INVALID_CART_ID);
        }
    }
    
    
    /**
    * Retrieve Cart Items based on Encrypted Cart Id
    *
    * @param  encryptedCartId               Encrypted Cart Id
    * 
    * @return List<SSCartItemModel>       Returns all Cart Items associated with the current Cart
    */
    global Static List<SSCartItemModel> getCartItems(String encryptedCartId) {
        List<SSCartItemModel> cartItemList = new List<SSCartItemModel>();
        List<ccrz__E_CartItem__c> cartItems = SSCartHelper.getCartItemsByEncryptedCartId(encryptedCartId);
        for (ccrz__E_CartItem__c cartItem : cartItems) {
            SSCartItemModel cartItemModel = SSCartHelper.getCartItemModel(cartItem);
            cartItemList.add(cartItemModel);
        }
        return cartItemList;
    }
    
    
    /**
    * Method to transform the CC Cart Item into a Cart Item Model
    *
    * @param  ccrz__E_CartItem__c       Cart Item
    * 
    * @return SSCartItemModel
    */
    global static SSCartItemModel getCartItemModel(ccrz__E_CartItem__c cartItem) {
        
        SSCartItemModel cartItemModel = new SSCartItemModel();
        cartItemModel.cartItemId = cartItem.Id;
        cartItemModel.cartItemNumber = cartItem.Name;
        cartItemModel.cartItemType = cartItem.ccrz__cartItemType__c;
        cartItemModel.productSku = cartItem.ccrz__Product__r.ccrz__SKU__c;
        cartItemModel.productId = cartItem.ccrz__Product__r.Id;
        cartItemModel.productName = cartItem.ccrz__Product__r.Name;
        cartItemModel.productShortDescription = cartItem.ccrz__Product__r.ccrz__ShortDesc__c;
        cartItemModel.productLongDescription = cartItem.ccrz__Product__r.ccrz__LongDesc__c;
        cartItemModel.productType = cartItem.ccrz__ProductType__c;
        cartItemModel.taxCode = cartItem.ccrz__Product__r.ccrz__TaxRateId__c;
        cartItemModel.cartId = cartItem.ccrz__Cart__c;
        cartItemModel.encryptedCartId = cartItem.ccrz__Cart__r.ccrz__EncryptedId__c;
        cartItemModel.category = cartItem.ccrz__Category__c;
        cartItemModel.quantity = cartItem.ccrz__Quantity__c;
        cartItemModel.price = cartItem.ccrz__Price__c;
        cartItemModel.priceModifierType = cartItem.ccrz__PricingModifierTypes__c;
        cartItemModel.pricingType = cartItem.ccrz__PricingType__c;
        cartItemModel.cartItemLabel = cartItem.ccrz__ItemLabel__c;
        cartItemModel.cartItemTotal = cartItem.ccrz__ItemTotal__c;
        cartItemModel.originalItemPrice = cartItem.ccrz__OriginalItemPrice__c;
        cartItemModel.originalQuantity = cartItem.ccrz__OriginalQuantity__c;
        
        cartItemModel.couponId = cartItem.ccrz__Coupon__c;
        cartItemModel.couponCode = cartItem.ccrz__Coupon__r.ccrz__CouponCode__c;
        cartItemModel.couponType =  cartItem.ccrz__Coupon__r.ccrz__CouponType__c;
        cartItemModel.couponMessage = cartItem.ccrz__Coupon__r.ccrz__Coupon_Notes__c;
        
        cartItemModel.isSubscription = cartItem.ccrz__Is_Subscription_Selected__c;
        cartItemModel.subProdTermId = cartItem.ccrz__SubProdTerm__c;
        cartItemModel.subscriptionTermType = cartItem.ccrz__SubProdTerm__r.ccrz__InstallmentFrequencyUOM__c;
        cartItemModel.subscriptionDuration = cartItem.ccrz__SubProdTerm__r.ccrz__InstallmentCount__c;
        cartItemModel.subscriptionFrequency = cartItem.ccrz__SubProdTerm__r.ccrz__InstallmentFrequency__c;
        cartItemModel.subscriptionTermId = cartItem.ccrz__SubProdTerm__c;
        
        cartItemModel.uom = cartItem.ccrz__UnitOfMeasure__c;
        cartItemModel.absoluteDiscount = cartItem.ccrz__AbsoluteDiscount__c;
        cartItemModel.percentageDiscount = cartItem.ccrz__PercentDiscount__c;
        cartItemModel.adjustmentAmount = cartItem.ccrz__AdjustmentAmount__c;
        cartItemModel.subAmount = cartItem.ccrz__SubAmount__c;
        cartItemModel.taxAmount = 0;
        cartItemModel.taxPercentage = 0;
        
        
        return cartItemModel;
    }
    
    /**
    * Method to update the status of Cart
    *
    * @param  cartId            Cart ID 
    * @param  status            Status to be associated wuth the Cart
    * 
    * @return               
    */
    global static void updateCartStatus(String cartId, String status) {
        ccrz__E_Cart__c cart = getCartByEncryptedId(cartId);
        if (cart == null) {
            throw new SSCartException(SSCartException.EXCEPTION_INVALID_CART_ID);
        }
        cart.ccrz__CartStatus__c = status;
        //this Validation status is needed by CloudCraze if Cart is managed through API
        cart.ccrz__ValidationStatus__c = SSCartConstants.CART_VALIDATION_STATUS_VALIDATED;
        update cart;
    }
    
    
    global static List<ccrz__E_Product__c> getCCProductsFromSkuPrIdSubs(Set<String> productSKUs, Set<String> productIds){
        return Database.query('SELECT Id, ccrz__SKU__c, ccrz__ProductType__c, Source_Product__c, Source_Product__r.Trial_Validation_Service__c, Source_Product__r.Asset_Code__c,'+
                              'Source_Product__r.Eval_Default_Quantity__c, Source_Product__r.Eval_Product_Duration__c, Source_Product__r.Product_Business_Unit__c, Source_Product__r.Business_Unit__c '+
                              ' FROM ccrz__E_Product__c WHERE (ccrz__SKU__c IN :productSKUs OR Id IN :productIds)');
    }
    
    
      /**
    * Method to get CC Order By order Id
    * @param  orderId             Salesforce CC order Id
    * @return ccrz__E_Order__c        
    */ 
    global Static ccrz__E_Order__c getCCOrderById(String orderId){
        ccrz__E_Order__c order =null;
        List<ccrz__E_Order__c> ccOrderList = [SELECT Id,Name,ccrz__CurrencyISOCode__c,ccrz__Order__c, ccrz__Storefront__c,ccrz__Account__r.Name,ccrz__Contact__r.Phone,
                                              ccrz__Account__c,ccrz__Contact__c,ccrz__User__c,ccrz__BillTo__c,ccrz__BillTo__r.ccrz__FirstName__c,ccrz__BillTo__r.ccrz__LastName__c,
                                              ccrz__BillTo__r.ccrz__AddressFirstline__c,ccrz__BillTo__r.ccrz__City__c,ccrz__BillTo__r.ccrz__State__c,ccrz__BillTo__r.ccrz__PostalCode__c,
                                              ccrz__BillTo__r.ccrz__Country__c,ccrz__BillTo__r.ccrz__Email__c,ccrz__PaymentMethod__c,ccrz__TotalAmount__c, ccrz__OrderDate__c,
                                              ccrz__OriginatedCart__c, ccrz__OriginatedCart__r.Opportunity__c 
                                              FROM ccrz__E_Order__c WHERE ID=:orderId]; 
        
        If(ccOrderList.size()>0){
            order = ccOrderList[0];
        }
        
        return order;       
    }
    
    
    global static void updatePriceOnCartItems(String cartId){
        List<ccrz__E_Cart__c> cartList =[SELECT Id,ccrz__Account__r.Name,ccrz__Account__r.Id,Opportunity__c, ccrz__Contact__c,ccrz__PaymentMethod__c,
                                         CurrencyIsoCode, ccrz__CurrencyISOCode__c, 
                                         (SELECT Id, ccrz__cartItemType__c,ccrz__Quantity__c, ccrz__Price__c,ccrz__SubAmount__c,
                                          ccrz__SubProdTerm__c, ccrz__Product__r.Source_Product__c, CurrencyIsoCode,
                                          ccrz__Product__r.Source_Product__r.SBQQ__BillingFrequency__c,
                                          //ccrz__Product__r.Source_Product__r.Billing_Frequency__c, 
                                          Parent_SKU__c,
                                          ccrz__Product__c, ccrz__Product__r.ccrz__SKU__c,ccrz__SubProdTerm__r.ccrz__InstallmentCount__c, 
                                          ccrz__Product__r.Source_Product__r.ProductCode, Start_Date__c, End_Date__c,
                                          ccrz__ParentCartItem__r.ccrz__Quantity__c, ccrz__OriginalQuantity__c,
                                           Original_Cart_Item__c, Original_Cart_Item__r.ccrz__Quantity__c   
                                          FROM ccrz__E_CartItems__r WHERE ccrz__Product__r.ccrz__SKU__c != null)
                                         FROM  ccrz__E_Cart__c WHERE ccrz__EncryptedId__c=:cartId];
        if(cartList.size() > 0) {
            // Create Quote
            ccrz__E_Cart__c cartObj = cartList[0];
            String cartCurrencyISO = cartObj.ccrz__CurrencyISOCode__c;
            if(String.isBlank(cartCurrencyISO) && String.isNotBlank(cartObj.CurrencyIsoCode)){
                cartCurrencyISO = cartObj.CurrencyIsoCode;
            }
            List<ccrz__E_CartItem__c> priceToUpdateCartItems = new List<ccrz__E_CartItem__c>();
            Map<String, PricebookEntry> prodIdToPBEntry = new Map<String, PricebookEntry>();
            List<String> cpqProductIds = new List<String>();
            Map<String, Product2> cpqIdToProduct = new Map<String, Product2>();
            Map<String, SSCartItemModel> cartItemToModel = new Map<String, SSCartItemModel>();
            for(ccrz__E_CartItem__c cartItem :cartObj.ccrz__E_CartItems__r){
                SSCartItemModel cartItemModel = new SSCartItemModel();
                SSQuoteManager.updateCartItemModel(cartItemModel, cartItem, null);
                cartItemToModel.put(cartItem.Id, cartItemModel);
                String cpqProdId = cartItemModel.sourceProductId;
                cpqProductIds.add(cpqProdId);
            }
            
            Set<String> priceBookIds = new Set<String>();
            Map<String, ccrz__E_PriceListItem__c> priceListItems = SSQuoteManager.getPriceListItems(cartItemToModel.values(), cartCurrencyISO);
            for(String sku : priceListItems.keySet()){
                ccrz__E_PriceListItem__c priceListItem = priceListItems.get(sku);
                priceBookIds.add(priceListItem.ccrz__Pricelist__r.Price_Book__c);
            }
            
            List<PricebookEntry> pbEntries = [SELECT Id, ProductCode, UnitPrice, Name, Product2Id FROM PricebookEntry WHERE Pricebook2Id  IN :priceBookIds AND Product2Id IN :cpqProductIds];
            for(PricebookEntry pbEntry: pbEntries){
                prodIdToPBEntry.put(pbEntry.Product2Id, pbEntry);
            }
            List<Product2> cpqProducts = [SELECT Id, SBQQ__SubscriptionTerm__c, StockKeepingUnit, ProductCode, Track_as_Asset__c, SBQQ__SubscriptionPricing__c   
                                          FROM Product2 WHERE Id IN :cpqProductIds];
            for(Product2 prod: cpqProducts){
                cpqIdToProduct.put(prod.Id, prod);
            }
            for(ccrz__E_CartItem__c cartItem :cartObj.ccrz__E_CartItems__r){
                System.debug('SSCartHelper: updatePriceOnCartItems: id: '+cartItem.Id);
                SSCartItemModel cartItemModel = cartItemToModel.get(cartItem.Id);
                PricebookEntry pbEntry = prodIdToPBEntry.get(cartItemModel.sourceProductId);
                if(pbEntry != null){
                    Double unitPrice = pbEntry.UnitPrice;
                    Double quantity = cartItem.ccrz__Quantity__c;
                    if(cartItem.Original_Cart_Item__c != null && cartItem.Original_Cart_Item__r.ccrz__Quantity__c != null && 
                       cartItem.Original_Cart_Item__r.ccrz__Quantity__c > 0){
                           quantity -= cartItem.Original_Cart_Item__r.ccrz__Quantity__c;
                       }
                    cartItem.ccrz__SubAmount__c = unitPrice * quantity;
                    System.debug('SSCartHelper: updatePriceOnCartItems: pbEntry: '+pbEntry);
                    System.debug('SSCartHelper: updatePriceOnCartItems: unitPrice: '+pbEntry.UnitPrice);
                }
                
                Product2 productSource = cpqIdToProduct.get(cartItemModel.sourceProductId);
                if(productSource != null){
                    System.debug('SSCartHelper: updatePriceOnCartItems: productSource: '+productSource);
                    System.debug('SSCartHelper: updatePriceOnCartItems: StockKeepingUnit: '+productSource.StockKeepingUnit);
                    System.debug('SSCartHelper: updatePriceOnCartItems: ProductCode: '+productSource.ProductCode);
                    if(productSource.Track_as_Asset__c != true){
                        Double defaultSubTerm = productSource.SBQQ__SubscriptionTerm__c;
                        System.debug('SSCartHelper: updatePriceOnCartItems: defaultSubTerm: '+defaultSubTerm);
                        Date todayDate = Date.today();
                        Date defaultEndDate = todayDate.addMonths(Integer.valueOf(defaultSubTerm));
                        Integer diffInDefaultDates = todayDate.daysBetween(defaultEndDate);
                        if(diffInDefaultDates <= 0){
                            diffInDefaultDates = 1;
                        }
                        System.debug('SSCartHelper: updatePriceOnCartItems: diffInDefaultDates: '+diffInDefaultDates);
                        Integer diffInActualDates = diffInDefaultDates;
                        if(cartItem.Start_Date__c != null && cartItem.End_Date__c != null){
                            diffInActualDates = cartItem.Start_Date__c.daysBetween(cartItem.End_Date__c);
                        }
                        System.debug('SSCartHelper: updatePriceOnCartItems: diffInActualDates: '+diffInActualDates);
                        cartItem.ccrz__SubAmount__c =  cartItem.ccrz__SubAmount__c * (diffInActualDates / diffInDefaultDates);
                    }  
                }
                System.debug('SSCartHelper: updatePriceOnCartItems: subAmount: '+cartItem.ccrz__SubAmount__c);
                cartItem.ccrz__Price__c = cartItem.ccrz__SubAmount__c;
                System.debug('SSCartHelper: updatePriceOnCartItems: price: '+cartItem.ccrz__Price__c);
                priceToUpdateCartItems.add(cartItem);
            }
            update priceToUpdateCartItems;
        }
        
    }
    
    global static List<SSCCProductModel> getAllDateUpdatedProdModels(List<SSCCProductModel> products, 
                                                                   Integer evalTerm){
        for(SSCCProductModel product: products){
            product.startDate = Date.today();
            product.endDate = product.startDate.addDays(evalTerm);
            if(product.childComponents != null && product.childComponents.size() > 0){
                product.childComponents = getAllDateUpdatedProdModels(product.childComponents, evalTerm);
            }
        }
        return products;
    }
        
    global static List<SSCCProductModel> getAllCartItemsFromRequest(List<SSCCProductModel> products, List<SSCCProductModel> models, 
                                                                   String parentSKU, String rootSKU){
        for(SSCCProductModel product: products){
            product.parentSKU = parentSKU;
            product.rootSKU = rootSKU;
            models.add(product);
            if(product.childComponents != null && product.childComponents.size() > 0){
                models = getAllCartItemsFromRequest(product.childComponents, models, product.sku, rootSKU == null ? product.sku : rootSKU);
            }
        }
        return models;
    }
    
    global static List<SSCartItemModel> getAllCartItemsFromNestedLists(List<SSCartItemModel> cartItems, List<SSCartItemModel> models){
        for(SSCartItemModel product: cartItems){
            List<SSCartItemModel> localList = new List<SSCartItemModel>();
            if(product.selectedBundleComponentList != null && product.selectedBundleComponentList.size() > 0){
                localList.addAll(product.selectedBundleComponentList);
            }
            product.selectedBundleComponentList = new List<SSCartItemModel>();
            models.add(product);
            if(localList.size() > 0){
                models = getAllCartItemsFromNestedLists(localList, models);
            }
        }
        return models;
    }
    
    global static void updateSSProdModel(SSCCProductModel child, Entitlement ent, Date startDate, Date endDate){
        child.sku = ent.Product__r.Eval_Product_Code__c;
        child.productId = ent.Product__c;
        child.quantity = Integer.valueOf(ent.Quantity__c);
        if(String.isNotBlank(ent.Eval_Product__r.Parent_SKU__c)){
            child.parentSKU = ent.Eval_Product__r.Parent_SKU__c;
        }
        child.startDate = startDate != null ? startDate : ent.StartDate;
        child.endDate = endDate != null ?  endDate : ent.EndDate;
    }
    
    global static List<SSCCProductModel> convertProdModelsToHierarchy(List<Entitlement> entitlements,
                                                  Map<String, String> skuToId, Date startDate, Date endDate){
        Map<String, SSCCProductModel> idToProdModel = new Map<String, SSCCProductModel>();
        for(Entitlement entitlement: entitlements){
            SSCCProductModel child;
            if(idToProdModel.containsKey(entitlement.Product__c)){
                child = idToProdModel.get(entitlement.Product__c);
                updateSSProdModel(child, entitlement, startDate, endDate);
            }
            else{
                child = new SSCCProductModel();
                updateSSProdModel(child, entitlement, startDate, endDate);
                idToProdModel.put(entitlement.Product__c, child);
            }
            
            SSCCProductModel parent;
            if(String.isNotBlank(entitlement.Eval_Product__r.Parent_SKU__c)){
                String parentId = skuToId.get(entitlement.Eval_Product__r.Parent_SKU__c);
                if(String.isNotBlank(parentId)){
                    if(idToProdModel.containsKey(parentId)){
                        parent = idToProdModel.get(parentId);
                    }
                    else{
                        parent = new SSCCProductModel();
                        parent.sku = entitlement.Eval_Product__r.Parent_SKU__c;
                        parent.productId = parentId;
                        idToProdModel.put(parentId,parent);
                    }
                    if(parent.childComponents == null){
                        parent.childComponents = new List<SSCCProductModel>();
                    }
                    parent.childComponents.add(child);
                }
            }
        }
        
        List<SSCCProductModel> finalData = new List<SSCCProductModel>(); 
        for(SSCCProductModel data : idToProdModel.values()){
            if(data.parentSKU == null){
               finalData.add(data);
            }
        }
        return finalData;
    }
    
    global static List<SSCCProductModel> getAllCCProductModelFromCartItems(List<SSCCProductModel> products, List<SSCartItemModel> cartItems,
                                                                          Date startDate, Date endDate){
        for(SSCartItemModel cartItem: cartItems){
            SSCCProductModel prodModel = new SSCCProductModel();
            prodModel.sku = cartItem.productSku;
            prodModel.quantity = Integer.valueOf(cartItem.quantity);
            prodModel.productType = cartItem.productType;
            prodModel.passThruConfig = cartItem.passThruConfig;
            prodModel.productConfig = cartItem.productConfig;
            prodModel.tenantId = cartItem.tenantId;
            prodModel.amendedAssetId = cartItem.amendedAssetId;
            prodModel.amendedSubscriptionId = cartItem.amendedSubscriptionId;
            if(startDate != null){
                prodModel.startDate = startDate;
            }else{
                prodModel.startDate = cartItem.startDate;
            }
            if(endDate != null){
                prodModel.endDate = endDate;
            }else{
                prodModel.endDate = cartItem.endDate;
            }
            if(cartItem.selectedBundleComponentList != null && cartItem.selectedBundleComponentList.size() > 0){
                prodModel.childComponents = new List<SSCCProductModel>();
                prodModel.childComponents = getAllCCProductModelFromCartItems(prodModel.childComponents, cartItem.selectedBundleComponentList,
                                                                             startDate, endDate);
            }
            products.add(prodModel);  
        }
        return products;
    }
    
    global static List<SSCartItemModel> getAllCartItemModelsFromRequest(List<SSCCProductModel> products, List<SSCartItemModel> cartItems,
                                                                String cartId, String rootSKU, String parentSKU){
        for(SSCCProductModel product: products){
            SSCartItemModel cartItem = new SSCartItemModel();
            cartItem.productSku = product.sku;
            cartItem.quantity = product.quantity;
            cartItem.productType = product.productType;
            cartItem.isTrial = false;
            cartItem.passThruConfig = product.passThruConfig;
            cartItem.productConfig = product.productConfig;
            cartItem.tenantId = product.tenantId;
            cartItem.amendedAssetId = product.amendedAssetId;
            cartItem.amendedSubscriptionId = product.amendedSubscriptionId;
            if(String.isNotBlank(cartId)){
                cartItem.cartId = cartId;
            }
            if(String.isNotBlank(rootSKU)){
                cartItem.rootSKU = rootSKU;
            }
            if(String.isNotBlank(parentSKU)){
                cartItem.parentSKU = parentSKU;
            }
            cartItem.startDate = product.startDate;
            cartItem.endDate = product.endDate;
            System.debug('SSCartAddToService: createCart: cartItem ' + cartItem);
            if(product.childComponents != null && product.childComponents.size() > 0){
                cartItem.isBundle = true;
                cartItem.selectedBundleComponentList = new List<SSCartItemModel>();
                String rootSKULocal = rootSKU;
                if(String.isBlank(rootSKULocal)){
                    rootSKULocal = product.sku;
                }
                cartItem.selectedBundleComponentList = getAllCartItemModelsFromRequest(product.childComponents, cartItem.selectedBundleComponentList, cartId,
                                                                                      rootSKULocal, product.sku);
            }
            cartItems.add(cartItem);  
        }
        return cartItems;
    }
}