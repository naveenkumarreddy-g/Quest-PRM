global class SSProductPricingModal {

    global class RequestModel extends SSBaseModel{
        global String xRefId {set; get;}
        global String id {set; get;}
        global String currencyCode {set; get;}
        global String sku {set; get;}
        global String searchTerm {set; get;}
        global Boolean skipPricing {set; get;}
    }

    global class ResponseModel extends SSBaseModel{
        global String xRefId {set; get;}
        global List<SSErrorModel> errors {set; get;}
        global List<SSProductModal> result {set; get;}
    }

    global class SSProductModal {

        global String status {set; get;}
        global String productSKU {set; get;}
        global String productName {set; get;}
        global String productDescription {set; get;}
        global String productId {set; get;}
        global String productFamily {set; get;}
        global String questProductFamily {set; get;}
        global String productType {set; get;}
        global String productGroup {set; get;}
        global String segment {set; get;}
        global String productBusinessUnit {set; get;}
        global String productSolutionArea {set; get;}
        global String deliveryMethod {set; get;}
        global String unitOfMeasure {set; get;}
        global Boolean isBundledProduct {set; get;}
        global Boolean taxable {set; get;}
        global String chargeType {set; get;}
        global String subscriptionPricing {set; get;}
        global Decimal subscriptionTerm {set; get;}
        global String subscriptionType {set; get;}
        global String billingType {set; get;}
        global Boolean tieredPricing {set; get;}
        global List<SSProductPriceModal> price{get;set;}
        global String entitlementProductId {set; get;}
        global String country {set; get;}
        global List<SSProductModal> components{get;set;}

        global SSProductModal(){}
        global SSProductModal(Product2 productObj){
            this.status = productObj.Status__c;
            this.productSKU = productObj.ProductCode;
            this.productName = productObj.Name;
            this.productDescription = productObj.Description;
            this.productId = productObj.Id;
            this.productFamily = productObj.Product_Family__c;
            this.questProductFamily = productObj.Product_Family__c;
            this.productType = productObj.Product_Type__c;
            this.productGroup = productObj.Product_Group__c;
            this.segment = productObj.Segment__c;
            this.productBusinessUnit = productObj.Product_Business_Unit__c;
            this.productSolutionArea = productObj.Product_Solution_Area__c;
            this.deliveryMethod = productObj.Delivery_Method__c;
            this.unitOfMeasure = productObj.QuantityUnitOfMeasure;
            this.isBundledProduct = productObj.CPQ_Bundle_Only__c;
            this.taxable = productObj.SBQQ__Taxable__c;
            this.chargeType = productObj.SBQQ__ChargeType__c;
            this.subscriptionPricing = productObj.SBQQ__SubscriptionPricing__c;
            this.subscriptionTerm = productObj.SBQQ__SubscriptionTerm__c;
            this.subscriptionType = productObj.SBQQ__SubscriptionType__c;
            this.billingType = productObj.SBQQ__BillingType__c;
            this.entitlementProductId = productObj.Entitlement_Product_Code__c ;
        }
       
    }

    global class SSProductPriceModal {
        global String currencyCode {set; get;}
        global Double listPrice {set; get;}
        global List<SSTierPriceModal> tierPriceList{get;set;}
        global String priceBookEntryId {set; get;}
        global String priceBookId {set; get;}  
        
        global SSProductPriceModal(){}
        global SSProductPriceModal(PricebookEntry pbEntry){
            this.currencyCode = pbEntry.CurrencyIsoCode;
            this.listPrice = pbEntry.UnitPrice;
            this.priceBookEntryId = pbEntry.Id;
            this.priceBookId = pbEntry.Pricebook2Id;
        }
    }

    global class SSTierPriceModal {
        global String tierDescription {set; get;}
        global String tierAttribute {set; get;}
        global Double minQuantity {set; get;}
        global Double maxQuantity {set; get;}
        global Double listPrice {set; get;}
    }
    
}