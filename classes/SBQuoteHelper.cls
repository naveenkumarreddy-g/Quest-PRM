public class SBQuoteHelper {
    public static String QUOTE_STATUS ='2 - Approved by Mgmt';
    public static String GENERIC_SKU = 'GENERIC-CONTRACT-SKU';
    public static String BACK_MAINTAINANCE_LINE_TYPE = 'Back Maintenance';
    public static STRING SAAS_SOFTWARE_LINE_TYPE= 'SAAS Software';
	public static STRING LICENSE_SUB_LINE_TYPE= 'OnPremise Subscription';
    
    public static void addGenericSKU(List<SBQQ__Quote__c> newQuoteList, Map<Id,SBQQ__Quote__c> oldQuoteMap){
        String quoteId = newQuoteList[0].Id;
        String priceBookId = '';
        try{
            if (String.isNotBlank(quoteId) && newQuoteList[0].SBQQ__Status__c == QUOTE_STATUS &&  newQuoteList[0].SBQQ__Status__c != oldQuoteMap.get(newQuoteList[0].Id).SBQQ__Status__c) {
                List<SBQQ__QuoteLine__c> netNewQuoteLines = [SELECT Id,SBQQ__StartDate__c,SBQQ__EndDate__c,SBQQ__PricebookEntryId__c,SBQQ__Quote__r.SBQQ__PriceBook__c
                                                             FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c =: quoteId AND SBQQ__SubscriptionPricing__c = 'Fixed Price'];
                if (netNewQuoteLines.size() == 0) {
                    System.debug('SBQuoteLineHelper:addGenericSKU' + netNewQuoteLines);
                    //Add UPG QuoteLine
                    List<SBQQ__QuoteLine__c> quoteLineLst = [SELECT Id,SBQQ__StartDate__c,SBQQ__EndDate__c,SBQQ__PricebookEntryId__c,SBQQ__BillingFrequency__c,SBQQ__ChargeType__c,
                                                             SBQQ__BillingType__c,SBQQ__Quote__r.SBQQ__PriceBook__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c =:quoteId 
                                                             AND SBQQ__SubscriptionPricing__c = ''];
                    SBQQ__QuoteLine__c exQL = quoteLineLst[0];
                    priceBookId = exQL.SBQQ__Quote__r.SBQQ__PriceBook__c;
                    PriceBookEntry genericProduct = [SELECT Id,Product2Id FROM PriceBookEntry WHERE ProductCode =:GENERIC_SKU AND isActive = true AND Pricebook2Id =:priceBookId];                   
                    //Insert New QuoteLine
                    SBQQ__QuoteLine__c newQL = getGenericSKUQuoteLine(quoteId, genericProduct.Product2Id, genericProduct.Id,exQL);   
                    System.debug('SBQuoteLineHelper:init:newQL' + newQL);
                    insert newQL; 
                }
            }
        } catch(Exception ex){
            System.debug('SBQuoteLineHelper:addGenericSKU:ex' + ex.getMessage());
        }
    } 
    
    public static String createRenewalBackMaintainanceQL(String contractId){
        
        String quoteId = '';
        String priceBookId = '';
        SBContractRenewService renewer = new SBContractRenewService();
        SBContractRenewService.RenewalContext renewalContext = new SBContractRenewService.RenewalContext();
        renewalContext.renewedContracts = [SELECT Id FROM Contract WHERE Id =:contractId];
        String renewalContextJson = JSON.serialize(renewalContext);
        System.debug('SBQuoteLineHelper:createRenewalBackMaintainanceQL:renewalContextJson' + renewalContextJson);
        
        QuoteModel[] quote = renewer.createRenewQuote(null,renewalContextJson);
        for(QuoteModel qt: quote){
            quoteId = qt.record.Id;
            priceBookId = qt.record.SBQQ__PriceBook__c;
        }
        
        System.debug('SBQuoteLineHelper:createRenewalBackMaintainanceQL:quote' + quote); 
        System.debug('SBQuoteLineHelper:createRenewalBackMaintainanceQL:quote' + quoteId);
        return quoteId;        
    }
    
    public static String addBackwardMaintenanceLines(String quoteId){
        
        String priceBookId = '';
        SBQQ__Quote__c quote = queryQuote(quoteId);
        quote.Is_Renewal_Dates_Set__c = true;
        update quote;
        System.debug('SBQuoteLineHelper:addBackwardMaintenanceLines:quote' + quote); 
        System.debug('SBQuoteLineHelper:addBackwardMaintenanceLines:quote' + quoteId);
        if(quote != null){
            insertBackwardMaintainanceQuoteLines(quoteId, quote.SBQQ__PriceBook__c);
        }
        return quoteId;        
    }
    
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
    
    public static void insertBackwardMaintainanceQuoteLines(String quoteId, String priceBookId){          
        Boolean insertBackMaintainanceLines = false;
        String parentSKU = '';
        String requiredBy = '';
        Decimal quantity =0.0;
        String contractId = '';
        String currencyCode = '';
        List<SBQQ__QuoteLine__c> toUpdateQLLst = new List<SBQQ__QuoteLine__c>();
        List<SBQQ__QuoteLine__c> missingDiscSchedQLLst = new List<SBQQ__QuoteLine__c>();
        try{
            List<SBQQ__QuoteLine__c> renewalQtLines = [SELECT id,SBQQ__Quote__r.SBQQ__StartDate__c, SBQQ__EndDate__c,SBQQ__StartDate__c,Quote_Line_Type__c,SBQQ__Quote__r.SBQQ__Type__c,Product_Type2__c,
                                                       SBQQ__Quote__r.SBQQ__PriceBook__c,SBQQ__ProductOption__c,SBQQ__ProductOption__r.SBQQ__ConfiguredSKU__c,SBQQ__RequiredBy__c,SBQQ__RequiredBy__r.SBQQ__Product__c,
                                                       SBQQ__RenewedSubscription__r.SBQQ__EndDate__c,SBQQ__Quantity__c,SBQQ__OptionLevel__c, SBQQ__RenewedSubscription__r.SBQQ__Contract__r.EndDate,
                                                       SBQQ__RenewedSubscription__r.SBQQ__Contract__c,SBQQ__RenewedSubscription__c,SBQQ__RenewedSubscription__r.SBQQ__RenewalPrice__c,SBQQ__Product__c,
                                                       SBQQ__RenewedSubscription__r.SBQQ__NetPrice__c,SBQQ__Quote__r.CurrencyIsoCode,SBQQ__Product__r.ProductCode,SBQQ__Product__r.SBQQ__DiscountSchedule__c,SBQQ__DiscountSchedule__c
                                                       FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c =: quoteId];
            System.debug('SBQuoteLineHelper:insertBackwardMaintainanceQuoteLines:renewalQtLines' + renewalQtLines); 
            Map<String,SBQQ__QuoteLine__c> parentQuoteLineMap = new Map<String,SBQQ__QuoteLine__c>();
            List<SBQQ__QuoteLine__c> renewalMaintainaceQuoteLineLst = new List<SBQQ__QuoteLine__c>();
            for(SBQQ__QuoteLine__c ql: renewalQtLines){
                if(ql.SBQQ__RenewedSubscription__c != null && ql.SBQQ__RenewedSubscription__r.SBQQ__EndDate__c < System.TODAY() && ql.Product_Type2__c.containsIgnoreCase('MAINTENANCE RENEWAL')){//&& ql.Quote_Line_Type__c =='Renewal Maintenance'){//&& ql.SBQQ__StartDate__c < ql.SBQQ__RenewedSubscription__r.SBQQ__EndDate__c
                    insertBackMaintainanceLines = true;
                    parentSKU = String.isNotBlank(ql.SBQQ__RequiredBy__r.SBQQ__Product__c) ? ql.SBQQ__RequiredBy__r.SBQQ__Product__c : ql.SBQQ__Product__c;// ql.SBQQ__ProductOption__r.SBQQ__ConfiguredSKU__c;
                    parentQuoteLineMap.put(parentSKU,ql);
                    renewalMaintainaceQuoteLineLst.add(ql);
                    
                    ql.SBQQ__StartDate__c = System.Today();
                    if(ql.SBQQ__EndDate__c == null){
                        ql.SBQQ__EndDate__c = System.Today().ADDMONTHS(12);
                    }
                    toUpdateQLLst.add(ql);
                    contractId = ql.SBQQ__RenewedSubscription__r.SBQQ__Contract__c;
                    currencyCode = ql.SBQQ__Quote__r.CurrencyIsoCode;
                    System.debug('SBQuoteLineHelper:insertBackwardMaintainanceQuoteLines:parentSKU' + parentSKU);
                } else if(ql.SBQQ__Product__r.SBQQ__DiscountSchedule__c != null && ql.SBQQ__DiscountSchedule__c == null){
                    ql.SBQQ__DiscountSchedule__c = ql.SBQQ__Product__r.SBQQ__DiscountSchedule__c;
                    missingDiscSchedQLLst.add(ql);
                }
            }
            System.debug('SBQuoteLineHelper:insertBackwardMaintainanceQuoteLines:renewalMaintainaceQuoteLineLst:'+renewalMaintainaceQuoteLineLst);
            if(insertBackMaintainanceLines){
                //get reinstatement and correseponding backward maintainance sku                
                Map<String,List<SBQQ__ProductOption__c>> productOptionMap = getBackwardMaintainanceProducts(parentQuoteLineMap.keySet(), priceBookId);
                System.debug('SBQuoteLineHelper:insertBackwardMaintainanceQuoteLines:productOptionMap'+productOptionMap);
                // Map<String,Decimal> renewalPriceMap = getRenewalPrice(contractId,parentQuoteLineMap.keySet());
                insertBMQuoteLines(quoteId, priceBookId,currencyCode,toUpdateQLLst, productOptionMap, renewalMaintainaceQuoteLineLst);
            }
            if(missingDiscSchedQLLst.size() > 0){
                update missingDiscSchedQLLst;
            }
        }catch(Exception ex){
            System.debug('SBQuoteLineHelper:insertBackwardMaintainanceQuoteLines' + ex.getMessage()); 
        }
    }
    
    public static void insertBMQuoteLines(String quoteId, String priceBookId,String currencyCode, List<SBQQ__QuoteLine__c> toUpdateQLLst, 
                                          Map<String,List<SBQQ__ProductOption__c>> productOptionMap, List<SBQQ__QuoteLine__c> renewalMaintainaceQuoteLineLst){
                                              List<SBQQ__QuoteLine__c> renewalQtLines = [SELECT id,SBQQ__Quote__r.SBQQ__StartDate__c, SBQQ__EndDate__c,SBQQ__StartDate__c,Quote_Line_Type__c,SBQQ__Quote__r.SBQQ__Type__c,Product_Type2__c,
                                                                                         SBQQ__Quote__r.SBQQ__PriceBook__c,SBQQ__ProductOption__c,SBQQ__ProductOption__r.SBQQ__ConfiguredSKU__c,SBQQ__RequiredBy__c,SBQQ__RequiredBy__r.SBQQ__Product__c,
                                                                                         SBQQ__RenewedSubscription__r.SBQQ__EndDate__c,SBQQ__Quantity__c,SBQQ__OptionLevel__c, SBQQ__RenewedSubscription__r.SBQQ__Contract__r.EndDate,
                                                                                         SBQQ__RenewedSubscription__r.SBQQ__Contract__c,SBQQ__RenewedSubscription__c,SBQQ__RenewedSubscription__r.SBQQ__RenewalPrice__c,SBQQ__Product__c,
                                                                                         SBQQ__RenewedSubscription__r.SBQQ__NetPrice__c,SBQQ__Quote__r.CurrencyIsoCode,SBQQ__Product__r.ProductCode,SBQQ__Product__r.SBQQ__DiscountSchedule__c,SBQQ__DiscountSchedule__c
                                                                                         FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c =: quoteId];                                      
                                              List<SBQQ__QuoteLine__c> qlLst = new List<SBQQ__QuoteLine__c>();
                                              Map<String,PriceBookEntry> priceBookEntryMap = new Map<String,PriceBookEntry>();                                      
                                              try{
                                                  If(productOptionMap.size() > 0){
                                                      List<PriceBookEntry> pbEntryLst = [SELECT Id,Product2Id,productCode,unitPrice,Product2.SBQQ__SubscriptionPricing__c,Product2.Description,
                                                                                         Product2.SBQQ__ChargeType__c, Product2.SBQQ__BillingType__c, Product2.SBQQ__BillingFrequency__c,Product2.SBQQ__SubscriptionType__c,Product2.Product_Type2__c,CurrencyIsoCode
                                                                                         FROM PriceBookEntry WHERE ProductCode IN: productOptionMap.keySet() AND isActive = true 
                                                                                         AND Pricebook2Id =:priceBookId AND CurrencyIsoCode=:currencyCode];    
                                                      for(PriceBookEntry p: pbEntryLst){
                                                          priceBookEntryMap.put(p.Product2Id,p);                                       
                                                      }
                                                      
                                                      Set<String> allBMParentQlProducts = new Set<String>();
                                                      
                                                      for(SBQQ__QuoteLine__c q: renewalMaintainaceQuoteLineLst){
                                                          //Insert New QuoteLine
                                                          If(priceBookEntryMap.get(q.SBQQ__Product__c) != null){
                                                              List<SBQQ__ProductOption__c> allPOs = productOptionMap.get(q.SBQQ__Product__r.ProductCode);
                                                              if(allPOs != null){
                                                                  for(SBQQ__ProductOption__c po: allPOs){
                                                                      if(po.SBQQ__ConfiguredSKU__c == q.SBQQ__RequiredBy__r.SBQQ__Product__c || 
                                                                         po.SBQQ__ConfiguredSKU__c == q.SBQQ__Product__c){
                                                                             SBQQ__QuoteLine__c newQL = getQuoteLine(quoteId, priceBookEntryMap.get(q.SBQQ__Product__c), po, q.SBQQ__Quantity__c,
                                                                                                                     q.Id, q.SBQQ__OptionLevel__c != null ? q.SBQQ__OptionLevel__c+1 : 1,
                                                                                                                     !Test.isRunningTest() ? q.SBQQ__RenewedSubscription__r.SBQQ__Contract__r.EndDate.ADDDAYS(1) : System.today()-1);
                                                                             qlLst.add(newQL);
                                                                             allBMParentQlProducts.add(q.SBQQ__Product__c);
                                                                         }
                                                                  }
                                                              }
                                                          }
                                                          //Add Reinstatement Line
                                                          for(String p: productOptionMap.keySet()){
                                                              System.debug('productOptionMap Key: ' + p);  
                                                              If(p != null && p.containsIgnoreCase('REINSTA')){
                                                                  List<SBQQ__ProductOption__c> allPOs = productOptionMap.get(p);
                                                                  for(SBQQ__ProductOption__c po: allPOs){
                                                                      System.debug('po.SBQQ__ConfiguredSKU__c: ' + po.SBQQ__ConfiguredSKU__c);
                                                                      System.debug('q.SBQQ__RequiredBy__r.SBQQ__Product__c: ' + q.SBQQ__RequiredBy__r.SBQQ__Product__c); 
                                                                      if(po.SBQQ__ConfiguredSKU__c == q.SBQQ__Product__c){
                                                                          SBQQ__QuoteLine__c reinstQL = getQuoteLine(quoteId, priceBookEntryMap.get(po.SBQQ__OptionalSKU__c), po, q.SBQQ__Quantity__c,
                                                                                                                     q.Id, q.SBQQ__OptionLevel__c != null ? q.SBQQ__OptionLevel__c+1 : 1,
                                                                                                                     !Test.isRunningTest() ? q.SBQQ__RenewedSubscription__r.SBQQ__Contract__r.EndDate.ADDDAYS(1) : System.today()-1);
                                                                          qlLst.add(reinstQL);
                                                                      }
                                                                  }
                                                              }
                                                          }
                                                          
                                                      }
                                                      System.debug('SBQuoteLineHelper:insertBMQuoteLines:qlLst' + qlLst);  
                                                      
                                                      if(qlLst.size() > 0){
                                                          insert qlLst; 
                                                      } 
                                                      if(toUpdateQLLst.size() > 0){
                                                          update toUpdateQLLst;
                                                      }
                                                      
                                                      //For Inserting Child Options on BM Lines
                                                      List<SBQQ__QuoteLine__c> childQLLst = new List<SBQQ__QuoteLine__c>();
                                                      Set<String> allChildPOProductIds = new Set<String>();
                                                      Map<String, SBQQ__QuoteLine__c> parentQLIdChildSKUToChildQL = new Map<String, SBQQ__QuoteLine__c>();
                                                      for(SBQQ__QuoteLine__c ql: renewalQtLines){
                                                          System.debug('ql.SBQQ__Product__r.ProductCode: '+ql.SBQQ__Product__r.ProductCode);
                                                          System.debug('ql.SBQQ__RequiredBy__c: '+ql.SBQQ__RequiredBy__c);
                                                          System.debug('ql.Quote_Line_Type__c: '+ql.Quote_Line_Type__c);
                                                          
                                                          if(String.isNotBlank(ql.SBQQ__RequiredBy__c) && ql.Quote_Line_Type__c != BACK_MAINTAINANCE_LINE_TYPE){
                                                              String key = ql.SBQQ__RequiredBy__c+'::'+ql.SBQQ__Product__c;
                                                              System.debug('key: '+key);
                                                              parentQLIdChildSKUToChildQL.put(key, ql);
                                                              allChildPOProductIds.add(ql.SBQQ__Product__c);
                                                          }
                                                      }
                                                      Map<String,PriceBookEntry> childPriceBookEntryMap = new Map<String,PriceBookEntry>();
                                                      List<PriceBookEntry> childpbEntryLst = [SELECT Id,Product2Id,productCode,unitPrice,Product2.SBQQ__SubscriptionPricing__c,Product2.Description,
                                                                                              Product2.SBQQ__ChargeType__c, Product2.SBQQ__BillingType__c, Product2.SBQQ__BillingFrequency__c,Product2.SBQQ__SubscriptionType__c,Product2.Product_Type2__c,CurrencyIsoCode
                                                                                              FROM PriceBookEntry WHERE Product2Id IN: allChildPOProductIds AND isActive = true 
                                                                                              AND Pricebook2Id =:priceBookId AND CurrencyIsoCode=:currencyCode];    
                                                      for(PriceBookEntry p: childpbEntryLst){
                                                          childPriceBookEntryMap.put(p.Product2Id,p);                                       
                                                      }
                                                      Map<String, List<SBQQ__ProductOption__c>> allBMParentChildOptions = getAllProductOptions(allBMParentQlProducts);
                                                      for(SBQQ__QuoteLine__c bmLine: qlLst){
                                                          List<SBQQ__ProductOption__c> childPOs = allBMParentChildOptions.get(bmLine.SBQQ__Product__c);
                                                          if(childPOs != null){
                                                              System.debug('childPOs: '+childPOs.size());
                                                              for(SBQQ__ProductOption__c po: childPOs){
                                                                  String key = bmLine.SBQQ__RequiredBy__c+'::'+po.SBQQ__OptionalSKU__c;
                                                                  System.debug('key: '+key);
                                                                  if(parentQLIdChildSKUToChildQL.containsKey(key) && 
                                                                     childPriceBookEntryMap.containsKey(po.SBQQ__OptionalSKU__c)){
                                                                         SBQQ__QuoteLine__c mainRenewalQL = parentQLIdChildSKUToChildQL.get(key);
                                                                         SBQQ__QuoteLine__c newQL = getQuoteLine(bmLine.SBQQ__Quote__c, childPriceBookEntryMap.get(po.SBQQ__OptionalSKU__c), po, mainRenewalQL.SBQQ__Quantity__c,
                                                                                                                 bmLine.Id, bmLine.SBQQ__OptionLevel__c != null ? bmLine.SBQQ__OptionLevel__c+1 : 1,
                                                                                                                 bmLine.SBQQ__StartDate__c);
                                                                         childQLLst.add(newQL);
                                                                     }
                                                              }
                                                          }
                                                      }
                                                      if(childQLLst.size() > 0){
                                                          insert childQLLst; 
                                                      } 
                                                      System.debug('childQLLst: '+childQLLst.size());
                                                  }
                                              }catch(Exception ex){
                                                  System.debug('SBQuoteLineHelper:init:newQL' + ex.getStackTraceString()); 
                                                  System.debug('SBQuoteLineHelper:init:newQL' + ex.getLineNumber()); 
                                                  System.debug('SBQuoteLineHelper:init:newQL' + ex.getMessage()); 
                                              }        
                                          }
    
    public static SBQQ__Quote__c getQuoteFieldValues(SBQQ__Quote__c quote){
        Legal_Entity__mdt resellerPartnerlegalEntity = null;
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
        
        if (directSales) {
            quote.Quote_Source__c = 'Direct';
            quote.Document_Type__c='Standard';
        } else {
            quote.Quote_Source__c = 'Channel';
            quote.Document_Type__c='Channel';
        }
        quote.End_User_Account__c = quote.SBQQ__Opportunity2__r.accountid;
        quote.Bill_To_Account__c  = quote.SBQQ__Opportunity2__r.Bill_To_Account__c;
        quote.Ship_To_Account__c  = quote.SBQQ__Opportunity2__r.Ship_To_Account__c;
        quote.End_User_Location__c = quote.SBQQ__Opportunity2__r.Account_Location__c;
        quote.Bill_To_Location__c = quote.SBQQ__Opportunity2__r.Bill_To_Location__c;
        quote.ship_to_location__c = quote.SBQQ__Opportunity2__r.ship_to_location__c;
        quote.end_user_contact__c = quote.SBQQ__Opportunity2__r.end_user_contact__c;
        quote.bill_to_contact__c = quote.SBQQ__Opportunity2__r.bill_to_contact__c;
        quote.Ship_To_Contact__c = quote.SBQQ__Opportunity2__r.Ship_To_Contact__c;
        quote.SBQQ__Distributor__c = quote.SBQQ__Opportunity2__r.Distributor__c;
        quote.SBQQ__Partner__c = null;
        quote.SBPrimary__c = false;
        quote.SBQQ__Primary__c = false;
        quote.SBQQ__Status__c = 'Draft';
        if (tier2Sales) {
            if (resellerPartner != null) {
                System.debug(LoggingLevel.DEBUG, 'SBQuoteCloneService:cloneQuote:Reseller Bill To');
                System.debug('\n SBQuoteCloneService:cloneQuote:22 resellerPartner=='+resellerPartner);
                quote.SBQQ__Partner__c = resellerPartner != null ? resellerPartner.Partners__c : null;
                resellerPartnerlegalEntity = Q2CUtility.getLegalEntity(quoteBusinessUnit,  quote.Bill_To_Account__r.User_Organization__c);
                quote.BillToLegalEntity__c = resellerPartnerlegalEntity != null ? resellerPartnerlegalEntity.Label : '84 - United States';
            }
            
        } else if (tier3Sales) {
            
            if (distributorPartner != null) {
                System.debug(LoggingLevel.DEBUG, 'SBQuoteCloneService:cloneQuote:Distributor Bill To');
                System.debug('\n SBQuoteCloneService:cloneQuote:22 distributorPartner=='+distributorPartner);
                
                quote.SBQQ__distributor__c = distributorPartner.Partners__c;
                quote.SBQQ__Partner__c = distributorPartner.Partners__c;
                
                resellerPartnerlegalEntity = Q2CUtility.getLegalEntity(quoteBusinessUnit,  quote.Bill_To_Account__r.User_Organization__c);
                quote.BillToLegalEntity__c = resellerPartnerlegalEntity != null ? resellerPartnerlegalEntity.Label : '84 - United States';
            }
            
            if (resellerPartner != null) {
                quote.SBQQ__Partner__c = resellerPartner.Partners__c;
                quote.Buying_Party_Account__c = resellerPartner.Partners__c;
            }
        }
        
        return quote;
    }
    
    public static Map<String,List<SBQQ__ProductOption__c>> getBackwardMaintainanceProducts(Set<String> parentSKUSet, String priceBookId){
        List<PricebookEntry> pbEntryLst = new List<PricebookEntry>();
        String configuredSKU = '';
        Map<String,List<SBQQ__ProductOption__c>> productOptionMap = new Map<String,List<SBQQ__ProductOption__c>>();
        List<SBQQ__ProductOption__c> backwardMaintainancePrds = [SELECT Id,SBQQ__OptionalSKU__c,SBQQ__OptionalSKU__r.ProductCode,SBQQ__Type__c,SBQQ__ConfiguredSKU__c FROM SBQQ__ProductOption__c 
                                                                 WHERE SBQQ__ConfiguredSKU__c IN: parentSKUSet AND SBQQ__Feature__r.Name LIKE 'Back Maintenance%'];
        
        for(SBQQ__ProductOption__c p: backwardMaintainancePrds){
            if(!productOptionMap.containsKey(p.SBQQ__OptionalSKU__r.ProductCode)){
                productOptionMap.put(p.SBQQ__OptionalSKU__r.ProductCode,new List<SBQQ__ProductOption__c>());
            }
            productOptionMap.get(p.SBQQ__OptionalSKU__r.ProductCode).add(p);
        }    
        return productOptionMap;       
    }
    
    
    public static Map<String,List<SBQQ__ProductOption__c>> getAllProductOptions(Set<String> parentProducts){
        Map<String,List<SBQQ__ProductOption__c>> productOptionMap = new Map<String,List<SBQQ__ProductOption__c>>();
        List<SBQQ__ProductOption__c> allProductOptions = [SELECT Id,SBQQ__OptionalSKU__c, SBQQ__OptionalSKU__r.ProductCode,SBQQ__ConfiguredSKU__r.ProductCode,SBQQ__Type__c,SBQQ__ConfiguredSKU__c FROM SBQQ__ProductOption__c 
                                                          WHERE SBQQ__ConfiguredSKU__c IN: parentProducts];
        
        for(SBQQ__ProductOption__c p: allProductOptions){
            if(!productOptionMap.containsKey(p.SBQQ__ConfiguredSKU__c)){
                productOptionMap.put(p.SBQQ__ConfiguredSKU__c,new List<SBQQ__ProductOption__c>());
            }
            productOptionMap.get(p.SBQQ__ConfiguredSKU__c).add(p);
        }    
        return productOptionMap;       
    }
    
    
    /* public static Map<String,Decimal> getRenewalPrice(String contractId,Set<String> parentSKUSet){
Map<String,Decimal> renewalPriceMap = new Map<String,Decimal>();
Map<String,String> bundleChildProductIdMap = new Map<String,String>();  
Decimal renewalPrice = 0.0;   
List<SBQQ__Subscription__c> subLst = [SELECT Id,SBQQ__RequiredByProduct__c,SBQQ__Product__c,SBQQ__RenewalPrice__c,SBQQ__NetPrice__c 
FROM SBQQ__Subscription__c WHERE SBQQ__Contract__c =: contractId AND SBQQ__RenewalQuantity__c > 0];  
for(String pId: parentSKUSet){
for(SBQQ__Subscription__c s: subLst){
if(s.SBQQ__RequiredByProduct__c != null && pId == s.SBQQ__RequiredByProduct__c){
bundleChildProductIdMap.put(pId,s.SBQQ__Product__c); 
if(s.SBQQ__RenewalPrice__c != null){
renewalPrice += s.SBQQ__RenewalPrice__c;
} else{
renewalPrice += s.SBQQ__NetPrice__c;       
}
renewalPriceMap.put(pId,renewalPrice);
}
}
renewalPrice = 0.0;
}
for(String pId:bundleChildProductIdMap.keySet()){
for(SBQQ__Subscription__c s: subLst){
if(bundleChildProductIdMap.get(pId) == s.SBQQ__RequiredByProduct__c){
if(s.SBQQ__RenewalPrice__c != null){
renewalPrice += s.SBQQ__RenewalPrice__c;
} else{
renewalPrice += s.SBQQ__NetPrice__c;       
}
renewalPriceMap.put(pId,renewalPrice);
}
}
renewalPrice =0.0;
}
System.debug('SBQuoteLineHelper:insertBackwardMaintainanceQuoteLines:renewalPriceMap'+renewalPriceMap);
return  renewalPriceMap;      
}*/
    
    public static SBQQ__QuoteLine__c getQuoteLine(String quoteId, PriceBookEntry p, SBQQ__ProductOption__c productOption, 
                                                  Decimal quantity, String parentQLId, Decimal optionLevel, Date startDate){      
                                                      //Insert New QuoteLine
                                                      SBQQ__QuoteLine__c newQL = new SBQQ__QuoteLine__c();
                                                      newQL.SBQQ__Quote__c = quoteId;
                                                      newQL.SBQQ__Product__c = p.Product2Id;
                                                      newQL.SBQQ__Quantity__c = quantity;
                                                      newQL.SBQQ__PricebookEntryId__c = p.Id;
                                                      newQL.SBQQ__ProductOption__c = productOption.Id;
                                                      newQL.SBQQ__RequiredBy__c = parentQLId;
                                                      newQL.Quote_Line_Type__c = BACK_MAINTAINANCE_LINE_TYPE;
                                                      newQL.CurrencyIsoCode = p.CurrencyIsoCode;
                                                      newQL.SBQQ__Description__c = p.Product2.Description;
                                                      newQL.SBQQ__SubscriptionPricing__c = p.Product2.SBQQ__SubscriptionPricing__c;
                                                      newQL.SBQQ__ChargeType__c = p.Product2.SBQQ__ChargeType__c;
                                                      newQL.SBQQ__BillingType__c = p.Product2.SBQQ__BillingType__c;  
                                                      newQL.SBQQ__BillingFrequency__c = p.Product2.SBQQ__BillingFrequency__c;                                              
                                                      newQL.SBQQ__SubscriptionType__c = p.Product2.SBQQ__SubscriptionType__c;
                                                      newQL.SBQQ__ProductSubscriptionType__c = p.Product2.SBQQ__SubscriptionType__c;
                                                      newQL.Product_Type2__c = p.Product2.Product_Type2__c;
                                                      newQL.SBQQ__EndDate__c = System.TODAY()-1;
                                                      newQL.SBQQ__OptionLevel__c = optionLevel;
                                                      newQL.SBQQ__OptionType__c = productOption.SBQQ__Type__c;
                                                      newQL.SBQQ__StartDate__c = startDate;                                        
                                                      System.debug('Start Date: '+newQL.SBQQ__StartDate__c);
                                                      System.debug('QL Type: '+newQL.Quote_Line_Type__c);
                                                      System.debug('SBQuoteLineHelper:init:newQL' + newQL);
                                                      return newQL;
                                                  }
    
    public static SBQQ__QuoteLine__c getGenericSKUQuoteLine(String quoteId, String productId, String priceBookEntryId,SBQQ__QuoteLine__c exQL){
        SBQQ__QuoteLine__c newQL = new SBQQ__QuoteLine__c();
        newQL.SBQQ__Quote__c = quoteId;
        newQL.SBQQ__Product__c = productId;
        newQL.SBQQ__Quantity__c = 1;
        newQL.SBQQ__StartDate__c = exQL.SBQQ__StartDate__c;
        newQL.SBQQ__EndDate__c = exQL.SBQQ__EndDate__c;
        newQL.SBQQ__PricebookEntryId__c = priceBookEntryId;
        newQL.SBQQ__BillingFrequency__c = exQL.SBQQ__BillingFrequency__c;
        newQL.SBQQ__ChargeType__c = exQL.SBQQ__ChargeType__c;
        newQL.SBQQ__BillingType__c = exQL.SBQQ__BillingType__c;    
        System.debug('SBQuoteLineHelper:init:newQL' + newQL);
        return newQL;
    }
    
    /*
     * Method to validate uplift update on the quotelines for pack products.
    */
    public static void validateQuotelineUpliftSave(List<SBQQ__QuoteLine__c> newQls) {
        Map<String, Decimal> requiredByToUpliftMap = new Map<String, Decimal>();
        Set<String> parentsWithErrors = new Set<String>();
        Set<Id> quoteIds = new Set<Id>();
        for(SBQQ__QuoteLine__c qtLine:newQls){
            quoteIds.add(qtLine.SBQQ__Quote__c);
        }
        
        Map<Id,SBQQ__Quote__c> quoteToId =  new Map<Id, SBQQ__Quote__c>([SELECT Id, Name, SBQQ__Type__c FROM SBQQ__Quote__c WHERE id in :quoteIds]);
        
        for (SBQQ__QuoteLine__c qle : newQls) {
            SBQQ__Quote__c qt = quoteToId.get(qle.SBQQ__Quote__c);
            String raw = qle.SBQQ__SegmentLabel__c;
            Integer yearNum = raw!=null ? Integer.valueOf(raw.replaceAll('[^0-9]', '')) : 0;
            if ( ((qle.Quote_Line_Type__c!=null && (SAAS_SOFTWARE_LINE_TYPE.contains(qle.Quote_Line_Type__c) || LICENSE_SUB_LINE_TYPE.contains(qle.Quote_Line_Type__c))) ||
                 (qle.SBQQ__OptionType__c!=null && qle.SBQQ__OptionType__c=='Component') )  && qle.SBQQ__Quantity__c > 0 && qle.SBQQ__RequiredBy__c != null) {
                    if(qt.SBQQ__Type__c=='Quote' && yearNum==1){
                        continue;
                    }
                    if (qle.SBQQ__Uplift__c == null) continue;
                    System.debug('requiredByToUpliftMap '+requiredByToUpliftMap);
                    String uniqueKey = qle.SBQQ__SegmentLabel__c + qle.SBQQ__RequiredBy__c;
                    if (!requiredByToUpliftMap.containsKey(uniqueKey)) {
                        requiredByToUpliftMap.put(uniqueKey, qle.SBQQ__Uplift__c);
                    } else {
                        
                        Decimal ref = requiredByToUpliftMap.get(uniqueKey);
                        if (qle.SBQQ__Uplift__c != ref) {
                            System.debug('parentsWithErrors '+uniqueKey);
                            parentsWithErrors.add(uniqueKey);
                        }
                    }
                }
        }
        
        // Tag the error back to the specific lines
        if (!parentsWithErrors.isEmpty()) {
            for (SBQQ__QuoteLine__c qle : newQls) {
                String uniqueKey = qle.SBQQ__SegmentLabel__c + qle.SBQQ__RequiredBy__c;
                if (parentsWithErrors.contains(uniqueKey)) {
                    System.debug('Throwing error ');
                    qle.SBQQ__Uplift__c.addError('Uplift mismatch detected: All pack products under the same parent must have identical uplift values.');
                }
            }
        }
    }
    
}