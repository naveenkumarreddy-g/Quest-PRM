/**
 * Created by hmudunuri on 11/29/20.
 */

public without sharing class SBConsolidateContractActionCtrl {

    // Custom permission by api Name
    public static final String CONSOLIDATE_CONTRACT_PERMISSION = 'Consolidate_Contracts';

    @AuraEnabled
    public static Boolean getMultiContractRenewalAccess() {

        return FeatureManagement.checkPermission(CONSOLIDATE_CONTRACT_PERMISSION);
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