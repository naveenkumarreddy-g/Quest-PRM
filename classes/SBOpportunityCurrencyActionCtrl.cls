/**
 * Created by Rajesh Mudunuri on 7/1/20.
 */

public without sharing class SBOpportunityCurrencyActionCtrl {

    @AuraEnabled
    public static OpportunityWrapper getOpportunityWrapper(String opportunityId) {
        OpportunityWrapper oppWrapper = new OpportunityWrapper();
        try {
            oppWrapper.currencyTypes = SBOpportunityCurrencySelector.queryCurrencyTypes();
            oppWrapper.quotes = SBOpportunityCurrencySelector.queryOpportunityQuotes(opportunityId);
        } catch (Exception ex) {
            throw new AuraHandledException('Error:' + ex.getMessage());
        }
        return oppWrapper;
    }

    @AuraEnabled
    public static QuoteLinePriceBookWrapper getQuoteLinePriceBookWrapper(String quoteId,String oppId,String currencyIsoCode) {
        QuoteLinePriceBookWrapper linePriceBookWrapper = new QuoteLinePriceBookWrapper();
        try {
            linePriceBookWrapper = validatePriceEntriesForQuoteLines(quoteId, oppId, linePriceBookWrapper,currencyIsoCode);
        } catch (Exception ex) {
            throw new AuraHandledException('Error:' + ex.getMessage());
        }
        return linePriceBookWrapper;
    }

    @AuraEnabled
    public static QuoteLinePriceBookWrapper validatePriceEntriesForQuoteLines(String quoteId, String oppId, QuoteLinePriceBookWrapper linePriceBookWrapper,String currencyIsoCode) {
        Set<Id> productIds = new Set<Id>();
        Map<Id, Id> productEntryIdsMap = new Map<Id, Id>();
        List<SBQQ__QuoteLine__c> invalidQuoteLines = new List<SBQQ__QuoteLine__c>();
        try {
            string oppQuery = QueryUtility.getObjectFieldsQuery('Opportunity') + ' From Opportunity where Id=:oppId ' ;
            System.debug('SBOpportunityCurrencyActionCtrl:Oppty Query with pse fields:  ' + oppQuery);
            oppQuery = oppQuery.replace(',pse__Test_Project_End_Date__c', '');
            oppQuery = oppQuery.replace(',pse__Test_Project_Start_Date__c', '');
            oppQuery = oppQuery.replace(',pse__test_project_end_date__c', '');
            oppQuery = oppQuery.replace(',pse__test_project_start_date__c', '');
            System.debug('SBOpportunityCurrencyActionCtrl:Oppty Query without pse fields:  ' + oppQuery);
            List<Opportunity> opportunities = (List<Opportunity>) Database.Query(oppQuery);
            Opportunity opportunity = opportunities != null && !opportunities.isEmpty() ? opportunities[0] : null;
            User salesRep = [select Id,CompanyName,Business_Unit__c from User where Id = :UserInfo.getUserId()];
            String oppCurrencyIsoCode = currencyIsoCode;
            String businessUnit = salesRep.CompanyName != null ? salesRep.CompanyName : 'Quest' ;

            String quoteBusinessUnit = Q2CUtility.getQuoteBusinessUnit(businessUnit);
            String accountRegion = opportunity.Account.Global_Geographic_Region__c;
            Pricebook2 matchingPrcPricebook2 = Q2CUtility.getPriceBookNameByRegionCurrency(quoteBusinessUnit, accountRegion, oppCurrencyIsoCode);

            string priceBookQuery = '';
            if (quoteBusinessUnit == 'OneIdentity') {
                priceBookQuery = QueryUtility.getObjectFieldsQuery('Pricebook2') + ' From Pricebook2 where CurrencyIsoCode=:oppCurrencyIsoCode AND NAME LIKE \'OI%\' AND IsActive=true ' ;

            } else {
                priceBookQuery = QueryUtility.getObjectFieldsQuery('Pricebook2') + ' From Pricebook2 where CurrencyIsoCode=:oppCurrencyIsoCode AND IsActive=true ' ;
            }

            System.debug('SBOpportunityCurrencyActionCtrl:validatePriceEntriesForQuoteLines: PriceBookQuery: ' + priceBookQuery);
            List<Pricebook2> pricebook2s = (List<Pricebook2>) Database.Query(priceBookQuery);
            system.debug('SBOpportunityCurrencyActionCtrl:validatePriceEntriesForQuoteLines: Default Pricebook is: ' + pricebook2s);
            Pricebook2 pricebook2 = pricebook2s != null && !pricebook2s.isEmpty() ? pricebook2s[0] : null;
            System.debug('\n priceBookQuery==' + priceBookQuery);
            //System.debug('\n pricebook2=='+pricebook2.Id);

            if (quoteBusinessUnit != null && matchingPrcPricebook2 != null) {
                pricebook2 = matchingPrcPricebook2;
            }

            System.debug('SBOpportunityCurrencyActionCtrl:validatePriceEntriesForQuoteLines: selected pricebook is: ' + pricebook2);
            if(pricebook2 != null){
                List<SBQQ__QuoteLine__c> quoteLines = SBOpportunityCurrencySelector.queryQuoteLines(quoteId);
                for (SBQQ__QuoteLine__c line : quoteLines) {
                    productIds.add(line.SBQQ__Product__c);
                }
                if (productIds.size() > 0) {
                    System.debug('SBOpportunityCurrencyActionCtrl:validatePriceEntriesForQuoteLines:productIds'+productIds);
                    List<PricebookEntry> pricebookEntries = SBOpportunityCurrencySelector.queryPricebookEntries(productIds, pricebook2.Id);
                    System.debug('SBOpportunityCurrencyActionCtrl:validatePriceEntriesForQuoteLines:pricebookEntries'+pricebookEntries);
                    for (PricebookEntry entry : pricebookEntries) {
                        productEntryIdsMap.put(entry.Product2Id, entry.Id);
                    }
                    for (SBQQ__QuoteLine__c line : quoteLines) {
                        if (!productEntryIdsMap.containsKey(line.SBQQ__Product__c)) {
                            invalidQuoteLines.add(line);
                        }
                    }
                }
            }

            linePriceBookWrapper.priceBookId = pricebook2 != null ? pricebook2.id : null;
            linePriceBookWrapper.invalidLines = invalidQuoteLines;
        } catch (Exception ex) {
            throw new AuraHandledException('Error:' + ex.getMessage());
        }
        return linePriceBookWrapper;
    }

    @AuraEnabled
    public static String cloneQuoteWithLines(String quoteId, String priceBookId, String currencyIsoCode, List<SBQQ__QuoteLine__c> invalidQuoteLines, Boolean currencySwitched) {
        
        System.debug('SBOpportunityCurrencyActionCtrl.cloneQuoteWithLines : PricebookId: ' + priceBookId + ' :QuoteId: ' + quoteId);
        Set<Id> productIds = new Set<Id>();
        set<Id> InvalidQuoteLine=new set <Id>();
        Map<Id, Id> productEntryIdsMap = new Map<Id, Id>();
        Map<Id, PricebookEntry> productEntrysMap = new Map<Id, PricebookEntry>();
       /* if(invalidQuoteLines.size()>0){
            For(SBQQ__QuoteLine__c InvLine: invalidQuoteLines){
                InvalidQuoteLine.add(InvLine.id);
            }
        }*/
        String clonedQuoteId = '';
        try {
            List<SBQQ__QuoteLine__c> quoteLines = SBOpportunityCurrencySelector.queryQuoteLines(quoteId);
            for (SBQQ__QuoteLine__c line : quoteLines) {
                productIds.add(line.SBQQ__Product__c);
            }
            System.debug('SBOpportunityCurrencyActionCtrl.cloneQuoteWithLines :ProductLines: ' + productIds);
            if (productIds.size() > 0) {
                List<PricebookEntry> pricebookEntries = SBOpportunityCurrencySelector.queryPricebookEntries(productIds, priceBookId);
                system.debug('SBOpportunityCurrencyActionCtrl:cloneQuoteWithLines:EntryMap :'+productEntrysMap);
                for (PricebookEntry entry : pricebookEntries) {
                    productEntryIdsMap.put(entry.Product2Id, entry.Id);
                    productEntrysMap.put(entry.Product2Id,entry);
                    
                }
            }
            clonedQuoteId = SBQuoteCloneService.cloneQuote(quoteId, priceBookId, currencyIsoCode, productEntrysMap, currencySwitched);
        } catch (Exception ex) {
            system.debug('SBOpportunityCurrencyActionCtrl:cloneQuoteWithLines:Exception stack trace'+ ex.getStackTraceString());
            throw new AuraHandledException('Error:' + ex.getMessage());
        }
        return clonedQuoteId;
    }

    @AuraEnabled
    public static String updateQuoteAsPrimary(String quoteId){
        system.debug('SBOpportunityCurrencyActionCtrl:updateQuoteAsPrimary:quoteId'+ quoteId);
        try {
            if (String.isNotBlank(quoteId)) {
                SBQQ__Quote__c quote = new SBQQ__Quote__c();
                quote.Id = quoteId;
                quote.SBPrimary__c = true;
                update quote;
            }
        } catch (Exception ex) {
            system.debug('SBOpportunityCurrencyActionCtrl:cloneQuoteWithLines:Exception stack trace' + ex.getStackTraceString());
            throw new AuraHandledException('Error:' + ex.getMessage());
        }
        return quoteId;
    }

    @AuraEnabled
    public static void updateOpportunityCurrencyCode(String currencyCode, String opportunityId) {
        try {
            System.debug('SBOpportunityCurrencyActionCtrl:updateOpportunityCurrencyCode:currencyCode'+currencyCode);
            System.debug('SBOpportunityCurrencyActionCtrl:updateOpportunityCurrencyCode:opportunityId'+opportunityId);

            List<SBQQ__Quote__c> existingQuotes = SBOpportunityCurrencySelector.queryPrimaryQuote(opportunityId);
            System.debug('SBOpportunityCurrencyActionCtrl:updateOpportunityCurrencyCode:existingQuotes'+existingQuotes);

            if (existingQuotes.size() > 0) {
                for (SBQQ__Quote__c quote : existingQuotes) {
                    //CSETHI- Don't remove primary for Web quotes sent to customer
                   if(quote.Quote_Source__c != 'Web' && quote.SBQQ__Status__c!= '3 - Sent to Customer')
                    quote.SBQQ__Primary__c = false;
                }
                update existingQuotes;
            }
            if (String.isNotBlank(opportunityId)) {
                updateOpportunityCurrency(currencyCode,opportunityId);
            }
        } catch (Exception ex) {
            throw new AuraHandledException('Error:' + ex.getMessage());
        }
    }

    public static void updateOpportunityCurrency(String currencyIsoCode,String opportunityId){
        Opportunity opportunity = new Opportunity();
        opportunity.Id = opportunityId;
        opportunity.CurrencyIsoCode = currencyIsoCode;
        opportunity.IsQuoteCloneRunning__c=true;
        update opportunity;
    }

    @AuraEnabled
    public static Boolean markQuoteAsPrimary(String quoteId) {
        System.debug('SBMarkPrimaryActionCtrl:markQuoteAsPrimary:quoteId' + quoteId);
        Boolean isSuccess = false;
        try {
            if(String.isNotBlank(quoteId)){
                SBQQ__Quote__c quote = new SBQQ__Quote__c();
                Boolean primexists=false;
                quote.Id = quoteId;
                SBQQ__Quote__c currentQuote= SBMarkPrimarySelector.queryNewPrimaryQuoteFields(quoteId);
                 System.debug('SBMarkPrimaryActionCtrl:markQuoteAsPrimary:Oppty' + currentQuote.SBQQ__Opportunity2__c);
             	List<SBQQ__Quote__c> existingWebQuotes = SBMarkPrimarySelector.queryExistingPrimaryQuoteFields(currentQuote.SBQQ__Opportunity2__c);
                System.debug('SBMarkPrimaryActionCtrl:markQuoteAsPrimary:returnedQuotes' + existingWebQuotes);
                    if (existingWebQuotes.size() > 0){
                        for(SBQQ__Quote__c exquotes : existingWebQuotes){
                            //CSETHI- Don't remove primary for Web quotes sent to customer
                          if(exquotes.Quote_Source__c == 'Web' && exquotes.SBQQ__Status__c== '3 - Sent to Customer' && exquotes.SBQQ__Primary__c==true && exquotes.id!= currentQuote.Id)
                              primexists=true;
                          
                        }  
                    }
                
				if(!primexists){
                currentQuote.SBQQ__Primary__c = true;
                update currentQuote;
                }
                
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
                    //CSETHI- Don't remove primary for Web quotes sent to customer
                    for (SBQQ__Quote__c quote : existingQuotes) {
                        if(quote.Quote_Source__c != 'Web' && quote.SBQQ__Status__c!= '3 - Sent to Customer' && quote.id!=newQuote.id)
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
					opportunity.IsQuoteCloneRunning__c	=false;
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


    public Class OpportunityWrapper{
        @AuraEnabled public List<CurrencyType> currencyTypes {get; set;}
        @AuraEnabled public List<SBQQ__Quote__c> quotes {get; set;}
    }
    public Class QuoteLinePriceBookWrapper{
        @AuraEnabled public String priceBookId {get; set;}
        @AuraEnabled public List<SBQQ__QuoteLine__c> invalidLines {get; set;}
    }
}