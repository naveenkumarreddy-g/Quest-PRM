/**
 * Created by hmudunuri on 7/14/20.
 */

public without sharing class SBMarkPrimarySelector {

    public static List<SBQQ__Quote__c> queryExistingPrimaryQuoteFields(String opportunityId) {

        return [
                SELECT Id,
                        SBQQ__Primary__c,SBQQ__Status__c,Quote_Source__c
                FROM SBQQ__Quote__c
                WHERE SBQQ__Opportunity2__c = :opportunityId
                AND SBQQ__Primary__c = True
        ];
    }

    public static SBQQ__Quote__c queryNewPrimaryQuoteFields(String quoteId) {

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
           				SBQQ__Status__c,
            			Quote_Source__c,
            			SBQQ__Primary__c,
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
                        SBQQ__Opportunity2__r.Distributor__c,
                (SELECT Id,Partner_Role__c,Partner__c,Primary__c,PSO_Partner_Amount_Under_Purchased__c,PSO_Partner_Model__c,currencyIsoCode
                FROM Quote_Partners__r WHERE partner__c != Null)
                FROM SBQQ__Quote__c
                WHERE Id = :quoteId
        ];
    }

    public static Opportunity queryOpportunityWithLineItems(String opportunityId) {

        return [
                SELECT Id,
                        Name,
                (SELECT Id,Partner_Role__c,Partners__c,Opportunity__c FROM Opportunity_Partners__r WHERE partners__c != Null),
                (SELECT Id,OpportunityId FROM OpportunityLineItems)
                FROM Opportunity
                WHERE Id = :opportunityId
        ];
    }
}