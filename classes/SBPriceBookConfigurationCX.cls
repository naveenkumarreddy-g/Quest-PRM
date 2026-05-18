public class SBPriceBookConfigurationCX {
    PUBLIC STATIC FINAL STRING SB_OBJECTNAME = 'Price_Book_Mapping__c';
    PUBLIC STATIC FINAL STRING SB_FIELDNAME = 'Price_List_Type__c';
    PUBLIC STATIC FINAL STRING SB_MAPPING_TYPE_SOURCE = 'source';
    PUBLIC STATIC FINAL STRING SB_MAPPING_TYPE_TARGET = 'target';
    
    public static Map<String, String> CONSTANT_MAP = SBSettingsHelper.fetchSBConstant(SBConstants.PRICE_APP_SYNC_CMD_MODULE);
    
    @auraEnabled
    public static Map<String, Object> getInitData(){
        return getDefaultData();
    }
    @auraEnabled
    public static Map<String, Object> removePriceBookMapping(String requestData){
        Map<String, Object> requestModel = (Map<String, Object>) JSON.deserializeUntyped(requestData);
        List<String> selectedItems = (List<String>)JSON.deserialize(JSON.serialize((List<Object>)requestModel.get('selectedItems')) , List<String>.class);
        // Map the price books to the source
        return SBPriceBookConfigurationCX.removePriceBookEntries((String)requestModel.get('parentId'), selectedItems, (String)requestModel.get('type'));
    }
    @auraEnabled
    public static Map<String, Object> savePriceBookMapping(String requestData){
        Map<String, Object> requestModel = (Map<String, Object>) JSON.deserializeUntyped(requestData);
        List<String> selectedItems = (List<String>)JSON.deserialize(JSON.serialize((List<Object>)requestModel.get('selectedItems')) , List<String>.class);
        // Map the price books to the source
        return SBPriceBookConfigurationCX.mapPriceBookEntries((String)requestModel.get('parentId'), selectedItems, (String)requestModel.get('type'));
    }
    @auraEnabled
    public static Map<String, Object> getAutoCompleteData(String requestData){
        Map<String, Object> requestModel = (Map<String, Object>) JSON.deserializeUntyped(requestData);
        Map<String, Object> responseModel = new Map<String, Object>();
        List<String> selectedItems = (List<String>)JSON.deserialize(JSON.serialize((List<Object>)requestModel.get('selectedItems')) , List<String>.class);
        // Fetch Price Books per searchText
        responseModel.put('entries', SBPriceBookConfigurationCX.getPriceBookItems((String)requestModel.get('searchText'), selectedItems));
        responseModel.put('type', 'autocomplete');
        responseModel.put('isSuccess', true);
        return responseModel;
    }
    //Get the default values for the pricebook configuration
    public static Map<String, Object> getDefaultData(){
        Map<String, Object> responseModel = new Map<String, Object>();
        try {
            List<priceBookWrapper> priceBookWrapperList = populateData();
            responseModel.put('entries', priceBookWrapperList);
        	responseModel.put('type', 'init');
            responseModel.put('isSuccess', true);
        } catch(Exception e){
            responseModel.put('message', e.getMessage());
            responseModel.put('isSuccess', false);
        }
        return responseModel;
    }
    private static List<priceBookWrapper> populateData(){
        List<priceBookWrapper> priceBookWrapperList = new List<priceBookWrapper>();
        //Get the tab Types based off picklist
        List<String> tabTypes = getPickListValue(SBPriceBookConfigurationCX.SB_OBJECTNAME, SBPriceBookConfigurationCX.SB_FIELDNAME);
        //Get price list mapping data
        List<Price_Book_Mapping__c> priceListMappingList = getPriceBookMapping(tabTypes);
        system.debug('priceListMappingList: '  + priceListMappingList);
        //Populate the source and target entries
        List<String> sourceIds = new List<String>();
        for(Price_Book_Mapping__c priceBookMapping: priceListMappingList){
            sourceIds.add(priceBookMapping.Id);
        }
        Map<String, List<Price_Book_Mapping_Target_Entries__c>> priceBookEntriesMap = getPriceBookMappingEntries(sourceIds);
        system.debug('priceBookEntriesMap: '  + priceBookEntriesMap);
        for(Price_Book_Mapping__c priceBookMapping: priceListMappingList){
            List<Price_Book_Mapping_Target_Entries__c> priceBookEntryList = priceBookEntriesMap.get(priceBookMapping.Id);
            system.debug('priceBookEntryList: ' + priceBookEntryList);
            priceBookWrapper pbWrapper = new priceBookWrapper();
            List<priceBookEntriesWrapper> priceBookEntryWrapperList = new List<priceBookEntriesWrapper>();
            pbWrapper.tabType = priceBookMapping.Price_List_Type__c;
            pbWrapper.priceBookMappingId = priceBookMapping.Id;
            pbWrapper.currencyCode = priceBookMapping.CurrencyIsoCode;
            pbWrapper.isDefault = (priceBookMapping.Price_List_Type__c == 'Quest'?true:false);
            //Populate Target Items
            if(priceBookEntryList != null){
                for(Price_Book_Mapping_Target_Entries__c priceBookEntry :priceBookEntryList){
                    if(priceBookEntry.Price_Book__c != null){
                        priceBookEntriesWrapper priceBookEntryWrapper = new priceBookEntriesWrapper();
                        priceBookEntryWrapper.label = priceBookEntry.Price_Book__r.Name;
                        priceBookEntryWrapper.value = priceBookEntry.Price_Book__c;
                        priceBookEntryWrapper.isSelected = true;
                        priceBookEntryWrapperList.add(priceBookEntryWrapper);
                    }
                }
            }
            pbWrapper.targetEntries = priceBookEntryWrapperList;
            List<priceBookEntriesWrapper> pbeWrapperList = SBPriceBookConfigurationCX.getAllPriceBookItems();
            pbWrapper.sourcePopulateEntries = pbeWrapperList;
            pbWrapper.targetPopulateEntries = pbeWrapperList;
            //Populate Source Items
            if(priceBookMapping.Source_Price_Book__c != null){
                priceBookEntriesWrapper priceBookEntrySourceWrapper = new priceBookEntriesWrapper();
                priceBookEntrySourceWrapper.label = priceBookMapping.Source_Price_Book__r.Name;
                priceBookEntrySourceWrapper.value = priceBookMapping.Source_Price_Book__c;
                priceBookEntrySourceWrapper.isSelected = true;
                pbWrapper.sourceEntries = new List<priceBookEntriesWrapper>{priceBookEntrySourceWrapper};
            } else {
                pbWrapper.sourceEntries = new List<priceBookEntriesWrapper>();
            }
            priceBookWrapperList.add(pbWrapper);
        }
        return priceBookWrapperList;
    }
    //Get picklist values
    public static List<String> getPickListValue(String objectName, String fieldName){
        List<String> pickListValues = new List<String>();
        Schema.SObjectType s = Schema.getGlobalDescribe().get(objectName) ;
        Schema.DescribeSObjectResult r = s.getDescribe() ;
        Map<String,Schema.SObjectField> fields = r.fields.getMap() ;
        Schema.DescribeFieldResult fieldResult = fields.get(fieldName).getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for( Schema.PicklistEntry pickListVal : ple){
            pickListValues.add(pickListVal.getValue());
        }  
        return pickListValues;
    }
    //Get Price Book Mapping
    @testVisible
    private static List<Price_Book_Mapping__c> getPriceBookMapping(List<String> types){
        return [SELECT Id, CurrencyIsoCode, Price_List_Type__c, Source_Price_Book__c, Source_Price_Book__r.Name 
                FROM Price_Book_Mapping__c pbm WHERE Price_List_Type__c =: types ORDER BY Source_Price_Book__r.Name ASC LIMIT 10000];
    }
    //Get Price Book Mapping Entries
    @testVisible
    private static Map<String, List<Price_Book_Mapping_Target_Entries__c>> getPriceBookMappingEntries(List<String> sourceIds){
        Map<String, List<Price_Book_Mapping_Target_Entries__c>> priceBookEntriesMap = new Map<String, List<Price_Book_Mapping_Target_Entries__c>>();
        for(Price_Book_Mapping_Target_Entries__c priceBookTargetEntries: [SELECT Id, Name, Price_Book__c, Price_Book_Mapping__c, CurrencyIsoCode, Price_Book__r.Name
                														  FROM Price_Book_Mapping_Target_Entries__c 
                                                                          WHERE Price_Book_Mapping__c =: sourceIds LIMIT 10000]){
                                                                              List<Price_Book_Mapping_Target_Entries__c> priceBookEntryList = new List<Price_Book_Mapping_Target_Entries__c>();
                                                                              if(priceBookEntriesMap.containsKey(priceBookTargetEntries.Price_Book_Mapping__c)){
                                                                                  priceBookEntryList = priceBookEntriesMap.get(priceBookTargetEntries.Price_Book_Mapping__c);
                                                                              }
                                                                              priceBookEntryList.add(priceBookTargetEntries);
                                                                              priceBookEntriesMap.put(priceBookTargetEntries.Price_Book_Mapping__c, priceBookEntryList);
                                                                          }
        return priceBookEntriesMap;
    }
    //Map Price Book entries to the source
    @testVisible
    private static Map<String,Object> mapPriceBookEntries(String parentId, List<String> selectedItems, String pType){
        if(pType == SBPriceBookConfigurationCX.SB_MAPPING_TYPE_SOURCE){
            Price_Book_Mapping__c priceBookMapping = [SELECT Id, Source_Price_Book__c FROM Price_Book_Mapping__c WHERE Id =: parentId LIMIT 1];
            priceBookMapping.Source_Price_Book__c = selectedItems[0];
            update priceBookMapping;
        } else if(pType == SBPriceBookConfigurationCX.SB_MAPPING_TYPE_TARGET){
            Price_Book_Mapping_Target_Entries__c pbmTargetEntry = new Price_Book_Mapping_Target_Entries__c(Price_Book_Mapping__c = parentId, Price_Book__c = selectedItems[0]);
        	insert pbmTargetEntry;
        }
        Map<String, Object> responseModel = new Map<String, Object>();
        List<priceBookWrapper> priceBookWrapperList = populateData();
        for(priceBookWrapper pbWrapper: priceBookWrapperList){
            if(pbWrapper.priceBookMappingId == parentId){
                if(pType == SBPriceBookConfigurationCX.SB_MAPPING_TYPE_SOURCE){
                    responseModel.put('entries', pbWrapper.sourceEntries);
                } else if(pType == SBPriceBookConfigurationCX.SB_MAPPING_TYPE_TARGET){
                    responseModel.put('entries', pbWrapper.targetEntries);
                }
                responseModel.put('lookupData', pbWrapper.sourcePopulateEntries);
            }
        }
        responseModel.put('type', 'save');
        responseModel.put('isSuccess', true);
        return responseModel;
    }
    //Remove Price Book entries from the source mapping
    @testVisible
    private static Map<String, Object> removePriceBookEntries(String parentId, List<String> selectedItems, String pType){
        if(pType == SBPriceBookConfigurationCX.SB_MAPPING_TYPE_SOURCE){
            Price_Book_Mapping__c priceBookMapping = [SELECT Id, Source_Price_Book__c FROM Price_Book_Mapping__c WHERE Id =: parentId LIMIT 1];
            priceBookMapping.Source_Price_Book__c = null;
            update priceBookMapping;
        } else if(pType == SBPriceBookConfigurationCX.SB_MAPPING_TYPE_TARGET){
            List<Price_Book_Mapping_Target_Entries__c> pbmTargetEntries = [SELECT Id, Name FROM Price_Book_Mapping_Target_Entries__c 
                                                                           WHERE Price_Book__c =: selectedItems 
                                                                           AND Price_Book_Mapping__c =:parentId LIMIT 1];
            delete pbmTargetEntries;
        }
        Map<String, Object> responseModel = new Map<String, Object>();
        List<priceBookWrapper> priceBookWrapperList = populateData();
        for(priceBookWrapper pbWrapper: priceBookWrapperList){
            if(pbWrapper.priceBookMappingId == parentId){
                if(pType == SBPriceBookConfigurationCX.SB_MAPPING_TYPE_SOURCE){
                    responseModel.put('entries', pbWrapper.sourceEntries);
                } else if(pType == SBPriceBookConfigurationCX.SB_MAPPING_TYPE_TARGET){
                    responseModel.put('entries', pbWrapper.targetEntries);
                }
                responseModel.put('lookupData', pbWrapper.sourcePopulateEntries);
            }
        }
        responseModel.put('type', 'remove');
        responseModel.put('isSuccess', true);
        return responseModel;
    }
    //Get Price Book Items by search text
    @testVisible
    private static List<priceBookEntriesWrapper> getAllPriceBookItems(){
        List<priceBookEntriesWrapper> priceBookEntryWrapperList = new List<priceBookEntriesWrapper>();
        for(Pricebook2 priceBook : [SELECT Id, Name FROM Pricebook2 ORDER BY Name LIMIT 10000]){
                                        priceBookEntriesWrapper pbeWrapper = new priceBookEntriesWrapper();
                                        pbeWrapper.label = priceBook.Name;
                                        pbeWrapper.value = priceBook.Id;
                                        pbeWrapper.isSelected = false;
                                        priceBookEntryWrapperList.add(pbeWrapper);
                                    }
        return priceBookEntryWrapperList;
    }
    //Get Price Book Items by search text
    @testVisible
    private static List<priceBookEntriesWrapper> getPriceBookItems(String searchText, List<String> selectedItems){
        searchText = '%' + searchText + '%';
        List<priceBookEntriesWrapper> priceBookEntryWrapperList = new List<priceBookEntriesWrapper>();
        for(Pricebook2 priceBook : [SELECT Id, Name FROM Pricebook2 
                                    WHERE Id !=:selectedItems and name LIKE :searchText ORDER BY Name LIMIT 10000]){
                                        priceBookEntriesWrapper pbeWrapper = new priceBookEntriesWrapper();
                                        pbeWrapper.label = priceBook.Name;
                                        pbeWrapper.value = priceBook.Id;
                                        pbeWrapper.isSelected = false;
                                        priceBookEntryWrapperList.add(pbeWrapper);
                                    }
        return priceBookEntryWrapperList;
    }
    //Price Book Mapping wrapped to contain the source and target entities
    public class priceBookWrapper {
        @auraEnabled
        public string priceBookMappingId {get;set;}
        @auraEnabled
        public string tabType {get;set;}
        @auraEnabled
        public String currencyCode {get;set;}
        @auraEnabled
        public Boolean isDefault {get;set;}
        @auraEnabled
        public List<priceBookEntriesWrapper> targetEntries {get;set;} 
        @auraEnabled
        public List<priceBookEntriesWrapper> sourceEntries {get;set;} 
        @auraEnabled
        public List<priceBookEntriesWrapper> sourcePopulateEntries {get;set;} 
        @auraEnabled
        public List<priceBookEntriesWrapper> targetPopulateEntries {get;set;} 
    }
    //Price Book Entries contains the child entry values of the price book mapping 
    public class priceBookEntriesWrapper {
        @auraEnabled
        public string label {get;set;}
        @auraEnabled
        public string value {get;set;}
        @auraEnabled
        public Boolean isSelected {get;set;}
    }
    
    //Get all Product Families
    public static List<Map<String, String>> getPickListValueAndLabels(String objectName, String fieldName){
        List<Map<String, String>> pickListValues = new List<Map<String, String>>();
        Map<String, String> noneOption = new Map<String, String>();
        noneOption.put('label', 'None');
        noneOption.put('value', ''); 
        pickListValues.add(noneOption); 
        Schema.SObjectType s = Schema.getGlobalDescribe().get(objectName) ;
        Schema.DescribeSObjectResult r = s.getDescribe() ;
        Map<String,Schema.SObjectField> fields = r.fields.getMap() ;
        Schema.DescribeFieldResult fieldResult = fields.get(fieldName).getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for( Schema.PicklistEntry pickListVal : ple){
            Map<String, String> option = new Map<String, String>();
             option.put('label', pickListVal.getLabel());
             option.put('value', pickListVal.getValue()); 
             pickListValues.add(option);   
        }  
        return pickListValues;
    }
    @AuraEnabled
    public static String getProductFamilies() {
       List<Map<String, String>> productFamilies =  getPickListValueAndLabels('Product2', 'Product_Family__c');   
       return JSON.serialize(productFamilies);
    }
    @AuraEnabled
    public static String getProductGroups(String productFamily) {
       List<AggregateResult> prods = [SELECT COUNT(Id), Product_Group__c FROM Product2 WHERE Product_Family__c =: productFamily GROUP By Product_Group__c];   
       List<Map<String, String>> pickListValues = new List<Map<String, String>>();
        Map<String, String> noneOption = new Map<String, String>();
        noneOption.put('label', 'None');
        noneOption.put('value', ''); 
        pickListValues.add(noneOption); 
        for( AggregateResult prod: prods ){
            Map<String, String> option = new Map<String, String>();
             option.put('label', String.valueOf(prod.get('Product_Group__c')));
             option.put('value', String.valueOf(prod.get('Product_Group__c'))); 
             pickListValues.add(option);   
        }  
        return JSON.serialize(pickListValues);
    }
    @AuraEnabled
    public static String getProducts(String productFamily, String productGroup, Integer offset, String searchText) {
        String queryString = 'SELECT Id, Name, ProductCode, Product_Family__c, Product_Group__c FROM Product2';
        String extraThings = 'IsActive = true ';
        if(String.isNotBlank(productFamily)){
            if(String.isNotBlank(extraThings)){
                extraThings += ' AND ';
            }
            extraThings += 'Product_Family__c =: productFamily';
        }
        if(String.isNotBlank(productGroup)){
            if(String.isNotBlank(extraThings)){
                extraThings += ' AND ';
            }
            extraThings += 'Product_Group__c =: productGroup';
        }
        if(String.isNotBlank(searchText)){
            if(String.isNotBlank(extraThings)){
                extraThings += ' AND ';
            }
            String searchTextFinal = '%'+searchText+'%';
            extraThings += '(Name LIKE :searchTextFinal OR ProductCode = :searchTextFinal)';
        }
        if(String.isNotBlank(extraThings)){
            queryString += ' WHERE '+extraThings+' ORDER BY Name ASC LIMIT 100 OFFSET :offset';
        }else{
            queryString += ' ORDER BY Name ASC LIMIT 100 OFFSET :offset';
        }
        List<Product2> prods = Database.query(queryString);
        return JSON.serialize(prods);
    }
    
    @AuraEnabled
    public static String getProductsFromPBEStaging(Date effectiveStartDate, String selectedPBMappingId) {
        List<Price_Book_Mapping__c> mappingIds = [SELECT Id, Source_Price_Book__c FROM Price_Book_Mapping__c WHERE Id =: selectedPBMappingId];
        if(mappingIds.size() > 0){
            List<PriceBook_Entry_Stage__c> pbeStagings = SBPAPriceBookEntrySelector.getExistingPriceBookEntryStagingForADate(effectiveStartDate, mappingIds.get(0).Source_Price_Book__c);
            Set<String> productIds = new Set<String>();
            for(PriceBook_Entry_Stage__c pbes: pbeStagings){
                productIds.add(pbes.Product__c);
            }
            if(productIds.size() > 0){
                String queryString = 'SELECT Id, Name, ProductCode, Product_Family__c, Product_Group__c FROM Product2 WHERE Id IN :productIds';
                List<Product2> prods = Database.query(queryString);
                return JSON.serialize(prods);
            }
        }
        return '[]';
    }
    
    @AuraEnabled
    public static String getIfExistingStagingEntriesExists(String selectedPBMappingId, Date effectiveStartDate) {
        Date localEffStartDate = effectiveStartDate;
        if(localEffStartDate == null){
            localEffStartDate = Date.today();
        }
        List<Price_Book_Mapping_Target_Entries__c> pbmtes = [SELECT Price_Book__c, Price_Book__r.Name FROM Price_Book_Mapping_Target_Entries__c WHERE Price_Book_Mapping__c =: selectedPBMappingId];
        System.debug('getPriceBooks: pbmtes: '+pbmtes);
        Set<String> pbmteNames = new Set<String>();
        for(Price_Book_Mapping_Target_Entries__c pbmte: pbmtes){
            pbmteNames.add(pbmte.Price_Book__r.Name);
        }
        List<PriceBook_Entry_Stage__c> pbeStagings = SBPAPriceBookEntrySelector.getExistingPBESWithoutJobId(pbmteNames, localEffStartDate);
        List<Map<String, Object>> response = new List<Map<String, Object>>();
        for(PriceBook_Entry_Stage__c pbes: pbeStagings){
            Map<String, Object> resp = new Map<String, Object>();
            resp.put('Id', pbes.Id);
            resp.put('PricebookName', pbes.Price_Book__r.Name);
            resp.put('ProductCode', pbes.Product__r.ProductCode);
            resp.put('EffectiveStartDate', pbes.Effective_Start_Date__c);
            resp.put('Price', pbes.price__c);
            response.add(resp);
        }
        return JSON.serialize(response);
    }
    
    @AuraEnabled
    public static Boolean createPriceJobWithSelectedPBES(List<String> selectedPBESIds, Date effectiveStartDate) {
        Price_Job__c pj = new Price_Job__c();
        pj.Effective_Start_Date__c = effectiveStartDate;
        pj.Job_Type__c = 'INCREMENTAL';
        pj.Submitted_By__c = UserInfo.getUserId();
        pj.Status__c = 'IN PROGRESS';  
        insert pj;
        List<PriceBook_Entry_Stage__c> pbes = [SELECT Id, Price_Job__c FROM PriceBook_Entry_Stage__c WHERE Id IN :selectedPBESIds];
        List<PriceBook_Entry_Stage__c> pbesToUpdate = new List<PriceBook_Entry_Stage__c>();
        for(PriceBook_Entry_Stage__c pbe: pbes){
            pbe.Price_Job__c = pj.Id;
            pbesToUpdate.add(pbe);
        }
        if(pbesToUpdate.size() > 0){
            update pbesToUpdate;
        }
        if(effectiveStartDate <= Date.today()){
            List<String> priceJobIdsToPublishRightNow = new List<String>{pj.Id};
            Map<String, String> CONSTANT_MAP = SBSettingsHelper.fetchSBConstant(SBConstants.PRICE_APP_SYNC_CMD_MODULE);
            SBPriceJobSyncBatch sbPriceJobSyncBatchObj = new SBPriceJobSyncBatch(priceJobIdsToPublishRightNow);
            
            Integer SB_MAX_PUBLISH_PRICEBOOKENT_PER_BATCH = 50;
            if(CONSTANT_MAP.containsKey('PRICING_APP_MAX_PUBLISH_PBENT_PER_BATCH')){
                try{
                    SB_MAX_PUBLISH_PRICEBOOKENT_PER_BATCH = Integer.valueOf(CONSTANT_MAP.get('PRICING_APP_MAX_PUBLISH_PBENT_PER_BATCH'));
                }catch(Exception e){
                    
                }
            }
            
            ID batchId = Database.executeBatch(sbPriceJobSyncBatchObj, SB_MAX_PUBLISH_PRICEBOOKENT_PER_BATCH);
            System.debug('Immediately Publishing for: '+priceJobIdsToPublishRightNow);
        }
        return true;
    }
    
    @AuraEnabled
    public static String getPriceBooks(String selectedPBMappingId, Integer offset, String searchText) {
        List<Price_Book_Mapping_Target_Entries__c> pbmtes = [SELECT Price_Book__c FROM Price_Book_Mapping_Target_Entries__c WHERE Price_Book_Mapping__c =: selectedPBMappingId];
        System.debug('getPriceBooks: pbmtes: '+pbmtes);
        List<String> pbmteIds = new List<String>();
        for(Price_Book_Mapping_Target_Entries__c pbmte: pbmtes){
            pbmteIds.add(pbmte.Price_Book__c);
        }
        System.debug('getPriceBooks: pbmteIds: '+pbmteIds);
        List<Pricebook2> prods = new List<Pricebook2>();
        if(pbmteIds.size() > 0){
            String queryString = 'SELECT Id, Name, Currency__c, Default__c FROM Pricebook2';
            String extraThings = ' IsActive = true AND Id IN :pbmteIds ';
            if(String.isNotBlank(searchText)){
                String searchTextFinal = '%'+searchText+'%';
                extraThings += ' AND (Name LIKE :searchTextFinal OR Currency__c LIKE :searchTextFinal) ';
            } 
            if(String.isNotBlank(extraThings)){
                queryString += ' WHERE '+extraThings+' ORDER BY Name ASC LIMIT 100 OFFSET :offset';
            }else{
                queryString += ' ORDER BY Name ASC LIMIT 100 OFFSET :offset';
            }
            System.debug('getPriceBooks: queryString: '+queryString);
            prods = Database.query(queryString);
        }
        return JSON.serialize(prods);
    }
    
    @AuraEnabled
    public static String savePriceBookSyncRequest(String selectedPBMappingId, Date effectiveStartDate, String syncDataRefreshType,
                                                 String productGroup, String productFamily,
                                                 List<String> selectedProductIds, List<String> selectedPricebookIds) {
        System.debug('savePriceBookSyncRequest: selectedPBMappingId: '+selectedPBMappingId);  
        System.debug('savePriceBookSyncRequest: effectiveStartDate: '+effectiveStartDate);  
        System.debug('savePriceBookSyncRequest: syncDataRefreshType: '+syncDataRefreshType);  
        System.debug('savePriceBookSyncRequest: productGroup: '+productGroup);  
        System.debug('savePriceBookSyncRequest: productFamily: '+productFamily);  
        System.debug('savePriceBookSyncRequest: selectedProductIds: '+selectedProductIds);  
        System.debug('savePriceBookSyncRequest: selectedPricebookIds: '+selectedPricebookIds);  
                                                     
        
        Integer SB_MAX_PRODUCTS_PER_BATCH = 1000;
        Integer SB_MAX_PRICEBOOKS_PER_BATCH = 1;
        
        if(CONSTANT_MAP.containsKey('PRICING_APP_MAX_PRICEBOOKS_PER_BATCH')){
            try{
                SB_MAX_PRICEBOOKS_PER_BATCH = Integer.valueOf(CONSTANT_MAP.get('PRICING_APP_MAX_PRICEBOOKS_PER_BATCH'));
            }catch(Exception e){
                
            }
        }
        if(CONSTANT_MAP.containsKey('PRICING_APP_MAX_PRODUCTS_PER_BATCH')){
            try{
                SB_MAX_PRODUCTS_PER_BATCH = Integer.valueOf(CONSTANT_MAP.get('PRICING_APP_MAX_PRODUCTS_PER_BATCH'));
            }catch(Exception e){
                
            }
        }
                                                     
        try{
           String sourcePBId = '';
            if(String.isNotBlank(selectedPBMappingId)){
                List<Price_Book_Mapping__c> mappingIds = [SELECT Id, Source_Price_Book__c FROM Price_Book_Mapping__c WHERE Id =: selectedPBMappingId];
                System.debug('savePriceBookSyncRequest: mappingIds: '+mappingIds); 
                if(mappingIds.size() > 0){
                    sourcePBId = mappingIds.get(0).Source_Price_Book__c;
                }
                System.debug('savePriceBookSyncRequest: sourcePBId: '+sourcePBId);  
            }                                            
            Price_Job__c pj = new Price_Job__c();
            if(String.isNotBlank(sourcePBId)){
                pj.Source_Price_Book__c = sourcePBId;
            }  
            if(effectiveStartDate != null){
                pj.Effective_Start_Date__c = effectiveStartDate;
            }                                            
            if(String.isNotBlank(syncDataRefreshType)){
                pj.Job_Type__c = syncDataRefreshType;
            }else{
                pj.Job_Type__c = 'FULL';
            } 
            pj.Submitted_By__c = UserInfo.getUserId();
            pj.Status__c = 'CREATING JOB';         
            insert pj;
            System.debug('savePriceBookSyncRequest: '+pj); 
            
            List<Price_Job_Batch__c> batches = new List<Price_Job_Batch__c>();
            
            
            if(selectedPricebookIds == null){
                selectedPricebookIds = new List<String>();
            }
            if(selectedProductIds == null){
                selectedProductIds = new List<String>();
            }
                
                        
            if(syncDataRefreshType == 'INCREMENTAL'){
                if(selectedProductIds.size() > 0){
                    List<Price_Job_Products__c> pjps = new List<Price_Job_Products__c>();
                    for(String prodId: selectedProductIds){
                        Price_Job_Products__c pjp = new Price_Job_Products__c();
                        pjp.Job_Id__c = pj.Id;
                        pjp.Product__c = prodId;
                        pjps.add(pjp);
                    }
                    insert pjps;
                }   
                if(String.isNotBlank(productGroup) || String.isNotBlank(productFamily) || 
                  selectedPricebookIds.size() > 0){
                      Price_Job_Criteria__c pjc = new Price_Job_Criteria__c();
                      pjc.Job_Id__c = pj.Id;
                      pjc.Product_Family__c = productFamily;
                      pjc.Product_Group__c = productGroup;
                      pjc.Price_Book_Ids__c = '';
                      if(selectedPricebookIds != null && selectedPricebookIds.size() > 0){
                          pjc.Price_Book_Ids__c = String.join(selectedPricebookIds, ',');
                      }
                      insert pjc;
                  }  
            }
            //In case of full selectedPricebookIds will be size 0, so all target pricebooks
            if(selectedPricebookIds.size() <= 0){
                List<Price_Book_Mapping_Target_Entries__c> pbmtes = [SELECT Price_Book__c FROM Price_Book_Mapping_Target_Entries__c WHERE Price_Book_Mapping__c =: selectedPBMappingId];
                for(Price_Book_Mapping_Target_Entries__c pbmte: pbmtes){
                    selectedPricebookIds.add(pbmte.Price_Book__c);
                }
            }
            // In case of full productFamily, productGroup will be null so it'll get all products
            if(selectedProductIds.size() <= 0){
                List<Product2> allProds = getProductsFromProdFamilyOrGroup(productFamily, productGroup);
                for(Product2 pd: allProds){
                    selectedProductIds.add(pd.Id);
                }
            }
            
            //Defining Batches
            System.debug(selectedProductIds);
            if(selectedProductIds.size() > 0){
                List<String> prodIdsLocal = new List<String>();
                for(String prodId: selectedProductIds){
                    prodIdsLocal.add(prodId);
                    if(prodIdsLocal.size() >= SB_MAX_PRODUCTS_PER_BATCH){
                        batches.add(createPriceJob(pj.Id, prodIdsLocal, selectedPricebookIds));
                        prodIdsLocal = new List<String>();
                    }
                }
                if(prodIdsLocal.size() > 0){
                    batches.add(createPriceJob(pj.Id, prodIdsLocal, selectedPricebookIds));
                }
            }
                
            if(batches.size() > 0){
                insert batches;
            }
            
            String priceJobId = pj.Id;
            updatePriceJob(priceJobId, SBSyncPriceBatch.PJ_STATUS_INPROGRESS);        
        
        	SBSyncPriceBatchMissingPBECreator batch = new SBSyncPriceBatchMissingPBECreator(selectedProductIds, selectedPricebookIds, priceJobId); 
            Database.executeBatch(batch, 1);
            
            update pj;
            return '{"status": true, "message": "Batch job will be initiated shortly"}';                                          
        }catch(Exception e){
            return '{"status": false, "message": "'+e.getMessage()+'"}';  
        }
    }
    
    public static Price_Job_Batch__c createPriceJob(String pjId, List<String> productIds, List<String> priceBookIds){
        Price_Job_Batch__c pjb = new Price_Job_Batch__c(
            Job_Id__c = pjId,
            Pricebook_Ids__c = String.join(priceBookIds, ','),
            Product_Ids__c = String.join(productIds, ','),
            Status__c = 'IN PROGRESS'
        );
        return pjb;
    }
    
    public static List<Product2> getProductsFromProdFamilyOrGroup(String productFamily, String productGroup) {
        String queryString = 'SELECT Id, Name, ProductCode, Product_Family__c, Product_Group__c FROM Product2';
        String extraThings = 'IsActive = true ';
        if(String.isNotBlank(productFamily)){
            if(String.isNotBlank(extraThings)){
                extraThings += ' AND ';
            }
            extraThings += 'Product_Family__c =: productFamily';
        }
        if(String.isNotBlank(productGroup)){
            if(String.isNotBlank(extraThings)){
                extraThings += ' AND ';
            }
            extraThings += 'Product_Group__c =: productGroup';
        }
        if(String.isNotBlank(extraThings)){
            queryString += ' WHERE '+extraThings+' ORDER BY Name ASC';
        }else{
            queryString += ' ORDER BY Name ASC';
        }
        List<Product2> prods = Database.query(queryString);
        return prods;
    }
    
    public static void updatePriceJob(String jobId, String status) {
        Price_Job__c priceJob = [SELECT Id, Status__c FROM Price_Job__c WHERE Id = :jobId LIMIT 1];
        priceJob.Status__c = status;
        update priceJob;
    }
}