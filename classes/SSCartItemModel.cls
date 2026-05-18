global class SSCartItemModel {
    
    @AuraEnabled
	global String cartItemId;
    @AuraEnabled
	global String cartItemNumber;
    @AuraEnabled
	global String cartItemType;
 
    @AuraEnabled
	global String productSku;
    @AuraEnabled
	global String productId;
    @AuraEnabled
	global String productName;
    @AuraEnabled
	global String productShortDescription;
    @AuraEnabled
	global String productLongDescription;
    @AuraEnabled
	global String productType;
    @AuraEnabled
	global String taxCode;


    @AuraEnabled
	global String cartId;
    @AuraEnabled
	global String encryptedCartId;
    @AuraEnabled
	global String parentProductId;
    @AuraEnabled
	global String parentSourceProductId;
    @AuraEnabled
	global Boolean isTrial;
    @AuraEnabled
	global Decimal trialLength;
    @AuraEnabled
	global String category;


    @AuraEnabled
	global Decimal quantity;
    @AuraEnabled
	global Decimal price;
    @AuraEnabled
	global String priceModifierType;
    @AuraEnabled
	global String pricingType;
    @AuraEnabled
	global String chargeType;

    @AuraEnabled
	global String cartItemLabel;
    @AuraEnabled
	global Decimal cartItemTotal;
    @AuraEnabled
	global Decimal originalItemPrice;
    @AuraEnabled
	global Decimal originalQuantity;

    //coupon related attributes
    @AuraEnabled
	global String couponId;
    @AuraEnabled
	global String couponCode;
    @AuraEnabled
	global String couponType;
    @AuraEnabled
	global String couponMessage;
    @AuraEnabled
	global String couponShortDescription;
    @AuraEnabled
	global String couponLongDescription;
    @AuraEnabled
	global String couponPurpose;
    
    //subscription related attributes
    @AuraEnabled
	global Boolean isSubscription;
    @AuraEnabled
	global String subProdTermId;
    @AuraEnabled
	global String subscriptionTermType;
    @AuraEnabled
	global Decimal subscriptionDuration;
    @AuraEnabled
	global Decimal subscriptionFrequency;
    @AuraEnabled
	global String subscriptionTermId;
    @AuraEnabled
	global Decimal subscriptionTerm;
    @AuraEnabled
	global String subscriptionPricing;
    @AuraEnabled
	global String subscriptionType;
    
    @AuraEnabled
	global String uom;

    //totals
    @AuraEnabled
	global Decimal absoluteDiscount;
    @AuraEnabled
	global Decimal percentageDiscount;
    @AuraEnabled
	global Decimal adjustmentAmount;
    @AuraEnabled
	global Decimal subAmount;
    @AuraEnabled
	global Decimal taxAmount;
    @AuraEnabled
	global Decimal taxPercentage;
        
    //Billing details
    @AuraEnabled
	global String billingProductId;
    //Billing details
    @AuraEnabled
	global String entitlementProductId;
    
    //Bundle attributes
    @AuraEnabled
	global String bundleProductDescription;
    @AuraEnabled
	global String bundleProductSKU;
    
  //  @AuraEnabled
	//global List<MktpBundleChildComponentModel> bundleChildComponents;
    
    //Tier description
    @AuraEnabled
	global String tierDescription;
    @AuraEnabled
	global Boolean isTierPriced;
    @AuraEnabled
	global Boolean isADCPriced;

    @AuraEnabled
    global List<SSCartItemModel> selectedBundleComponentList;

    @AuraEnabled
	global String productInstanceRegion;
    @AuraEnabled
	global String isPrimaryProduct;
    @AuraEnabled
    global Date startDate;
    @AuraEnabled
    global Date endDate;
    @AuraEnabled
	global String rootSKU;
    @AuraEnabled
	global String parentSKU;
    @AuraEnabled
	global Boolean isBundle;
    @AuraEnabled
	global String currencyISOCode;
    @AuraEnabled
    global String sourceProductId;
    @AuraEnabled
    global Decimal installmentCount;
    @AuraEnabled
    global String billingFrequency;
    @AuraEnabled
    global String amendedAssetId {set; get;}
    @AuraEnabled
    global String amendedSubscriptionId {set; get;}
    
    @AuraEnabled
    global String productConfig {set; get;}
    @AuraEnabled
    global String passThruConfig {set; get;}
    @AuraEnabled
    global String tenantId {set; get;}
    
    global SSCartItemModel(){}
        
    global SSCartItemModel(ccrz__E_CartItem__c cartItem){
        this.subAmount = cartItem.ccrz__SubAmount__c;
        this.productSku = cartItem.ccrz__Product__r.ccrz__SKU__c;
        this.productShortDescription = cartItem.ccrz__Product__r.ccrz__ShortDesc__c;
        this.quantity = cartItem.ccrz__Quantity__c;
        this.productType = cartItem.ccrz__ProductType__c;
        this.productName = cartItem.ccrz__Product__r.Name;
        this.productId = cartItem.ccrz__Product__c;
        this.price = cartItem.ccrz__Price__c;
        this.chargeType = cartItem.ccrz__Product__r.Source_Product__r.SBQQ__ChargeType__c;
        this.subscriptionPricing = cartItem.ccrz__Product__r.Source_Product__r.SBQQ__SubscriptionPricing__c;
        this.subscriptionTerm = cartItem.ccrz__Product__r.Source_Product__r.SBQQ__SubscriptionTerm__c;
        this.subscriptionType = cartItem.ccrz__Product__r.Source_Product__r.SBQQ__SubscriptionType__c;
        this.cartItemNumber = cartItem.Name;
        this.cartItemId = cartItem.Id;
        this.startDate = cartItem.Start_Date__c;
        this.endDate = cartItem.End_Date__c;
    }
    
    global void addBundleComponent(SSCartItemModel child){
        if(this.selectedBundleComponentList == null){
            this.selectedBundleComponentList = new List<SSCartItemModel>();
        }
        if(!this.selectedBundleComponentList.contains(child)){
            this.selectedBundleComponentList.add(child);
        }
    }
}