trigger SBOrderProductConsumptionRateTrigger on SBQQ__OrderItemConsumptionRate__c (before insert) {
    
     if(Trigger.isInsert && Trigger.isBefore){
         SBOrderProductConsumptionRateHandler.overrideUnitPriceOnConsumptionRates(Trigger.New);
    } 

}