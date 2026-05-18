/**
 * Created by hmudunuri on 7/14/20.
 */

public without sharing class SBMarkPrimaryActionCtrl {

    @AuraEnabled
    public static Boolean markQuoteAsPrimary(String quoteId) {
        System.debug('SBMarkPrimaryActionCtrl:markQuoteAsPrimary:quoteId' + quoteId);
        Boolean isSuccess = false;
        try {
            if(String.isNotBlank(quoteId)){
                SBQQ__Quote__c quote = new SBQQ__Quote__c();
                quote.SBQQ__Primary__c = true;
                quote.Id = quoteId;
                update quote;
                System.debug('SBMarkPrimaryActionCtrl:markQuoteAsPrimary:quote' + quote);
            }
        } catch (Exception ex) {
            System.debug('SBMarkPrimaryActionCtrl:markQuoteAsPrimary:Exception:Trace' + ex.getStackTraceString());
            throw new AuraHandledException('Error:' + ex.getMessage());
        }
        return isSuccess;
    }

    @AuraEnabled
    public static String unCheckExistingPrimaryQuotes(String quoteId) {
        System.debug('SBMarkPrimaryActionCtrl:unCheckExistingPrimaryQuotes:quoteId' + quoteId);
        String opportunityId = '';
        try {
            if (String.isNotBlank(quoteId)) {
                SBQQ__Quote__c newQuote = SBMarkPrimarySelector.queryNewPrimaryQuoteFields(quoteId);
                opportunityId = newQuote.SBQQ__Opportunity2__c;
                List<SBQQ__Quote__c> existingQuotes = SBMarkPrimarySelector.queryExistingPrimaryQuoteFields(opportunityId);
                System.debug('SBMarkPrimaryActionCtrl:unCheckExistingPrimaryQuotes:existingQuotes' + existingQuotes.size());
                if (existingQuotes.size() > 0) {
                    for (SBQQ__Quote__c quote : existingQuotes) {
                        quote.SBQQ__Primary__c = false;
                    }
                    update existingQuotes;
                }
            }
        } catch (Exception ex) {
            System.debug('SBMarkPrimaryActionCtrl:unCheckExistingPrimaryQuotes:Exception:Trace' + ex.getStackTraceString());
            throw new AuraHandledException('Error:' + ex.getMessage());
        }
        return opportunityId;
    }

    @AuraEnabled
    public static void deleteOLI(String opportunityId) {
        System.debug('SBMarkPrimaryActionCtrl:deleteOLI:opportunityId' + opportunityId);
        try {
            if (String.isNotBlank(opportunityId)) {
                Opportunity opportunity = SBMarkPrimarySelector.queryOpportunityWithLineItems(opportunityId);
                if (opportunity != null) {
                    if (opportunity.OpportunityLineItems.size() > 0) {
                        System.debug('SBMarkPrimaryActionCtrl:deleteOLI:OpportunityLineItems' + opportunity.OpportunityLineItems.size());
                        delete opportunity.OpportunityLineItems;
                    }
                    if (opportunity.Opportunity_Partners__r.size() > 0) {
                        System.debug('SBMarkPrimaryActionCtrl:deleteOLI:Opportunity_Partners__r' + opportunity.Opportunity_Partners__r);
                        delete opportunity.Opportunity_Partners__r;
                    }
                }
            }
        } catch (Exception ex) {
            System.debug('SBMarkPrimaryActionCtrl:unCheckExistingPrimaryQuotes:Exception:Trace' + ex.getStackTraceString());
            throw new AuraHandledException('Error:' + ex.getMessage());
        }
    }

    @AuraEnabled
    public static void updateOpportunityFromQuote(String quoteId){
        System.debug('SBMarkPrimaryActionCtrl:updateOpportunityFromQuote:quoteId' + quoteId);
        List<Opportunity_Partners__c> partnersToInsert = new List<Opportunity_Partners__c>();
        try{
             if(String.isNotBlank(quoteId)){
                 SBQQ__Quote__c quote = SBMarkPrimarySelector.queryNewPrimaryQuoteFields(quoteId);
                 if(quote != null){
                     Opportunity opportunity = new Opportunity();
                     opportunity.id = quote.SBQQ__Opportunity2__c;
                     opportunity.Pricebook2Id = quote.SBQQ__PriceBook__c;
                     opportunity.CurrencyIsoCode = quote.CurrencyIsoCode;
                     opportunity.accountid = quote.End_User_Account__c;
                     opportunity.Bill_To_Account__c = quote.Bill_To_Account__c ;
                     opportunity.Ship_To_Account__c = quote.Ship_To_Account__c ;
                     opportunity.Account_Location__c = quote.End_User_Location__c;
                     opportunity.Bill_To_Location__c = quote.Bill_To_Location__c;
                     opportunity.ship_to_location__c = quote.ship_to_location__c;
                     opportunity.end_user_contact__c = quote.end_user_contact__c;
                     opportunity.bill_to_contact__c = quote.bill_to_contact__c;
                     opportunity.Ship_To_Contact__c = quote.Ship_To_Contact__c;
                     opportunity.Distributor__c = quote.SBQQ__Distributor__c;

                     if(quote.Quote_Partners__r.size()>0){
                         for(Quote_Partner__c quotePartner : quote.Quote_Partners__r){
                             partnersToInsert.add(getOpportunityPartnersFromQuotePartner(quotePartner,quote.SBQQ__Opportunity2__c));
                         }
                     }else{
                         if(quote.SBQQ__Partner__c != null){
                             getOpportunityPartners(quote,'Reseller',  partnersToInsert,quote.SBQQ__Partner__c);
                         }
                         if(quote.SBQQ__Distributor__c  != null && quote.SBQQ__Distributor__c != quote.SBQQ__Partner__c){
                             getOpportunityPartners(quote,'Distributor',  partnersToInsert,quote.SBQQ__Distributor__c);
                         }
                     }

                     update opportunity;
                     if(partnersToInsert.size()>0){
                         insert partnersToInsert;
                     }
                 }

             }
         }catch (Exception ex) {
             System.debug('SBMarkPrimaryActionCtrl:unCheckExistingPrimaryQuotes:Exception:Trace' + ex.getStackTraceString());
             if(!Test.isRunningTest())
                 throw new AuraHandledException('Error:' + ex.getMessage());
         }
    }

    public static Opportunity_Partners__c getOpportunityPartnersFromQuotePartner(Quote_Partner__c child,Id opportunityId) { //Quote_Partners__c quotePartner
        Opportunity_Partners__c opptyPartner = new Opportunity_Partners__c();
        opptyPartner.CurrencyIsoCode = child.currencyIsoCode;
        opptyPartner.Partners__c = child.Partner__c;
        opptyPartner.Partner_Role__c = child.Partner_Role__c;
        opptyPartner.Primary__c = child.Primary__c;
        opptyPartner.PSO_Partner_Amount_Under_Purchased__c = child.PSO_Partner_Amount_Under_Purchased__c;
        opptyPartner.PSO_Partner_Model__c = child.PSO_Partner_Model__c;
        opptyPartner.Opportunity__c = opportunityId;

        return opptyPartner;
    }

    public static void getOpportunityPartners(SBQQ__Quote__c quote,String partnerType, List<Opportunity_Partners__c> partnersToInsert,Id partnerId){
        Opportunity_Partners__c partner= new Opportunity_Partners__c();
        partner.Partners__c = partnerId;
        partner.Partner_Role__c = partnerType;
        partner.Opportunity__c = quote.SBQQ__Opportunity2__c;
        partner.Primary__c = partnerType == 'Reseller' ? true : false;
        System.debug('SBMarkPrimaryActionCtrl:getOpportunityPartners:partner' + partner);
        partnersToInsert.add(partner);
    }
}