global class SSCCProductModel {
    //core attributes
    @AuraEnabled
    global String productId {set; get;}
    @AuraEnabled
    global String sku {set; get;}
    @AuraEnabled
    global String name {set; get;}
    @AuraEnabled
    global String productType {set; get;}
    @AuraEnabled
    global String productConfig {set; get;}
    @AuraEnabled
    global Integer quantity {set; get;}
    @AuraEnabled
    global String passThruConfig {set; get;}
    @AuraEnabled
    global String tenantId {set; get;}
    @AuraEnabled
    global String serialNumber {set; get;}
    @AuraEnabled
    global Date startDate {set; get;}
    @AuraEnabled
    global Date endDate {set; get;}
    @AuraEnabled
    global String cartItemType {set; get;}
    @AuraEnabled
    global Boolean isBundle {set; get;}
    @AuraEnabled
    global String amendedAssetId {set; get;}
    @AuraEnabled
    global String amendedSubscriptionId {set; get;}
    @AuraEnabled
    global List<SSCCProductModel> childComponents {set; get;}
    @AuraEnabled
    global String parentSKU {set; get;}
    @AuraEnabled
    global String rootSKU {set; get;}
    @AuraEnabled
    global String evalProductId {set; get;}
}