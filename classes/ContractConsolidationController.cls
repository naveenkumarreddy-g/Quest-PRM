public class ContractConsolidationController {

    /**
     * Get Contract Data
     */
    @AuraEnabled
    public static Contract getData(String contractId) {
        return [SELECT Id, ContractNumber, StartDate, EndDate, Status 
                FROM Contract
                WHERE Id=:contractId
                LIMIT 1];

    }

    /**
     * Get all subscription data
     */
    @AuraEnabled
        public static List<SBQQ__Subscription__c> getSubscriptions(String contractId){
        System.debug('Id = ' + contractId);

        return [SELECT Id, Name, Status__c, SBQQ__Contract__c, SBQQ__StartDate__c, SBQQ__EndDate__c, SBQQ__ProductName__c, SBQQ__Product__r.Description, SBQQ__RequiredById__c, SBQQ__Quantity__c, SBQQ__RenewalQuantity__c, Renewal_Base_Price__c, SBQQ__TerminatedDate__c, Consolidate_Data__c, Consolidated_With__c, SBQQ__RevisedSubscription__c
                FROM SBQQ__Subscription__c
                WHERE SBQQ__Contract__c=:contractId
                AND Asset__c=null
                AND (Status__c=null OR Status__c IN ('Active','Cancelled - Consolidated','Expired'))];
    }


    public class ContractWrapper {
        @AuraEnabled
        public String contractId {get; set;}
        @AuraEnabled
        public List<SBQQ__Subscription__c> subscriptions {get; set;}
    }

    /**
     * Save consolidated subscription data
     */
    @AuraEnabled
    public static Boolean saveData(String wrapperData) {

        System.debug('wrapperData = ' + wrapperData);
        
        ContractWrapper wrapper = (ContractWrapper) JSON.deserialize(wrapperData,ContractWrapper.class);
        System.debug('wrapper = ' + wrapper);

        //decode consolidate data
        List<SBQQ__Subscription__c> subscriptions = wrapper.subscriptions;
        
        ContractTriggerHandler.enabled=false;
        SubscriptionHandler.enabled=false;

        System.debug('subscriptions = ' + subscriptions);

        try{
            update subscriptions;
        } catch(DMLException ex) {
            System.debug('ex = ' + ex);
            return false;
        }

        return true;
    }
}