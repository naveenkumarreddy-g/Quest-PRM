global without sharing class SSCartService {
    
    global static SSCartModel addProducts(String storefront,String userLocale, String cartName,
                                            List<SSCartItemModel> cartItems,
                                          String contactAddressId, String contactId,
                                         String transactionSource, String accountName, String accountId)
    {
        return addProducts(storefront, userLocale, null,  cartName,cartItems,
                                           contactAddressId,  contactId,
                                          transactionSource,  accountName, accountId);
    }
	/*
     * Method to add selected Products to the Cart
     */ 
    global static SSCartModel addProducts(String storefront,String userLocale, String userCurrency, String cartName,
                                            List<SSCartItemModel> cartItems,
                                          String contactAddressId, String contactId,
                                         String transactionSource, String accountName, String accountId)
    {
        System.debug('SSCartService: addProducts: enter ' + cartItems);
        SSCartModel cartModel = new SSCartModel();
        try
        {
            String cartId ;
            if(!cartItems.Isempty())
            {
                for(SSCartItemModel cartItem: cartItems){
                    if(String.isBlank(cartId) && String.isNotBlank(cartItem.cartId)){
                        cartId = cartItem.cartId; // If the Cart ID already exists
                        break;
                    }
                }
                List<ccrz__E_Cart__c> carts = [SELECT Id, ccrz__EncryptedId__c FROM ccrz__E_Cart__c WHERE Id =: cartId];
                if(carts.size() > 0){
                    cartId = carts.get(0).ccrz__EncryptedId__c;
                }
            }
            System.debug('SSCartService: addProducts: cartId ' + cartId);
            if(String.IsBlank(cartId))
            {
                cartModel =  SSCartManager.createCart(storefront,userLocale, userCurrency, cartName, contactAddressId) ;
                System.debug('SSCartService: addProducts: created cart ' + cartModel);
                cartId = cartModel.cartId;
                System.debug('SSCartService: addProducts: cartId ' + cartId);
            }
            System.debug('SSCartService: addProducts: checking if cartItems is empty ' + cartItems);
            
            System.debug('Update cart with contact: '+contactId);
            ccrz__E_Cart__c cart = SSCartHelper.getCartByEncryptedId(cartId);
            cart.Transaction_Source__c = transactionSource;
            cart.Account_Name__c = accountName;
            if(String.isNotBlank(contactId)){
                cart.ccrz__Contact__c = contactId;
            }
            if(String.isNotBlank(accountId)){
                cart.ccrz__Account__c = accountId;
            }
            update cart;
            
            if(!cartItems.Isempty())
            {
                System.debug('SSCartService: addProducts: product type ~~~~~~ ' + cartItems[0].productType);
                system.debug('SSCartService addProducts product' + cartItems[0]);
                SSCartManager.addProductsToCart(cartId,  cartItems);
            }
                cartModel = SSCartHelper.getCart(null, cartId, true);
                system.debug('SSCartService: addProducts'+cartModel.cartId);
                system.debug('SSCartService: addProducts: FINAL JSON CART'+json.serialize(cartModel));
                system.debug('SSCartService: addProducts: FINAL CART'+cartModel);
            
                cartModel.setStatus(true);
        }
        catch (Exception ex) {
            System.debug('SSCartService: addProducts: Exception ' + ex.getMessage()+'line no. exception'+ex.getLineNumber());
            cartModel.setErrorMessage(ex.getMessage());
            cartModel.setStatus(false);
            throw new SSCartException(SSCartException.EXCEPTION_ADD_TO_CART);
        }
        return cartModel; 
    }
}