global class SSCCSubscriptionModel {
    global String subscriptionId {set; get;}
    global String subscriptionUrl {set; get;}
    global String subscriptionNumber {set; get;}
    global DateTime subscriptionStartDate {set; get;}
    global DateTime subscriptionEndDate {set; get;}
    global String productSKU {set; get;}
    global String productShortDescription {set; get;}
    global String productLongDescription {set; get;}
    global String productName {set; get;}
    global String productType {set; get;}
    global Integer quantity {set; get;}
    global String unitOfMeasure {set; get;}
    global SSAccountModel salesAccount { set; get; }
    global String billToAccountName { set; get; }
    global SSContactModel contact { set; get; }
    global PRVEntitlementModel tenant {set; get;}

    global SSCCSubscriptionModel(){}
    
    global SSCCSubscriptionModel(ccrz__E_Subscription__c  subscription){
        this.subscriptionId = subscription.Id;
        this.subscriptionNumber = subscription.Name;
        this.subscriptionStartDate = subscription.ccrz__SubscriptionStartDate__c;
        this.subscriptionEndDate = subscription.ccrz__InstallmentLastDate__c;
        this.productSKU = subscription.ccrz__SubscriptionProduct__r.ccrz__SKU__c;
        if(String.isNotBlank(subscription.ccrz__SubscriptionProduct__r.ccrz__ShortDesc__c)){
            this.productShortDescription = subscription.ccrz__SubscriptionProduct__r.ccrz__ShortDesc__c;
        }else{
            this.productShortDescription = subscription.ccrz__SubscriptionProduct__r.ccrz__ShortDescRT__c;
		}
        if(String.isNotBlank(subscription.ccrz__SubscriptionProduct__r.ccrz__LongDesc__c)){
            this.productLongDescription = subscription.ccrz__SubscriptionProduct__r.ccrz__LongDesc__c;
        }else{
            this.productLongDescription = subscription.ccrz__SubscriptionProduct__r.ccrz__LongDescRT__c;
		}
        this.productName = subscription.ccrz__SubscriptionProduct__r.Name;
        this.productType = subscription.ccrz__SubscriptionProduct__r.ccrz__ProductType__c;
        this.quantity = Integer.valueOf(subscription.ccrz__Quantity__c);
        this.unitOfMeasure = subscription.ccrz__SubscriptionProduct__r.ccrz__UnitOfMeasure__c;
        this.subscriptionUrl = SSUtil.getSObjectUrl(subscription.Id);
        
        if(String.isNotBlank(subscription.ccrz__Account__c)){
            if(String.isNotBlank(subscription.ccrz__Account__r.Bill_to_Customer_Name__c)){
                this.billToAccountName = subscription.ccrz__Account__r.Bill_to_Customer_Name__c;
            }
            SSAccountModel salesAccount = new SSAccountModel();
            salesAccount.accountId = subscription.ccrz__Account__c;
            salesAccount.accountURL = SSUtil.getSObjectUrl(subscription.ccrz__Account__c);
            salesAccount.accountName = subscription.ccrz__Account__r.Name;
            SSAddressModel address = new SSAddressModel();
            address.streetAddress = subscription.ccrz__Account__r.Street__c;
            address.city = subscription.ccrz__Account__r.City__c;
            address.stateProvince = subscription.ccrz__Account__r.State__r.Name;
            address.country = subscription.ccrz__Account__r.Country__r.Name;
            address.postalCode = subscription.ccrz__Account__r.Zip_Postal_Code__c;
            salesAccount.address = address;
            this.salesAccount = salesAccount;
            
            if(String.isNotBlank(subscription.ccrz__Account__r.blng__BillToContact__c)){
                //this.contact = new SSContactModel(subscription.ccrz__Account__r.blng__BillToContact__r);
            }
        }
    }
    
}