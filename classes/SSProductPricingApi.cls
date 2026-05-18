@RestResource(urlMapping='/api/v1/product/price')
global without sharing class SSProductPricingApi {

    global static String DEFAULT_CURRENCY = 'USD';

    @HttpPost
    global static void getProductPricing() {
        RestResponse res = RestContext.response;
        if (res == null)
            res = new RestResponse();
        RestRequest req = RestContext.request;

        SSProductPricingModal.ResponseModel response = new SSProductPricingModal.ResponseModel();
        response.errors = new List<SSErrorModel>();

        String requestBody = RestContext.request.requestBody.toString();
        System.debug('SSProductPricingService: getProductInfo: RequestBody: '+requestBody);
        SSProductPricingModal.RequestModel request = (SSProductPricingModal.RequestModel)JSON.deserialize(requestBody, SSProductPricingModal.RequestModel.class);
        if(String.isBlank(request.xRefId)){
            request.xRefId = SSGuidUtils.getGUID();
        }
        response.xRefId = request.xRefId;
        response.status = true;
        String productFilter = String.isNotBlank(request.id) ? request.id : 
            String.isNotBlank(request.sku) ? request.sku : null;
        if(String.isBlank(productFilter)){
            response.status = false;
            response.errors.add(
                new SSErrorModel(
                    String.valueOf(SSConstants.INTERNAL_SERVER_ERROR),
                    'PRODUCT_PRICING_SERVICE', '',
                    'No sku and id provided'
                )
            );
        }else{
            List<SSProductPricingModal.SSProductModal>  ssProductModalList = getProductInfoFromRequest(request);
            response.result = ssProductModalList;
            if(response.result == null || response.result.size() <= 0){
                response.status = false;
                res.statusCode = SSConstants.NOT_FOUND;
                res.addHeader('Content-Type', 'application/json');
            }else{
                res.statusCode = SSConstants.SUCCESS;
                res.addHeader('Content-Type', 'application/json');
            }
            res.responseBody = Blob.valueOf(JSON.serialize(response, true));
        }

        
    }


    public static List<SSProductPricingModal.SSProductModal> getProductInfoFromRequest(SSProductPricingModal.RequestModel request){
        String productFilter = String.isNotBlank(request.id) ? request.id : 
            String.isNotBlank(request.sku) ? request.sku : null;
        String currencyCode = String.isNotBlank(request.currencyCode) ? request.currencyCode : DEFAULT_CURRENCY;

        List<Product2> productList = 
            [SELECT Id, Name, ProductCode, Description, IsActive, Family, Product_Family__c,
             Product_Type__c, Product_Group__c, Segment__c, Product_Business_Unit__c, 
             Product_Solution_Area__c, Delivery_Method__c, QuantityUnitOfMeasure, CPQ_Bundle_Only__c, 
             LargeBundle__c, Large_Bundle__c, SBQQ__Taxable__c, SBQQ__ChargeType__c, 
             SBQQ__SubscriptionPricing__c, SBQQ__SubscriptionTerm__c, SBQQ__SubscriptionType__c, 
             SBQQ__BillingType__c, Status__c,Entitlement_Product_Code__c  
             FROM Product2 
             WHERE ( ( ProductCode != null AND ProductCode =: productFilter) OR (Id =: productFilter) OR
             ( Eval_Product_Code__c != null AND Eval_Product_Code__c =: productFilter) ) AND IsActive = true];

        // Product Options
        List<String> optionProductIds = new List<String>();
        Map<String, List<SBQQ__ProductOption__c>> productIdOptionList = new  Map<String, List<SBQQ__ProductOption__c>>();
        List<SBQQ__ProductOption__c> productOptionList =  
            [SELECT Id, SBQQ__Bundled__c, SBQQ__ConfiguredSKU__c, SBQQ__DiscountSchedule__c
            FROM SBQQ__ProductOption__c Where SBQQ__ConfiguredSKU__c IN: productList 
            AND CurrencyIsoCode =: currencyCode ];
        for(SBQQ__ProductOption__c productOptionObj : productOptionList){
            String productId = productOptionObj.SBQQ__ConfiguredSKU__c;
            if(productIdOptionList.containsKey(productId)){
                List<SBQQ__ProductOption__c> tempProdOptionList =  productIdOptionList.get(productId);
                tempProdOptionList.add(productOptionObj);
                productIdOptionList.put(productId, tempProdOptionList);
            }else{
                productIdOptionList.put(productId, new List<SBQQ__ProductOption__c>{ productOptionObj });
            } 

            optionProductIds.add(productId);  
        }
        Map<String,Product2> productIdOptionProductMap = new Map<String,Product2>(
            [SELECT Id, Name, ProductCode, Description, IsActive, Family, Product_Family__c,
             Product_Type__c, Product_Group__c, Segment__c, Product_Business_Unit__c, 
             Product_Solution_Area__c, Delivery_Method__c, QuantityUnitOfMeasure, CPQ_Bundle_Only__c, 
             LargeBundle__c, Large_Bundle__c, SBQQ__Taxable__c, SBQQ__ChargeType__c, 
             SBQQ__SubscriptionPricing__c, SBQQ__SubscriptionTerm__c, SBQQ__SubscriptionType__c, 
             SBQQ__BillingType__c, Status__c,Entitlement_Product_Code__c  
             FROM Product2 
             WHERE Id IN: optionProductIds ]);
        
        // Pricing 
        Map<String, List<PricebookEntry>> productIdPricebookEntries = new  Map<String, List<PricebookEntry>>();
        // Discount Scheduler
        List<String> discountScheulerIds = new List<String>();
        Map<String, List<SBQQ__DiscountSchedule__c>> productIdDiscountSchList = new  Map<String, List<SBQQ__DiscountSchedule__c>>();
        if(request.skipPricing != true){
            // Pricing 
            List<PricebookEntry> pricebookEntries = 
                 [SELECT Id, Pricebook2Id, Product2Id, CurrencyIsoCode, UnitPrice, ProductCode 
                 FROM PricebookEntry 
                 WHERE (Product2Id IN: productList 
                 OR Product2Id IN:optionProductIds)
                 AND IsActive = true AND CurrencyIsoCode=:currencyCode];
            
            for(PricebookEntry pbEntryObj : pricebookEntries){
                String productId =pbEntryObj.Product2Id;
                if(productIdPricebookEntries.containsKey(productId)){
                    List<PricebookEntry> tempPbEntries =  productIdPricebookEntries.get(productId);
                    tempPbEntries.add(pbEntryObj);
                    productIdPricebookEntries.put(productId, tempPbEntries);
                }else{
                    productIdPricebookEntries.put(productId, new List<PricebookEntry>{ pbEntryObj });
                }   
            }   
            
            // Discount Scheduler
            List<SBQQ__DiscountSchedule__c> discountSchedulerList = 
                [SELECT Id, Name, SBQQ__Pricebook__c, SBQQ__Product__c, SBQQ__Type__c, SBQQ__UsePriceForAmount__c, 
                    (SELECT Id, Name, SBQQ__Schedule__c, SBQQ__DiscountAmount__c, 
                    SBQQ__Discount__c, SBQQ__Number__c, SBQQ__UpperBound__c,SBQQ__LowerBound__c 
                    FROM SBQQ__DiscountTiers__r order by SBQQ__Number__c asc)
                FROM SBQQ__DiscountSchedule__c
                WHERE ( SBQQ__Product__c IN: productList OR SBQQ__Product__c IN:optionProductIds) ];
            
            for(SBQQ__DiscountSchedule__c discountSchedulerObj : discountSchedulerList){
                String productId = discountSchedulerObj.SBQQ__Product__c;
                if(productIdDiscountSchList.containsKey(productId)){
                    List<SBQQ__DiscountSchedule__c> tempProdDiscountSchList =  productIdDiscountSchList.get(productId);
                    tempProdDiscountSchList.add(discountSchedulerObj);
                    productIdDiscountSchList.put(productId, tempProdDiscountSchList);
                }else{
                    productIdDiscountSchList.put(productId, new List<SBQQ__DiscountSchedule__c>{ discountSchedulerObj });
                }  
                discountScheulerIds.add(discountSchedulerObj.Id); 
            }  

        }

        // Looping Product
        List<SSProductPricingModal.SSProductModal> ssProductModalList = new  List<SSProductPricingModal.SSProductModal>();
        for(Product2 productObj : productList){
            
            // Main Product
            String productId = productObj.Id;
            SSProductPricingModal.SSProductModal ssProductModalObj = 
                new SSProductPricingModal.SSProductModal(productObj);
            ssProductModalObj.tieredPricing = productIdDiscountSchList.containsKey(productId);

            List<PricebookEntry> productPbEntries = productIdPricebookEntries.get(productId);
            if(productPbEntries != null){
                List<SSProductPricingModal.SSProductPriceModal> ssProdPricingModalList = 
                    new List<SSProductPricingModal.SSProductPriceModal>();
                for(PricebookEntry productPbEntryObj : productPbEntries){
                    SSProductPricingModal.SSProductPriceModal ssProdPricingModalObj = 
                        new SSProductPricingModal.SSProductPriceModal(productPbEntryObj);

                    // TierPrice    
                    Decimal productUnitPrice = productPbEntryObj.UnitPrice;
                    List<SBQQ__DiscountSchedule__c> productSchedulerList =   productIdDiscountSchList.get(productId);
                    if(productSchedulerList != null){
                        List<SSProductPricingModal.SSTierPriceModal> ssTierPriceModalList = 
                            new List<SSProductPricingModal.SSTierPriceModal>();
                        for(SBQQ__DiscountSchedule__c productSchedulerObj : productSchedulerList){                   
                            List<SBQQ__DiscountTier__c> discountTiersList = productSchedulerObj.SBQQ__DiscountTiers__r;
                            for(SBQQ__DiscountTier__c dicountTier : discountTiersList ){
                                Decimal upperBound = dicountTier.SBQQ__UpperBound__c;
                                Decimal lowerBound = dicountTier.SBQQ__LowerBound__c;
                                if(upperBound != null){
                                    Decimal discount = dicountTier.SBQQ__Discount__c;
                                    if(discount != 0 && productUnitPrice != 0){
                                        Decimal tierAbsAmount = productUnitPrice - ((discount/productUnitPrice) * 100);
                                        SSProductPricingModal.SSTierPriceModal ssTierPriceModalObj = 
                                            new SSProductPricingModal.SSTierPriceModal();
                                        ssTierPriceModalObj.tierDescription = lowerBound + '-'+ upperBound;
                                        ssTierPriceModalObj.minQuantity = lowerBound;
                                        ssTierPriceModalObj.maxQuantity = upperBound;
                                        ssTierPriceModalObj.listPrice = tierAbsAmount;
                                        ssTierPriceModalList.add(ssTierPriceModalObj);
                                    }
                                } 
                            }
                        }
                        ssProdPricingModalObj.tierPriceList = ssTierPriceModalList;
                    }
                    ssProdPricingModalList.add(ssProdPricingModalObj);
                }
                ssProductModalObj.price = ssProdPricingModalList;
            }
            
            // Option Product
            List<SBQQ__ProductOption__c> prodOptionList = productIdOptionList.get(productId);
            if(prodOptionList != null){
                ssProductModalObj.isBundledProduct = true;
                List<SSProductPricingModal.SSProductModal> ssOptionProductModalList = new  List<SSProductPricingModal.SSProductModal>();
                for(SBQQ__ProductOption__c productOptionObj : prodOptionList){
                    String optionProductId = productOptionObj.SBQQ__ConfiguredSKU__c;
                    Product2 optionProductObj = productIdOptionProductMap.get(optionProductId);
                    SSProductPricingModal.SSProductModal ssOptionProductModalObj = 
                        new SSProductPricingModal.SSProductModal(optionProductObj);
                    List<PricebookEntry> optionProductPbEntries = productIdPricebookEntries.get(optionProductId);
                    if(optionProductPbEntries != null){
                        List<SSProductPricingModal.SSProductPriceModal> ssOptionProdPricingModalList = 
                            new List<SSProductPricingModal.SSProductPriceModal>();
                        for(PricebookEntry optionProductPbEntryObj : optionProductPbEntries){
                            SSProductPricingModal.SSProductPriceModal ssProdPricingModalObj = 
                                new SSProductPricingModal.SSProductPriceModal(optionProductPbEntryObj);
                                ssOptionProdPricingModalList.add(ssProdPricingModalObj);
                        }
                        ssOptionProductModalObj.price = ssOptionProdPricingModalList;
                    }
                    ssOptionProductModalList.add(ssOptionProductModalObj);
                }
                ssProductModalObj.components = ssOptionProductModalList;
            }
            ssProductModalList.add(ssProductModalObj); 
        }
        return ssProductModalList;
    }
}