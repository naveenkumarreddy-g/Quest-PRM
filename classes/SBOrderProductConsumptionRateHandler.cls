public class SBOrderProductConsumptionRateHandler {
    
    public Static void overrideUnitPriceOnConsumptionRates(List<SBQQ__OrderItemConsumptionRate__c> newConsumptionRateLst){
        Set<Id> consumptionRateIds= new Set<Id>();
        Map<String,Decimal> consumptionPriceMap = new Map<String,Decimal>();
        try{
            for(SBQQ__OrderItemConsumptionRate__c p: newConsumptionRateLst){
                consumptionRateIds.add(p.SBQQ__OrderItemConsumptionSchedule__c);        
            }
            List<SBQQ__OrderItemConsumptionSchedule__c> consumptionSchLst = [SELECT Id,SBQQ__OrderItem__r.ListPrice,SBQQ__OrderItem__r.SBQQ__QuoteLine__c,
                                                                             SBQQ__OrderItem__r.SBQQ__QuoteLine__r.SBQQ__CustomerPrice__c FROM SBQQ__OrderItemConsumptionSchedule__c 
                                                                             WHERE Id IN:consumptionRateIds];
            System.debug('SBOrderProductConsumptionRateHandler:setUnitPriceOnPriceTier:consupmtionRateLst'+consumptionSchLst);
            if(consumptionSchLst.size() > 0){
                for(SBQQ__OrderItemConsumptionSchedule__c c: consumptionSchLst){
                    if(c.SBQQ__OrderItem__r.SBQQ__QuoteLine__c != null){
                      consumptionPriceMap.put(c.Id,c.SBQQ__OrderItem__r.SBQQ__QuoteLine__r.SBQQ__CustomerPrice__c); 
                    } else{
                      consumptionPriceMap.put(c.Id,c.SBQQ__OrderItem__r.ListPrice);
                    }
                }
                
                for(SBQQ__OrderItemConsumptionRate__c p: newConsumptionRateLst){
                    if(consumptionPriceMap.size() > 0){
                        p.SBQQ__Price__c = consumptionPriceMap.get(p.SBQQ__OrderItemConsumptionSchedule__c);
                    }    
                } 
            }
        }catch(Exception e){
            System.debug('SBOrderProductConsumptionRateHandler: bulkBeforeUpdate:Exception getMessage'+e.getMessage());
            System.debug('SBOrderProductConsumptionRateHandler: bulkBeforeUpdate:Exception getStackTraceString'+e.getStackTraceString());
            
        }
        
    }
}