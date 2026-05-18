global without sharing class SSCartModel extends SSBaseModel {
	
    @AuraEnabled
    global String encryptedCartId;
    @AuraEnabled
    global String cartId;
    @AuraEnabled
    global String cartURL;
    @AuraEnabled
    global String id;
    @AuraEnabled
    global String storefront;    
    @AuraEnabled
    global String cartNumber;    
    @AuraEnabled
    global String cartStatus;
    @AuraEnabled
    global Boolean status;
    @AuraEnabled
    global Boolean activeCart;
    @AuraEnabled
    global String cartType;
    @AuraEnabled
    global String transactionType;
    @AuraEnabled
    global String locale;
    @AuraEnabled
    global String country;    
    @AuraEnabled
    global String vatNumber;
    @AuraEnabled
    global String taxCode;
    
    @AuraEnabled
    global String accountId;
    @AuraEnabled
    global String contactId;
    @AuraEnabled
    global String userId;

    @AuraEnabled
    global String opportunityId;    
	@AuraEnabled
    global Boolean quoteRequested;
	@AuraEnabled
    global String quoteId;

    @AuraEnabled
    global String paymentMethod;
    @AuraEnabled
    global String currencyCode;
    @AuraEnabled
    global Decimal totalAmount;
    @AuraEnabled
    global Decimal subTotalAmount;
    @AuraEnabled
    global Decimal adjustmentAmount;
    @AuraEnabled
    global String adjustmentReason;
    @AuraEnabled
    global Decimal taxAmount;
    @AuraEnabled
    global Boolean taxExemptFlag;
    @AuraEnabled
    global Decimal taxSubtotalAmount;
    @AuraEnabled
    global Decimal taxPercentage;
    @AuraEnabled
    global Decimal totalDiscount;
    @AuraEnabled
    global Decimal totalQuantiy;
    @AuraEnabled
    global Decimal totalSurcharge;

    @AuraEnabled
    global String ccPaymentTransactionReference;
    @AuraEnabled
    global String poNumber;

    @AuraEnabled
    global String billTo;
    @AuraEnabled
    global String buyerCompanyName;
    @AuraEnabled
    global String buyerEmail;
    @AuraEnabled
    global String buyerFirstName;
    @AuraEnabled
    global String buyerLastName;
    @AuraEnabled
    global String buyerMobile;
    @AuraEnabled
    global String buyerPhone;

    
    @AuraEnabled
    global String docuSignStatus;

    @AuraEnabled
    global Boolean sentForPO;
    @AuraEnabled
    global Date sentForPODate;
    
    @AuraEnabled
    global String dealReferralCode;
	@AuraEnabled
    global String campaignCode;
	
    @AuraEnabled
    global Boolean isAbandoned;
	@AuraEnabled
    global String parentCartId;
    
    @AuraEnabled
    global String portalUserName;
    
    @AuraEnabled
    global List<SSCartItemModel> cartItems;
    
    @AuraEnabled
    global Boolean sendToDocuSign;

    @AuraEnabled
    global Boolean autoRenew;
    @AuraEnabled
    global SSAccountModel account;
    
    global SSCartModel(){
        
    }
    
    global SSCartModel(ccrz__E_Cart__c cart){
        this.status = true;
        this.encryptedCartId = cart.ccrz__EncryptedId__c;
        this.cartId = cart.Id;
        //this.id = cart.Id;
        this.cartURL = SSUtil.getSObjectUrl(cart.Id);
        this.transactionType = cart.Transaction_Source__c;
        this.totalAmount = cart.ccrz__TotalAmount__c;
        this.taxSubtotalAmount = cart.ccrz__TaxSubTotalAmount__c;
        this.taxPercentage = 0;
        this.subTotalAmount = cart.ccrz__SubtotalAmount__c;
        if(cart.ccrz__TaxAmount__c != null && this.subTotalAmount != null){
            try{
                this.taxPercentage = (cart.ccrz__TaxAmount__c * 100)/this.subTotalAmount;
                this.taxPercentage.setScale(1);
            }catch(Exception e){}
        }
        this.currencyCode = cart.ccrz__CurrencyISOCode__c;
        this.cartStatus = cart.ccrz__CartStatus__c;
        this.cartNumber = cart.Name;
    }
    
    global void addCartItem(ccrz__E_CartItem__c cartItem){
        if(this.cartItems == null){
            this.cartItems = new List<SSCartItemModel>();
        }
        this.cartItems.add(new SSCartItemModel(cartItem));
    }
    
    global void addCartItem(SSCartItemModel cartItem){
        if(this.cartItems == null){
            this.cartItems = new List<SSCartItemModel>();
        }
        this.cartItems.add(cartItem);
    }
    
}