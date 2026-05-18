/**
* @author     Rajesh Mudunuri
* @date       June-23-2020
* @decription Quick Action component controller for multi contract renewals
* */

public without sharing class SBMultiContractRenewActionCtrl { 

    // Custom permission by api Name
    public static final String MULTI_CONTRACT_RENEWAL_PERMISSION = 'Create_MultiContract_Renewal';

    @AuraEnabled
    public static Boolean getMultiContractRenewalAccess() {

        return FeatureManagement.checkPermission(MULTI_CONTRACT_RENEWAL_PERMISSION);
    }

    @AuraEnabled
    public static ContractActionWrapper getAccessWrapper(String opportunityId){
        ContractActionWrapper actionWrapper = new ContractActionWrapper();
        actionWrapper.hasAccess = getMultiContractRenewalAccess();
        actionWrapper.isOrderPlaced = queryOrderedQuotes(opportunityId).size() >0 ? true :false;
        return actionWrapper;
    }

    public static List<SBQQ__Quote__c> queryOrderedQuotes(String opportunityId){

        return [SELECT Id,
                Name
        FROM SBQQ__Quote__c
        WHERE SBQQ__Opportunity2__c =:opportunityId AND SBQQ__Ordered__c = TRUE ];
    }

    public Class ContractActionWrapper{
        @AuraEnabled public Boolean hasAccess {get;set;}
        @AuraEnabled public Boolean isOrderPlaced {get;set;}
    }
}