global without sharing class SBQuotePriceHelper {
	global static String STANDARD_PRICE_BOOK = 'Standard Price Book';
	global static String INTL_USD_PRICE_BOOK = 'INTL USD RETAIL PRICING';
	global static String NAM_USD_PRICE_BOOK = 'NAM USD RETAIL PRICING';
    
    global static String DEFAULT_CURRENCY_ISO_CODE = 'USD';
    
    
    /*
     * Method to check for a TierPriced Product By the productId
     * 
     * @param       productId       SFID or SKU for the product

     * @return      Returns a boolean that indicates whether it is a tiered Product or not
     */ 
    global static Boolean isTierPriced(String productId) {
        Boolean tieredPricingRule = false;
        list<ccrz__E_PriceListItem__c> plst = [select id,ccrz__ItemType__c,ccrz__PricingTiers__c from ccrz__E_PriceListItem__c where (ccrz__Product__r.id =:productId 
        or ccrz__Product__r.ccrz__SKU__c =:productId ) and ccrz__ItemType__c=:'tiered' limit 1];
        system.debug('>>>>'+plst);
        if(plst.size()>0){
            tieredPricingRule = true;    
        }  
        return tieredPricingRule;                   
    }
    
    
    
   	/*
     * Method to fetch PricingInfo by productId,SubProdTermList,BundledProduct and tierPricing
     * 
     * @param  productId               SFID for the Product
     * @param  isBundledProduct        Boolean that indicates if it is a bundledProduct
     * @param  tierPricing             Boolean that indicates if it is a tierPriced Product
     * @param  subProdTermList         List Of Map of Product subProdTerm
     * 
     * @return SSPriceModel     		Returns the data populated in a Custom Model class with the Pricing Object info
     */ 
    global static List<SSPriceModel> getPricingInfo(String productId, boolean isBundledProduct, boolean tierPricing, 
                                                    Map<String,String> productTier, List<Map<String, String>> subProdTermList,
                                                   String currencyCode) {
        List<SSPriceModel> priceListItems = new List<SSPriceModel>();
        
        //Added Logic to pick the pricelists based on logged in user
        List<ccrz__E_PriceListItem__c> ccPriceListItems;
        List<User> userList = [Select u.Id,u.ContactId,accountid from User u where u.Id =: userinfo.getuserid() and accountid!=null];
        System.debug('MktpPriceHelper: getPricingInfo: Logged In User'+ userList);
        
       	//retrieve the pricelists associated with the current user
        if (userList.size()>0) {
          	//Account acct =[SELECT ccrz__E_AccountGroup__r.Id FROM Account WHERE Id=: userList[0].accountId];
          	ccrz__E_AccountGroup__c acctGrp = [select id,name from ccrz__E_AccountGroup__c where name=:SSCartConstants.PORTAL_ACCOUNT LIMIT 1];
			ccPriceListItems = [SELECT id,Name,ccrz__SubProdTerm__c, ccrz__Product__r.ccrz__UnitOfMeasure__c,ccrz__Price__c, 
                             ccrz__StartDate__c, ccrz__EndDate__c,ccrz__Product__r.name,ccrz__Pricelist__r.name,
                             ccrz__UnitOfMeasure__c,ccrz__RecurringPrice__c,ccrz__MinQty__c,ccrz__MaxQty__c,
                             ccrz__Pricelist__r.ccrz__CurrencyISOCode__c,ccrz__Product__r.ccrz__Sequence__c 
                            FROM ccrz__E_PriceListItem__c 
                           	WHERE ccrz__RecurringPrice__c = false and ccrz__Product__r.id = :productId and 
                             ccrz__StartDate__c <= TODAY and ccrz__EndDate__c >= TODAY and 
                             ccrz__Pricelist__c IN (SELECT ccrz__Pricelist__c FROM ccrz__E_AccountGroupPriceList__c 
                                                    WHERE ccrz__AccountGroup__r.Id=: acctGrp.Id)];
                                                   

        }
        else {
            ccPriceListItems = [SELECT id,Name,ccrz__SubProdTerm__c, ccrz__Product__r.ccrz__UnitOfMeasure__c,ccrz__Price__c, 
                             ccrz__StartDate__c, ccrz__EndDate__c,ccrz__Product__r.name,ccrz__Pricelist__r.name,ccrz__UnitOfMeasure__c,
                             ccrz__RecurringPrice__c,ccrz__MinQty__c,ccrz__MaxQty__c,ccrz__Pricelist__r.ccrz__CurrencyISOCode__c,
                             ccrz__Product__r.ccrz__Sequence__c 
                             FROM ccrz__E_PriceListItem__c 
                             WHERE ccrz__RecurringPrice__c = false and ccrz__Product__r.id = :productId 
                             and ccrz__StartDate__c <= TODAY and ccrz__EndDate__c >= TODAY];
        }
        
      	System.debug('MktPriceHelper: priceItemList '+ccPriceListItems);
        System.debug('MktPriceHelper: subProdTermList '+subProdTermList);
        for (ccrz__E_PriceListItem__c priceListItem : ccPriceListItems) {
            if(String.isBlank(currencyCode) || priceListItem.ccrz__Pricelist__r.ccrz__CurrencyISOCode__c == currencyCode){
                SSPriceModel price = getPriceListWithSPT(priceListItem, subProdTermList);
                System.debug('MktPriceHelper: getPricingInfo: price ' + price);
                System.debug('MktPriceHelper: getPricingInfo: priceListItem.Name'+priceListItem.Name); 
    
                if (tierPricing) {
                    //price.tierPriceList = getTierPricingInfo(priceListItem.id, priceListItem.Name, productTier, subProdTermList); 
                    price.tierPriceList = getTierdPricingInfo(priceListItem.id, priceListItem.Name, productTier); 
                }
                priceListItems.add(price);
            }
        }
        System.debug('MktPriceHelper: priceListItems size is '+priceListItems.size());
        return priceListItems;
    }


   	/*
     * Method to return SPT details matching the Pricelist
     * 
     * @param  ccrz__E_PriceListItem__c			Pricelist item
     * @param  List<Map<String, String>>        List of Subscription Product terms that needs to be matched against
     * 
     * @return MktpPriceModel     		Returns the data populated in a Custom Model class with the Pricing Object info
     */ 
    global static SSPriceModel getPriceListWithSPT(ccrz__E_PriceListItem__c priceListItem, List<Map<String, String>> subProdTermList) {
        SSPriceModel price = new SSPriceModel();
        String subProdTermId = priceListItem.ccrz__SubProdTerm__c;
        if (!String.IsBlank(subProdTermId)) {        
            for (Map<String, String> subscriptionProductTerm : subProdTermList) {
                String tSubProdTerm = (String)subscriptionProductTerm.get('subscriptionTermId');
                System.debug('MktPriceHelper: getPriceListWithSPT: subProdTermId '+ subProdTermId);
                System.debug('MktPriceHelper: getPriceListWithSPT: tSubProdTerm '+ tSubProdTerm);
                if (tSubProdTerm.equalsIgnoreCase(subProdTermId)) {
                    System.debug('MktPriceHelper: getPriceListWithSPT: SubProdTerm match found '+ tSubProdTerm);
                    if(subscriptionProductTerm.get('subscriptionAutoRenewal')!=null)
                    {
                        price.subscriptionAutoRenewal = Boolean.valueOf(subscriptionProductTerm.get('subscriptionAutoRenewal'));     
                    }
                    if(subscriptionProductTerm.get('subscriptionInstallmentCount')!=null)
                    {
                        System.debug('MktPriceHelper: getPriceListWithSPT: subscriptionProductTerm.get(subscriptionInstallmentCount) '+ subscriptionProductTerm.get('subscriptionInstallmentCount'));
                        price.subscriptionInstallmentCount = Decimal.valueOf(subscriptionProductTerm.get('subscriptionInstallmentCount'));
                        // price.subInstallmentCount = (String)subscriptionProductTerm.get('subscriptionInstallmentCount');
                    }
                    if(subscriptionProductTerm.get('subscriptionInstallmentFrequency')!=null)
                    {
                        System.debug('MktPriceHelper: getPriceListWithSPT: subscriptionProductTerm.get(subscriptionInstallmentFrequency) '+ subscriptionProductTerm.get('subscriptionInstallmentFrequency'));
                        price.subscriptionInstallmentFrequency = Decimal.valueOf(subscriptionProductTerm.get('subscriptionInstallmentFrequency'));   
                        //price.subInstallmentFrequency = (String)subscriptionProductTerm.get('subscriptionInstallmentFrequency');
                    }
                    if(subscriptionProductTerm.get('subscriptionInstallmentUOM')!=null)
                    {
                        price.subscriptionInstallmentUOM = String.valueOf(subscriptionProductTerm.get('subscriptionInstallmentUOM'));   
                    }
                    if(subscriptionProductTerm.get('availableForSubscription')!=null)
                    {
                        price.availableForSubscription = Boolean.valueOf(subscriptionProductTerm.get('availableForSubscription'));    
                    }
                    if(subscriptionProductTerm.get('subscriptionName')!=null)
                    {
                        price.subscriptionName = String.valueOf(subscriptionProductTerm.get('subscriptionName'));    
                    }
                    price.subscriptionTermId = tSubProdTerm;
                }  
            }
        }
        price.productName = priceListItem.ccrz__Product__r.name;
        price.startDate = priceListItem.ccrz__StartDate__c;
        price.endDate = priceListItem.ccrz__EndDate__c;
        price.currencyCode = priceListItem.ccrz__Pricelist__r.ccrz__CurrencyISOCode__c;
        //price.listID  = priceListItem.ccrz__Pricelist__r.id; 
        //price.listItemID  = priceListItem.id; 
        //price.listName  = priceListItem.ccrz__Pricelist__r.name;
        price.priceListItemID = priceListItem.id;
        price.priceListID = priceListItem.ccrz__Pricelist__c;
        price.listPrice  = priceListItem.ccrz__Price__c; 
        price.minQuantity  = priceListItem.ccrz__MinQty__c;
        price.maxQuantity  = priceListItem.ccrz__MaxQty__c;
        price.recurringPrice  = priceListItem.ccrz__RecurringPrice__c;
        price.unitOfMeasure  = priceListItem.ccrz__UnitOfMeasure__c;            
        price.enabled = true; //priceItemList[0].ccrz__StartDate__c < system.today() ? (priceItemList[0].ccrz__EndDate__c > system.today() ? true : false) : false;
        return price;
    }
         
	/*
     * Method to fetch Tiered PricingInfo by priceListItemId,tierAttribute,productTier and subProdTermList
     * 
     * @param       priceListItemId         SFID for the PriceListItem
     * @param       tierAttribute           Tier Attribute 
     * @param       productTier             Map of Product Tiers
     * 
     * @return      Returns the data populated in a Custom Model class with the Pricing Object Tier info
     */ 
	global static List<SSTierPriceModel> getTierdPricingInfo(String priceListItemId, String tierAttribute, 
        Map<String,String> productTier) {
        
        System.debug('MktpPriceHelper: getTierPricingInfo: priceListItemId ' + priceListItemId);        
        List<SSTierPriceModel> tierPriceDetailList = new List<SSTierPriceModel>();
            
        List<Decimal> tierPriceValueList = new List<Decimal>();
        Decimal minQuantity = 0;
        Integer tierCount = 0;
        Integer tierIndex= -1;
        Decimal deafultTierQuantity = 0;
        
        List< ccrz__E_PriceListItem__c> priceListItems = [SELECT id,ccrz__Price__c,ccrz__UnitOfMeasure__c,ccrz__PricingTiers__c 
                                                           FROM ccrz__E_PriceListItem__c 
             											   WHERE id =:priceListItemId ];
        string priceTiersJSON = priceListItems[0].ccrz__PricingTiers__c;
        String attributeName = priceListItems[0].ccrz__UnitOfMeasure__c;
        system.debug('MktpPriceHelper: getTierPricingInfo:Product Tier JSON '+ priceTiersJSON);
        
        if(priceTiersJSON == null)
	        return tierPriceDetailList;

        Map<String, Object> pricingTiersMap = (Map<String, Object>)JSON.deserializeUntyped(priceTiersJSON);
        system.debug('MktpPriceHelper: getTierPricingInfo: pricingTiersMap '+ pricingTiersMap);
        List<Object>  pricingTiersList=(List<Object>)pricingTiersMap.get('tiers');
        system.debug('MktpPriceHelper: getTierPricingInfo:pricingTiersList '+ pricingTiersList);
        
        for(Object pricingTier : pricingTiersList)
        {
            Map<String, Object> mapProdTier = (Map<String, Object>)pricingTier;            
            SSTierPriceModel tierPrice = new SSTierPriceModel();
            Decimal maxQuantity = (Decimal)mapProdTier.get('q');
            tierPriceValueList.add((Decimal)mapProdTier.get('p'));

            if(productTier != null)
	            deafultTierQuantity = Decimal.valueOf(productTier.get('tierQuantity'));
            
            tierPrice.tierAttribute = attributeName;
            tierPrice.minQuantity = minQuantity ;
            tierPrice.maxQuantity  = maxQuantity - 1;
            tierPrice.listPrice  = 
            tierCount == 0? priceListItems[0].ccrz__Price__c :tierPriceValueList.get(tierIndex);
            tierPrice.tierDescription = tierPrice.minQuantity + '-' + tierPrice.maxQuantity ;
            
            if(productTier == null)           
	            tierPriceDetailList.add(tierPrice);
            
            if(deafultTierQuantity != 0 && productTier != null)
            {   
                if(tierPrice.minQuantity <= deafultTierQuantity && 
                  tierPrice.maxQuantity >= deafultTierQuantity)
                { 
                    tierPriceDetailList.add(tierPrice);
                    break;
                }
            }
            
            tierCount++;
            tierIndex++;
            minQuantity = maxQuantity;  
            //add the last tier towards end of the loop
            if(pricingTiersList.Size() - tierIndex == 1 )
            {
                SSTierPriceModel lastPricingTier = new SSTierPriceModel();
                lastPricingTier.minQuantity = (Decimal)mapProdTier.get('q');
                lastPricingTier.tierDescription = lastPricingTier.minQuantity + '+' ;//+ ' To Max' ;
                       
                tierPriceDetailList.add(lastPricingTier);
            }
        }
        
      system.debug(' Final List '+ tierPriceDetailList);
      return tierPriceDetailList;
     }

}