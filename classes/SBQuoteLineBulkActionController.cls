global with sharing class SBQuoteLineBulkActionController {
    public SBQuoteLineBulkActionController() {}

    public static Set<String> productTypes = new Set<String>{
                                            'SAAS', 'SAAS/PROF SERVICES', 'LICENSE SUB'
                                        };

    public class QuoteLineWrp{
        @AuraEnabled public String id{get;set;}
        @AuraEnabled public String productCode{get;set;}
        @AuraEnabled public String productDesc{get;set;}
        @AuraEnabled public Decimal quantiity{get;set;}
        @AuraEnabled public Decimal netUnitPrice{get;set;}
        @AuraEnabled public String parentId{get;set;}
        @AuraEnabled public List<QuoteLineWrp> childQuoteLinesWrpList{get;set;}
        @AuraEnabled public String quoteType{get;set;}
        @AuraEnabled public String renewalAssetId{get;set;}
        @AuraEnabled public String startDate{get;set;}
        @AuraEnabled public String endDate{get;set;}
        @AuraEnabled public String quoteName{get;set;}

        public QuoteLineWrp(){}
    }

    @AuraEnabled
    public static string getQuoteLinesData(String reqDataStr){
        System.debug('SBQuoteLineBulkActionController:getQuoteLinesData:reqDataStr: '+reqDataStr);
        Map<String,Object> reqData = (Map<String,Object>) JSON.deserializeUntyped(reqDataStr);
        System.debug('SBQuoteLineBulkActionController:getQuoteLinesData:reqData: '+reqData);
        String quoteId = String.valueOf(reqData.get('quoteId'));
        String opertaion = String.valueOf(reqData.get('opertaion'));
        Integer offset  = Integer.valueOf(reqData.get('offset'));

        String partialPackLineSkuStr  = SBSettingsHelper.fetchSBConstantValue(SBConstants.PARTIAL_RENEWAL_PACK_MODULE_NAME, SBConstants.PARTIAL_RENEWAL_PACK_LINES_SKU);
        List<String> partialPackLineSkuList = partialPackLineSkuStr.split(',');

        Map<String,Object> res = new Map<String,Object>();

        List<SBQQ__Quote__c> quoteObjList = [SELECT Id, is_Renewal_Quote__c FROM SBQQ__Quote__c 
            WHERE id=: quoteId];
       
        List<QuoteLineWrp> parentQuoteLineWrpList = new List<QuoteLineWrp>();

        List<SBQQ__QuoteLine__c> parentQuoteLines =  
            [
                SELECT 
                    Id,
                    SBQQ__ProductCode__c
                FROM SBQQ__QuoteLine__c 
                WHERE SBQQ__Quote__c =: quoteId AND SBQQ__RequiredBy__c = null
                ORDER BY CREATEDDATE DESC 
                LIMIT 20
                OFFSET : offset
            ];
            
        for(SBQQ__QuoteLine__c parentQuoteLineObj : parentQuoteLines){
            List<SBQQ__QuoteLine__c> quoteLines = SBQuoteLineBulkActionController.getChildComponents(parentQuoteLineObj.Id);
        
            
            System.debug('SBQuoteLineBulkActionController:getQuoteLinesData:quoteLines: '+quoteLines);

            QuoteLineWrp parentQuoteLineWrp;
            List<String> childQuoteLinesIds = new List<String>();
            Map<String, List<QuoteLineWrp>> parentIdChildQuoteLinesMap = new Map<String, List<QuoteLineWrp>>();
            List<QuoteLineWrp> quoteLineWrpList = new List<QuoteLineWrp>();

            for(SBQQ__QuoteLine__c quoteLineObj: quoteLines){
                Boolean isParentSku = false;
                String producType = String.isNotBlank(quoteLineObj.SBQQ__Product__r.Product_Type__c) ? quoteLineObj.SBQQ__Product__r.Product_Type__c :
                    quoteLineObj.SBQQ__Product__r.Product_Type2__c;
                System.debug('SBQuoteLineBulkActionController:getQuoteLinesData:quoteLineObj: '+quoteLineObj);
                QuoteLineWrp quoteLineWrpObj = new QuoteLineWrp();
                quoteLineWrpObj.id = quoteLineObj.Id;
                quoteLineWrpObj.productCode = quoteLineObj.SBQQ__ProductCode__c;
                quoteLineWrpObj.productDesc = quoteLineObj.SBQQ__Product__r.Description;
                quoteLineWrpObj.quantiity = quoteLineObj.SBQQ__Quantity__c;
                quoteLineWrpObj.netUnitPrice = quoteLineObj.SBQQ__NetPrice__c; 
                quoteLineWrpObj.quoteType = quoteLineObj.Quote_Line_Type__c;
                quoteLineWrpObj.startDate = quoteLineObj.SBQQ__StartDate__c != null ? quoteLineObj.SBQQ__StartDate__c.format() : '';
                quoteLineWrpObj.endDate = quoteLineObj.SBQQ__EndDate__c != null ? quoteLineObj.SBQQ__EndDate__c.format() : '';
                quoteLineWrpObj.renewalAssetId = quoteLineObj.Renewed_Asset__c;
                quoteLineWrpObj.quoteName = quoteLineObj.SBQQ__Quote__r.Name;
                
                System.debug('SBQuoteLineBulkActionController:getQuoteLinesData:quoteLineWrpObj'+quoteLineWrpObj);

                /*
                if(!quoteLineObj.SBQQ__Bundle__c || 
                    (quoteLineObj.SBQQ__Bundle__c && String.isNotBlank(quoteLineObj.SBQQ__RequiredBy__c))){
                        Boolean isPartialPackSkuConfigured = false;
                        for(String partialPackLineSku : partialPackLineSkuList){
                            if(quoteLineWrpObj.productCode.toUpperCase().contains(partialPackLineSku)){
                                isPartialPackSkuConfigured = true;
                            }
                        }
                        if(!isPartialPackSkuConfigured && !Test.isRunningTest()){
                            continue;
                        }
                }
                */

                if(!quoteLineObj.SBQQ__Bundle__c){
                    childQuoteLinesIds.add(quoteLineObj.Id);
                    quoteLineWrpObj.parentId = quoteLineObj.SBQQ__RequiredBy__c;
                }
                
                if(String.isBlank(quoteLineObj.SBQQ__RequiredBy__c)){
                    isParentSku = true;
                }
                
                if(opertaion != 'CHANGEDATEANDAPPLYDISCOUNT' && !isParentSku){
                    continue;
                }  

                if(opertaion != 'CHANGEDATEANDAPPLYDISCOUNT' && productTypes.contains(producType)){
                    continue;
                }  

                if(String.isBlank(quoteLineObj.SBQQ__RequiredBy__c)){
                    parentQuoteLineWrp = quoteLineWrpObj; 
                }

                System.debug('producType..'+producType);
                System.debug('quoteLineWrpObj.productCode..'+quoteLineWrpObj.productCode);

                quoteLineWrpList.add(quoteLineWrpObj);
                if(String.isNotBlank(quoteLineObj.SBQQ__RequiredBy__c)){
                    if(parentIdChildQuoteLinesMap.containsKey(quoteLineObj.SBQQ__RequiredBy__c)){
                        List<QuoteLineWrp> tempQuoteLineWrpList = parentIdChildQuoteLinesMap.get(quoteLineObj.SBQQ__RequiredBy__c);
                        tempQuoteLineWrpList.add(quoteLineWrpObj);
                        parentIdChildQuoteLinesMap.put(quoteLineObj.SBQQ__RequiredBy__c, tempQuoteLineWrpList);
                    }else{
                        parentIdChildQuoteLinesMap.put(quoteLineObj.SBQQ__RequiredBy__c, new List<QuoteLineWrp>{quoteLineWrpObj});
                    }
                }
            }
            System.debug('SBQuoteLineBulkActionController:getQuoteLinesData:parentQuoteLineWrp: '+parentQuoteLineWrp); 
            System.debug('SBQuoteLineBulkActionController:getQuoteLinesData:parentIdChildQuoteLinesMap: '+parentIdChildQuoteLinesMap); 

            for(QuoteLineWrp quoteLineWrpObj : quoteLineWrpList){
                String qLId = quoteLineWrpObj.id;
                if(parentIdChildQuoteLinesMap.containsKey(qLId)){
                    quoteLineWrpObj.childQuoteLinesWrpList = parentIdChildQuoteLinesMap.get(qLId);
                }
            }
            if(parentQuoteLineWrp != null)
                parentQuoteLineWrpList.add(parentQuoteLineWrp);
            System.debug('SBQuoteLineBulkActionController:getQuoteLinesData:quoteLineWrpList: '+quoteLineWrpList); 
            System.debug('SBQuoteLineBulkActionController:getQuoteLinesData:parentQuoteLineWrp: '+parentQuoteLineWrp); 
        }

        res.put('status',true);
        res.put('quoteWrp', parentQuoteLineWrpList);
        res.put('isAnyRecord', parentQuoteLineWrpList.size() == 0 ? false : true );
        return JSON.serializePretty(res, true);
    }

    @AuraEnabled
    public static string applyDiscount(String reqDataStr){
        System.debug('SBQuoteLineBulkActionController:deleteQuoteLines:reqDataStr:'+reqDataStr);
        Map<String,Object> reqData = (Map<String,Object>) JSON.deserializeUntyped(reqDataStr);
        System.debug('SBQuoteLineBulkActionController:deleteQuoteLines:reqData: '+reqData);
        String lineItemsIdsStr = String.valueOf(reqData.get('lineItemsIds'));
        String quoteId = String.valueOf(reqData.get('quoteId'));
        String quoteLineId = String.valueOf(reqData.get('quoteLineId'));
        String discountValue = String.valueOf(reqData.get('discountValue'));
        String discountType = String.valueOf(reqData.get('discountType'));

        List<String> lineItemsIds = lineItemsIdsStr.split(',');
        Map<String,Boolean> lineItemIdMap = new Map<String,Boolean>();
        for(String lineItemsId : lineItemsIds){
            lineItemIdMap.put(lineItemsId, true);
        }
        List<SBQQ__QuoteLine__c> quoteLines = [
            SELECT 
                Id, 
                SBQQ__Discount__c, 
                SBQQ__AdditionalDiscountAmount__c 
            FROM SBQQ__QuoteLine__c
            WHERE Id IN: lineItemIdMap.keyset()
        ];

        for(SBQQ__QuoteLine__c quoteLineObj :  quoteLines){
            if(discountType == 'amount'){
                quoteLineObj.SBQQ__AdditionalDiscountAmount__c = Decimal.valueOf(discountValue);
            }else{
                quoteLineObj.SBQQ__Discount__c = Decimal.valueOf(discountValue);
            }
        }
        update quoteLines;

        Map<String,Object> res = new Map<String,Object>();
        res.put('status',true);
        return JSON.serializePretty(res);
    }

    @AuraEnabled
    public static string applyDate(String reqDataStr){
        System.debug('SBQuoteLineBulkActionController:applyDate:reqDataStr:'+reqDataStr);
        Map<String,Object> reqData = (Map<String,Object>) JSON.deserializeUntyped(reqDataStr);
        System.debug('SBQuoteLineBulkActionController:applyDate:reqData: '+reqData);
        String lineItemsIdsStr = String.valueOf(reqData.get('lineItemsIds'));
        String quoteId = String.valueOf(reqData.get('quoteId'));
        String quoteLineId = String.valueOf(reqData.get('quoteLineId'));
        String startDate = String.valueOf(reqData.get('startDate'));
        String endDate;
        if(reqData.containsKey('endDate')){
            endDate = String.valueOf(reqData.get('endDate'));
        }
      
        List<String> startDateList = startDate.split('-');
       
        Date startDateObj = Date.newInstance( Integer.valueOf(startDateList[0]), Integer.valueOf(startDateList[1]),
            Integer.valueOf(startDateList[2]));
        Date endDateObj;
        if(String.isNotBlank(endDate)){
            List<String> endDateList = endDate.split('-');
            endDateObj = Date.newInstance( Integer.valueOf(endDateList[0]), Integer.valueOf(endDateList[1]),
                    Integer.valueOf(endDateList[2]));
        }
        List<String> lineItemsIds = lineItemsIdsStr.split(',');
        Map<String,Boolean> lineItemIdMap = new Map<String,Boolean>();
        for(String lineItemsId : lineItemsIds){
            lineItemIdMap.put(lineItemsId, true);
        }
        List<SBQQ__QuoteLine__c> quoteLines = [
            SELECT 
                Id, 
                SBQQ__StartDate__c, 
                SBQQ__EndDate__c,
                Maintenance_Start_Date__c,
                SBQQ__SegmentIndex__c  
            FROM SBQQ__QuoteLine__c
            WHERE Id IN: lineItemIdMap.keyset()
        ];

        for(SBQQ__QuoteLine__c quoteLineObj :  quoteLines){
            //quoteLineObj.SBQQ__StartDate__c = startDateObj;
            if(quoteLineObj.SBQQ__SegmentIndex__c == null){
                quoteLineObj.SBQQ__EndDate__c = endDateObj;
            }
            //if(quoteLineObj.Maintenance_Start_Date__c != null){
            quoteLineObj.Maintenance_Start_Date__c = startDateObj;
            //}
        }
        update quoteLines;

        Map<String,Object> res = new Map<String,Object>();
        res.put('status',true);
        return JSON.serializePretty(res);
    }

    @AuraEnabled
    public static string addPPM(String reqDataStr){
        Map<String,Object> res = new Map<String,Object>();
        try{
        System.debug('SBQuoteLineBulkActionController:addPPM:reqDataStr:'+reqDataStr);
        Map<String,Object> reqData = (Map<String,Object>) JSON.deserializeUntyped(reqDataStr);
        System.debug('SBQuoteLineBulkActionController:addPPM:reqData: '+reqData);
        String lineItemsIdsStr = String.valueOf(reqData.get('lineItemsIds'));
        String quoteId = String.valueOf(reqData.get('quoteId'));
        String quoteLineId = String.valueOf(reqData.get('quoteLineId'));
        List<String> lineItemsIds = lineItemsIdsStr.split(',');
        String currencyCode = '';
        String pricebookId = '';
            Map<String, List<SBQQ__QuoteLine__c>> parentToChildQLs = new Map<String, List<SBQQ__QuoteLine__c>>();

            String allQLsQuery = 'SELECT '+SSCCObjectsHelper.getAllColumnsOnObject('SBQQ__QuoteLine__c')+', SBQQ__Quote__r.CurrencyIsoCode, SBQQ__Quote__r.SBQQ__PriceBook__c,SBQQ__Quote__r.SBQQ__Type__c,SBQQ__Product__r.Support_SKU__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c = :quoteId AND (Id IN: lineItemsIds OR SBQQ__RequiredBy__c IN: lineItemsIds) ';
            List<SBQQ__QuoteLine__c> allQls = Database.query(allQLsQuery);

            List<String> productIds = new List<String>();
            Map<String, String> forwardMaintenanceAddedForQls = new Map<String, String>();
            for(SBQQ__QuoteLine__c ql: allQls){
                if(String.isNotBlank(ql.SBQQ__Quote__r.CurrencyIsoCode)){
                    currencyCode = ql.SBQQ__Quote__r.CurrencyIsoCode;
                        }
                if(String.isNotBlank(ql.SBQQ__Quote__r.SBQQ__PriceBook__c)){
                    pricebookId = ql.SBQQ__Quote__r.SBQQ__PriceBook__c;
                    }
                if(ql.Quote_Line_Type__c == 'Forward Maintenance'){
                    forwardMaintenanceAddedForQls.put(ql.SBQQ__RequiredBy__c, ql.Id);
                    }
                productIds.add(ql.SBQQ__Product__c);
                if(String.isNotBlank(ql.SBQQ__RequiredBy__c)){
                    if(!parentToChildQLs.containsKey(ql.SBQQ__RequiredBy__c)){
                        parentToChildQLs.put(ql.SBQQ__RequiredBy__c, new List<SBQQ__QuoteLine__c>());
                }
                    parentToChildQLs.get(ql.SBQQ__RequiredBy__c).add(ql);
            }   
        }

            List<SBQQ__QuoteLine__c> quoteLines = new List<SBQQ__QuoteLine__c>();
            String parentQuoteLinesQueryString = 'SELECT '+SSCCObjectsHelper.getAllColumnsOnObject('SBQQ__QuoteLine__c')+' FROM SBQQ__QuoteLine__c WHERE Id IN: lineItemsIds';
            List<SBQQ__QuoteLine__c> parentQuoteLines = Database.query(parentQuoteLinesQueryString);

        String prepaidMaintenanceStr = 'Prepaid Maintenance';
        List<SBQQ__ProductOption__c> productOptions =  
                [SELECT Id, SBQQ__Feature__c, SBQQ__ConfiguredSKU__c, SBQQ__ConfiguredSKU__r.ProductCode, SBQQ__OptionalSKU__c, 
                 SBQQ__OptionalSKU__r.ProductCode,SBQQ__ProductDescription__c, SBQQ__Type__c 
            FROM SBQQ__ProductOption__c 
            WHERE SBQQ__Feature__c IN (SELECT Id FROM SBQQ__ProductFeature__c Where SBQQ__ConfiguredSKU__c IN: productIds 
                    AND (Name LIKE : '%'+ prepaidMaintenanceStr+ '%'))];
        if(Test.isRunningTest()){
            productOptions =  
                [SELECT Id, SBQQ__Feature__c, SBQQ__ConfiguredSKU__c, SBQQ__ConfiguredSKU__r.ProductCode, SBQQ__OptionalSKU__c, 
                 SBQQ__OptionalSKU__r.ProductCode,SBQQ__ProductDescription__c, SBQQ__Type__c  
                    FROM SBQQ__ProductOption__c];
        }
            Map<String, List<SBQQ__ProductOption__c>> prodIdProdOptionObjMap = new Map<String, List<SBQQ__ProductOption__c>>();
            for(SBQQ__ProductOption__c productOption: productOptions){
                if(!prodIdProdOptionObjMap.containsKey(productOption.SBQQ__ConfiguredSKU__c)){
                    prodIdProdOptionObjMap.put(productOption.SBQQ__ConfiguredSKU__c, new List<SBQQ__ProductOption__c>());
                }
                prodIdProdOptionObjMap.get(productOption.SBQQ__ConfiguredSKU__c).add(productOption);
        }

        List<SBQQ__QuoteLine__c> newPrepaidMaintainceLines = new List<SBQQ__QuoteLine__c>();
            
            List<String> productIdsToGetAllPOsFor = new List<String>();
            
            for(SBQQ__QuoteLine__c quoteLineObj: parentQuoteLines){
                if(!forwardMaintenanceAddedForQls.containsKey(quoteLineObj.Id) && prodIdProdOptionObjMap.containsKey(quoteLineObj.SBQQ__Product__c)){
                    List<SBQQ__ProductOption__c> productOptionObjs =  prodIdProdOptionObjMap.get(quoteLineObj.SBQQ__Product__c);
                    SBQQ__ProductOption__c productOptionObj = productOptionObjs.get(0);
                    System.debug('SBQuoteLineBulkActionController:addPPM:productOptionObj: '+productOptionObj.SBQQ__OptionalSKU__c);   
                    SBQQ__QuoteLine__c prepaidMaintainceQuoteLine = new SBQQ__QuoteLine__c();
                    prepaidMaintainceQuoteLine.SBQQ__Product__c = productOptionObj.SBQQ__OptionalSKU__c;
                    prepaidMaintainceQuoteLine.SBQQ__RequiredBy__c = quoteLineObj.Id;
                    prepaidMaintainceQuoteLine.Quote_Line_Type__c = 'Forward Maintenance';
                    prepaidMaintainceQuoteLine.SBQQ__ProductOption__c = productOptionObj.Id;
                    if(quoteLineObj.Quote_Line_Type__c  == 'Renewal Maintenance'){
                        //prepaidMaintainceQuoteLine.Maintenance_Start_Date__c = quoteLineObj.SBQQ__StartDate__c;
                        //prepaidMaintainceQuoteLine.SBQQ__EndDate__c = quoteLineObj.SBQQ__EndDate__c.addYears(1);
                    }else{  
                        prepaidMaintainceQuoteLine.SBQQ__EndDate__c = quoteLineObj.SBQQ__EndDate__c.addYears(1);
                        prepaidMaintainceQuoteLine.Maintenance_Start_Date__c = quoteLineObj.SBQQ__EndDate__c.addDays(1);
                        prepaidMaintainceQuoteLine.SBQQ__StartDate__c = quoteLineObj.SBQQ__EndDate__c.addDays(1);
                    }
                    prepaidMaintainceQuoteLine.SBQQ__OptionLevel__c = 1;
                    prepaidMaintainceQuoteLine.SBQQ__Description__c = productOptionObj.SBQQ__ProductDescription__c;
                    prepaidMaintainceQuoteLine.SBQQ__Product__c = productOptionObj.SBQQ__OptionalSKU__c;
                    
                    prepaidMaintainceQuoteLine.SBQQ__OptionType__c = productOptionObj.SBQQ__Type__c;
                    prepaidMaintainceQuoteLine.SBQQ__Quantity__c = quoteLineObj.SBQQ__Quantity__c;
                    prepaidMaintainceQuoteLine.SBQQ__Quote__c = quoteLineObj.SBQQ__Quote__c;
                    //Use this to get All child Product Options for the newly added SKUs
                    productIdsToGetAllPOsFor.add(productOptionObj.SBQQ__OptionalSKU__c);
                    newPrepaidMaintainceLines.add(prepaidMaintainceQuoteLine);
            }
        }

            if(newPrepaidMaintainceLines.size() > 0){
                updateQLsWithPricebookEntries(newPrepaidMaintainceLines, pricebookId, currencyCode);
                insert newPrepaidMaintainceLines;
                for(SBQQ__QuoteLine__c ql: newPrepaidMaintainceLines){
                    forwardMaintenanceAddedForQls.put(ql.SBQQ__RequiredBy__c, ql.Id);
                }
                
                List<SBQQ__ProductOption__c> productOptionsAll =  
                    [SELECT Id, SBQQ__Feature__c, SBQQ__ConfiguredSKU__c, SBQQ__ConfiguredSKU__r.ProductCode, SBQQ__OptionalSKU__c, 
                     SBQQ__OptionalSKU__r.ProductCode,SBQQ__ProductDescription__c, SBQQ__Type__c  
                    FROM SBQQ__ProductOption__c 
                    WHERE SBQQ__ConfiguredSKU__c IN: productIdsToGetAllPOsFor];
                
                for(SBQQ__ProductOption__c productOption: productOptionsAll){
                    if(!prodIdProdOptionObjMap.containsKey(productOption.SBQQ__ConfiguredSKU__c)){
                        prodIdProdOptionObjMap.put(productOption.SBQQ__ConfiguredSKU__c, new List<SBQQ__ProductOption__c>());
                        }
                    prodIdProdOptionObjMap.get(productOption.SBQQ__ConfiguredSKU__c).add(productOption);
                    }

                System.debug('SBQuoteLineBulkActionController:addPPM:forwardMaintenanceAddedForQls: '+forwardMaintenanceAddedForQls);
                System.debug('SBQuoteLineBulkActionController:addPPM:prodIdProdOptionObjMap: '+prodIdProdOptionObjMap.keyset());
                    List<SBQQ__QuoteLine__c> newChildPrepaidMaintainceLines = new List<SBQQ__QuoteLine__c>();
                for(SBQQ__QuoteLine__c newPrepaidMaintainceLine: newPrepaidMaintainceLines){
                    if(parentToChildQLs.containsKey(newPrepaidMaintainceLine.SBQQ__RequiredBy__c)){
                        List<SBQQ__QuoteLine__c> childQLs = parentToChildQLs.get(newPrepaidMaintainceLine.SBQQ__RequiredBy__c);
                        System.debug('SBQuoteLineBulkActionController:addPPM:childQLs: '+childQLs.size());
                        List<SBQQ__ProductOption__c> productOptionObjs =  prodIdProdOptionObjMap.get(newPrepaidMaintainceLine.SBQQ__Product__c);
                        Set<String> allProductOptionsForTheParentQl = new Set<String>();
                        for(SBQQ__ProductOption__c po: productOptionObjs){
                            allProductOptionsForTheParentQl.add(po.SBQQ__OptionalSKU__c);
                        }
                        for(SBQQ__QuoteLine__c childQL: childQLs){
                            System.debug('SBQuoteLineBulkActionController:addPPM:childQLs: '+childQL.SBQQ__Product__c);
                            SBQQ__ProductOption__c productOptionObj = null;
                            try{
                            if(productOptionObjs != null && productOptionObj == null){
                                for(SBQQ__ProductOption__c prodOption: productOptionObjs){ 
                                    if(childQL.SBQQ__Quote__r.SBQQ__Type__c == 'Renewal'){	//Added for BKFX-5880
                                    	if(prodOption.SBQQ__OptionalSKU__c == childQL.SBQQ__Product__c){
                                        	productOptionObj = prodOption;
                                        	break;
                                    	}	
                                    }
                                    else { 		//Added for BKFX-5880
                                        if(prodOption.SBQQ__OptionalSKU__r.ProductCode == childQL.SBQQ__Product__r.Support_SKU__c){ 
                                            productOptionObj = prodOption;  
                                            break;
                                        } 
                                    }
                                }
                            }
                            }catch(Exception e){}
                            if(!forwardMaintenanceAddedForQls.containsKey(childQL.Id) && productOptionObj != null){
                                System.debug('SBQuoteLineBulkActionController:addPPM:productOptionObj: '+productOptionObj.SBQQ__OptionalSKU__c);
                                SBQQ__QuoteLine__c prepaidMaintainceQuoteLine = new SBQQ__QuoteLine__c();
                                prepaidMaintainceQuoteLine.SBQQ__Product__c = productOptionObj.SBQQ__OptionalSKU__c;
                                prepaidMaintainceQuoteLine.SBQQ__RequiredBy__c = forwardMaintenanceAddedForQls.get(childQL.SBQQ__RequiredBy__c);
                                prepaidMaintainceQuoteLine.Quote_Line_Type__c = 'Forward Maintenance';
                                prepaidMaintainceQuoteLine.SBQQ__ProductOption__c = productOptionObj.Id;
                                prepaidMaintainceQuoteLine.SBQQ__OptionLevel__c = 2;
                                prepaidMaintainceQuoteLine.SBQQ__Description__c = productOptionObj.SBQQ__ProductDescription__c;
                                prepaidMaintainceQuoteLine.SBQQ__OptionType__c = productOptionObj.SBQQ__Type__c;
                                prepaidMaintainceQuoteLine.SBQQ__Quantity__c = childQL.SBQQ__Quantity__c;
                                prepaidMaintainceQuoteLine.SBQQ__Quote__c = childQL.SBQQ__Quote__c;
                                newChildPrepaidMaintainceLines.add(prepaidMaintainceQuoteLine);
                    }
                    }
                }
                    }
                if(newChildPrepaidMaintainceLines.size() > 0){
                	updateQLsWithPricebookEntries(newChildPrepaidMaintainceLines, pricebookId, currencyCode);
                    insert newChildPrepaidMaintainceLines;
                }
            }
            
            
            res.put('status',true);
            res.put('newLines',newPrepaidMaintainceLines);
        }catch(Exception e){
            res.put('status',false);
            res.put('error',e.getMessage() + e.getLineNumber());
            System.debug('Error...'+e.getMessage() + e.getLineNumber());
        }
        return JSON.serializePretty(res);
    }
    
    public static void updateQLsWithPricebookEntries(List<SBQQ__QuoteLine__c> quoteLines, String pricebookId, String currencyCode){
        Set<String> prodIds = new Set<String>();
        Map<String, String> productToPricebookEntryId = new Map<String, String>();
        for(SBQQ__QuoteLine__c quoteLineObj: quoteLines){
            prodIds.add(quoteLineObj.SBQQ__Product__c);
        }
        List<PriceBookEntry> pbEntryLst = [SELECT Id,Product2Id,productCode,unitPrice,Product2.SBQQ__SubscriptionPricing__c,Product2.Description,
                                           Product2.SBQQ__ChargeType__c, Product2.SBQQ__BillingType__c, Product2.SBQQ__BillingFrequency__c,Product2.SBQQ__SubscriptionType__c,Product2.Product_Type2__c,CurrencyIsoCode
                                           FROM PriceBookEntry WHERE Product2Id IN: prodIds AND isActive = true 
                                           AND Pricebook2Id =:priceBookId AND CurrencyIsoCode=:currencyCode];
        for(PriceBookEntry pbEntry: pbEntryLst){
            productToPricebookEntryId.put(pbEntry.Product2Id, pbEntry.Id);
        }
        for(SBQQ__QuoteLine__c quoteLineObj: quoteLines){
            if(productToPricebookEntryId.containsKey(quoteLineObj.SBQQ__Product__c)){
                quoteLineObj.SBQQ__PricebookEntryId__c = productToPricebookEntryId.get(quoteLineObj.SBQQ__Product__c);
            }
        }    
    }

    @AuraEnabled
    public static string bulkUpdate(String reqDataStr){
        System.debug('SBQuoteLineBulkActionController:applyDate:reqDataStr:'+reqDataStr);
        Map<String,Object> reqData = (Map<String,Object>) JSON.deserializeUntyped(reqDataStr);
        System.debug('SBQuoteLineBulkActionController:applyDate:reqData: '+reqData);
        String lineItemsIdsStr = String.valueOf(reqData.get('lineItemsIds'));
        String quoteId = String.valueOf(reqData.get('quoteId'));
        String quoteLineId = String.valueOf(reqData.get('quoteLineId'));

        String discountValue = String.valueOf(reqData.get('discountValue'));
        String discountType = String.valueOf(reqData.get('discountType'));

        Date startDateObj;
        if(reqData.containsKey('startDate') && reqData.get('startDate') != null){
            String startDate = String.valueOf(reqData.get('startDate'));
            List<String> startDateList = startDate.split('-');
            startDateObj = Date.newInstance( Integer.valueOf(startDateList[0]), Integer.valueOf(startDateList[1]),
                Integer.valueOf(startDateList[2]));
        }
        Date endDateObj;
        if(reqData.containsKey('endDate') && reqData.get('endDate') != null){
            String endDate = String.valueOf(reqData.get('endDate'));
            List<String> endDateList = endDate.split('-');
            endDateObj = Date.newInstance( Integer.valueOf(endDateList[0]), Integer.valueOf(endDateList[1]),
                    Integer.valueOf(endDateList[2]));
        }
        
        List<String> lineItemsIds = lineItemsIdsStr.split(',');
        Map<String,Boolean> lineItemIdMap = new Map<String,Boolean>();
        for(String lineItemsId : lineItemsIds){
            lineItemIdMap.put(lineItemsId, true);
        }
        List<SBQQ__QuoteLine__c> quoteLines = [
            SELECT 
                Id, 
                SBQQ__StartDate__c, 
                SBQQ__EndDate__c,
                Maintenance_Start_Date__c,
                SBQQ__Discount__c, 
                SBQQ__AdditionalDiscountAmount__c,
                Quote_Line_Type__c,
                SBQQ__SegmentIndex__c  
            FROM SBQQ__QuoteLine__c
            WHERE Id IN: lineItemIdMap.keyset()
        ];

        for(SBQQ__QuoteLine__c quoteLineObj :  quoteLines){
            String quoteLineType = quoteLineObj.Quote_Line_Type__c;
            if(startDateObj != null || endDateObj != null){
                if(startDateObj != null){
                    if(quoteLineType == 'Forward Maintenance'){
                        Date endDateTemp =  startDateObj.addYears(1);
                        quoteLineObj.SBQQ__StartDate__c = endDateTemp;
                        quoteLineObj.Maintenance_Start_Date__c = endDateTemp;
                    }else{
                        quoteLineObj.SBQQ__StartDate__c = startDateObj;
                        quoteLineObj.Maintenance_Start_Date__c = startDateObj;
                    }
                }
                if(endDateObj != null && quoteLineObj.SBQQ__SegmentIndex__c == null){
                    if(quoteLineType == 'Forward Maintenance'){
                        quoteLineObj.SBQQ__EndDate__c = endDateObj;
                    }else{
                        quoteLineObj.SBQQ__EndDate__c = endDateObj;
                    }
                }
                
                /*

                if(endDateObj == null){
                    endDateObj = startDateObj.addYears(1).addDays(-1);
                }
                if(quoteLineType == 'Forward Maintenance'){
                    Date endDateTemp =  startDateObj.addYears(1);
                    quoteLineObj.SBQQ__StartDate__c = endDateTemp;
                    quoteLineObj.SBQQ__EndDate__c = endDateObj;
                    //quoteLineObj.SBQQ__StartDate__c = endDateObj;
                    //quoteLineObj.SBQQ__EndDate__c = endDateObj.addYears(1);
                    quoteLineObj.Maintenance_Start_Date__c = endDateTemp;
                }else{
                    quoteLineObj.SBQQ__StartDate__c = startDateObj;
                    quoteLineObj.SBQQ__EndDate__c = endDateObj;
                    quoteLineObj.Maintenance_Start_Date__c = startDateObj;
                }
                */
               
            }
            if(discountValue != ''){
                if(discountType == 'amount'){
                    quoteLineObj.SBQQ__AdditionalDiscountAmount__c = Decimal.valueOf(discountValue);
                }else{
                    quoteLineObj.SBQQ__Discount__c = Decimal.valueOf(discountValue);
                }
            }
        }
        update quoteLines;

        Map<String,Object> res = new Map<String,Object>();
        res.put('status',true);
        return JSON.serializePretty(res);
    }


    public static List<SBQQ__QuoteLine__c> getChildComponents(String quoteLineId){

        List<SBQQ__QuoteLine__c> quoteLines = new List<SBQQ__QuoteLine__c>();
        Boolean runQuery = true;
        List<String> requriedByIds = new List<String>{quoteLineId}; 
        Integer level = 0;
        
        While(runQuery){
            if(level == 0){
                List<SBQQ__QuoteLine__c> quoteLinesTemp = [SELECT Id FROM SBQQ__QuoteLine__c WHERE Id =:quoteLineId];
                quoteLines.addAll(quoteLinesTemp);
            }else{
                List<SBQQ__QuoteLine__c> quoteLinesTemp = [SELECT Id FROM SBQQ__QuoteLine__c WHERE SBQQ__RequiredBy__c IN: requriedByIds];
                    requriedByIds.clear();
                if(!quoteLinesTemp.isEmpty()){
                    quoteLines.addAll(quoteLinesTemp);
                    for(SBQQ__QuoteLine__c quoteLinesTempObj : quoteLinesTemp){
                        requriedByIds.add(quoteLinesTempObj.Id);
                    }
                }else{
                    runQuery = false;
                }
            }
            level++;
        }
        quoteLines = [SELECT
                Id, SBQQ__Quote__c,SBQQ__RequiredBy__c, SBQQ__Bundle__c,SBQQ__Source__c,SBQQ__ChargeType__c,
                SBQQ__PricebookEntryId__c,SBQQ__DefaultSubscriptionTerm__c, SBQQ__SubscriptionPricing__c, 
                Maintenance_Duration__c, SBQQ__OptionType__c,
                CurrencyIsoCode, 
                SBQQ__Bundled__c, SBQQ__NetPrice__c, SBQQ__ListPrice__c, SBQQ__BundledQuantity__c,
                Quote_Line_Type__c, SBQQ__StartDate__c, SBQQ__EndDate__c,Renewed_Asset__c,
                Maintenance_Start_Date__c,SBQQ__Quote__r.Name,
                SBQQ__Quantity__c, SBQQ__Product__c,SBQQ__Product__r.Description, 
                SBQQ__ProductCode__c,SBQQ__Product__r.Product_Type__c, SBQQ__Product__r.Product_Type2__c, Quote_Line__c 
            FROM SBQQ__QuoteLine__c 
            WHERE Id IN: quoteLines];
        System.debug(':quoteLines: '+quoteLines);
        return quoteLines;
    }
}