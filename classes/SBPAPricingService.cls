public class SBPAPricingService {

    public class SBPAPricingServiceGetPriceModel{
        public Decimal price {set; get;}
        public Decimal sourcePrice {set; get;}
        public String sourceCurrency {set; get;}
        public String targetCurrency {set; get;}
        public Boolean isExcluded {set; get;}
        public String pricingStackTrace {set; get;}
    }    
    
    public class SBPAPricingStackTraceModel{
        public String ruleType {set; get;}
        public String ruleId {set; get;}
        public String explanation {set; get;}
        public Decimal postPrice {set; get;}
    }
    
    public static Map<String, String> CONSTANT_MAP = SBSettingsHelper.fetchSBConstant(SBConstants.PRICE_APP_SYNC_CMD_MODULE);
    
    public static SBPAPricingServiceGetPriceModel getPriceInfo(String sourcePriceBookId, String targetPriceBookId, String productId, String effectiveDate) {
        SBPAPricingServiceGetPriceModel responseModel = new SBPAPricingServiceGetPriceModel();
        List<SBPAPricingStackTraceModel> stackTrace = new List<SBPAPricingStackTraceModel>();
        //String productCode = 'TKK-TOD-TB'; //16411.02   	01t140000063hp0AAA
        //PRODUCT FAMILY --> Toad Oracle
        //PRODUCT GROUP --> 	TOAD FOR SYBASE
        //PRODUCT INTEREST --> Toad for Sybase
        //NAM USD Price Book Id --> 01s14000000B6wWAAS 
        //APJ AUD RETAIL PRICING --> 01s14000000B6uLAAS
    	List<Currency_Rate_Entry__c> currencyRateList = SBPAConfigSelector.getCurrencyConfigurations(effectiveDate);
    	System.debug('SBPAPricingService: getPriceInfo: currencyRateList ' + currencyRateList);
        List<Price_Copy_Entry__c> priceRuleList = SBPAConfigSelector.getPriceRuleConfigurations(effectiveDate);
    	System.debug('SBPAPricingService: getPriceInfo: priceRuleList ' + priceRuleList);
    	List<Price_Exclusion_Entry__c> priceExclusionRuleList = SBPAConfigSelector.getPriceExclusionConfigurations(effectiveDate);
    	System.debug('SBPAPricingService: getPriceInfo: priceExclusionRuleList ' + priceExclusionRuleList);
        
        Product2 product = [SELECT ID, Name, Family, Product_Family__c, Product_Group__c, ProductCode, Product_Interest__c, 
                            Product_Business_Unit__c, Product_Solution_Area__c, Business_Unit__c, Solution_Area__c 
                            FROM PRODUCT2 WHERE ID =: productId];
    	System.debug('SBPAPricingService: getPriceInfo: product ' + product);
		//check if Exclusion Rules apply
        List<Map<String, object>> priceExclusionRules = SBPAExclusionConfigDomain.getProductExclusionRules(priceExclusionRuleList, targetPriceBookId, product);
    	System.debug('SBPAPricingService: getPriceInfo: priceExclusionRules ' + priceExclusionRules);
        
        Boolean PRICING_APP_PRICE_BOOK_ENTRY_DEFAULT = false;
        if(CONSTANT_MAP.containsKey('PRICING_APP_PRICE_BOOK_ENTRY_DEFAULT')){
            try{
                String pbEntryDefault = CONSTANT_MAP.get('PRICING_APP_PRICE_BOOK_ENTRY_DEFAULT');
                if(pbEntryDefault.compareTo('true') == 0){
                    PRICING_APP_PRICE_BOOK_ENTRY_DEFAULT = true;
                }
            }catch(Exception e){
                
            }
        }
        System.debug('SBPAPricingService: getPriceInfo: PRICING_APP_PRICE_BOOK_ENTRY_DEFAULT:'+PRICING_APP_PRICE_BOOK_ENTRY_DEFAULT);
        
        List<PricebookEntry> sourceProductPricingPublished = new List<PricebookEntry>();
        if(PRICING_APP_PRICE_BOOK_ENTRY_DEFAULT){
            sourceProductPricingPublished = [
                SELECT Id,
                Pricebook2Id,
                Product2Id,
                Product2.productCode,
                UnitPrice,
                Product2.family,
                product2.Product_Group__c,
                product2.Product_Interest__c,
                Product2.Product_Family__c,
                CurrencyIsoCode 
                FROM PricebookEntry
                WHERE Pricebook2Id = :sourcePriceBookId AND Product2Id =: productId
            ];
        }
        
        PriceBook_Entry_Stage__c sourceProductPricing = SBPAPriceBookEntrySelector.getPriceBookEntryStaging(sourcePriceBookId, productId, effectiveDate);
        System.debug('SBPAPricingService: getPriceInfo: sourceProductPricing ' + sourceProductPricing);
        Decimal productPriceInSourcePB = null;
        if (sourceProductPricingPublished.size() <= 0 && sourceProductPricing == null) {
            throw new SBException('No Pricing information found for product: ' + product.ProductCode);
        }  
        else if(sourceProductPricing != null) {
            productPriceInSourcePB = sourceProductPricing.price__c;
        }else{
            productPriceInSourcePB = sourceProductPricingPublished.get(0).UnitPrice;
        }
        responseModel.sourcePrice = productPriceInSourcePB;
        if(sourceProductPricing != null){
            if(String.isNotBlank(sourceProductPricing.Price_Book__r.Currency_Formula__c)){
                responseModel.sourceCurrency = sourceProductPricing.Price_Book__r.Currency_Formula__c;
            }else{
                responseModel.sourceCurrency = sourceProductPricing.Price_Book__r.Currency__c;
            }
        }else if(sourceProductPricingPublished != null && sourceProductPricingPublished.size() > 0){
            responseModel.sourceCurrency = sourceProductPricingPublished.get(0).CurrencyIsoCode;
        }
        Decimal targetPBProductPrice = productPriceInSourcePB;
        System.debug('SBPAPricingService: getPriceInfo: productPriceInSourcePB ' + productPriceInSourcePB);
        System.debug('SBPAPricingService: getPriceInfo: targetPBProductPrice ' + targetPBProductPrice);
            
        
        Map<String, object> currencyConfigMap = SBPACurrencyConfigDomain.getCurrencyConversionRule(currencyRateList, targetPriceBookId);
        System.debug('SBPAPricingService: getPriceInfo: currencyConfigMap ' + currencyConfigMap);
        if (currencyConfigMap != null) {
            String targetCurrencyCode = (String)currencyConfigMap.get('targetCurrencyCode');
            responseModel.targetCurrency = targetCurrencyCode;
            Decimal conversionRate = (Decimal)currencyConfigMap.get('conversionRate');
            String priceBookName = (String)currencyConfigMap.get('priceBookName');
            String priceBookId = (String)currencyConfigMap.get('priceBookId');
            String currencyConfigId = (String)currencyConfigMap.get('currencyConfigId');
            System.debug('SBPAPricingService: getPriceInfo: conversionRate ' + conversionRate);
            targetPBProductPrice = targetPBProductPrice * conversionRate;
            System.debug('SBPAPricingService: getPriceInfo: targetPBProductPrice post fx conversion' + targetPBProductPrice);
            
            SBPAPricingStackTraceModel conversionTrace = new SBPAPricingStackTraceModel();
            conversionTrace.ruleType = 'Currency Conversion';
            conversionTrace.ruleId = (String)currencyConfigMap.get('currencyRateEntryId');
            conversionTrace.postPrice = targetPBProductPrice;
            conversionTrace.explanation = 'ConversionRate: '+String.valueOf(conversionRate)+', '+
                'Currency Config Id: '+currencyConfigId;
            stackTrace.add(conversionTrace);
        }
                
        Boolean isExclusionApplicable = false;
        if(priceExclusionRules.size() > 0){
            isExclusionApplicable = true;
            for(Map<String, object> priceExclusionRule: priceExclusionRules){
                if(isExclusionApplicable){
                    SBPAPricingStackTraceModel priceRuleTrace = new SBPAPricingStackTraceModel();
                    priceRuleTrace.ruleType = 'Exclusion Rule';
                    priceRuleTrace.postPrice = targetPBProductPrice;
                    priceRuleTrace.ruleId = (String)priceExclusionRule.get('priceExclusionConfigId');
                    priceRuleTrace.explanation = 'Product Attribute: ' + (String)priceExclusionRule.get('productAttribute') + ', Attribute Value:  ' + (String)priceExclusionRule.get('attributeValue')
                        + ', Custom Rule:  ' + (String)priceExclusionRule.get('customRule') + ', Custom Rule Value: '+(String)priceExclusionRule.get('customRuleValue')+', Price Exclusion Rule Id:  ' + priceRuleTrace.ruleId;
                    stackTrace.add(priceRuleTrace);
                    break;
                }
            }
        }
        
        if(!isExclusionApplicable){
                //if there is an international uplift, price rules needs to be applied
                List<Map<String, object>> priceRules = SBPAPriceRuleConfigDomain.getProductPriceRule(priceRuleList, targetPriceBookId, product);
                for (Map<String, Object> priceRuleConfigMap : priceRules) {
                    String productAttribute = (String)priceRuleConfigMap.get('productAttribute');
                    String productAttributeValue = (String)priceRuleConfigMap.get('attributeValue');
                    String customRule = (String)priceRuleConfigMap.get('customRule');
                    String customRuleValue = (String)priceRuleConfigMap.get('customRuleValue');
                    Decimal rank = (Decimal)priceRuleConfigMap.get('rank');
                    String targetPBName = (String)priceRuleConfigMap.get('priceBookName');
                    String targetPBId = (String)priceRuleConfigMap.get('priceBookId');
                    String priceRuleConfigId = (String)priceRuleConfigMap.get('priceRuleConfigId');
                    String priceCopyEntryId = (String)priceRuleConfigMap.get('priceCopyEntryId');
                    
                    Decimal discountUplift = (Decimal) priceRuleConfigMap.get('discountUplift');
                    String discountOperator = (String)priceRuleConfigMap.get('discountOperator');
                    String discountType = (String)priceRuleConfigMap.get('discountType');
                    System.debug('SBPAPricingService: getPriceInfo: targetPBProductPrice priceRuleConfigId ' + priceRuleConfigId + ', discountUplift' + discountUplift + ', discountOperator ' + discountOperator + ', discountType ' + discountType);
                    
                    // Check for custom rule and use that class to get the price
                    if(customRule.equalsIgnoreCase('ISBPAPricingService')){
                        try{
                            Type tPricingServiceType = Type.forName(customRuleValue);
        					ISBPAPricingService pricingService = (ISBPAPricingService)tPricingServiceType.newInstance();
                            targetPBProductPrice = pricingService.getPrice(targetPBProductPrice, sourcePriceBookId, targetPriceBookId,
                                                                          productId, effectiveDate, priceRuleConfigId, priceCopyEntryId);
                            SBPAPricingStackTraceModel priceRuleTrace = new SBPAPricingStackTraceModel();
                            priceRuleTrace.ruleType = 'Custom Rule';
                            priceRuleTrace.ruleId = customRuleValue;
                            priceRuleTrace.explanation = 'Applied Custom Rule - '+customRuleValue;
                            priceRuleTrace.postPrice = targetPBProductPrice;
                            stackTrace.add(priceRuleTrace);
                        }catch(Exception e){
                            SBPAPricingStackTraceModel priceRuleTrace = new SBPAPricingStackTraceModel();
                            priceRuleTrace.ruleType = 'Error Occurred';
                            priceRuleTrace.ruleId = 'Custom Rule';
                            priceRuleTrace.explanation = 'Errored: '+e.getMessage();
                            priceRuleTrace.postPrice = targetPBProductPrice;
                            stackTrace.add(priceRuleTrace);
                        }
                    }else{
                        targetPBProductPrice = SBPAPricingService.getFinalResultAfterMathOperation(targetPBProductPrice, discountType, discountOperator, discountUplift);
                    
                        System.debug('SBPAPricingService: getPriceInfo: targetPBProductPrice post priceRuleConfigId ' + priceRuleConfigId + ' - targetPBProductPrice ' + targetPBProductPrice);
                        
                        SBPAPricingStackTraceModel priceRuleTrace = new SBPAPricingStackTraceModel();
                        priceRuleTrace.ruleType = 'Price Rule';
                        priceRuleTrace.ruleId = (String)priceRuleConfigMap.get('priceCopyEntryId');
                        priceRuleTrace.explanation = 'PriceRuleConfigId:  ' + priceRuleConfigId + ', DiscountUplift: ' + discountUplift + ', DiscountOperator:  ' + discountOperator + ', DiscountType:  ' + discountType;
                        priceRuleTrace.postPrice = targetPBProductPrice;
                        stackTrace.add(priceRuleTrace);
                    }
                }
                System.debug('SBPAPricingService: getPriceInfo: targetPBProductPrice with international uplift ' + targetPBProductPrice);
        }else{
            responseModel.isExcluded = true;
        }  
        try{
            if(targetPBProductPrice != null){
                targetPBProductPrice = targetPBProductPrice.setScale(2, RoundingMode.HALF_UP);
            }
        }catch(Exception e){}
        responseModel.price = targetPBProductPrice;
        responseModel.pricingStackTrace = JSON.serialize(stackTrace, true);
        return responseModel;
    }
    
    public static Decimal getFinalResultAfterMathOperation(Decimal targetPBProductPrice, String discountType, String discountOperator, Decimal discountUplift) {
        Decimal targetPBProductPriceFinal = targetPBProductPrice + 0;
        if(discountType.equalsIgnoreCase('Percentage')){
            if (discountOperator.equals('+')) {
                targetPBProductPriceFinal = targetPBProductPriceFinal + (targetPBProductPriceFinal * (discountUplift/100));
            }
            if (discountOperator.equals('*')) {
                targetPBProductPriceFinal = targetPBProductPriceFinal * (discountUplift/100);
            }
            if (discountOperator.equals('/')) {
                targetPBProductPriceFinal = targetPBProductPriceFinal / (discountUplift/100);
            }
            if (discountOperator.equals('-')) {
                targetPBProductPriceFinal = targetPBProductPriceFinal - (targetPBProductPriceFinal * (discountUplift/100));
            }
        }else if(discountType.equalsIgnoreCase('Fixed')){
            if (discountOperator.equals('+')) {
                targetPBProductPriceFinal = targetPBProductPriceFinal + discountUplift;
            }
            if (discountOperator.equals('*')) {
                targetPBProductPriceFinal = (targetPBProductPriceFinal * discountUplift);
            }
            if (discountOperator.equals('/')) {
                targetPBProductPriceFinal = (targetPBProductPriceFinal / discountUplift);
            }
            if (discountOperator.equals('-')) {
                targetPBProductPriceFinal = targetPBProductPriceFinal - discountUplift;
            }
        }
        return targetPBProductPriceFinal;
    }
}