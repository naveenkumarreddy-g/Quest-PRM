global without sharing class SSQuoteManager {
    
    global static String DEFAULT_QUOTE_BUSINESS_UNIT = 'Quest';
    global Static String ORDER_ORIGINATION_SELF_SERVICE = 'Self-Service';
	
    /**
    * Method to create CPQ Quote
    * @param  cartId                    cart Encrypted Id
    * @param  orderDate                 CC Order Date
    * @param  ccOrderId                 Salesforce CC Order Id
    * @return
    */
    global static String createCPQQuote(String cartId, Date orderDate, String ccOrderId, String xRefId){
        try {
            System.debug('SSQuoteManager: createCPQQuote: Quote Id '+cartId);
            List<ccrz__E_Cart__c> cartList =[SELECT Id,ccrz__Account__r.Name,ccrz__Account__r.Id,Opportunity__c, ccrz__Contact__c,ccrz__PaymentMethod__c,
                                             CurrencyIsoCode, ccrz__CurrencyISOCode__c, 
                                             (SELECT Id, ccrz__cartItemType__c,ccrz__Quantity__c, ccrz__Price__c,
                                              ccrz__SubProdTerm__c, ccrz__Product__r.Source_Product__c, CurrencyIsoCode,
                                              ccrz__Product__r.Source_Product__r.SBQQ__BillingFrequency__c,
                                             // ccrz__Product__r.Source_Product__r.Billing_Frequency__c, 
                                              Parent_SKU__c,
                                              ccrz__Product__c, ccrz__Product__r.ccrz__SKU__c,ccrz__SubProdTerm__r.ccrz__InstallmentCount__c, 
                                              ccrz__Product__r.Source_Product__r.ProductCode, Start_Date__c, End_Date__c,
                                              ccrz__Product__r.Source_Product__r.Business_Unit__c, ccrz__Product__r.Source_Product__r.Product_Business_Unit__c   
                                              FROM ccrz__E_CartItems__r WHERE ccrz__Product__r.ccrz__SKU__c != null)
                                             FROM  ccrz__E_Cart__c WHERE ccrz__EncryptedId__c=:cartId];
            
            Map<String, Boolean> oppHasPrimary = new Map<String, Boolean>();
            if(cartList.size() > 0) {
                // Create Quote
                ccrz__E_Cart__c cartObj = cartList[0];
                System.debug('SSQuoteManager: createCPQQuote:  cart opty '+cartObj.Opportunity__c);
                
                if(!oppHasPrimary.containsKey(cartObj.Opportunity__c)){
                    List<SBQQ__Quote__c> quotesExisting = [SELECT Id FROM SBQQ__Quote__c WHERE SBQQ__Opportunity2__c =: cartObj.Opportunity__c AND (SBQQ__Primary__c = true OR SBPrimary__c = true)];
                    if(quotesExisting.size() > 0){
                        oppHasPrimary.put(cartObj.Opportunity__c, true);
                    }
                }
                String businessUnit = '';
                for(ccrz__E_CartItem__c cartItem :cartObj.ccrz__E_CartItems__r){
                    if(String.isBlank(businessUnit)){
                        businessUnit = cartItem.ccrz__Product__r.Source_Product__r.Business_Unit__c;
                    }else{
                        break;
                    }
                    if(String.isBlank(businessUnit)){
                        businessUnit = cartItem.ccrz__Product__r.Source_Product__r.Product_Business_Unit__c;
                    }else{
                        break;
                    }
                }
                System.debug('SSQuoteManager: createCPQQuote: oppHasPrimary: '+oppHasPrimary);
                Boolean quoteCreationStatus = CreateQuote.newQuote(cartObj.Opportunity__c);
                System.debug('quoteCreationStatus: '+quoteCreationStatus);
                System.debug('quoteCreationStatus Error: '+CreateQuote.errorMsg);
                System.debug('quoteCreationStatus QuoteId: '+CreateQuote.quoteId);
                String quoteId = CreateQuote.quoteId;
                SBQQ__Quote__c quoteObj= new SBQQ__Quote__c(
                	Id = quoteId
                );
                if(String.isNotBlank(xRefId)){
                    quoteObj.X_Ref_Id__c = xRefId;
                }
                //quoteObj.SBQQ__Opportunity2__c = cartObj.Opportunity__c;
                quoteObj.SBQQ__PaymentTerms__c = cartObj.ccrz__PaymentMethod__c=='CC'?SSConstants.CART_QUOTE_DEFAULT_TERM_CC:SSConstants.CART_QUOTE_DEFAULT_TERM;
                quoteObj.SBQQ__PrimaryContact__c = cartObj.ccrz__Contact__c;
                quoteObj.Bill_To_Contact__c = cartObj.ccrz__Contact__c;
                quoteObj.End_User_Contact__c = cartObj.ccrz__Contact__c;
                quoteObj.Ship_To_Contact__c = cartObj.ccrz__Contact__c;
                quoteObj.SBQQ__PrimaryContact__c = cartObj.ccrz__Contact__c;
                quoteObj.Bill_To_Account__c = cartObj.ccrz__Account__r.Id;
                quoteObj.End_User_Account__c = cartObj.ccrz__Account__r.Id;
                quoteObj.Ship_To_Account__c = cartObj.ccrz__Account__r.Id;
                quoteObj.SBQQ__Account__c = cartObj.ccrz__Account__r.Id;
                //quoteObj.SBQQ__Status__c = SSConstants.CART_QUOTE_DEFAULT_STATUS;
                quoteObj.CC_Order__c = ccOrderId;
                quoteObj.SBQQ__StartDate__c = System.today();
                quoteObj.Order_Origination__c = ORDER_ORIGINATION_SELF_SERVICE;
                //quoteObj.Business_Unit__c = DEFAULT_QUOTE_BUSINESS_UNIT;
                quoteObj.CC_Cart__c = cartObj.Id;
                
                //insert quoteObj;
                System.debug('SSQuoteManager: createCPQQuote: created Quote Id '+quoteObj);
                
                
                quoteObj.SBQQ__Primary__c = true;
                quoteObj.SBPrimary__c = true;
                /*if(oppHasPrimary.get(cartObj.Opportunity__c) != true){
                    quoteObj.SBQQ__Primary__c =true;
                    quoteObj.SBPrimary__c = true;
                    oppHasPrimary.put(cartObj.Opportunity__c, true);
                }*/
                //Update happening below afetr price book set
                update quoteObj;

                // Create QuoteLine Items
                List<SBQQ__QuoteLine__c>  insertableQuoteLine =new List<SBQQ__QuoteLine__c>();
                Map<String,Product2> prodSKUToProdId = new Map<String, Product2>();
                
                
                Map<String, String> skuToProd2Id = new Map<String, String>();
                for(ccrz__E_CartItem__c cartItem :cartObj.ccrz__E_CartItems__r){
					skuToProd2Id.put(cartItem.ccrz__Product__r.ccrz__SKU__c, cartItem.ccrz__Product__r.Source_Product__c);
                }
                List<SSCartItemModel> cartItemModels = convertCartItemsToHierarchy(cartObj.ccrz__E_CartItems__r, skuToProd2Id, null);
                
                
                String cartCurrencyISO = cartObj.ccrz__CurrencyISOCode__c;
                if(String.isBlank(cartCurrencyISO)){
                    cartCurrencyISO = cartObj.CurrencyIsoCode;
                }
                
                if(String.isBlank(quoteObj.SBQQ__PricebookId__c)){
                    Map<String, ccrz__E_PriceListItem__c> priceListItems = getPriceListItems(cartItemModels, cartCurrencyISO);
                	for(String sku : priceListItems.keySet()){
                        ccrz__E_PriceListItem__c priceListItem = priceListItems.get(sku);
                        quoteObj.SBQQ__PricebookId__c = priceListItem.ccrz__Pricelist__r.Price_Book__c;
                        if(String.isNotBlank(quoteObj.SBQQ__PricebookId__c)){
                            break;
                        }
                    }
                }
                System.debug('SSQuoteManager: createCPQQuote: created Quote PriceBook: '+quoteObj.SBQQ__PricebookId__c);
                update quoteObj;
                          
                System.debug('SSQuoteManager: createCPQQuote: Opportunity: '+cartObj.Opportunity__c);
                
                insertableQuoteLine = getFinalQuoteLines(cartItemModels, insertableQuoteLine, quoteObj.Id, cartCurrencyISO,
                                                        quoteObj.SBQQ__PricebookId__c, null, 0);
                           
                for (SBQQ__QuoteLine__c line : [SELECT Id, Name, SBQQ__PricebookEntryId__c, SBQQ__Product__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c =: quoteObj.Id]) {
                    System.debug('line. Name ' + line.Name);
                    System.debug('line. Pricebook ' + line.SBQQ__PricebookEntryId__c);
                    System.debug('line. SBQQ__Product__c ' + line.SBQQ__Product__c);
                    System.debug('line. Id ' + line.Id);
                }
                return quoteObj.Id;
            }
        } catch(Exception ex){
            System.debug('SSQuoteManager:createCPQQuote'+ex.getMessage());
            System.debug('SSQuoteManager:createCPQQuote'+ex.getLineNumber());
            throw ex;
        }
        return null;
    }
    
    
    /**
    * Method to add Products to Quote Line Items
    * @param  quoteId                       quote ID
    * @param  billingFrequency              Billing Frequency to Indicate 'Monthly' or 'Annual'
    * @param  newListPrice                  List Price of the product
    * @param  quantity                      Quantity Subscribed
    * @param  priceBookEntryId              Price Book Entry Id
    * @param  productId                     Billing product Id
    * @return SBQQ__QuoteLine__c
    */
    global static SBQQ__QuoteLine__c addProductToQuote(String quoteId,
                                                      Decimal newListPrice, Decimal quantity,
                                                      String priceBookEntryId, String productId, Date startDate,
                                                      Date endDate) {
        System.debug('SSQuoteManager: addProductToQuote: productId ' + productId);
        System.debug('SSQuoteManager: addProductToQuote: newListPrice ' + newListPrice);
        System.debug('SSQuoteManager: addProductToQuote: priceBookEntryId ' + priceBookEntryId);

        System.debug('SSQuoteManager: addProductToQuote: quoteId ' + quoteId);
        String productQuery = 'SELECT '+SSCCObjectsHelper.getAllColumnsOnObject('Product2')+' FROM Product2 WHERE Id =: productId LIMIT 1';                                                 
        Product2 productSource = Database.query(productQuery);
        SBQQ__QuoteLine__c quoteLine = new SBQQ__QuoteLine__c();
        quoteLine.SBQQ__Quote__c = quoteId;
                 
        quoteLine.List_Price__c = newListPrice;  
        quoteLine.SBQQ__ListPrice__c = newListPrice;                                                  
        quoteLine.SBQQ__SpecialPrice__c = newListPrice;
        quoteLine.SBQQ__CustomerPrice__c = newListPrice;
        quoteLine.SBQQ__NetPrice__c = newListPrice;
        //quoteLine.SBQQ__SpecialPriceType__c = 'Custom';
        quoteLine.SBQQ__RegularPrice__c = newListPrice;
        quoteLine.SBQQ__SubscriptionBase__c = 'List';

        quoteLine.SBQQ__Quantity__c  = quantity;
        quoteLine.SBQQ__PriorQuantity__c = 0;
                                                          
        quoteLine.SBQQ__PricebookEntryId__c = priceBookEntryId;
        quoteLine.SBQQ__Product__c = productId;

        if(startDate == null){
            startDate = Date.today();
        }                                                  
        if(endDate == null){
            endDate = (startDate).addMonths(12);
        }                                                  
        quoteLine.SBQQ__StartDate__c = startDate;
        quoteLine.SBQQ__EndDate__c = endDate;
        quoteLine.SBQQ__SubscriptionScope__c = 'Quote';
        Integer monthDiff = startDate.monthsBetween(endDate);
		if (endDate.day() > startDate.day()) monthDiff++;
        quoteLine.Custom_Subscription_Term__c = monthDiff;

        quoteLine.SBQQ__Existing__c = false;
        quoteLine.SBQQ__CostEditable__c = false;
        quoteLine.SBQQ__PriceEditable__c = false;
                                                         
        quoteLine.SBQQ__SubscriptionPricing__c = productSource.SBQQ__SubscriptionPricing__c;
        quoteLine.SBQQ__BillingFrequency__c  = productSource.SBQQ__BillingFrequency__c;
        quoteLine.SBQQ__BillingType__c = productSource.SBQQ__BillingType__c;
        quoteLine.Billing_Frequency2__c = productSource.Billing_Frequency2__c;  
        quoteLine.Product_Billing_Type__c = productSource.Product_Billing_Type__c;                                                 
        //quoteLine.Billing_Frequency__c = productSource.Billing_Frequency__c; 
        quoteLine.SBQQ__ChargeType__c = productSource.SBQQ__ChargeType__c;
        quoteLine.Delivery_Method2__c = productSource.Delivery_Method2__c;
        quoteLine.Delivery_Method__c = productSource.Delivery_Method__c;  
        quoteLine.SBQQ__HasConsumptionSchedule__c = productSource.SBQQ__HasConsumptionSchedule__c;
        //quoteLine.Forecast_Group_Product_Category__c = productSource.SKU_Type__c;
        quoteLine.Maintenance_Duration__c = productSource.Maintenance_Duration__c;
        //quoteLine.Maintenance_Duration_For_Document__c = productSource.Maintenance_Duration_Text__c;
        quoteLine.Minimum_Purchase_Amount__c = productSource.Minimum_Purchase_Amount__c;
        quoteLine.Minimum_Purchase_Quantity__c = productSource.Minimum_Purchase_Quantity__c;                                                  
        quoteLine.Product_Type2__c = productSource.Product_Type2__c;
        quoteLine.Product_Type__c = productSource.Product_Type__c;
        //quoteLine.Quote_Line_Type__c = '';    
        //quoteLine.QuoteDoc_LineType__c = '';
        //quoteLine.QuoteDoc_MaintDuration__c = productSource.Maintenance_Duration__c;
        //quoteLine.Renewal_Cap__c = quoteLine.SBQQ__ListPrice__c;                                           
        quoteLine.SBQQ__DefaultSubscriptionTerm__c = productSource.SBQQ__SubscriptionTerm__c;
        quoteLine.SBQQ__Description__c = productSource.Description;
        quoteLine.Support_Level__c = productSource.Support_Level__c;
        quoteLine.SBQQ__ProductSubscriptionType__c = productSource.SBQQ__SubscriptionType__c;
        quoteLine.SBQQ__SubscriptionType__c = productSource.SBQQ__SubscriptionType__c;                                                  
        System.debug('SSQuoteManager: addProductToQuote: quoteLine ' + quoteLine);
        return quoteLine;
    }
    
    
    global static List<SSCartItemModel> convertCartItemsToHierarchy(List<ccrz__E_CartItem__c> cartItems,
                                                  Map<String, String> skuToId, Map<String, Double> oldQuantities){
        Map<String, SSCartItemModel> idToCartItemModel = new Map<String, SSCartItemModel>();
        for(ccrz__E_CartItem__c cartItemLocal: cartItems){
            SSCartItemModel child;
            if(idToCartItemModel.containsKey(cartItemLocal.ccrz__Product__r.Source_Product__c)){
                child = idToCartItemModel.get(cartItemLocal.ccrz__Product__r.Source_Product__c);
                updateCartItemModel(child, cartItemLocal, oldQuantities);
            }
            else{
                child = new SSCartItemModel();
                updateCartItemModel(child, cartItemLocal, oldQuantities);
                idToCartItemModel.put(cartItemLocal.ccrz__Product__r.Source_Product__c, child);
            }
            
            SSCartItemModel parent;
            if(String.isNotBlank(cartItemLocal.Parent_SKU__c)){
                String parentId = skuToId.get(cartItemLocal.Parent_SKU__c);
                if(String.isNotBlank(parentId)){
                    if(idToCartItemModel.containsKey(parentId)){
                        parent = idToCartItemModel.get(parentId);
                    }
                    else{
                        parent = new SSCartItemModel();
                        parent.productSku = cartItemLocal.Parent_SKU__c;
                        parent.productId = parentId;
                        idToCartItemModel.put(parentId,parent);
                    }
                    child.parentSourceProductId = parentId;
                    parent.addBundleComponent(child);
                }
            }
        }
        
        List<SSCartItemModel> finalData = new List<SSCartItemModel>(); 
        for(SSCartItemModel data : idToCartItemModel.values()){
            if(data.parentSKU == null){
               finalData.add(data);
            }
        }
        return finalData;
    }
    
    global static void updateCartItemModel(SSCartItemModel child, ccrz__E_CartItem__c cartItemLocal, Map<String, Double> oldQuantities){
        child.cartItemId = cartItemLocal.Id;
        child.productSku = cartItemLocal.ccrz__Product__r.ccrz__SKU__c;
        child.productId = cartItemLocal.ccrz__Product__c;
        child.subProdTermId = cartItemLocal.ccrz__SubProdTerm__c;
        child.quantity = cartItemLocal.ccrz__Quantity__c;
        if(oldQuantities != null && oldQuantities.containsKey(child.productSku)){
            child.quantity -= oldQuantities.get(child.productSku);
        }
        child.currencyISOCode = cartItemLocal.CurrencyIsoCode;
        child.sourceProductId = cartItemLocal.ccrz__Product__r.Source_Product__c;
        child.installmentCount = cartItemLocal.ccrz__SubProdTerm__r.ccrz__InstallmentCount__c;
        if(String.isNotBlank(cartItemLocal.ccrz__Product__r.Source_Product__r.SBQQ__BillingFrequency__c)){
            child.billingFrequency = cartItemLocal.ccrz__Product__r.Source_Product__r.SBQQ__BillingFrequency__c;
        }//else if(String.isNotBlank(cartItemLocal.ccrz__Product__r.Source_Product__r.Billing_Frequency__c)){
           // child.billingFrequency = cartItemLocal.ccrz__Product__r.Source_Product__r.Billing_Frequency__c;
        //}
        if(String.isNotBlank(cartItemLocal.Parent_SKU__c)){
            child.parentSKU = cartItemLocal.Parent_SKU__c;
        }
        child.startDate = cartItemLocal.Start_Date__c;
        child.endDate = cartItemLocal.End_Date__c;
    }
    
    
    global static Map<String, ccrz__E_PriceListItem__c> getPriceListItems(List<SSCartItemModel> cartItemModels, String cartCurrencyISO){
        Map<String, ccrz__E_PriceListItem__c> priceListItems = new Map<String, ccrz__E_PriceListItem__c>();
        Set<String> priceListItemIds = new Set<String>();
        for(SSCartItemModel cartItemModel: cartItemModels){
            String productId = cartItemModel.productId;
            System.debug('Source productId: '+cartItemModel.productId);
            String subProdTermId = cartItemModel.subProdTermId;
            Boolean isTierPriced = SBQuotePriceHelper.isTierPriced(productId);
            System.debug('SSQuoteManager: updatePriceOnCartItemsByPriceType: product Tier Priced ' + isTierPriced);
            Map<String, String> productTier = new Map<String, String>();
            productTier.put('tierQuantity', String.valueOf(cartItemModel.quantity));
            System.debug('SSQuoteManager: updatePriceOnCartItemsByPriceType: Passing Tier quantity for calculations ' + cartItemModel.quantity);
            //retrieve the subprod term associated with the current product
            List<Map<String, String>> subProdTermList = new List<Map<String, String>>();
            if (!String.isBlank(subProdTermId)) {
                Map<String, String> subscriptionProductTerm = new Map<String, String>();
                subscriptionProductTerm.put('subscriptionTermId', subProdTermId);
                subProdTermList.add(subscriptionProductTerm);
            }
            Boolean isBundledProduct = false;
            if(cartItemModel.selectedBundleComponentList != null && cartItemModel.selectedBundleComponentList.size() > 0){
                isBundledProduct = true;
            }
            List<SSPriceModel> prices = SBQuotePriceHelper.getPricingInfo(productId, isBundledProduct, isTierPriced, productTier, subProdTermList,
                                                                         cartCurrencyISO);
            String priceListItemId = '';
            if(String.isNotBlank(cartItemModel.currencyISOCode)){
                for(SSPriceModel priceModel: prices){
                    System.debug('Cart Item: SSPriceModel: '+priceModel);
                    System.debug('Cart Item: SSPriceModel Currency: '+priceModel.currencyCode);
                    if(priceModel.currencyCode == cartItemModel.currencyISOCode){
                        priceListItemId = priceModel.priceListItemID;
                    }
                }
            }
            
            if(String.isBlank(priceListItemId)){
                for(SSPriceModel priceModel: prices){
                    if(priceModel.currencyCode == cartCurrencyISO){
                        priceListItemId = priceModel.priceListItemID;
                    }
                }
            }
            System.debug('PriceListItemId: '+priceListItemId);
            if(String.isNotBlank(priceListItemId)){
                priceListItemIds.add(priceListItemId);
            }
        }
        
        List<ccrz__E_PriceListItem__c> priceListItemsLocal = [SELECT ccrz__Pricelist__r.Price_Book__c, ccrz__Product__c, ccrz__Product__r.ccrz__SKU__c FROM ccrz__E_PriceListItem__c WHERE Id IN :priceListItemIds];
        for(ccrz__E_PriceListItem__c priceListItem : priceListItemsLocal){
        	priceListItems.put(priceListItem.ccrz__Product__r.ccrz__SKU__c, priceListItem);
        }
        return priceListItems;
    }
    
    global static List<SBQQ__QuoteLine__c> getFinalQuoteLines(List<SSCartItemModel> cartItemModels, List<SBQQ__QuoteLine__c> quoteLines,
                                                              String quoteObjId, String cartCurrencyISO, String priceBookId,
                                                             String parentQuoteLineId, Integer level){
        Map<String, ccrz__E_PriceListItem__c> skuToPriceListItem = getPriceListItems(cartItemModels, cartCurrencyISO);
        for(SSCartItemModel cartItemModel : cartItemModels){
            if(String.isBlank(priceBookId) && skuToPriceListItem.containsKey(cartItemModel.productSku)){
                ccrz__E_PriceListItem__c priceListItem = skuToPriceListItem.get(cartItemModel.productSku);
                priceBookId = priceListItem.ccrz__Pricelist__r.Price_Book__c;
            }
            PricebookEntry pbEntry = [SELECT Id, ProductCode, UnitPrice, Name FROM PricebookEntry WHERE Pricebook2Id  = :priceBookId AND Product2Id = :cartItemModel.sourceProductId LIMIT 1];
            System.debug('pbEntry-----------> ' + pbEntry);
            Decimal installmentCount = cartItemModel.installmentCount;
            System.debug('SSQuoteManager: createCPQQuote: adding product to quote '+quoteObjId);
            
            SBQQ__QuoteLine__c quoteLineObj = addProductToQuote(quoteObjId,
                                                                pbEntry.UnitPrice, cartItemModel.quantity, pbEntry.Id,
                                                                cartItemModel.sourceProductId, cartItemModel.startDate, 
                                                                cartItemModel.endDate);
                          
            if(String.isNotBlank(cartItemModel.parentSourceProductId)){
                List<SBQQ__ProductOption__c> prodOptions = [SELECT Id, SBQQ__Type__c FROM SBQQ__ProductOption__c WHERE SBQQ__ConfiguredSKU__c = :cartItemModel.parentSourceProductId
                                                            AND SBQQ__OptionalSKU__c = :cartItemModel.sourceProductId];
                if(prodOptions.size() > 0){
                    quoteLineObj.SBQQ__ProductOption__c = prodOptions.get(0).Id;
                	quoteLineObj.SBQQ__OptionType__c = prodOptions.get(0).SBQQ__Type__c;
                }
                quoteLineObj.SBQQ__RequiredBy__c = parentQuoteLineId;
                if(level > 0){
                    quoteLineObj.SBQQ__OptionLevel__c = level;
                }
            }
            insert quoteLineObj;
            quoteLines.add(quoteLineObj);
            if(cartItemModel.selectedBundleComponentList != null &&
              cartItemModel.selectedBundleComponentList.size() > 0){
                quoteLines = getFinalQuoteLines(cartItemModel.selectedBundleComponentList, quoteLines,
                                               quoteObjId, cartCurrencyISO, priceBookId, quoteLineObj.Id, level+1);
            }
        }
		return quoteLines;
    }
    
    public static SBQQ__Quote__c callAmenderAPI(String contractId) {
        String quoteId = '';
        SBQQ__Quote__c amendmentQuote;
        try {
            System.debug('SSQuoteManager: callAmenderAPI: create amendment from contract ' + contractId);
            QuoteModel quoteObj = createAmendmentFromContract(contractId);
            System.debug('SSQuoteManager: callAmenderAPI: quoteObj ' + quoteObj);
            quoteId = quoteObj.record.Id;
            System.debug('SSQuoteManager: callAmenderAPI: quoteId ' + quoteId);
            // retrieve the amend quote results
            amendmentQuote = [SELECT ID, NAME, SBQQ__Opportunity2__c, SBQQ__SubscriptionTerm__c, SBQQ__PricebookId__c 
                FROM SBQQ__Quote__c WHERE ID =: quoteId LIMIT 1];
            System.debug('SSQuoteManager: callAmenderAPI: amendmentQuote' + amendmentQuote);
            // retrieve the opportunity results by contract
            List<Opportunity> optyList = [SELECT Id FROM Opportunity WHERE Type = NULL AND SBQQ__AmendedContract__c =: contractId];
            if ((optyList != null) && (optyList.size() > 0)){
                delete optyList;
            }
        }
        catch (Exception ex) {
            System.debug('SSQuoteManager: callAmenderAPI: exception ' + ex.getMessage());
            System.debug('SSQuoteManager: callAmenderAPI: stacktrace ' + ex.getStackTraceString());
            throw ex;
        }
        return amendmentQuote;
    }
    
    
    public static QuoteModel createAmendmentFromContract(String contractId) {
        String quoteJSON = SBQQ.ServiceRouter.load('SBQQ.ContractManipulationAPI.ContractAmender', contractId, null);
		QuoteModel quoteObj = (QuoteModel)JSON.deserialize(quoteJSON, QuoteModel.class);
        return quoteObj;
    }
    
    global static String amendApiCall(String requestBody, String api) {
        return SSUtil.makeHttpRequest(requestBody, 'POST', api);
    }
    
}