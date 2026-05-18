/**
* @author     Rajesh Mudunuri
* @date       June-11-2020
* @description Selector Class for Multi Contract Renewer functionality
**/

public without sharing class SBContractRenewSelector {

    public static List<Contract> queryContractsForRenewal(List<Contract> contractsToBeMovedToRoot){
        return [SELECT Id
        FROM Contract
        WHERE Id = :contractsToBeMovedToRoot];
    }

    public static List<Account> queryAccountTree(Id accountId) {
        return [
                SELECT Id,
                        Name,
                        Site,
                        Owner.Name,
                        ParentID,
                        Parent.ParentID,
                        Parent.Parent.ParentID,
                        Parent.Parent.Parent.ParentID,
                        Parent.Parent.Parent.Parent.ParentID,
                        Parent.Parent.Parent.Parent.Parent.ParentID, // soql cannot query foreign key relationships more than 5 levels away from the root SObject
                        BillingCity, (SELECT Id,Name,Site,Owner.Name,BillingCity FROM ChildAccounts ORDER BY Name), (SELECT Id,ContractNumber,StartDate,EndDate FROM Contracts ORDER BY EndDate DESC)
                FROM Account
                WHERE Id = :accountId 
                ORDER By Name
        ];
    }

    public static List<SBQQ__Subscription__c> queryContractSubscriptions(List<Id> contractIds) {
 	//Added By Ram.Induri - CRMEHMT-382 Asset numbers need to be added to the “renew multiple contracts screen"
        return [
                SELECT Id,
                        Name,
                        SBQQ__Product__r.ProductCode,
                        SBQQ__Quantity__c,
                        SBQQ__Contract__c,
                        SBQQ__Contract__r.AccountId,
                        SBQQ__Contract__r.EndDate,
                        Primary_Asset__r.Name
                FROM SBQQ__Subscription__c
                WHERE SBQQ__Contract__c = :contractIds
                ORDER BY SBQQ__Contract__r.EndDate DESC
        ];
    }

    public static List<SBQQ__Subscription__c> queryContractSubscriptions(Set<String> contractIds) {

        /*
        return [
                SELECT Id,
                        Name,
                        SBQQ__Product__r.ProductCode,
                        SBQQ__Quantity__c,
                        SBQQ__Contract__c,
                        SBQQ__Contract__r.AccountId,
                        SBQQ__Contract__r.EndDate,
                        SBQQ__EndDate__c
                FROM SBQQ__Subscription__c
                WHERE SBQQ__Contract__c = :contractIds AND SBQQ__TerminatedDate__c = NULL
                ORDER BY SBQQ__Contract__r.EndDate DESC
        ];
        */
        return [
                SELECT Id,
                        Name,
                        SBQQ__Product__r.ProductCode,
                        SBQQ__Quantity__c,
                        SBQQ__Contract__c,
                        SBQQ__Contract__r.AccountId,
                        SBQQ__Contract__r.EndDate,


                        SBQQ__EndDate__c,
                        SBQQ__QuoteLine__r.Quote_Line_Type__c,
                        Primary_Asset__c


                FROM SBQQ__Subscription__c
                WHERE SBQQ__Contract__c = :contractIds AND SBQQ__TerminatedDate__c = NULL
                ORDER BY SBQQ__EndDate__c DESC
        ];
    }

    //Keeping the query minimal to improve server side performance
    public static Account queryAccountWithoutChildren(String accountId) {
        return [
                SELECT Id,
                        ParentID,
                        Parent.ParentID,
                        Parent.Parent.ParentID,
                        Parent.Parent.Parent.ParentID,
                        Parent.Parent.Parent.Parent.ParentID,
                        Parent.Parent.Parent.Parent.Parent.ParentID // soql cannot query foreign key relationships more than 5 levels away from the root SObject
                FROM Account
                WHERE Id = :accountId
                ORDER By Name
        ];
    }

    public static List<Contract> queryContractsWithAccountDetails(String[] contractIds) {
        return [
                SELECT Id,
                        AccountId,
                        Account.Name
                FROM Contract
                WHERE Id = :contractIds
        ];
    }

    public static Contract queryMasterContract(String masterContractId){
        return [SELECT Id,
                SBQQ__RenewalOpportunity__c
        FROM Contract
        WHERE Id = :masterContractId];
    }

    public static List<SBQQ__QuoteLine__c> queryQuoteLines(String quoteId){
        return [SELECT Id,
                SBQQ__RenewedSubscription__c,
                SBQQ__RenewedSubscription__r.SBQQ__Contract__r.AccountId
        FROM SBQQ__QuoteLine__c
        WHERE SBQQ__Quote__c = :quoteId];
    }

    public static List<SBQQ__QuoteLine__c> queryQuoteLinesForMerge(String quoteId){
        return [SELECT Id,
                SBQQ__RenewedSubscription__c,
                SBQQ__RenewedAsset__c,
                SBQQ__RenewedAsset__r.Entitlement_ID__c,
                SBQQ__RenewedSubscription__r.Entitlement_ID__c,
                SBQQ__Quantity__c,
                SBQQ__ListPrice__c,
                Renewal_Base_Price__c,
                SBQQ__PriorQuantity__c,
                SBQQ__Product__c,
                SBQQ__ProductCode__c ,
                SBQQ__RequiredBy__c,
                Renewed_Asset_Id__c, 
                Renewed_Entitlement_Id__c,
                Renewed_Subscription_Id__c,
                SBQQ__RequiredBy__r.SBQQ__RenewedAsset__c,
                SBQQ__RequiredBy__r.SBQQ__RenewedSubscription__c,


                SBQQ__RenewedSubscription__r.Primary_Asset__c,
                Quote_Line_Type__c


        FROM SBQQ__QuoteLine__c
        WHERE SBQQ__Quote__c = :quoteId ORDER BY SBQQ__Product__c];
    }

    public static List<AggregateResult> queryQuoteLinesForAggregateResults(String quoteId){
        return [SELECT
                SBQQ__Product__c sku,
                SUM(SBQQ__Quantity__c) qty,
                SUM(SBQQ__PriorQuantity__c) priorQty,
                AVG(SBQQ__ListPrice__c) listPrice,
                AVG(Renewal_Base_Price__c) renewalPrice
        FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c=:quoteId GROUP BY SBQQ__Product__c];
    }

    public static List<OpportunityLineItem> queryOpportunityLineItems(Id oppId){
        return [SELECT Id
        FROM OpportunityLineItem
        WHERE OpportunityId = :oppId];
    }

    public static Map<Id,SBQQ__Subscription__c> queryFinalSubscriptions(Set<String> contractIds ,Set<String> subscriptionIds){
        return new Map<Id,SBQQ__Subscription__c>([SELECT Id,SBQQ__Contract__r.AccountId
        FROM SBQQ__Subscription__c
        WHERE (Id IN:subscriptionIds OR SBQQ__Contract__c IN:contractIds )]);
    }

    public static List<Contract> queryContracts(String [] contractIds) {

        return [
                SELECT Id,
                        StartDate,
                        EndDate
                FROM Contract
                WHERE Id = :contractIds AND EndDate != NULL ORDER BY EndDate DESC
        ];
    }
}