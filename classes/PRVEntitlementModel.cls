global class PRVEntitlementModel extends SSBaseModel {
    global String xRefId { set; get; }
    global String eventType { set; get; }
    global String tenantId { set; get; }
    global String serialNumber { set; get; }
    global String businessUnit { set; get; }
    global String productGroup { set; get; }
    global SSAccountModel salesAccount { set; get; }
    global List<SSContactModel> contacts { set; get; }
    global String entitlementGroupId { set; get; }
    global Double versionNumber { set; get; }
    global String opportunityId { set; get; }
    global List<SSEntitlement> entitlements { set; get; }
    global SSEntitlement entitlement { set; get; }
    global String supportType { set; get; }
    
    global String provisioningStatus { set; get; }
    global String errorType { set; get; }
    global String responseMessage { set; get; }
    global String instanceUrl { set; get; }
    global Date processedDate { set; get; }
    global String region { set; get; }
    
    global List<EntitlementErrors> errors { set; get; }

    global class SSEntitlement extends SSEntitlementModel {
        global String entitlementName { set; get; }
        global String sku { set; get; }
        global String productName { set; get; }
        global String startDate { set; get; }
        global String endDate { set; get; }
        global String sourcePlatform { set; get; }
        global List<SSEntitlementProductLicenseFeatures> licenseFeatures { set; get; }
        global List<SSEntitlement> addOnEntitlements { set; get; }
    	global List<SSEntitlement> relatedEntitlements { set; get; }
        global List<SSEntitlement> supportEntitlements { set; get; }
        
        global String responseRecord {set; get;}
        global String businessUnit {set; get;}
        global String entitlementUrl {set; get;}
        global String responseRecordUrl {set; get;}
        
        global String ccSubscription {set; get;}
        global String ccSubscriptionUrl {set; get;}
        global String evalRequest {set; get;}
        global String evalRequestId {set; get;}
        global String evalRequestUrl {set; get;}
        global Double quantity {set; get;}
        global Boolean isMigrated {set; get;}
        global String transactionSource {set; get;}
        global String opportunity {set; get;}
        global String opportunityUrl {set; get;}
        global String salesOrder {set; get;}
        global String salesOrderUrl {set; get;}
        global String salesOrderItem {set; get;}
        global String salesOrderItemUrl {set; get;}
        global String subscription {set; get;}
        global String subscriptionUrl {set; get;}
        global String subscriptionId {set; get;}
        global String asset {set; get;}
        global String assetUrl {set; get;}
        global String quoteType {set; get;}
        global String quote {set; get;}
        global String quoteUrl {set; get;}
        global String quoteLine {set; get;}
        global String quoteLineUrl {set; get;}
        global String provisioningStatus {set; get;}
        global String supportType {set; get;}
        global String zuoraAccountId {set; get;}
        global String zuoraInitialSubscriptionId {set; get;}
        global String zuoraSubscriptionName {set; get;}
        global String legacySiebelAssetNumber { set; get; }
        global Boolean timsFulfillmentRequired { set; get; }
        global String siebelAssetProduct {set; get;}
        global String siebelRowId {set; get;}
    	global Boolean isAutoRegistration { set; get; }
    	global String productDescription { set; get; }
        
    	global Integer maxNoOfEvalExtensionsAllowed { set; get; }
    	global Integer noOfEvalExtensionsDone { set; get; }
    }
    global class SSEntitlementProductLicenseFeatures {
        global Integer quantity { get; set; }
        global String unitOfMeasure { get; set; }
    }
    
    global class EntitlementErrors{
        global String code { get; set; }
        global String source { get; set; }
        global String data { get; set; }
        global String description { get; set; }
        global String entitlementId { get; set; }
    }
    
    global virtual class SSEntitlementModel {
        global Boolean isMigrated {set; get;}
        global Boolean isTrial {set; get;}
        global Date activationDate {set; get;}
        global Double versionNumber {set; get;}
        global String contractAction {set; get;}
        global String entitlementGroupId {set; get;}
        global String entitlementId {set; get;}
        global String eventType {set; get;}
        global String fulfillmentError {set; get;}
        global String instanceUrl {set; get;}
        global String licenseType {set; get;}
        global String passThruConfig {set; get;}
        global String productConfiguration {set; get;}
        global String productId {set; get;}
        global String productType {set; get;}
        global String typeOfSKU {set; get;}
        global String serialNumber {set; get;}
        global String status {set; get;}
        global String supportLevel {set; get;}
        global String supportType {set; get;}
        global String tenantId {set; get;}
        global String timsLicenseNumber {set; get;}
        global Map<String, String> licenseConfig {set; get;}
        global String transactionSource {set; get;}
    	global List<SSContactModel> contacts { set; get; }
        global String chargeType {set; get;}
        global Boolean isOnboardingCompleted {set; get;}
    }
    
    global class SSEntitlementProductConfiguration {
        global String region { get; set; }
    }

    
    global class CustomObjectModel extends SSEntitlementModel {
        global String relatedEntitlement {set; get;}
        global String ccSubscriptionId {set; get;}
        global String salesOrderId {set; get;}
        global String contractId {set; get;}
        global String assetId {set; get;}
        global String cpqSubscriptionId {set; get;}
        global String opportunityId {set; get;}
        global Date startDate {set; get;}
        global Date endDate {set; get;}
        global String unitOfMeasure {set; get;}
        global Integer quantity {set; get;}
        global String fulfillmentStatus {set; get;}
        global String licenseConfig {set; get;}
        global String accountId {set; get;} 
        global String parentAccountId {set; get;}
        global String entType {set; get;}
        global Boolean isMigrated {set; get;}
        global String evalRequestId {set; get;}
    }
}