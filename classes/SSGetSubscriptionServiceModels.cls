global class SSGetSubscriptionServiceModels {

    global class ResponseModel extends SSBaseModel{
        global String xRefId {set; get;}
        global List<SubscriptionModel> subscriptions {set; get;}
    }
    
    global class SubscriptionBillingModel{
        
        global String chargeType {set; get;}
        global String invoiceGroup {set; get;}
        global String billingFrequency {set; get;}
        global String billingType {set; get;}
        global Double billedAmountWithoutTax {set; get;}
        global Double totalBillings {set; get;}
        global Double pendingBillingAmount {set; get;}
        global Double canceledBillingAmount {set; get;}
        global Double billedTax {set; get;}
        global Double billableUnitPrice {set; get;}
        global Double fullTermNetUnitPrice {set; get;}
        global Double overrideBillableUnitPrice {set; get;}
        global Double unitPrice {set; get;}
        global Double estimatedTax {set; get;}
        global Double listPrice {set; get;}
        global String priceSchedule {set; get;}
        global String priceScheduleURL {set; get;}
        global String priceScheduleName {set; get;}
        global DateTime lastBillingDate {set; get;}
        global DateTime nextBillingDate {set; get;}
        
        global SubscriptionBillingModel(){
            
        }
        
        global SubscriptionBillingModel(OrderItem orderItem){
            if(orderItem != null){
                this.invoiceGroup = orderItem.blng__InvoiceGrouping__c;
                this.billingFrequency = orderItem.SBQQ__BillingFrequency__c;
                this.billingType = orderItem.SBQQ__BillingType__c;
                this.chargeType = orderItem.SBQQ__ChargeType__c;
                this.billableUnitPrice = orderItem.blng__BillableUnitPrice__c;
                this.fullTermNetUnitPrice = orderItem.SBQQ__UnproratedNetPrice__c;
                this.overrideBillableUnitPrice = orderItem.blng__OverrideBillableUnitPrice__c;
                this.unitPrice = orderItem.UnitPrice;
                this.priceSchedule = orderItem.SBQQ__PriceSchedule__c;
                this.priceScheduleURL = SSUtil.getSObjectUrl(orderItem.SBQQ__PriceSchedule__c);
                this.priceScheduleName = orderItem.SBQQ__PriceSchedule__r.Name;
                this.estimatedTax = orderItem.SBQQ__TaxAmount__c;
                this.listPrice = orderItem.ListPrice;
                this.billedAmountWithoutTax = orderItem.blng__BilledAmountwithouttax__c;
                this.totalBillings = orderItem.blng__TotalBilling__c;
                this.pendingBillingAmount = orderItem.blng__PendingBillings__c;
                this.canceledBillingAmount = orderItem.blng__CanceledBillings__c;
                this.billedTax = orderItem.blng__BilledTax__c;
                this.nextBillingDate = orderItem.blng__NextBillingDate__c;
                this.lastBillingDate = orderItem.blng__LastChargeToDate__c;
            }
        }
        
    }
    
    global class SubscriptionModel{
        global String subscriptionNumber {set; get;}
        global String subscriptionUrl {set; get;}
        global String contractId {set; get;}
        global String contractNumber {set; get;}
        global String contractURL {set; get;}
        global String salesOrderNumber {set; get;}
        global String salesOrderURL {set; get;}
        global String salesOrderItemNumber {set; get;}
        global String salesOrderItemURL {set; get;}
        global DateTime subscriptionStartDate {set; get;}
        global DateTime subscriptionEndDate {set; get;}
        global Double quantity {set; get;}
        global String subscriptionType {set; get;}
        global String productSKU {set; get;}
        global String productShortDescription {set; get;}
        global String productName {set; get;}
        global String productType {set; get;}
        global String unitOfMeasure {set; get;}
        
        global List<PRVEntitlementModel.SSEntitlement> entitlements {set; get;}
        global List<SubscriptionModel> relatedSubscriptions {set; get;}
        
        
        global Decimal subscriptionTerm {set; get;}
        global String subscriptionPricing {set; get;}
        global DateTime nextChargeDate {set; get;}
        global SSAccountModel salesAccount {set; get;}
        global SSAccountModel distributorAccount {set; get;}
        global SSAccountModel resellerAccount {set; get;}
        global SSContactModel contact {set; get;}
        
        global String billToAccountName {set; get;}
        
        global SubscriptionBillingModel billing {set; get;}
        
        global List<SSSubscriptionInvoiceModel> invoices {set; get;}
        
        
        
        global SubscriptionModel(ccrz__E_Subscription__c ccSub){
            if(ccSub != null){
                this.subscriptionNumber = ccSub.Name;
                this.subscriptionUrl = SSUtil.getSObjectUrl(ccSub.Id);
                this.salesOrderNumber = ccSub.ccrz__CCOrder__r.Name;
                this.salesOrderURL = SSUtil.getSObjectUrl(ccSub.ccrz__CCOrder__c);
                this.salesOrderItemNumber = ccSub.ccrz__CCOrderItem__r.Name;
                this.salesOrderItemURL = SSUtil.getSObjectUrl(ccSub.ccrz__CCOrderItem__c);
                this.subscriptionStartDate = ccSub.ccrz__SubscriptionStartDate__c;
                this.subscriptionEndDate = ccSub.ccrz__OrderLastDate__c;
                if(this.subscriptionEndDate == null){
                    this.subscriptionEndDate = ccSub.ccrz__InstallmentLastDate__c;
                }
                this.quantity = ccSub.ccrz__Quantity__c;
                this.productSKU = ccSub.ccrz__SubscriptionProduct__r.ccrz__SKU__c;
                if(String.isNotBlank(ccSub.ccrz__SubscriptionProduct__r.ccrz__ShortDesc__c)){
                    this.productShortDescription = ccSub.ccrz__SubscriptionProduct__r.ccrz__ShortDesc__c;
                }else{
                    this.productShortDescription = ccSub.ccrz__SubscriptionProduct__r.ccrz__ShortDescRT__c;
                }
                this.productName = ccSub.ccrz__SubscriptionProduct__r.Name;
                this.productType = ccSub.ccrz__SubscriptionProduct__r.ccrz__ProductType__c;
                this.unitOfMeasure = ccSub.ccrz__SubscriptionProduct__r.ccrz__UnitOfMeasure__c;
            }
        }
        
        global SubscriptionModel(Entitlement ent){
            if(ent != null){
                this.subscriptionNumber = ent.Name;
                this.subscriptionUrl = SSUtil.getSObjectUrl(ent.Id);
                this.subscriptionStartDate = ent.StartDate;
                this.subscriptionEndDate = ent.EndDate;
                this.quantity = ent.Quantity__c;
                this.productSKU = ent.Product__r.ProductCode;
                this.productShortDescription = ent.Product__r.Description;
                this.productName = ent.Product__r.Name;
                this.productType = ent.Product__r.Product_Type2__c;
                this.unitOfMeasure = ent.Product__r.QuantityUnitOfMeasure;
            }
        }
        
        global SubscriptionModel(SBQQ__Subscription__c sbqqSub){
            if(sbqqSub != null){
                this.subscriptionNumber = sbqqSub.Name;
                this.subscriptionUrl = SSUtil.getSObjectUrl(sbqqSub.Id);
                this.contractNumber = sbqqSub.SBQQ__ContractNumber__c;
                this.contractId = sbqqSub.SBQQ__Contract__c;
                this.contractURL = SSUtil.getSObjectUrl(sbqqSub.SBQQ__Contract__c);
                this.salesOrderNumber = sbqqSub.SBQQ__OrderProduct__r.Order.OrderNumber;
                this.salesOrderURL = SSUtil.getSObjectUrl(sbqqSub.SBQQ__OrderProduct__r.OrderId);
                this.salesOrderItemNumber = String.valueOf(sbqqSub.SBQQ__OrderProduct__r.Order_Item_Number__c);
                this.salesOrderItemURL = SSUtil.getSObjectUrl(sbqqSub.SBQQ__OrderProduct__c);
                this.subscriptionStartDate = sbqqSub.SBQQ__StartDate__c;
                this.subscriptionEndDate = sbqqSub.SBQQ__EndDate__c;
                this.quantity = sbqqSub.SBQQ__Quantity__c;
                this.subscriptionType = sbqqSub.SBQQ__SubscriptionType__c;
                if(String.isNotBlank(sbqqSub.SBQQ__Product__r.StockKeepingUnit)){
                    this.productSKU = sbqqSub.SBQQ__Product__r.StockKeepingUnit;
                }else{
                    this.productSKU = sbqqSub.SBQQ__Product__r.Name;
                }
                this.productShortDescription = sbqqSub.SBQQ__Product__r.Description;
                this.productName = sbqqSub.SBQQ__Product__r.Name;
                this.productType = sbqqSub.SBQQ__Product__r.Product_Type2__c;
                this.unitOfMeasure = sbqqSub.SBQQ__Product__r.QuantityUnitOfMeasure;
                this.subscriptionTerm = sbqqSub.SBQQ__Product__r.SBQQ__SubscriptionTerm__c;
                this.subscriptionPricing = sbqqSub.SBQQ__Product__r.SBQQ__SubscriptionPricing__c;
                
                if(sbqqSub.SBQQ__QuoteLine__r.SBQQ__Quote__r.Bill_To_Account__r != null){
                    this.salesAccount = new SSAccountModel(sbqqSub.SBQQ__QuoteLine__r.SBQQ__Quote__r.Bill_To_Account__r);   
                }else if(sbqqSub.SBQQ__OrderProduct__r.Order.Bill_To_Account__r != null){
                    this.salesAccount = new SSAccountModel(sbqqSub.SBQQ__OrderProduct__r.Order.Bill_To_Account__r);   
                }
                if(sbqqSub.SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Partner__r != null){
                    this.distributorAccount = new SSAccountModel(sbqqSub.SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Partner__r);
                }   
                if(sbqqSub.SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Distributor__r != null){
                    this.resellerAccount = new SSAccountModel(sbqqSub.SBQQ__QuoteLine__r.SBQQ__Quote__r.SBQQ__Distributor__r);
                }            
                if(sbqqSub.SBQQ__QuoteLine__r.SBQQ__Quote__r.Bill_To_Contact__r != null){
                    this.contact = new SSContactModel(sbqqSub.SBQQ__QuoteLine__r.SBQQ__Quote__r.Bill_To_Contact__r);
                }else if(sbqqSub.SBQQ__OrderProduct__r.Order.Bill_To_Contact__r != null){
                    this.contact = new SSContactModel(sbqqSub.SBQQ__OrderProduct__r.Order.Bill_To_Contact__r);
                }
                if(sbqqSub.SBQQ__QuoteLine__r.SBQQ__Quote__r.Bill_To_Account_Name__c != null){
                    this.billToAccountName = sbqqSub.SBQQ__QuoteLine__r.SBQQ__Quote__r.Bill_To_Account_Name__c;
                }else if(sbqqSub.SBQQ__OrderProduct__r.Order.Bill_To_Account__r.Name != null){
                    this.billToAccountName = sbqqSub.SBQQ__OrderProduct__r.Order.Bill_To_Account__r.Name;
                }
                
                this.nextChargeDate = sbqqSub.SBQQ__OrderProduct__r.blng__NextChargeDate__c;
                
                if(sbqqSub.SBQQ__OrderProduct__r != null){
                    this.billing = new SubscriptionBillingModel(sbqqSub.SBQQ__OrderProduct__r);
                }
            }
        }
        
        global void addBlngInvoiceLineItem(blng__InvoiceLine__c invoiceLine){
            if(this.invoices == null){
                this.invoices = new List<SSSubscriptionInvoiceModel>();
            }
            if(invoiceLine != null){
                this.invoices.add(new SSSubscriptionInvoiceModel(invoiceLine));
            }
        }
        
    }
    
}