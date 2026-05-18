/**
 * Created by hmudunuri on 7/1/20.
 */

public without sharing class SBQuoteTriggerSelector {

    public static List<SBQQ__Quote__c> queryQuotePrimaryFields(Set<Id> quoteIds, Set<Id> oppIds) {

        return [
                SELECT Id,
                        SBQQ__Primary__c
                FROM SBQQ__Quote__c
                WHERE Id != :quoteIds AND
                SBQQ__Opportunity2__c = :oppIds
                AND (SBQQ__Primary__c = True OR SBPrimary__c = True)
        ];
    }

    public static List<SBQQ__Quote__c> queryQuoteFields(set<Id> quoteIds) {

        return [
                SELECT Id,
                        SBQQ__PriceBook__c,
                        CurrencyIsoCode,
                        SBQQ__Opportunity2__c,
                        End_User_Account__c,
                        Bill_To_Account__c,
                        Ship_To_Account__c,
                        End_User_Location__c,
                        Bill_To_Location__c,
                        ship_to_location__c,
                        end_user_contact__c,
                        bill_to_contact__c,
                        Ship_To_Contact__c,
                        SBQQ__Distributor__c,
                        SBQQ__Partner__c,
                        SBQQ__Opportunity2__r.Pricebook2Id,
                        SBQQ__Opportunity2__r.CurrencyIsoCode,
                        SBQQ__Opportunity2__r.accountid,
                        SBQQ__Opportunity2__r.Bill_To_Account__c,
                        SBQQ__Opportunity2__r.Ship_To_Account__c,
                        SBQQ__Opportunity2__r.Account_Location__c,
                        SBQQ__Opportunity2__r.Bill_To_Location__c,
                        SBQQ__Opportunity2__r.Ship_To_Location__c,
                        SBQQ__Opportunity2__r.End_User_Contact__c,
                        SBQQ__Opportunity2__r.Bill_to_Contact__c,
                        SBQQ__Opportunity2__r.ship_to_contact__c,
                        SBQQ__Opportunity2__r.Distributor__c

                FROM SBQQ__Quote__c
                WHERE Id = :quoteIds
        ];
    }

    public static List<Opportunity> queryOpportunityWithLineItems(Set<Id> opportunityIdsForOLI) {

        return [
                SELECT Id,
                        Name,
                (SELECT Id,Partner_Role__c,Partners__c,Opportunity__c FROM Opportunity_Partners__r WHERE partners__c != Null),
                (SELECT Id,OpportunityId FROM OpportunityLineItems)
                FROM Opportunity
                WHERE Id = :opportunityIdsForOLI
        ];
    }
}