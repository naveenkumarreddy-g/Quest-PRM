public without sharing class SBUsageSummaryTriggerHandler {
    
    public static void setMatchingIds(List<blng__UsageSummary__c> usages) {
        Set<Id> orderPrdsIds = new Set<Id>();
        Map<String,String> orderProductUOMMap = new Map<String,String>();
        try{
            System.debug('SBUsageSummaryTriggerHandler: bulkBeforeInsert: usages size '+usages.size());
            System.debug('SBUsageSummaryTriggerHandler: bulkBeforeInsert: usages size '+usages);
            Integer count =0;
            for(blng__UsageSummary__c us : usages) {  
                orderPrdsIds.add(us.blng__OrderProduct__c);
            }
            List<OrderItem> orderPrdLst = [SELECT Id,Product2.QuantityUnitOfMeasure FROM OrderItem WHERE Id IN:orderPrdsIds];
            for(OrderItem od: orderPrdLst){
                orderProductUOMMap.put(od.Id,od.Product2.QuantityUnitOfMeasure);        
            }           
            for(blng__UsageSummary__c us : usages) {   
                count++;
                If(us.name != null){
                    us.blng__MatchingId__c = us.Name;
                } else{
                    us.blng__MatchingId__c = String.valueOf(us.blng__Order__c) + '-' + count;  
                }
                if(orderProductUOMMap.size() > 0 && orderProductUOMMap.get(us.blng__OrderProduct__c) != null){
                    us.blng__UnitOfMeasure__c = orderProductUOMMap.get(us.blng__OrderProduct__c);
                }
            }
        }catch(Exception e){
            System.debug('SBUsageSummaryTriggerHandler: bulkBeforeInsert:Exception getMessage'+e.getMessage());
            System.debug('SBUsageSummaryTriggerHandler: bulkBeforeInsert:Exception getStackTraceString'+e.getStackTraceString());
            
        }
    }
    
}