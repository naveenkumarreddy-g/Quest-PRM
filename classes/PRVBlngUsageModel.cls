global without sharing class PRVBlngUsageModel extends SSBaseModel{
	@AuraEnabled
    global String id {set; get;}
    @AuraEnabled
    global String matchingId {set; get;}
    @AuraEnabled
    global Double quantity {set; get;}
    @AuraEnabled
    global String unitOfMeasure {set; get;}
    @AuraEnabled
    global DateTime startDateTime {set; get;}
    @AuraEnabled
    global DateTime endDateTime {set; get;}
    @AuraEnabled
    global String usageUrl {set; get;}
    @AuraEnabled
    global String usageSummaryUrl {set; get;}
    @AuraEnabled
    global String usageSummaryId {set; get;}
    @AuraEnabled
    global String tenantId {set; get;}
    @AuraEnabled
    global String serialNumber {set; get;}
    @AuraEnabled
    global String sku {set; get;}
    @AuraEnabled
    global String timsLicenseNumber {set; get;}
    
   
       
    global PRVBlngUsageModel(){
        
    }
    
    global PRVBlngUsageModel(blng__Usage__c usage){
        this.id = usage.Id;
        this.quantity = usage.blng__Quantity__c;
        this.matchingId = usage.blng__MatchingId__c;
        this.startDateTime = usage.blng__StartDateTime__c;
        this.endDateTime = usage.blng__EndDateTime__c;
        this.usageUrl = SSUtil.getSObjectUrl(usage.Id);
        this.usageSummaryId = usage.blng__UsageSummary__c;
        this.usageSummaryUrl = SSUtil.getSObjectUrl(usage.blng__UsageSummary__c);
    }
    
}