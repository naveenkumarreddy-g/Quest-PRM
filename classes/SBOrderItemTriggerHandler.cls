public class SBOrderItemTriggerHandler {
    public static void resetSegmentDetailsOnOrderItemsBeforeInsert(List<OrderItem> orderItems){
        for(OrderItem oi: orderItems){
            oi.SB_SegmentIndex__c = oi.SBQQ__SegmentIndex__c;
            oi.SB_SegmentKey__c = oi.SBQQ__SegmentKey__c;
            oi.SBQQ__SegmentIndex__c = null;
            oi.SBQQ__SegmentKey__c = null;
        }
    }
	public static void resetSegmentDetailsOnOrderItems(List<OrderItem> orderItems, Map<Id, OrderItem> oldOrderItems){
        for(OrderItem oi: orderItems){
            if(oldOrderItems.containsKey(oi.Id) && oi.SBQQ__Contracted__c && oldOrderItems.get(oi.Id).SBQQ__Contracted__c != oi.SBQQ__Contracted__c){
                oi.SBQQ__SegmentIndex__c = oi.SB_SegmentIndex__c;
                oi.SBQQ__SegmentKey__c = oi.SB_SegmentKey__c;
            }
        }
    }
}