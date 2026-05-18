global class SBContractSelector {

    //method to retrieve subscriptions and contract info based on a contract id
    global static List<SBQQ__Subscription__c> getSubscriptions(String contractId){
        List<SBQQ__Subscription__c> subscriptionList = new List<SBQQ__Subscription__c>();
        
        subscriptionList = [SELECT Id, Name,  SBQQ__Account__c, 
                            SBQQ__Bundle__c, SBQQ__Bundled__c, SBQQ__BundledQuantity__c, SBQQ__ChargeType__c,
                            SBQQ__Contract__c, SBQQ__ContractNumber__c, SBQQ__Discount__c, SBQQ__DiscountSchedule__c, 
                            SBQQ__EndDate__c, SBQQ__ListPrice__c, SBQQ__NetPrice__c, SBQQ__OrderProduct__c, 
                            SBQQ__Product__c, SBQQ__ProductId__c, SBQQ__ProductName__c, SBQQ__ProrateMultiplier__c, 
                            SBQQ__Quantity__c, SBQQ__QuoteLine__c, SBQQ__RenewalQuantity__c, SBQQ__StartDate__c,
                            SBQQ__SubscriptionEndDate__c, SBQQ__SubscriptionStartDate__c, SBQQ__SubscriptionType__c, 
                            SBQQ__Product__r.ProductCode, SBQQ__Product__r.Family,
                            SBQQ__OrderProduct__r.OrderId, 
                            SBQQ__Contract__r.Id, SBQQ__Contract__r.AccountId, SBQQ__Contract__r.ContractNumber,
                            SBQQ__Contract__r.ContractTerm, SBQQ__Contract__r.CreatedDate,  SBQQ__Contract__r.EndDate,
                            SBQQ__Contract__r.SBQQ__ActiveContract__c, SBQQ__Contract__r.SBQQ__AmendmentStartDate__c, 
                            SBQQ__Contract__r.SBQQ__MasterContract__c, SBQQ__Contract__r.SBQQ__Opportunity__c, SBQQ__Contract__r.SBQQ__Order__c, SBQQ__Contract__r.SBQQ__Quote__c, 
                            SBQQ__Contract__r.SBQQ__RenewalOpportunity__c, SBQQ__Contract__r.StartDate, SBQQ__Contract__r.Status
                            FROM SBQQ__Subscription__c
                            WHERE SBQQ__Contract__c = :contractId];
        
        return subscriptionList;
    }
    
}