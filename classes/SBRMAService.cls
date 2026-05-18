global without sharing class SBRMAService {
    global static void returnOrder(String orderId, Date returnDate){
        Order order = [SELECT Id, Status, OpportunityId FROM Order WHERE Id =: orderId];
        SBRMAHelper.processOrder(order, returnDate);
    }
    
    global static void returnOrderByContract(String contractId, Date returnDate){
        Contract contract = [SELECT Id, SBQQ__Order__c, SBQQ__Order__r.Status, SBQQ__Order__r.OpportunityId FROM Contract WHERE Id =: contractId];
        if (null != contract && null != contract.SBQQ__Order__c) {
            Order order = new Order();
            order.Id = contract.SBQQ__Order__c;
            order.Status = contract.SBQQ__Order__r.Status;
            order.OpportunityId = contract.SBQQ__Order__r.OpportunityId;
            SBRMAHelper.processOrder(order, returnDate);
        } else {
            List<SBQQ__Subscription__c> subscriptions = [SELECT Id, SBQQ__SubscriptionStartDate__c, SBQQ__SubscriptionEndDate__c, SBQQ__TerminatedDate__c 
                                                     FROM SBQQ__Subscription__c WHERE SBQQ__Contract__c =: contractId];
            SBRMAHelper.updateContract(contractId, returnDate);
            if (!subscriptions.isEmpty()) {
            	SBRMAHelper.updateSubscriptions(subscriptions, returnDate);
            }
        }
    }
}