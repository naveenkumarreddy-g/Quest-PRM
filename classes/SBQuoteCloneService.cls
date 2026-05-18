/**
 * Created by hmudunuri on 7/9/20.
 */

public without sharing class SBQuoteCloneService {

    public static SBQQ__Quote__c queryQuote(Id quoteId){
        SBQQ__Quote__c qt = new SBQQ__Quote__c();
        String query = 'SELECT ' + String.join(new List<String>(Schema.getGlobalDescribe().get('SBQQ__Quote__c').getDescribe().fields.getMap().keySet()), ',') +
                ' ,SBQQ__Opportunity2__r.accountid,SBQQ__Opportunity2__r.Bill_To_Account__c,SBQQ__Opportunity2__r.Ship_To_Account__c,' +
                'SBQQ__Opportunity2__r.Account_Location__c,SBQQ__Opportunity2__r.Bill_To_Location__c,SBQQ__Opportunity2__r.ship_to_location__c,' +
                'SBQQ__Opportunity2__r.end_user_contact__c,SBQQ__Opportunity2__r.bill_to_contact__c,SBQQ__Opportunity2__r.Ship_To_Contact__c,' +
                'SBQQ__Opportunity2__r.Distributor__c,Bill_To_Account__r.User_Organization__c FROM SBQQ__Quote__c where Id = : quoteId';
        System.debug('SBQuoteCloneService: queryQuote: query: '+query);
        qt = Database.query(query);
        return qt;
    }


    public static List<SBQQ__QuoteLine__c> queryQuoteLines(Id quoteId){
        List<SBQQ__QuoteLine__c>  quoteLines = new List<SBQQ__QuoteLine__c >();
        String query = 'SELECT ' + String.join(new List<String>(Schema.getGlobalDescribe().get('SBQQ__QuoteLine__c').getDescribe().fields.getMap().keySet()), ',') +
                ' ,SBQQ__RenewedSubscription__r.Renewal_Base_Price__c,SBQQ__RenewedSubscription__r.CurrencyIsoCode,SBQQ__RenewedAsset__r.Renewal_Base_Price__c,SBQQ__RenewedAsset__r.CurrencyIsoCode FROM SBQQ__QuoteLine__c where SBQQ__Quote__c = : quoteId';
        System.debug('SBQuoteCloneService: queryQuoteLines: query: '+query);
        quoteLines = Database.query(query);
        return quoteLines;
    }


    public static List<Product_Sales_Credit__c> querySalesCredits(Id quoteId){
        List<Product_Sales_Credit__c>  salesCredits = new List<Product_Sales_Credit__c >();
        String query = 'SELECT ' + String.join(new List<String>(Schema.getGlobalDescribe().get('Product_Sales_Credit__c').getDescribe().fields.getMap().keySet()), ',') + ' ,Quote_Line__r.SBQQ__Product__c FROM Product_Sales_Credit__c where Quote__c = : quoteId';
        System.debug('SBQuoteCloneService: querySalesCredits: query: '+query);
        salesCredits = Database.query(query);
        return salesCredits;
    }

    public static Id cloneQuote(String quoteId,String priceBookId,String currencyIsoCode, Map<Id, PricebookEntry> productEntrysMap, Boolean currencySwitched) {
        //Similar method in OpptyQuoteCloneWithNewAccount
        
        System.debug('SBQuoteCloneService: cloneQuote: currencySwitched: '+currencySwitched);
        System.debug('SBQuoteCloneService: cloneQuote: quoteId: '+quoteId);
        SBQQ__Quote__c clonedQuote;
        Legal_Entity__mdt resellerPartnerlegalEntity = null;
        Legal_Entity__mdt distPartnerlegalEntity = null;
        boolean isDistributorPartner=false;
        Contact distributorResellerContact;
        List<SBQQ__QuoteLine__c>  quoteLines = queryQuoteLines(quoteId);
        List<SBQQ__QuoteLine__c>  quoteLinesToInsert = new List<SBQQ__QuoteLine__c >();
        Map<Id,SBQQ__QuoteLine__c> oldLineIdsByNewLinesMap = new Map<Id,SBQQ__QuoteLine__c>();
        Map<Id,Decimal> renewBaseCurrencyMap = new Map<Id,Decimal>();
        Map<Id,Decimal> renewBaseDefaultCurrencyFinalMap = new Map<Id,Decimal>();
        Map<Id,Decimal> renewBaseCurrencyFinalMap = new Map<Id,Decimal>();
        String subscriptionCurrency = '';
        SBQQ__Quote__c quote = queryQuote(quoteId);
        String oppId = quote.SBQQ__Opportunity2__c;
        string oppQuery = QueryUtility.getObjectFieldsQuery('Opportunity') + ' From Opportunity where Id=:oppId ' ;
        List<Opportunity> opportunities = (List<Opportunity>) Database.Query(oppQuery);
        Opportunity opportunity = opportunities != null && !opportunities.isEmpty() ? opportunities[0] : null;
        User salesRep = [select Id,CompanyName,Business_Unit__c from User where Id=:UserInfo.getUserId()];
        String businessUnit = salesRep.CompanyName!= null ? salesRep.CompanyName : 'Quest' ;
        String quoteBusinessUnit = Q2CUtility.getQuoteBusinessUnit(businessUnit);
        List<Opportunity_Partners__c> oppPartners = Q2CUtility.getOpportunityPartners(opportunity);
        System.debug('\n SBQuoteCloneService:cloneQuote:oppPartners=='+oppPartners);
        Opportunity_Partners__c otherResellerPartner = Q2CUtility.getResellerPartner(oppPartners);
        System.debug('\n SBQuoteCloneService:cloneQuote:otherResellerPartner=='+otherResellerPartner);
        Opportunity_Partners__c resellerPartner = Q2CUtility.getPrimaryResellerPartner(oppPartners);
        System.debug('\n SBQuoteCloneService:cloneQuote:resellerPartner=='+resellerPartner);
        Opportunity_Partners__c otherPartner = Q2CUtility.getRemainderPartner(oppPartners);
        System.debug('\n SBQuoteCloneService:cloneQuote:otherPartner=='+otherPartner);
        resellerPartner = resellerPartner == null ? otherResellerPartner : resellerPartner;
        resellerPartner = resellerPartner == null ? otherPartner : resellerPartner;
        Opportunity_Partners__c distributorPartner = Q2CUtility.getDistributorPartner(oppPartners);
        System.debug('\n SBQuoteCloneService:cloneQuote:distributorPartner=='+distributorPartner);
        boolean directSales = Q2CUtility.isDirectSalesMotion(oppPartners);
        boolean tier2Sales = Q2CUtility.isTier2SalesMotion(oppPartners);
        boolean tier3Sales = Q2CUtility.isTier3SalesMotion(oppPartners);
        System.debug('\n SBQuoteCloneService:cloneQuote:directSales=='+directSales);
        System.debug('\n SBQuoteCloneService:cloneQuote:tier2Sales=='+tier2Sales);
        System.debug('\n SBQuoteCloneService:cloneQuote:tier3Sales=='+tier3Sales);
		executionFlowUtility.OpportunityCloneRunning= true;
        clonedQuote = quote.clone(false, true, false, false);
        setClonedQuoteSource(clonedQuote, directSales);
        
        //LDW 2/17/22 combining this logic with oppty clone with new account, oppty is null in SB's clone but poppulated for oppty clone
        setClonedQuoteFields(clonedQuote, quote, currencyIsoCode, priceBookId, opportunity);
        
        setClonedQuotePartners(clonedQuote, quote, tier2Sales, resellerPartner, resellerPartnerlegalEntity, quoteBusinessUnit, tier3Sales, distributorPartner);
        insert clonedQuote;
        System.debug('SBQuoteCloneService: cloneQuote: quote: '+quote);
        System.debug('SBQuoteCloneService: cloneQuote: clonedQuote: '+clonedQuote);
		executionFlowUtility.OpportunityCloneRunning= false;
        for (SBQQ__QuoteLine__c line : quoteLines) {
            if (currencySwitched && quote.SBQQ__Type__c == 'Renewal') {
                if (line.SBQQ__RenewedSubscription__c != null && String.IsNotBlank(line.SBQQ__RenewedSubscription__r.CurrencyIsoCode)) {
                    subscriptionCurrency = line.SBQQ__RenewedSubscription__r.CurrencyIsoCode;
                    if (line.SBQQ__RenewedSubscription__r.Renewal_Base_Price__c != null) {
                        renewBaseCurrencyMap.put(line.Id, line.SBQQ__RenewedSubscription__r.Renewal_Base_Price__c);
                    }
                    subscriptionCurrency = line.SBQQ__RenewedSubscription__r.CurrencyIsoCode;
                } else if (line.SBQQ__RenewedAsset__c != null && String.IsNotBlank(line.SBQQ__RenewedAsset__r.CurrencyIsoCode)) {
                    if (line.SBQQ__RenewedAsset__r.Renewal_Base_Price__c != null) {
                        renewBaseCurrencyMap.put(line.Id, line.SBQQ__RenewedAsset__r.Renewal_Base_Price__c);
                    }
                    subscriptionCurrency = line.SBQQ__RenewedAsset__r.CurrencyIsoCode;
                }
            }
            else
            {
                //LDW BKFX-626 need to convert special price field on the quote too, so I always need the base currency not just for renewals
                subscriptioncurrency = line.currencyisocode;
            }
        }
        if(Test.isRunningTest()){
            subscriptionCurrency = 'USD';
        }
        Decimal defaultCurrencyRate = 0;
        Decimal finalCurrencyRate = 0;
        if(currencySwitched){
            DatedConversionRate[] priorRate = SBOpportunityCurrencySelector.queryDatedExchangeEntry(subscriptionCurrency);
            DatedConversionRate[] newRate = SBOpportunityCurrencySelector.queryDatedExchangeEntry(currencyIsoCode);
            System.debug('SBQuoteCloneService: cloneQuote: subscriptionCurrency: '+subscriptionCurrency);
            System.debug('SBQuoteCloneService: cloneQuote: currencyIsoCode: '+currencyIsoCode);
            System.debug('SBQuoteCloneService: cloneQuote: currencySwitched: '+priorRate);
            System.debug('SBQuoteCloneService: cloneQuote: currencySwitched: '+newRate);

            // First converting previous currency into USD which is default currency for dated Exchanges
            if(priorRate.size()>0){
                defaultCurrencyRate = 1/priorRate[0].ConversionRate ;
                System.debug('SBQuoteCloneService: cloneQuote: defaultCurrencyRate: '+defaultCurrencyRate);
                finalCurrencyRate = defaultCurrencyRate*newRate[0].ConversionRate;
                System.debug('SBQuoteCloneService: cloneQuote: finalCurrencyRate: '+finalCurrencyRate);
            }
            for(Id lineId : renewBaseCurrencyMap.keySet()){
                if(renewBaseCurrencyMap.containsKey(lineId)){
                    System.debug('SBQuoteCloneService: cloneQuote: lineId:renewBaseCurrencyMap.get(lineId)*finalCurrencyRate  '+lineId +' ::: '+renewBaseCurrencyMap.get(lineId)*finalCurrencyRate);
                    renewBaseDefaultCurrencyFinalMap.put(lineId,renewBaseCurrencyMap.get(lineId)*finalCurrencyRate);
                }
            }
        }

        system.debug('*** ldw SBQuoteCloneService productEntrysMap ' + productEntrysMap);

        for (SBQQ__QuoteLine__c line : quoteLines) {
            if(productEntrysMap.containsKey(line.SBQQ__Product__c)){
                SBQQ__QuoteLine__c newLine = line.clone(false, true, false, false);
                Double unitPrice = productEntrysMap.get(line.SBQQ__Product__c).UnitPrice;
                system.debug('*** ldw SBQuoteCloneService unit price ' + unitPrice + ' for product id ' + line.sbqq__product__c + ', quote line ' + line.id);
                newLine.SBQQ__Quote__c  = clonedQuote.id;
                newLine.SBQQ__PricebookEntryId__c = productEntrysMap.get(line.SBQQ__Product__c).Id;
                system.debug('*** ldw SBQuoteCloneService pricebook entry id ' + newLine.SBQQ__PricebookEntryId__c + ' for product id ' + line.sbqq__product__c);
                newLine.CurrencyIsoCode = currencyIsoCode;
                if(currencySwitched && quote.SBQQ__Type__c == 'Quote'){
                    system.debug('*** ldw SBQuoteCloneService quote');
                    newLine.SBQQ__ListPrice__c = unitPrice;
                    newLine.sbqq__specialprice__c = unitPrice;
                    newLine.SBQQ__OriginalPrice__c = unitPrice;
                    newLine.SBQQ__AdditionalDiscountAmount__c = null;
                    newLine.SBQQ__Discount__c = null;
                }else if(currencySwitched && quote.SBQQ__Type__c == 'Renewal'){
                    system.debug('*** ldw SBQuoteCloneService renewal');
                    newLine.SBQQ__AdditionalDiscountAmount__c = null;
                    newLine.SBQQ__Discount__c = null;
                    newLine.SBQQ__ListPrice__c = renewBaseDefaultCurrencyFinalMap.containsKey(line.Id) ? renewBaseDefaultCurrencyFinalMap.get(line.Id) : newLine.SBQQ__ListPrice__c;
                    newLine.Renewal_Base_Price__c = renewBaseDefaultCurrencyFinalMap.containsKey(line.Id) ? renewBaseDefaultCurrencyFinalMap.get(line.Id) : newLine.SBQQ__ListPrice__c;
                } else {
                    system.debug('*** ldw SBQuoteCloneService invalid quote type ' + quote.sbqq__type__c + ' or currency switched is false (' + currencySwitched + ')');
                }
                
                system.debug('*** ldw SBQuoteCloneService currencySwitched = ' + currencyswitched + ', special price ' + newLine.special_price__c + ', rate ' + finalCurrencyRate);
                //LDW BKFX-626 need to convert special price field on the quote too, so I always need the base currency not just for renewals
                if (currencySwitched && newLine.Special_Price__c != null && newLine.Special_Price__c != 0.0)
                {
                	newLine.Special_Price__c = newLine.Special_Price__c * finalCurrencyRate;    
                    system.debug('*** ldw SBQuoteCloneService new special price ' + newLine.special_price__c);
                }
                
                //ldw 2/17/22 Clear out tax
                newLine.TaxAmount__c = 0;
                
                oldLineIdsByNewLinesMap.put(line.id,newLine);
                quoteLinesToInsert.add(newLine);
            }
        }
        System.debug('SBQuoteCloneService: cloneQuote: quoteLinesToInsert: '+oldLineIdsByNewLinesMap.values());

        if(oldLineIdsByNewLinesMap.keySet().size()>0){
            insert oldLineIdsByNewLinesMap.values();

            for(SBQQ__QuoteLine__c line : oldLineIdsByNewLinesMap.values()){
                system.debug('*** ldw SBQuoteCloneService cloned quote line ' + line.id + ', list price ' + line.SBQQ__ListPrice__c);

                if(line.SBQQ__RequiredBy__c != null && oldLineIdsByNewLinesMap.containsKey(line.SBQQ__RequiredBy__c)){
                    line.SBQQ__RequiredBy__c = oldLineIdsByNewLinesMap.get(line.SBQQ__RequiredBy__c).Id;
                }
            }
            update oldLineIdsByNewLinesMap.values();
        }

        List<Quote_Partner__c> quotePartners = new List<Quote_Partner__c>();
        for (Opportunity_Partners__c opptyPartner : oppPartners) {
            quotePartners.add(getQuotePartnerFromOpptyPartner(opptyPartner,clonedQuote.Id,currencyIsoCode));
        }
        System.debug('SBQuoteCloneService:cloneQuote:quotePartners Size'+quotePartners.size());
        if(quotePartners.size()>0){
            insert quotePartners;
            System.debug('SBQuoteCloneService:cloneQuote:quotePartners'+quotePartners);
        }
        return clonedQuote.Id;
    }

    public static void setClonedQuoteSource(SBQQ__Quote__c clonedQuote,Boolean directSales){
        if (directSales) {
            clonedQuote.Quote_Source__c = 'Direct';
            clonedQuote.Document_Type__c='Standard';
        } else {
            clonedQuote.Auto_Renewal__c = false; 
            clonedQuote.Quote_Source__c = 'Channel';
            clonedQuote.Document_Type__c='Channel';
        }
        System.debug('SBQuoteCloneService:setClonedQuoteFields:setClonedQuoteSource '+clonedQuote);
    }

    //LDW 2/17/22 combining this logic with oppty clone with new account, oppty is null in SB's clone but poppulated for oppty clone
    public static void setClonedQuoteFields(SBQQ__Quote__c clonedQuote, SBQQ__Quote__c quote,String currencyIsoCode, String priceBookId, Opportunity theOppty){
        clonedQuote.CurrencyIsoCode = currencyIsoCode;
        clonedQuote.SBQQ__PriceBook__c = priceBookId;
        clonedQuote.SBQQ__PricebookId__c = priceBookId;
        clonedQuote.SBQQ__Account__c = theOppty.accountId;  //CRMEHMT-1205 quote's account needs to match oppty account not carry over from old quote.
        clonedQuote.End_User_Account__c = theOppty.accountid;
        clonedQuote.Bill_To_Account__c  = theOppty.Bill_To_Account__c;
        clonedQuote.Ship_To_Account__c  = theOppty.Ship_To_Account__c;
        clonedQuote.End_User_Location__c = theOppty.Account_Location__c;
        clonedQuote.Bill_To_Location__c = theOppty.Bill_To_Location__c;
        clonedQuote.ship_to_location__c = theOppty.ship_to_location__c;
        clonedQuote.end_user_contact__c = theOppty.end_user_contact__c;
        clonedQuote.bill_to_contact__c = theOppty.bill_to_contact__c;
        clonedQuote.Ship_To_Contact__c = theOppty.Ship_To_Contact__c;
        clonedQuote.SBQQ__Distributor__c = theOppty.Distributor__c;
        clonedQuote.SBQQ__PrimaryContact__c = quote.SBQQ__PrimaryContact__c;
        clonedQuote.SBQQ__Partner__c = null;
        clonedQuote.SBPrimary__c = false;
        clonedQuote.SBQQ__Primary__c = false;
        clonedQuote.SBQQ__Status__c = 'Draft';
        
        if(quote.Auto_Renewal__c==true)
           clonedQuote.Auto_Renewal__c=true; 
        
        clonedQuote.SBQQ__Status__c = 'Draft';
        clonedQuote.Bypass_Approval__c = false; //LDW here down
        clonedQuote.Bypass_Approval_Date__c = null;
        clonedQuote.Bypass_Approval_User__c = null;
        clonedQuote.ApprovalStatus__c = '';
        clonedQuote.SubmittedDate__c = null;
        clonedQuote.SubmittedUser__c = null;
        
        //LDW 2/17/22 clear out tax fields - these are the ones set in the TaxAPI class
        clonedQuote.Bill_To_Oracle_Customer__c = null;
        clonedQuote.Ship_To_Oracle_Customer__c = null;
        clonedQuote.Ship_To_Tax_Area_Id__c = null;
        clonedQuote.Tax_Call_Flag__c = false;
        clonedQuote.TaxCalculated__c = false;
        clonedQuote.VAT_Registration__c = '';
        clonedQuote.Estimated_Tax__c = 0;    
        clonedQuote.Oracle_VAT_Status__c = null;
        
        //LDW 2/17 - for SB clone quote (no new oppty) this oppty is the quote's oppty so no set change.  For clone oppty & quote for new account
        //this oppty is the newly cloned one.
        clonedQuote.SBQQ__Opportunity2__c = theOppty.id;	
        
        System.debug('SBQuoteCloneService:setClonedQuoteFields:clonedQuote '+clonedQuote);
    }

    public static void setClonedQuotePartners(SBQQ__Quote__c clonedQuote, SBQQ__Quote__c quote, Boolean tier2Sales,Opportunity_Partners__c resellerPartner,
            Legal_Entity__mdt resellerPartnerlegalEntity,String quoteBusinessUnit, Boolean tier3Sales,Opportunity_Partners__c distributorPartner){
        if (tier2Sales) {
            if (resellerPartner != null) {
                System.debug(LoggingLevel.DEBUG, 'SBQuoteCloneService:cloneQuote:Reseller Bill To');
                System.debug('\n SBQuoteCloneService:cloneQuote:22 resellerPartner=='+resellerPartner);
                clonedQuote.SBQQ__Partner__c = resellerPartner != null ? resellerPartner.Partners__c : null;
                resellerPartnerlegalEntity = Q2CUtility.getLegalEntity(quoteBusinessUnit,  quote.Bill_To_Account__r.User_Organization__c);
                clonedQuote.BillToLegalEntity__c = resellerPartnerlegalEntity != null ? resellerPartnerlegalEntity.Label : '84 - United States';
            }

        } else if (tier3Sales) {

            if (distributorPartner != null) {
                System.debug(LoggingLevel.DEBUG, 'SBQuoteCloneService:cloneQuote:Distributor Bill To');
                System.debug('\n SBQuoteCloneService:cloneQuote:22 distributorPartner=='+distributorPartner);

                clonedQuote.SBQQ__distributor__c = distributorPartner.Partners__c;
                clonedQuote.SBQQ__Partner__c = distributorPartner.Partners__c;

                resellerPartnerlegalEntity = Q2CUtility.getLegalEntity(quoteBusinessUnit,  quote.Bill_To_Account__r.User_Organization__c);
                clonedQuote.BillToLegalEntity__c = resellerPartnerlegalEntity != null ? resellerPartnerlegalEntity.Label : '84 - United States';
            }

            if (resellerPartner != null) {
                clonedQuote.SBQQ__Partner__c = resellerPartner.Partners__c;
                clonedQuote.Buying_Party_Account__c = resellerPartner.Partners__c;
            }
        }
        System.debug('SBQuoteCloneService:setClonedQuoteFields:setClonedQuotePartners '+clonedQuote);
    }

    public static Quote_Partner__c getQuotePartnerFromOpptyPartner(Opportunity_Partners__c opptyPartner,String quoteId,String currencyIsoCode) {
        Quote_Partner__c quotePartner = new Quote_Partner__c();
        quotePartner.CurrencyIsoCode = currencyIsoCode;
        quotePartner.Partner__c = opptyPartner.Partners__c;
        quotePartner.Partner_Role__c = opptyPartner.Partner_Role__c;
        quotePartner.Primary__c = opptyPartner.Primary__c;
        quotePartner.PSO_Partner_Amount_Under_Purchased__c = opptyPartner.PSO_Partner_Amount_Under_Purchased__c;
        quotePartner.PSO_Partner_Model__c = opptyPartner.PSO_Partner_Model__c;
        quotePartner.Quote__c = quoteId;
        System.debug('SBQuoteCloneService:getQuotePartnerFromOpptyPartner:quotePartner'+quotePartner);
        return quotePartner;
    }

    public static List<PricebookEntry> queryPricebookEntries(Set<Id> productIds, String priceBookId){

        return[SELECT Id,
                Pricebook2Id,
                Product2Id,
                UnitPrice
        FROM PricebookEntry
        WHERE Pricebook2Id =:priceBookId AND Product2Id =:productIds AND IsActive = TRUE];
    }

}