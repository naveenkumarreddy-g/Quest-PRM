/**
 * Created by hmudunuri on 4/2/20.
 */

global with sharing Class SBTrialConversionModel {
    @AuraEnabled public String name {get;set;}
    @AuraEnabled public String id {get;set;}
    @AuraEnabled public String productId {get;set;}
    @AuraEnabled public String productCode {get;set;}
    @AuraEnabled public String productGroup {get;set;}
    @AuraEnabled public String productDescription {get;set;}
    @AuraEnabled public String productType {get;set;}
    @AuraEnabled public String serialNumber {get;set;}
    @AuraEnabled public String tenantId {get;set;}
    @AuraEnabled public String opportunityId {get;set;}
    @AuraEnabled public String accountId {get;set;}
    @AuraEnabled public String evalRequest {get;set;}
    @AuraEnabled public String evalRequestName {get;set;}
    @AuraEnabled public String evalRequestStatus {get;set;} 
    @AuraEnabled public String status {get;set;}
    @AuraEnabled public String entitlementGroupId {get;set;}
    @AuraEnabled public Date startDate {get;set;}
    @AuraEnabled public Date endDate {get;set;}
    @AuraEnabled public Integer quantity{get;set;}
    @AuraEnabled public Boolean selectedEntitlement{get;set;}
    @AuraEnabled public String email {get; set;}
    @AuraEnabled public String subscriptionId {get; set;}
    @AuraEnabled public String subscriptionName {get; set;}

    global Class EntitlementProductLicenseFeatures{
        @AuraEnabled public Integer workloads{get; set;}
        @AuraEnabled public Integer quantity {get; set;}
        @AuraEnabled public String unit_of_measure {get; set;}
    }

    global Class ConvertedEntitlements{
        public List<EntitlementWrapper> convertedEntitlements{get; set;}
    }

    global Class EntitlementWrapper{
        public String entitlementId {get; set;}
        public String sku {get; set;}
        public String productGroup {get; set;}
        public String cspId {get; set;}
        public String entGroupId {get; set;}
        public String tenantId {get; set;}
        public String instanceUrl {get; set;} 
        public String serialNumber {get; set;}
        public String email {get; set;}
    }

}