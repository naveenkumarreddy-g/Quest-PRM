public without sharing class SBQuoteLineELASubsumeController {
    
    public SBQuoteLineELASubsumeController() {
    }
    
    @AuraEnabled
    public static String getProductFamilies() {
       List<Map<String, String>> productFamilies =  new List<Map<String, String>>();            
	   Map<String, String> noneOption = new Map<String, String>();
       noneOption.put('label', 'None');
       noneOption.put('value', ''); 
       productFamilies.add(noneOption);                          
       Schema.DescribeFieldResult fieldResult = Product2.Product_Family__c.getDescribe();            
       List<Schema.picklistEntry> ple = fieldResult.getPicklistValues();            
       for(Schema.picklistEntry f:ple){           
         Map<String, String> option = new Map<String, String>();
         option.put('label', f.getLabel());
         option.put('value', f.getValue()); 
         productFamilies.add(option);   
       }            
       return JSON.serialize(productFamilies);
    }
    
    @AuraEnabled
    public static String getQuoteDetails(String quoteId) {
       Map<String, String> quoteDetails = new Map<String, String>();            
       SBQQ__Quote__c quote = [SELECT Id, SBQQ__Account__c, Bill_To_Account__c, End_User_Account__c, Buying_Party_Account__c 
                               FROM SBQQ__Quote__c WHERE Id =: quoteId];
       quoteDetails.put('account', quote.SBQQ__Account__c);
       quoteDetails.put('billToAccount', quote.Bill_To_Account__c);
       quoteDetails.put('endUserAccount', quote.End_User_Account__c);
       quoteDetails.put('buyingPartyAccount', quote.Buying_Party_Account__c);
       return JSON.serialize(quoteDetails);
    }
    
    @AuraEnabled
    public static String getAssetsList(String accountId, String searchText, String productFamily,
                                      Boolean includeFromHierarchy, String childAccIds, String quoteLineId) {
       Map<String, Object> returnData = new Map<String, Object>();                                   
       List<SBAssetModel> assetModels =  new List<SBAssetModel>(); 

        List<SBQQ__QuoteLine__c> quoteLineList = 
            [
                SELECT  
                    Id,
                    ELA_Subsumed_Asset_Ids__c
                    FROM SBQQ__QuoteLine__c
                WHERE Id=: quoteLineId
            ];
        List<String> existingAssets = new List<String>();
        for(SBQQ__QuoteLine__c quoteLineObj  : quoteLineList){
            if( String.isNotBlank(quoteLineObj.ELA_Subsumed_Asset_Ids__c)){
                existingAssets = quoteLineObj.ELA_Subsumed_Asset_Ids__c.split(',');
            }
        }                                
        
       Set<String> childAccountIds = new Set<String>();
       System.debug('Child Acc Ids: '+childAccIds);                                      
       if(String.isNotBlank(childAccIds)){
           childAccountIds = new Set<String>(childAccIds.split(','));
       }         
       System.debug('Child Acc Ids: '+childAccountIds);                                     
       SBAssetService.AccountsFromHierarchyModel accHierarchyModel;
       if(childAccountIds.size() <= 0){
           accHierarchyModel = SBAssetService.getAllAccountsFromHierarchy(accountId, includeFromHierarchy);
       }else{
           accHierarchyModel = SBAssetService.getAllChildAccounts(new Set<String>(), childAccountIds, 1);
       }     
       System.debug('Acc Model: '+accHierarchyModel);                                   
       Set<String> accountIds = accHierarchyModel.accountIds;
       String queryString = 'SELECT Id, Name, AccountId, Account.Name, Product2.ProductCode, Quantity, CreatedDate FROM Asset WHERE Audit__c != true AND AccountId IN :accountIds';
       if(String.isNotBlank(searchText)){
           queryString += ' AND (Product2.ProductCode LIKE \'%'+searchText+'%\' OR Product2.Product_Group__c LIKE \'%'+searchText+'%\'OR Product2.Product_Group__c LIKE \'%'+searchText+'%\''+
               ' OR Product2.Name LIKE \'%'+searchText+'%\' OR Name LIKE \'%'+searchText+'%\')';
       }
       if(String.isNotBlank(productFamily)){
           queryString += ' AND Product2.Product_Family__c = :productFamily';
       }
       queryString += ' ORDER BY CreatedDate DESC';
       List<Asset> assets = Database.query(queryString);
       for(Asset asset: assets){
           assetModels.add(new SBAssetModel(asset));
       }
       if(accHierarchyModel.accountIds.size() == 0 || (accHierarchyModel.accountIds.size() == accHierarchyModel.lastLevelChildAccountIds.size() &&
         accHierarchyModel.accountIds.containsAll(accHierarchyModel.lastLevelChildAccountIds))){
           accHierarchyModel.lastLevelChildAccountIds = new Set<String>();
       }    
       returnData.put('selectedAssets', existingAssets);                               
       returnData.put('assets', assetModels); 
       returnData.put('childAccs', String.join(new List<String>(accHierarchyModel.lastLevelChildAccountIds), ','));                                   
       return JSON.serialize(returnData);
    }
    
    
    @AuraEnabled
    public static String subsumeAssetsSelected(String newAssetIds, String quoteLineId) {
       SBQQ__QuoteLine__c  quoteLine = [SELECT Id, ELA_Subsumed_Asset_Ids__c FROM SBQQ__QuoteLine__c WHERE Id =: quoteLIneId];
       String existingAssets = quoteLine.ELA_Subsumed_Asset_Ids__c;
       Set<String> assetIds = new Set<String>();
       if(String.isNotBlank(existingAssets)){
           List<String> assetIdsExisting = existingAssets.split(',');
           //assetIds = new Set<String>(assetIdsExisting);
       }
       List<String> newAssetIdList = newAssetIds.split(',');
        for(String assetId: newAssetIdList){
            assetIds.add(assetId);
        }
       List<Asset> assetsFinal = [SELECT Id, Name, Product2Id, Product2.ProductCode FROM Asset WHERE Id IN :assetIds];
       String displayUrls = '';
       String finalAssetIds = '';
        for(Asset asset: assetsFinal){
            displayUrls += '<a href=\'/'+asset.Id+'\' target="_blank">'+asset.Name+' ('+asset.Product2.ProductCode+')'+'</a>, ';
            finalAssetIds += asset.Id;
            finalAssetIds += ',';
        }
       quoteLine.ELA_Subsumed_Assets_Display__c = displayUrls;
       quoteLine.ELA_Subsumed_Asset_Ids__c = newAssetIds;
       update quoteLine;
       return JSON.serialize(assetIds);
        
    }
}