public class UsageHandler {
    
    public static void findMatches(List<Usage__c> usages) {
        
        List<Usage__c> filtered = new List<Usage__c>();
        Set<Id> orderProductIds = new Set<Id>();
        
        for (Usage__c u :usages) {
            if (u.Billing_Plan_Item__c == null) {
                filtered.add(u);
                orderProductIds.add(u.Order_Product__c);
            }
        }
        
        if (filtered.size() > 0) {
            System.debug(LoggingLevel.DEBUG, 'UsageHandler.findMatches :: Usage (filtered) ' + filtered);
            
            Map<Id, List<Billing_Plan__c>> oiMap = UsageHandler.getOrderItemBillingPlans(orderProductIds);
            System.debug(LoggingLevel.DEBUG, 'UsageHandler.findMatches :: oiMap = ' + oiMap);
            
            for (Usage__c u : filtered) {
                if (oiMap.containsKey(u.Order_Product__c)) {
                    String billingPlanId = UsageHandler.searchBillingPlan(u, oiMap.get(u.Order_Product__c));
                    if (billingPlanId != null) {
                        u.Billing_Plan_Item__c = billingPlanId;
                    } else {
                        u.Status__c = 'Error';
                    }
                    System.debug('UsageHandler.findMatches :: BillingPlanId = '+ billingPlanId);
                    System.debug('UsageHandler.findMatches :: Status = '+ u.Status__c);
                }
                
            }
        }
        
    }
    
    
    public static Map<Id, List<Billing_Plan__c>> getOrderItemBillingPlans(Set<Id> oIds) {
        
        Map<Id, List<Billing_Plan__c>> oiMap = new Map<Id, List<Billing_Plan__c>>();
        
        List<Billing_Plan__c> planItems = [SELECT Id, Order_Product__c, Start_Date__c, End_Date__c FROM Billing_Plan__c WHERE Start_Date__c <> NULL AND End_Date__c != NULL AND Order_Product__c IN :oIds ORDER BY Start_Date__c ASC];
        if (planItems.size() > 0){
            for (Billing_Plan__c pb: planItems) {
                if (!oiMap.containsKey(pb.Order_Product__c))
                    oiMap.put(pb.Order_Product__c, new List<Billing_Plan__c>());
                
                List<Billing_Plan__c> pbList = oiMap.get(pb.Order_Product__c);
                pbList.add(pb);
                oiMap.put(pb.Order_Product__c, pbList);
            }
        }
        return oiMap;
    }
    
    public static String searchBillingPlan(Usage__c usage, List<Billing_Plan__c> items) {
        String billingPlanId;
        for (Billing_Plan__c item :items) {
            if (usage.Start_Date__c >= item.Start_Date__c && usage.Start_Date__c <= item.End_Date__c) {
                billingPlanId = item.Id;
                break;
            }
        }
        return billingPlanId;
    }
    
    
    
    
    public static void updateAggregatedBillingPlanQty(List<Usage__c> usages) {
        Set<Id> billingPlanIds = new Set<Id>(); 
        Map<String,Billing_Plan__c> billingPlanUpdateMap = new Map<String,Billing_Plan__c>();
        for(Usage__c u: usages){
            if(u.Billing_Plan_Item__c != null){
                billingPlanIds.add(u.Billing_Plan_Item__c);
            } 
        }
        if(billingPlanIds.size() > 0){
            Map<String,Billing_Plan__c> billingPlanMap =  getBillingPlanDetails(billingPlanIds); 
            Decimal quantity = 0;
            System.debug('UsageHandler:updateAggregatedBillingPlanQty:billingPlanMap'+ billingPlanMap);
            for(Usage__c u: usages){
                if(billingPlanMap.get(u.Billing_Plan_Item__c) != null){
                    String billPlanId = billingPlanMap.get(u.Billing_Plan_Item__c).Id;
                    Decimal billingPlanQty = 0;
                    if(billingPlanMap.get(u.Billing_Plan_Item__c).Quantity__c == null){
                        billingPlanQty = 0;
                    } else{
                        billingPlanQty = billingPlanMap.get(u.Billing_Plan_Item__c).Quantity__c;
                    }
                    System.debug('UsageHandler:updateAggregatedBillingPlanQty:billPlanId'+ billPlanId);
                    System.debug('UsageHandler:updateAggregatedBillingPlanQty:billingPlanUpdateMap.get(billPlanId).Quantity__c'+ billingPlanUpdateMap.get(billPlanId));
                    if(billingPlanUpdateMap.get(billPlanId) != null){
                        quantity = billingPlanQty + u.Quantity__c + billingPlanUpdateMap.get(billPlanId).Quantity__c;
                    } else{
                        quantity = billingPlanQty + u.Quantity__c;  
                    }
                    System.debug('UsageHandler:updateAggregatedBillingPlanQty:quantity'+ quantity);
                    //Update Billing Plan with the quantity
                    Billing_Plan__c billingPlan = new Billing_Plan__c();
                    billingPlan.Id = billPlanId;
                    billingPlan.Quantity__c = quantity;
                    billingPlan.Status__c = 'Queued';
                    billingPlanUpdateMap.put(billPlanId,billingPlan);
                } 
            } 
            
            if(billingPlanUpdateMap.size() > 0){
                update billingPlanUpdateMap.values();
            }
        }
        
    }
    
    public static Map<String, Billing_Plan__c> getBillingPlanDetails(Set<Id> billingPlanIds){
        Map<String,Billing_Plan__c> billingPlanMap = new Map<String,Billing_Plan__c>();
        List<Billing_Plan__c> billingPlan = [SELECT ID,Quantity__c,Status__c FROM Billing_Plan__c WHERE Id IN: billingPlanIds];
        for(Billing_Plan__c b:  billingPlan){
            billingPlanMap.put(b.Id, b);
        }
        return billingPlanMap;
    }
    
    
    public static void adjustBillingPlanQty(List<Usage__c> usages){
        Set<Id> billingPlanIds = new Set<Id>(); 
        Map<String,Billing_Plan__c> billingPlanUpdateMap = new Map<String,Billing_Plan__c>();
        for(Usage__c u: usages){
            if(u.Billing_Plan_Item__c != null){
                billingPlanIds.add(u.Billing_Plan_Item__c);
            } 
        }
        List<Usage__c> lstAllRecords = [SELECT Id,quantity__c,Billing_Plan_Item__c FROM Usage__c WHERE Billing_Plan_Item__c IN: billingPlanIds];
        Decimal quantity = 0;
        for(Usage__c u: lstAllRecords){
            Billing_Plan__c billingPlan = new Billing_Plan__c(); 
            Decimal billingPlanQty = 0;
            billingPlan.Id = u.Billing_Plan_Item__c;
            if(billingPlan.Quantity__c ==  null){
                billingPlan.Quantity__c = 0;
            }
            if(billingPlanUpdateMap.get(u.Billing_Plan_Item__c) != null){
                quantity = billingPlanQty + u.Quantity__c + billingPlanUpdateMap.get(u.Billing_Plan_Item__c).Quantity__c;
            } else{
                quantity = billingPlanQty + u.Quantity__c;  
            }
            billingPlan.Quantity__c = quantity;
            billingPlanUpdateMap.put(u.Billing_Plan_Item__c,billingPlan);            
        }
        if(billingPlanUpdateMap.size() > 0){
            update billingPlanUpdateMap.values();
        }
    }
}