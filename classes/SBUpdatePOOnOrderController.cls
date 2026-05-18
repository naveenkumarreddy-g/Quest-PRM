public without sharing class SBUpdatePOOnOrderController {
	@AuraEnabled
    public static String updatePOOnOrderComponentInit(String orderId) {
        List<Order> orders = [SELECT Id, PO_Number__c, (SELECT Id, SBQQ__QuoteLine__r.SBQQ__SegmentLabel__c FROM OrderItems) FROM Order WHERE Id =: orderId];
        if(orders.isEmpty()){
            return '{"status": false, "error": "No valid order found."}';
        }else{
            Order order = orders.get(0);
            Boolean isSegmentedOrder = false;
            String yearLabel = null;
            for(OrderItem oi: order.OrderItems){
                if(String.isNotBlank(oi.SBQQ__QuoteLine__r.SBQQ__SegmentLabel__c)){
                    yearLabel = oi.SBQQ__QuoteLine__r.SBQQ__SegmentLabel__c;
                    isSegmentedOrder = true;
                    break;
                }
            }
            if(!isSegmentedOrder){return '{"status": false, "error": "PO update is available only Multi-Year deal orders."}';}
            //Skip orders with Year 1
            Boolean isValidOrderForPOUpdate = yearLabel != 'Year  1';
            for(OrderItem oi: order.OrderItems){
                if(String.isNotBlank(oi.SBQQ__QuoteLine__r.SBQQ__SegmentLabel__c) && yearLabel != oi.SBQQ__QuoteLine__r.SBQQ__SegmentLabel__c){
                    isValidOrderForPOUpdate = false;
                    break;
                }
            }
            if(!isValidOrderForPOUpdate){
                return '{"status": false, "error": "PO update is available only on orders belonging to Year 2 or greater in Multi-Year deals."}';
            }
            return '{"status": true, "poNumber": "'+(String.isNotBlank(order.PO_Number__c) ? order.PO_Number__c : '')+'"}';
        }
    }
    @AuraEnabled
    public static String updatePOOnOrder(String orderId, String poNumber) {
        Order order = [SELECT Id, PO_Number__c FROM Order WHERE Id =: orderId];
        Boolean isPOupdated = order.PO_Number__c != poNumber;
        order.PO_Number__c = poNumber;
        if(isPOupdated){
            update order;
            //Send API call to oracle
        }
        return '{"status": true}';
    }
}