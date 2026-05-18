public class BillingPlanHandler {
    
    public static final Map<String,Integer> billingFreqMap = new Map<String, Integer>{'Monthly' => 1, 'Quarterly' => 3, 'Semi-Annual' => 6, 'Annual' => 12};
        public static void setBillingPlanDates(List<Billing_Plan__c> billingPlans){
            Set<Id> orderProductIds = new Set<Id>();
            Map<Id,OrderItem> orderItemMap = new Map<Id,OrderItem>();
            for(Billing_Plan__c b: billingPlans){
                if(b.Order_Product__c != null){
                 orderProductIds.add(b.Order_Product__c);   
                }   
            }
            if(orderProductIds.size() > 0){
                orderItemMap = new Map<ID, OrderItem>([SELECT ID,SBQQ__ChargeType__c,SBQQ__BillingFrequency__c,ServiceDate,Billing_Type__c FROM OrderItem WHERE Id IN: orderProductIds]);
            }
            for(Billing_Plan__c b: billingPlans){
                if(b.Bill_Date__c != null && b.Order_Product__c != null){
                    OrderItem ordrItm = orderItemMap.get(b.Order_Product__c);
                    b.Start_Date__c = setStartDate(b, ordrItm);
                    b.End_Date__c = setEndDate(b, ordrItm);
                }
            }
        }
    
    /*public static OrderItem getOrderItemDetails(String orderItmId){
        OrderItem OrderItem = [SELECT ID,SBQQ__ChargeType__c,SBQQ__BillingFrequency__c,ServiceDate,SBQQ__BillingType__c FROM OrderItem WHERE Id =: orderItmId];
        return OrderItem;
    }*/
    
    public static Date setStartDate(Billing_Plan__c billingPlan, OrderItem orderItm){
        Date startDate = null;
        Integer getMonths = 0;
        if(orderItm.Billing_Type__c == 'Arrears'){
            getMonths =  billingFreqMap.get(orderItm.SBQQ__BillingFrequency__c) * -1;
            startDate = billingPlan.Bill_Date__c.ADDMONTHS(getMonths);
        } else{
           startDate = billingPlan.Bill_Date__c; 
        }
        return startDate;
    }
    
    public static Date setEndDate(Billing_Plan__c billingPlan, OrderItem orderItm){
        Date endDate = null;
        Integer getMonths = 0;
        Integer bEndDateDay = 0;
        Integer billDay = billingPlan.bill_Date__c.Day();
        //OrderItem orderItm = getOrderItemDetails(billingPlan.Order_Product__c);
        Date orderItemStartDate = orderItm.ServiceDate;
        Integer ordrItmBillDay = orderItemStartDate.day();//Integer.valueOf(billingPlan.ServiceDate__c);
        if(orderItm.SBQQ__BillingFrequency__c != null){
            getMonths =  billingFreqMap.get(orderItm.SBQQ__BillingFrequency__c);
            endDate = billingPlan.Start_Date__c.ADDMONTHS(getMonths);                        
            System.debug('BillingPlanHandler:setEndDate:endDate' +endDate);  
            bEndDateDay = endDate.day();
            System.debug('BillingPlanHandler:setEndDate:bEndDateDay'+ bEndDateDay);
            if(ordrItmBillDay > 28){ 
                if(billDay != ordrItmBillDay && ordrItmBillDay - billDay > 0){ 
                    bEndDateDay = ordrItmBillDay -1;
                }else{
                    bEndDateDay = bEndDateDay -1;
                }                
                System.debug('BillingPlanHandler:setEndDate:ordrItmBillDay'+ bEndDateDay +':' +endDate);       
            } else{
                bEndDateDay = bEndDateDay -1;     
            }
            System.debug('BillingPlanHandler:setEndDate:bEndDateDay'+ bEndDateDay +':' +endDate);  
            endDate = Date.newInstance(endDate.year(), endDate.month(), bEndDateDay);
            System.debug('BillingPlanHandler:setEndDate:endDate'+ endDate);  
        }   
        return endDate;
    }
    
    public static void sendBillPlanUpdateCal(List<Billing_Plan__c> billingPlans, Map<Id, Billing_Plan__c> oldBillPlans){
        for (Billing_Plan__c b : billingPlans) {
            Billing_Plan__c billPlanOld = null;
            if(oldBillPlans != null && oldBillPlans.containsKey(b.Id)){
                billPlanOld = (Billing_Plan__c)oldBillPlans.get(b.Id);
            }
            if(b.Quantity__c !=  null && b.Quantity__c != billPlanOld.Quantity__c){
                BillPlanUpdateAPI.callBillPlanUpdateAPI(b.External_Id__c, Integer.valueOf(b.Quantity__c), b.Order_Number__c, b.Order_Item_Number__c, b.OrgId__c);
                System.debug('BillPlanHandler:sendBillPlanUpdateCal:updateCallSent');
            }
        }
    }
}