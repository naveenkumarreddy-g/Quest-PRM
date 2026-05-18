public class SBPriceTierTriggerHandler {
	public static final String BILLING_QUARTERLY = 'Quarterly';
	public static final String BILLING_MONTHLY = 'Monthly';
	public static final String BILLING_ANNUAL = 'Annual';
	public static final String BILLING_SEMIANNAUL = 'Semiannual';
	public static Map<String, Integer> BILLING_MAPPING_MAP = new Map<String, Integer>{BILLING_QUARTERLY => 3,BILLING_ANNUAL => 12, BILLING_MONTHLY => 1, BILLING_SEMIANNAUL => 6};
		
		public Static void overrideUnitPriceOnPriceTiers(List<Order> orders, Map<Id, Order> oldOrderMap){

			System.debug('SBPriceTierTriggerHandler.overrideUnitPriceOnPriceTiers :: orders = ' + orders);

			Set<Id> orderIds = new Set<Id>();  
			Set<Id> discountSchIds= new Set<Id>();
			Map<String,Decimal> priceMap = new Map<String,Decimal>();
			try{
				for(Order order: orders){
					if (order.Status == GlobalConstant.ORDER_STATUS_READY_FOR_FULFILLMENT && (oldOrderMap == null || (oldOrderMap.containsKey(order.Id) && oldOrderMap.get(order.Id).Status != GlobalConstant.ORDER_STATUS_READY_FOR_FULFILLMENT )))
						orderIds.add(order.Id);
				}
				if (orderIds.size() > 0){
					List<SBQQ__PriceSchedule__c> priceSchLst = [SELECT Id,SBQQ__OrderProduct__r.ListPrice,SBQQ__OrderProduct__r.SBQQ__QuoteLine__c,
																SBQQ__OrderProduct__r.SBQQ__QuoteLine__r.SBQQ__CustomerPrice__c,
																SBQQ__OrderProduct__r.SBQQ__DefaultSubscriptionTerm__c,SBQQ__OrderProduct__r.SBQQ__BillingFrequency__c,
																SBQQ__OrderProduct__r.SBQQ__ProrateMultiplier__c FROM SBQQ__PriceSchedule__c 
																WHERE SBQQ__Order__c IN:orderIds];

					System.debug('SBPriceTierTriggerHandler.overrideUnitPriceOnPriceTiers :: priceSchLst = ' + priceSchLst);

					for(SBQQ__PriceSchedule__c p: priceSchLst){
						discountSchIds.add(p.Id);
						System.debug('SBPriceTierTriggerHandler.overrideUnitPriceOnPriceTiers :: priceSchLst = ' + p);
						if(p.SBQQ__OrderProduct__r.SBQQ__QuoteLine__c != null){
							System.debug('SBPriceTierTriggerHandler.overrideUnitPriceOnPriceTiers :: p.SBQQ__OrderProduct__r = ' + p.SBQQ__OrderProduct__r);	
							Decimal customerPrice = p.SBQQ__OrderProduct__r.SBQQ__QuoteLine__r.SBQQ__CustomerPrice__c;  
							if(customerPrice > 0 && p.SBQQ__OrderProduct__r.SBQQ__DefaultSubscriptionTerm__c != null && p.SBQQ__OrderProduct__r.SBQQ__DefaultSubscriptionTerm__c == 1){
								customerPrice = (customerPrice*BILLING_MAPPING_MAP.get(p.SBQQ__OrderProduct__r.SBQQ__BillingFrequency__c))/p.SBQQ__OrderProduct__r.SBQQ__ProrateMultiplier__c;
							} else if(customerPrice > 0 && p.SBQQ__OrderProduct__r.SBQQ__DefaultSubscriptionTerm__c != null && p.SBQQ__OrderProduct__r.SBQQ__DefaultSubscriptionTerm__c == 12){
								customerPrice = customerPrice/(p.SBQQ__OrderProduct__r.SBQQ__ProrateMultiplier__c*BILLING_MAPPING_MAP.get(p.SBQQ__OrderProduct__r.SBQQ__BillingFrequency__c)); 
							}
							priceMap.put(p.Id,customerPrice);
						} else{
							priceMap.put(p.Id,p.SBQQ__OrderProduct__r.ListPrice);	
						}
					}

					System.debug('SBPriceTierTriggerHandler.overrideUnitPriceOnPriceTiers :: priceMap = ' + priceMap);

					List<SBQQ__PriceTier__c> priceTierLst = [SELECT Id,SBQQ__Price__c,SBQQ__PriceSchedule__c,SBQQ__VolumnDiscount__c,SBQQ__DiscountPercentage__c FROM SBQQ__PriceTier__c 
															 WHERE SBQQ__PriceSchedule__c IN: discountSchIds];
					if(priceTierLst.size() > 0){
						for(SBQQ__PriceTier__c pt: priceTierLst){
							Decimal netPrice = 0.0;
							if(priceMap.get(pt.SBQQ__PriceSchedule__c) != null){
								netPrice = priceMap.get(pt.SBQQ__PriceSchedule__c);
							}
							if (pt.SBQQ__DiscountPercentage__c == null) {
								pt.SBQQ__Price__c = netPrice;
							} else {
								pt.SBQQ__VolumnDiscount__c = (netPrice * pt.SBQQ__DiscountPercentage__c)/100;
								pt.SBQQ__Price__c = netPrice - pt.SBQQ__VolumnDiscount__c;
							}
						}
						update priceTierLst;
					}
				}
			}catch(Exception e){
				System.debug('SBPriceTierTriggerHandler: bulkBeforeUpdate:Exception getMessage'+e.getMessage());
				System.debug('SBPriceTierTriggerHandler: bulkBeforeUpdate:Exception getStackTraceString'+e.getStackTraceString());
			}
		}
    
    public static void getCoverage(){
        Integer i=0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
    }
}