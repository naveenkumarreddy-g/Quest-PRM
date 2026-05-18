public with sharing class SBLicenceTransferController {
    public SBLicenceTransferController() {}

    //public final static String ASSET_MODULE_NAME = 'Asset Management';

    public final static String ASSET_TRANSFER = 'ASSET_TRANSFER';
    public final static String ASSET_UPDATE = 'ASSET_UPDATE';
    

    

    //public final static String ASSET_TRANSFER_GROUP = 'ASSET TRANSFER';
    //public final static String ASSET_UPDATE_GROUP = 'ASSET UPDATE';
    


    public class AssetWrp{
        @AuraEnabled public String id{get;set;}
        @AuraEnabled public String accountName{get;set;}
        @AuraEnabled public String assetNumber{get;set;}
        @AuraEnabled public String contractNumber{get;set;}
        @AuraEnabled public String startDate{get;set;}
        @AuraEnabled public String endDate{get;set;}
        @AuraEnabled public String productCode{get;set;}
        @AuraEnabled public String createdDate{get;set;}
        @AuraEnabled public String quatity{get;set;}
        @AuraEnabled public String recordUrl{get;set;}
        @AuraEnabled public Date startDateObj{get;set;}
        @AuraEnabled public Date endDateObj{get;set;}
        @AuraEnabled public String productDesc{get;set;}

        @AuraEnabled public String status{get;set;}
        @AuraEnabled public String mainEndDateObj{get;set;}
        @AuraEnabled public Date maintainceEndDate{get;set;}

        
        @AuraEnabled public String timsLicenceNo{get;set;}
        @AuraEnabled public Decimal quantitiyNo{get;set;}
        @AuraEnabled public String Account{get;set;}
        @AuraEnabled public String assetName{get;set;}
        @AuraEnabled public String oracleOrderNo{get;set;}
        @AuraEnabled public String siebelOrderNumber{get;set;}
        @AuraEnabled public String siebelRowId{get;set;}

        @AuraEnabled public String assetRecordUrl{get;set;}
        @AuraEnabled public String subscriptionNumber{get;set;}
        @AuraEnabled public String subscriptionRecordUrl{get;set;} 

        @AuraEnabled public String isOnboardingCompleteText{get;set;}
        @AuraEnabled public Boolean isOnboardingComplete{get;set;}

        
        public AssetWrp(){}

        public AssetWrp(Asset assetObj){
            this.id = assetObj.Id;
            this.accountName = assetObj.Account.Name;
            this.assetNumber = assetObj.Name;
            this.productCode = assetObj.ProductCode;
            this.createdDate = assetObj.CreatedDate.format();
            this.quatity = assetObj.Quantity != null ? String.valueOf(assetObj.Quantity) : '';
            this.recordUrl = '/'+this.id;
            this.mainEndDateObj = assetObj.Maint_End_Date__c != null ? assetObj.Maint_End_Date__c.format() : '';
            this.status = assetObj.Status;
            this.productDesc = assetObj.Product2.Description;
            this.maintainceEndDate = assetObj.Maint_End_Date__c != null ? assetObj.Maint_End_Date__c : null;

            //this.timsLicenceNo = assetObj.TIMS_License_Number__c;
            this.quantitiyNo = assetObj.Quantity;
            this.assetName = assetObj.Name;
            this.oracleOrderNo = assetObj.Oracle_Order__c;
            this.siebelOrderNumber = assetObj.Siebel_Order_Number__c;
            this.siebelRowId = assetObj.Siebel_Row_Id__c;

        }

        public AssetWrp(SBQQ__Subscription__c assetObj){
            this.id = assetObj.Id;
            this.accountName = assetObj.SBQQ__Account__r.Name;
            this.assetNumber = assetObj.Name;
            this.productCode = assetObj.SBQQ__Product__r.ProductCode;
            this.startDate = assetObj.SBQQ__StartDate__c.format();
            this.endDate = assetObj.SBQQ__EndDate__c.format();
            this.createdDate = assetObj.CreatedDate.format();
            this.quatity = assetObj.SBQQ__Quantity__c != null ? String.valueOf(assetObj.SBQQ__Quantity__c) : '';
            this.recordUrl = '/'+this.id;
            this.productDesc = assetObj.SBQQ__Product__r.Description;

            this.quantitiyNo = assetObj.SBQQ__Quantity__c;
            this.startDateObj = assetObj.SBQQ__StartDate__c;
            this.endDateObj = assetObj.SBQQ__EndDate__c;

        }

        public AssetWrp(Contract assetObj){
            this.id = assetObj.Id;
            this.accountName = assetObj.Account.Name;
            this.assetNumber = assetObj.ContractNumber;
            this.startDate = assetObj.startDate.format();
            this.endDate = assetObj.EndDate != null ? assetObj.EndDate.format() : null;
            this.createdDate = assetObj.CreatedDate.format();
            this.recordUrl = '/'+this.id;
        }

        public AssetWrp(Entitlement assetObj){
            this.id = assetObj.Id;
            this.accountName = assetObj.Account.Name;
            this.assetNumber = assetObj.Name;
            this.productCode = assetObj.Product__r.ProductCode;
            this.startDate = assetObj.startDate != null ? assetObj.startDate.format() : '';
            this.endDate = assetObj.EndDate != null ? assetObj.EndDate.format() : '';
            this.createdDate = assetObj.CreatedDate.format();
            this.quatity = assetObj.Quantity__c != null ? String.valueOf(assetObj.Quantity__c) : '';
            this.recordUrl = '/'+this.id;
            this.startDateObj = assetObj.startDate;
            this.endDateObj = assetObj.endDate;
            this.productDesc = assetObj.Product__r.Description;


            this.timsLicenceNo = assetObj.TIMS_License_Number__c;
            this.quantitiyNo = assetObj.Quantity__c;
            this.assetName = assetObj.Asset.Name;
            this.oracleOrderNo = assetObj.Asset.Oracle_Order__c;
            this.siebelOrderNumber = assetObj.Asset.Siebel_Order_Number__c;
            this.siebelRowId = assetObj.Asset.Siebel_Row_Id__c;

            if(String.isNotBlank(assetObj.AssetId))
                this.assetRecordUrl = '/'+assetObj.AssetId;
            if(String.isNotBlank(assetObj.Subscription__c)){
                this.subscriptionNumber = assetObj.Subscription__r.Name;
                this.subscriptionRecordUrl = '/'+assetObj.Subscription__c;
            }

            this.isOnboardingComplete = assetObj.is_onboarding_completed__c;
            this.isOnboardingCompleteText = String.valueOf(assetObj.is_onboarding_completed__c);

        }
    }    

    @AuraEnabled
    public static string getAssetList(String reqDataStr){
        System.debug('reqDataStr..'+reqDataStr);
        Map<String,Object> reqData = (Map<String,Object>) JSON.deserializeUntyped(reqDataStr);
        System.debug('reqData..'+reqData);
        String startDate = String.valueOf(reqData.get('startDate'));
        String endDate = String.valueOf(reqData.get('endDate'));
        String accountId = String.valueOf(reqData.get('accountId'));
        Boolean isIncludeAccHierarchy = Boolean.valueOf(reqData.get('isIncludeAccHierarchy'));
        String selectedTab = String.valueOf(reqData.get('selectedTab'));
        String searchAssetNameText = String.valueOf(reqData.get('searchAssetNameText'));
        String searchSubscriptionNoText = String.valueOf(reqData.get('searchSubscriptionNoText'));
        String searchProductCodeText = String.valueOf(reqData.get('searchProductCodeText'));
        String serachProductFamily = String.valueOf(reqData.get('productFamily'));
        String searchProductGroupText = String.valueOf(reqData.get('searchProductGroupText'));
        String operation = String.valueOf(reqData.get('operation'));
        if(operation == null){
            operation = '';
        }

        Date startDateObj;
        if(String.isNotBlank(startDate)){
            List<String> startDateParts = startDate.split('-');
            startDateObj = Date.newinstance(Integer.valueOf(startDateParts[0]), Integer.valueOf(startDateParts[1]), Integer.valueOf(startDateParts[2]));
            System.debug('startDateObj..'+startDateObj);
        }
        Date endDateObj;
        if(String.isNotBlank(endDate)){
            List<String> endDateParts = endDate.split('-');
            endDateObj = Date.newinstance(Integer.valueOf(endDateParts[0]), Integer.valueOf(endDateParts[1]), Integer.valueOf(endDateParts[2]));
            System.debug('endDateObj..'+endDateObj);
        }

        // Account Hierarchy
        List<Account> accList = [Select id From Account Where Id=:accountId];
        Set<String> accountIds = new Set<String>();
        if(isIncludeAccHierarchy && String.isNotBlank(accountId)){
            //accList.addAll(getAllChildAccounts(accountId));
            SBAssetService.AccountsFromHierarchyModel accHierarchyModel = SBAssetService.getAllAccountsFromHierarchy(accountId, true);
            System.debug('Acc Model: '+accHierarchyModel);                                   
            accountIds = accHierarchyModel.accountIds;  
        }

        String query;
        if(selectedTab == 'Asset'){
            query = 'SELECT Id, AccountId,Account.Name, ProductCode, CreatedDate, Quantity, Name, Maint_End_Date__c, Status ';
            query += ' ,Oracle_Order__c, Siebel_Order_Number__c, Siebel_Row_Id__c,Product2.Description ';
            query += ' FROM Asset ';
        }
        else if(selectedTab == 'Subscription'){
            query = 'SELECT Id, Name, SBQQ__Account__c,SBQQ__Account__r.Name,SBQQ__Product__C,SBQQ__Product__r.ProductCode,SBQQ__Product__r.Description, SBQQ__Quantity__c, CreatedDate ,SBQQ__EndDate__c, SBQQ__StartDate__c ';
            query += ' FROM SBQQ__Subscription__c ';
        }else if(selectedTab == 'Contract'){
            query = 'SELECT Id, AccountId,Account.Name, Name, CreatedDate, StartDate, EndDate, ContractNumber ';
            query += ' FROM Contract ';
        }else if(selectedTab == 'Entitlement'){
            query = 'SELECT Id, Name, AccountId,Account.Name, Product__c,Product__r.ProductCode,Product__r.Description, Quantity__c, CreatedDate, StartDate, EndDate ';
            query += ' ,TIMS_License_Number__c,Asset.Name, Asset.Oracle_Order__c, Asset.Siebel_Order_Number__c, Asset.Siebel_Row_Id__c,is_onboarding_completed__c, ';
            query+= ' AssetId, Subscription__c, Subscription__r.Name ';
            query += ' FROM Entitlement ';
        }else if(selectedTab == 'EntitlementUpdate'){
          /*
          String assetLicenceUpdateSetting = SBSettingsHelper.fetchSBConstantValue(ASSET_MODULE_NAME, 'ASSET MANAGEMENT LICENSE UPDATE ATTRIBUT');
           List<String> fieldListFromSetting = assetLicenceUpdateSetting.split(',');
           List<String> fieldStringFromSetting = new List<String>();
           String queryFieldListStr = 'Id, Name,';
           for(String fieldListItem  : fieldListFromSetting){
                List<String> fieldListItemParts = fieldListItem.split('/');
                if(String.isNotBlank(queryFieldListStr)){
                    queryFieldListStr+=','+fieldListItemParts[0];
                }else{
                    queryFieldListStr+=fieldListItemParts[0];
                }
            }
            
            query = 'SELECT Id, Name, AccountId,Account.Name, Product__c,Product__r.ProductCode, Quantity__c, CreatedDate, StartDate, EndDate ';
            query += ' ,TIMS_License_Number__c,Asset.Name, Asset.Oracle_Order__c, Asset.Siebel_Order_Number__c, Asset.Siebel_Row_Id__c ';
            query += ' FROM Entitlement ';

            */

        }

        if(selectedTab == 'Subscription'){
            if(accList != null && !accList.isEmpty()){
                query += ' WHERE SBQQ__Account__c != null AND (SBQQ__Account__c IN: accList OR SBQQ__Account__c IN: accountIds) ';
            }else{
                query += ' WHERE SBQQ__Account__c != null ';
            }
        }else{
            if(accList != null && !accList.isEmpty()){
                query += ' WHERE AccountId != null AND (AccountId IN: accList OR AccountId IN: accountIds) ';
            }else{
                query += ' WHERE AccountId != null ';
            }
        }

        if(selectedTab == 'Asset'){
            if(!Test.isRunningTest() && operation == 'Licence Transer')            
                query += ' AND SBQQ__RequiredByAsset__c = null ';
        }else if(selectedTab == 'Subscription'){
            if(!Test.isRunningTest() && operation == 'Licence Transer')
                query += ' AND Primary_Asset__c != null ';
        }else if(selectedTab == 'Entitlement'){
            if(!Test.isRunningTest() && operation == 'Licence Transer')
                query += ' AND Related_Entitlement__c = null ';
        }

        string searchAssetNameTextTemp = searchAssetNameText;
        string searchSubscriptionNoTextTemp = searchSubscriptionNoText;
        string searchProductCodeTextTemp = searchProductCodeText;
        string searchProductGroupTextTemp = searchProductGroupText;
        

        String searchAssetNameTextQuery = '';
        String searchSubscriptionNoTextQuery = '';
        String searchProductCodeTextQuery = '';
        String searchProductFamilyQuery = '';
        String searchProductGroupTextQuery = '';

        if(String.isNotBlank(searchAssetNameText)){
            searchAssetNameText  = '%' +searchAssetNameText+ '%';
            if(selectedTab == 'Asset'){
                searchAssetNameTextQuery= ' (Name =: searchAssetNameTextTemp) ';
            }
            if(selectedTab == 'Entitlement'){
                searchAssetNameTextQuery= ' (Asset.Name =: searchAssetNameTextTemp OR Name =: searchAssetNameTextTemp) ';
            }
            if(selectedTab == 'Subscription'){
                searchAssetNameTextQuery= ' (Primary_Asset__r.Name  =: searchAssetNameTextTemp) ';
            }
        }

        if(String.isNotBlank(searchSubscriptionNoText)){
            searchSubscriptionNoText  = '%' +searchSubscriptionNoText+ '%';
            if(selectedTab == 'Asset'){
                searchSubscriptionNoTextQuery= ' (SBQQ__RequiredBySubscription__r.Name =: searchSubscriptionNoTextTemp) ';
            }
            if(selectedTab == 'Entitlement'){
                searchSubscriptionNoTextQuery= ' (Subscription__r.Name =: searchSubscriptionNoTextTemp) ';
            }
            if(selectedTab == 'Subscription'){
                searchSubscriptionNoTextQuery= ' (Name  =: searchSubscriptionNoTextTemp) ';
            }
            if(selectedTab == 'Contract'){
                searchSubscriptionNoTextQuery= ' (ContractNumber  =: searchSubscriptionNoTextTemp) ';
            }
        }

        if(String.isNotBlank(searchProductCodeText)){
            searchProductCodeText  = '%' +searchProductCodeText+ '%';
            if(selectedTab == 'Asset'){
                searchProductCodeTextQuery= ' (Product2.ProductCode =: searchProductCodeTextTemp OR Product2.Name =: searchProductCodeTextTemp) ';
            }
            if(selectedTab == 'Entitlement'){
                searchProductCodeTextQuery= ' (Product__r.ProductCode =: searchProductCodeTextTemp OR Product__r.Name =: searchProductCodeTextTemp) ';
            }
            if(selectedTab == 'Subscription'){
                searchProductCodeTextQuery= ' (SBQQ__Product__r.ProductCode =: searchProductCodeTextTemp OR SBQQ__Product__r.Name =: searchProductCodeTextTemp) ';
            }
        }

        if(String.isNotBlank(serachProductFamily)){
            if(selectedTab == 'Asset'){
                searchProductFamilyQuery= ' Product2.Family =: serachProductFamily ';
            }
            if(selectedTab == 'Entitlement'){
                searchProductFamilyQuery= ' Product__r.Family =: serachProductFamily ';
            }
            if(selectedTab == 'Subscription'){
                searchProductFamilyQuery= ' SBQQ__Product__r.Family =: serachProductFamily ';
            }
        }

        if(String.isNotBlank(searchProductGroupText)){
            searchProductGroupText  = '%' +searchProductGroupText+ '%';
            if(selectedTab == 'Asset'){
                searchProductGroupTextQuery= ' (Product2.Product_Group__c  =: searchProductGroupTextTemp) ';
            }
            if(selectedTab == 'Entitlement'){
                searchProductGroupTextQuery= ' (Product__r.Product_Group__c  =: searchProductGroupTextTemp) ';
            }
            if(selectedTab == 'Subscription'){
                searchProductGroupTextQuery= ' (SBQQ__Product__r.Product_Group__c  =: searchProductGroupTextTemp) ';
            }
        }

        String finalTextSearchQuery = '';
        if(String.isNotBlank(searchProductFamilyQuery) || String.isNotBlank(searchProductCodeTextQuery) ||
            String.isNotBlank(searchSubscriptionNoTextQuery) || String.isNotBlank(searchAssetNameTextQuery)){
                finalTextSearchQuery+= ' AND ( ';
                
                if(String.isNotBlank(searchAssetNameTextQuery)){
                    finalTextSearchQuery += searchAssetNameTextQuery;
                }

                if(String.isNotBlank(searchSubscriptionNoTextQuery)){
                    if(String.isNotBlank(searchAssetNameTextQuery)){
                        finalTextSearchQuery += ' AND '+ searchSubscriptionNoTextQuery;
                    }else{
                        finalTextSearchQuery += searchSubscriptionNoTextQuery;
                    } 
                }

                if(String.isNotBlank(searchProductCodeTextQuery)){
                    if(String.isNotBlank(searchSubscriptionNoTextQuery)){
                        finalTextSearchQuery += ' AND '+ searchProductCodeTextQuery;
                    }
                    else if(String.isNotBlank(searchAssetNameTextQuery)){
                        finalTextSearchQuery += ' AND '+ searchProductCodeTextQuery;
                    }
                    else{
                        finalTextSearchQuery += searchProductCodeTextQuery;
                    } 
                }

                if(String.isNotBlank(searchProductFamilyQuery)){
                    if(String.isNotBlank(searchProductCodeTextQuery)){
                        finalTextSearchQuery += ' AND '+ searchProductFamilyQuery;
                    }
                    else if(String.isNotBlank(searchSubscriptionNoTextQuery) && String.isBlank(searchProductCodeTextQuery)){
                        finalTextSearchQuery += ' AND '+ searchProductFamilyQuery;
                    }
                    else if(String.isNotBlank(searchAssetNameTextQuery) && String.isBlank(searchSubscriptionNoTextQuery) && String.isBlank(searchProductCodeTextQuery)){
                        finalTextSearchQuery += ' AND '+ searchProductFamilyQuery;
                    }
                    else{
                        finalTextSearchQuery += searchProductFamilyQuery;
                    } 
                }

                if(String.isNotBlank(searchProductGroupTextQuery)){
                    if(String.isNotBlank(searchProductFamilyQuery)){
                        finalTextSearchQuery += ' AND '+ searchProductGroupTextQuery;
                    }
                    else if(String.isNotBlank(searchProductCodeTextQuery)){
                        finalTextSearchQuery += ' AND '+ searchProductGroupTextQuery;
                    }
                    else if(String.isNotBlank(searchSubscriptionNoTextQuery)){
                        finalTextSearchQuery += ' AND '+ searchProductGroupTextQuery;
                    }
                    else if(String.isNotBlank(searchAssetNameTextQuery)){
                        finalTextSearchQuery += ' AND '+ searchProductGroupTextQuery;
                    }
                    else{
                        finalTextSearchQuery += searchProductGroupTextQuery;
                    } 
                }

                finalTextSearchQuery+= ' )';
                System.debug('finalTextSearchQuery..'+finalTextSearchQuery);
        }

        query+= finalTextSearchQuery;

        if(startDateObj != null){
            query += ' AND Createddate >=: startDateObj ';
        }

        if(endDateObj != null){
            query += ' AND Createddate <=: endDateObj ';
        }

        query+= ' ORDER BY LastModifiedDate desc limit 500';

        System.debug('query..'+query);

        Map<String,Object> res = new Map<String,Object>();
        res.put('status',true);

        List<AssetWrp> assetWrpList = new List<AssetWrp>();

        if(accList != null){

            if(selectedTab == 'Asset'){
                List<Asset> assetList = Database.query(query);
                if(!assetList.isEmpty()){
                    for(Asset assetObj : assetList){
                        AssetWrp assetWrpObj = new AssetWrp(assetObj);
                        assetWrpList.add(assetWrpObj);
                    }
                    res.put('assetList', assetWrpList);
                }
            }
            else if(selectedTab == 'Subscription'){
                List<SBQQ__Subscription__c> subList = Database.query(query);
                if(!subList.isEmpty()){
                    for(SBQQ__Subscription__c subObj : subList){
                        AssetWrp assetWrpObj = new AssetWrp(subObj);
                        assetWrpList.add(assetWrpObj);
                    }
                    res.put('assetList', assetWrpList);
                }
            }else if(selectedTab == 'Contract'){
                List<Contract> contractList = Database.query(query);
                if(!contractList.isEmpty()){
                    for(Contract contractObj : contractList){
                        AssetWrp assetWrpObj = new AssetWrp(contractObj);
                        assetWrpList.add(assetWrpObj);
                    }
                    res.put('assetList', assetWrpList);
                }
            }else if(selectedTab == 'Entitlement'){
                List<Entitlement> entitlementList = Database.query(query);
                if(!entitlementList.isEmpty()){
                    for(Entitlement entitlementObj : entitlementList){
                        AssetWrp assetWrpObj = new AssetWrp(entitlementObj);
                        assetWrpList.add(assetWrpObj);
                    }
                    res.put('assetList', assetWrpList);
                }
            }

        }else{
            res.put('status',false);
        }
        return JSON.serializePretty(res);
    }

    @AuraEnabled
    public static string tranferAssetList(String reqDataStr){

        Map<String,Object> reqData = (Map<String,Object>) JSON.deserializeUntyped(reqDataStr);
        System.debug('reqData..'+reqData);
        String assestIdsStr = String.valueOf(reqData.get('assestIdsStr'));
        Map<String,Object> res = new Map<String,Object>();
        res.put('status',true);

        String maxAssetNoSyncStr  = SBSettingsHelper.fetchSBConstantValue(SBConstants.ASSET_MODULE_NAME, 'ASSET TRANSFER SYNC NO');
        Integer maxAssetNo = Integer.valueOf(maxAssetNoSyncStr);

        if(assestIdsStr.split(',').size() > maxAssetNo){
            SBLicenceTransferQueueable licenceTranferJob = new SBLicenceTransferQueueable(reqDataStr);
            ID jobID = System.enqueueJob(licenceTranferJob); 
            //SBLicenceTransferController.tranferAssetsAsc(reqDataStr);
            res.put('isAsyncProcess',true);
        }else{
            return SBLicenceTransferController.tranferAssets(reqDataStr, false);
        }
        return JSON.serializePretty(res); 
    }
    

    @AuraEnabled
    public static string updateLicence(String reqDataStr){

        System.debug('reqDataStr..'+reqDataStr);
        Map<String,Object> reqData = (Map<String,Object>) JSON.deserializeUntyped(reqDataStr);
        System.debug('reqData..'+reqData);
        //String sourceAccId = String.valueOf(reqData.get('sourceAccId'));
        String entitlementRecordsStr = String.valueOf(reqData.get('entitlementRecordsStr'));

        List<SBLicenceTransferController.AssetWrp> entitlementRecords = (List<SBLicenceTransferController.AssetWrp>) JSON.deserializeStrict(entitlementRecordsStr, List<SBLicenceTransferController.AssetWrp>.class);
        
        List<Entitlement> entitlementRecordList = new List<Entitlement>();
        List<SBQQ__Subscription__c> subRecordList = new List<SBQQ__Subscription__c>();
        List<Asset> assetRecordList = new List<Asset>();

        List<String> assetIds = new List<String>();
        List<String> subIds = new List<String>();
        List<String> entitlementIds = new List<String>();
        for(SBLicenceTransferController.AssetWrp entitlementRecord : entitlementRecords){
            String sObjName = Id.valueOf(entitlementRecord.id).getSObjectType().getDescribe().getName();
            if(sObjName ==  'Asset'){
                assetIds.add(entitlementRecord.id);
            }else if(sObjName ==  'SBQQ__Subscription__c'){
                subIds.add(entitlementRecord.id);
            }else if(sObjName ==  'Entitlement'){
                entitlementIds.add(entitlementRecord.id);
            }
        }

        Map<String, Asset> assetObjMap = new Map<String, Asset>();
        if(!assetIds.isEmpty()){
            assetObjMap = new Map<String, Asset>(
                [Select Id,Entitlement_ID__c From Asset Where Id IN : assetIds]
            );
        }
        Map<String, SBQQ__Subscription__c> subObjMap = new Map<String, SBQQ__Subscription__c>();
        if(!subIds.isEmpty()){
            subObjMap = new Map<String, SBQQ__Subscription__c>(
                [SELECT Id,Entitlement_ID__c,Primary_Asset__c  FROM SBQQ__Subscription__c WHERE Id IN: subIds]
            );
        }

        Map<String,Boolean> addedEntitlementIdMap = new Map<String,Boolean>();
        Map<String,Boolean> addedSubscriptionIdMap = new Map<String,Boolean>();
        Map<String,Boolean> addedAssetIdMap = new Map<String,Boolean>();
        
        for(SBLicenceTransferController.AssetWrp entitlementRecord : entitlementRecords){
            Boolean isAssetUpdate = false;
            Boolean isSubUpdate = false;
            Boolean isEntitlementUpdate = false;
            String assetId;
            String subscriptionId;
            String entitlementId;

            String sObjName = Id.valueOf(entitlementRecord.id).getSObjectType().getDescribe().getName();
            if(sObjName ==  'Asset'){
                isAssetUpdate = true;
                assetId = entitlementRecord.id;
                //List<Asset> assetEntitlement = [Select Id,Entitlement_ID__c From Asset Where Id=: assetId];
                Asset assetEntitlement = assetObjMap.get(assetId);
                if(assetEntitlement != null && String.isNotBlank(assetEntitlement.Entitlement_ID__c)){
                    entitlementId = assetEntitlement.Entitlement_ID__c;
                }
                isEntitlementUpdate = true;
                isSubUpdate = true;
            }else if(sObjName ==  'SBQQ__Subscription__c'){
                subscriptionId = entitlementRecord.id;
                SBQQ__Subscription__c subList = subObjMap.get(subscriptionId);
                if(subList != null && String.isNotBlank(subList.Entitlement_ID__c)){
                    entitlementId = subList.Entitlement_ID__c;
                }
                if(subList != null && String.isNotBlank(subList.Primary_Asset__c)){
                    assetId = subList.Primary_Asset__c;
                }
                isEntitlementUpdate = true;
                isSubUpdate = true;
                isAssetUpdate = true;
            }else if(sObjName ==  'Entitlement'){
                isEntitlementUpdate = true;
                isAssetUpdate = true;
                isSubUpdate = true;
                entitlementId = entitlementRecord.id;
            }
            
            String accountId;
            /*
            if(entitlementRecord.accountName != null){
                List<Account> newAccObjList = [Select Id From Account Where (Name =: entitlementRecord.accountName OR id=: entitlementRecord.accountName) limit 1];
                if(!newAccObjList.isEmpty()){
                    accountId = newAccObjList[0].Id;
                }
            }  
            */         

            if(isEntitlementUpdate){
                List<Entitlement> entitlementObjList = [Select Id,AssetId,Subscription__c From Entitlement 
                    Where (Id=:entitlementId OR (AssetId != null AND AssetId =: assetId) OR 
                    (Subscription__c != null AND Subscription__c=: subscriptionId))];

                for(Entitlement entitlementObj : entitlementObjList){
                    Entitlement entitlementRecordObj = new Entitlement();
                    entitlementRecordObj.id = entitlementObj.Id;

                    if(entitlementRecord.isOnboardingComplete != null){
                        entitlementRecordObj.is_onboarding_completed__c = entitlementRecord.isOnboardingComplete;
                    }
                    if(entitlementRecord.startDateObj != null 
                        && String.isNotBlank(entitlementObj.Subscription__c)){
                            entitlementRecordObj.StartDate = entitlementRecord.startDateObj;
                    }
                    if(entitlementRecord.endDateObj != null   
                        && String.isNotBlank(entitlementObj.Subscription__c)){
                            entitlementRecordObj.EndDate = entitlementRecord.endDateObj; 
                    }
                    if(entitlementRecord.timsLicenceNo != null)
                        entitlementRecordObj.TIMS_License_Number__c = entitlementRecord.timsLicenceNo;
                    if(entitlementRecord.quantitiyNo != null)
                        entitlementRecordObj.Quantity__c = entitlementRecord.quantitiyNo; 

                    if(entitlementRecord.maintainceEndDate != null 
                        && String.isNotBlank(entitlementObj.Subscription__c)){
                            entitlementRecordObj.EndDate = entitlementRecord.maintainceEndDate; 
                    }

                    if(String.isNotBlank(accountId))
                        entitlementRecordObj.AccountId = accountId;
                    if(!addedEntitlementIdMap.containsKey(entitlementRecordObj.Id)){
                        entitlementRecordList.add(entitlementRecordObj);
                        addedEntitlementIdMap.put(entitlementRecordObj.Id, true);
                    }
                    if(String.isBlank(assetId)){
                        assetId = entitlementObj.AssetId;
                    }
                    if(String.isBlank(subscriptionId)){
                        subscriptionId = entitlementObj.Subscription__c;
                    } 
                }
            }

            if(isAssetUpdate){
                List<Asset> assetObjList = [Select Id,Oracle_Order__c,Name,Siebel_Order_Number__c,Siebel_Row_Id__c,AccountId,Quantity,SBQQ__SubscriptionEndDate__c, SBQQ__SubscriptionStartDate__c,Maint_End_Date__c,Status From Asset 
                    Where (id=: assetId OR (Entitlement_ID__c != null AND Entitlement_ID__c=: entitlementId)
                    )];
                List<Asset> assetUpdatableList = new List<Asset>();
                for(Asset assetObj : assetObjList ){           
                    if(entitlementRecord.assetName != null)
                        assetObj.Name = entitlementRecord.assetName; 
                    if(entitlementRecord.oracleOrderNo != null)
                        assetObj.Oracle_Order__c = entitlementRecord.oracleOrderNo; 
                    if(entitlementRecord.siebelOrderNumber != null)
                        assetObj.Siebel_Order_Number__c = entitlementRecord.siebelOrderNumber; 
                    if(entitlementRecord.siebelRowId != null)
                        assetObj.Siebel_Row_Id__c = entitlementRecord.siebelRowId; 
                    if(String.isNotBlank(accountId))
                        assetObj.AccountId = accountId;
                    if(entitlementRecord.quantitiyNo != null){
                        assetObj.Quantity = entitlementRecord.quantitiyNo;
                    } 
                    if(entitlementRecord.startDateObj != null)
                        assetObj.SBQQ__SubscriptionStartDate__c = entitlementRecord.startDateObj;
                    if(entitlementRecord.endDateObj != null)
                        assetObj.SBQQ__SubscriptionEndDate__c = entitlementRecord.endDateObj; 
                    if(entitlementRecord.maintainceEndDate != null)
                        assetObj.Maint_End_Date__c = entitlementRecord.maintainceEndDate; 
                    if(entitlementRecord.status != null)
                        assetObj.Status = entitlementRecord.status;
                    
                    if(!addedAssetIdMap.containsKey(assetObj.Id)){
                        assetUpdatableList.add(assetObj);
                        addedAssetIdMap.put(assetObj.Id, true);
                    }
                } 
                if(!assetUpdatableList.isEmpty())
                    assetRecordList.addAll(assetUpdatableList);
            }

            if(isSubUpdate){
                if(true){
                    List<SBQQ__Subscription__c> subList;
                    //if(entitlementRecord.maintainceEndDate != null && String.isNotBlank(assetId)){
                        System.debug('entitlementRecord.maintainceEndDate..'+entitlementRecord.maintainceEndDate);
                        if(sObjName ==  'Asset'){
                            subList = [SELECT Id,SBQQ__SubscriptionStartDate__c, SBQQ__SubscriptionEndDate__c, SBQQ__RenewalQuantity__c, SBQQ__Quantity__c 
                                FROM SBQQ__Subscription__c 
                                WHERE (Entitlement_ID__c != null AND Entitlement_ID__c =: entitlementRecord.id) 
                                OR Id =: subscriptionId OR Primary_Asset__c=: assetId order by SBQQ__EndDate__c desc limit 1];
                        }else{
                            subList = [SELECT Id,SBQQ__SubscriptionStartDate__c, SBQQ__SubscriptionEndDate__c, SBQQ__RenewalQuantity__c, SBQQ__Quantity__c 
                                FROM SBQQ__Subscription__c 
                                WHERE (Entitlement_ID__c != null AND Entitlement_ID__c =: entitlementRecord.id) 
                                OR Id =: subscriptionId OR Primary_Asset__c=: assetId order by SBQQ__EndDate__c desc limit 1];
                        }
                        /*
                        subList = [SELECT Id,SBQQ__SubscriptionStartDate__c, SBQQ__SubscriptionEndDate__c, SBQQ__RenewalQuantity__c, SBQQ__Quantity__c 
                            FROM SBQQ__Subscription__c 
                            WHERE (Entitlement_ID__c != null AND Entitlement_ID__c =: entitlementRecord.id) 
                            OR Id =: subscriptionId OR Primary_Asset__c=: assetId];
                        */
                   /* }else{
                        subList = [SELECT Id,SBQQ__SubscriptionStartDate__c, SBQQ__SubscriptionEndDate__c, SBQQ__RenewalQuantity__c, SBQQ__Quantity__c 
                            FROM SBQQ__Subscription__c 
                            WHERE (Entitlement_ID__c != null AND Entitlement_ID__c =: entitlementRecord.id) OR Id =: subscriptionId];
                    }*/

                    System.debug('subList..'+subList);
                    List<SBQQ__Subscription__c> subUpdatableList = new List<SBQQ__Subscription__c>();
                    if(!subList.isEmpty()){
                        for(SBQQ__Subscription__c sub: subList){
                            if(entitlementRecord.startDateObj != null)
                                sub.SBQQ__SubscriptionStartDate__c = entitlementRecord.startDateObj;
                            if(entitlementRecord.endDateObj != null)
                                sub.SBQQ__SubscriptionEndDate__c = entitlementRecord.endDateObj; 
                            if(entitlementRecord.quantitiyNo != null){
                                sub.SBQQ__RenewalQuantity__c = entitlementRecord.quantitiyNo;
                                sub.SBQQ__Quantity__c  = entitlementRecord.quantitiyNo;
                            } 
                            if(entitlementRecord.maintainceEndDate != null)
                                sub.SBQQ__SubscriptionEndDate__c = entitlementRecord.maintainceEndDate; 
                            if(!addedSubscriptionIdMap.containsKey(sub.Id)){
                                subUpdatableList.add(sub);
                                addedSubscriptionIdMap.put(sub.Id, true);
                            }
                        }

                        if(!subUpdatableList.isEmpty())
                            subRecordList.addAll(subUpdatableList);
                    }
                }
            }
        }
        Map<String,Object> res = new Map<String,Object>();
        res.put('status',true);

        Savepoint sp = Database.setSavepoint();
        try{
            if(!entitlementRecordList.isEmpty()){
                update entitlementRecordList;
            }
            if(!assetRecordList.isEmpty()){
                update assetRecordList;
            }
            if(!subRecordList.isEmpty()){
                update subRecordList;
            }
        }catch(Exception e){
            Database.rollback(sp);
            res.put('status',false);
            res.put('error',e.getMessage());
        }
        return JSON.serializePretty(res);
    }

   /*
    @future(callout = true)
    public static void tranferAssetsAsc(String reqDataStr){
        SBLicenceTransferController.tranferAssets(reqDataStr, true);
    }
    */
    
    public static string tranferAssets(String reqDataStr, Boolean isAsync){
        System.debug('reqDataStr..'+reqDataStr);
        Map<String,Object> reqData = (Map<String,Object>) JSON.deserializeUntyped(reqDataStr);
        System.debug('reqData..'+reqData);
        String sourceAccId = String.valueOf(reqData.get('sourceAccId'));
        String destinationAccId = String.valueOf(reqData.get('destinationAccId'));
        String assestIdsStr = String.valueOf(reqData.get('assestIdsStr'));
        String selectedTab = String.valueOf(reqData.get('selectedTab'));
        List<String> assetIds = assestIdsStr.split(',');

        Map<String,Object> res = new Map<String,Object>();
        res.put('status',true);
        res.put('hasRenewalQuote',false);
        Savepoint sp = Database.setSavepoint();
        try{
            
            Boolean isAssetUpdate = false;
            Boolean isSubscriptionUpdate = false;
            Boolean isContractUpdate = false;
            Boolean isEntitilementUpdate = false;

            List<String> entitlementIds = new List<String>();
            List<String> contractIds = new List<String>();
            List<String> subscriptionIds = new List<String>();
            
            if(selectedTab == 'Asset'){
                isAssetUpdate = isSubscriptionUpdate = isContractUpdate = isEntitilementUpdate = true;
            }
            else if(selectedTab == 'Subscription'){
                isAssetUpdate = isSubscriptionUpdate = isContractUpdate = isEntitilementUpdate = true;
                //isSubscriptionUpdate = isContractUpdate = isEntitilementUpdate = true;
                subscriptionIds = assetIds; 
            }else if(selectedTab == 'Contract'){
                isAssetUpdate = isSubscriptionUpdate = isContractUpdate = isEntitilementUpdate = true;
                contractIds = assetIds;
            }else if(selectedTab == 'Entitlement'){
                //isEntitilementUpdate = true;
                isAssetUpdate = isSubscriptionUpdate = isContractUpdate = isEntitilementUpdate = true;
                entitlementIds = assetIds;
            }

            // Getting assets, entitilements and subscription ids from contract or subscription
            if(!contractIds.isEmpty() || !subscriptionIds.isEmpty()){
                List<SBQQ__Subscription__c> subList = [SELECT Id,SBQQ__Contract__c,Entitlement_ID__c,
                    Primary_Asset__c  
                    FROM SBQQ__Subscription__c 
                    WHERE ( (SBQQ__Contract__c IN: contractIds AND SBQQ__Contract__c != null) 
                            OR Id IN: subscriptionIds)];
                if(!subList.isEmpty()){
                    for(SBQQ__Subscription__c sub: subList){
                        subscriptionIds.add(sub.Id);
                        if(String.isNotBlank(sub.Entitlement_ID__c))
                            entitlementIds.add(sub.Entitlement_ID__c);
                        if(String.isNotBlank(sub.Primary_Asset__c))
                            assetIds.add(sub.Primary_Asset__c);
                    }
                }
            }

            // Getting assets Ids From Entitlment
            if(!entitlementIds.isEmpty()){
                List<Entitlement> assetEntitlements =  [
                    SELECT Id, AssetId
                    FROM Entitlement 
                    WHERE Id IN: entitlementIds];
                for(Entitlement assetEntitlementObj : assetEntitlements){
                    if(String.isNotBlank(assetEntitlementObj.AssetId))
                        assetIds.add(assetEntitlementObj.AssetId);
                }
            }

            // Assets Update
            if(isAssetUpdate){
                List<Asset> assetList = [
                SELECT Id, AccountId, Entitlement_ID__c,SBQQ__Subscription__c 
                FROM Asset
                WHERE Id IN: assetIds OR ( SBQQ__RequiredByAsset__c IN: assetIds AND SBQQ__RequiredByAsset__c != null)];
                if(!assetList.isEmpty()){
                    for(Asset assetObj : assetList){
                        assetObj.AccountId = destinationAccId;
                        if(String.isNotBlank(assetObj.Entitlement_ID__c)){
                            entitlementIds.add(assetObj.Entitlement_ID__c);
                        }
                        if(String.isNotBlank(assetObj.SBQQ__Subscription__c)){
                            subscriptionIds.add(assetObj.SBQQ__Subscription__c);
                        }
                    }
                    update assetList;

                    List<Entitlement> assetEntitlements =  [
                        SELECT Id, Contract__c 
                        FROM Entitlement 
                        WHERE AssetId IN: assetIds];
                    for(Entitlement assetEntitlementObj : assetEntitlements){
                        entitlementIds.add(assetEntitlementObj.Id);
                        if(String.isNotBlank(assetEntitlementObj.Contract__c)){
                            contractIds.add(assetEntitlementObj.Contract__c);
                        }
                    }
                    List<SBQQ__Subscription__c> subs = [SELECT Id,Entitlement_ID__c FROM SBQQ__Subscription__c 
                        WHERE ( (Entitlement_ID__c != null AND Entitlement_ID__c IN :entitlementIds)
                        OR (Entitlement_ID__r.Related_Entitlement__c != null AND Entitlement_ID__r.Related_Entitlement__c IN: entitlementIds)
                        OR (Primary_Asset__c != null AND Primary_Asset__c IN: assetIds))];
                    for(SBQQ__Subscription__c sub: subs){
                        subscriptionIds.add(sub.Id);
                        if(String.isNotBlank(sub.Entitlement_ID__c))
                            entitlementIds.add(sub.Entitlement_ID__c);
                    }
                }
            }

            // subscription update
            if(isSubscriptionUpdate){
                List<SBQQ__Subscription__c> subList = [SELECT Id, SBQQ__Account__c,SBQQ__Contract__c,Entitlement_ID__c  FROM SBQQ__Subscription__c WHERE Id IN: subscriptionIds];
                if(!subList.isEmpty()){
                    for(SBQQ__Subscription__c sub: subList){
                        sub.SBQQ__Account__c = destinationAccId;
                        if(String.isNotBlank(sub.SBQQ__Contract__c))
                            contractIds.add(sub.SBQQ__Contract__c);
                        if(String.isNotBlank(sub.Entitlement_ID__c))
                            entitlementIds.add(sub.Entitlement_ID__c);
                    }
                    update subList;
                }
            }

            // Entitlement update
            if(isEntitilementUpdate){
                List<Entitlement> assetEntitlements =  [
                    SELECT Id, AccountId, Contract__c 
                    FROM Entitlement 
                    WHERE (Id IN: entitlementIds 
                    OR (Related_Entitlement__c != null AND Related_Entitlement__c IN: entitlementIds)
                    OR (Adjusted_Entitlement__c != null AND Adjusted_Entitlement__c IN: entitlementIds))];
                if(!assetEntitlements.isEmpty()){
                    for(Entitlement assetEntitlementObj : assetEntitlements){
                        assetEntitlementObj.AccountId = destinationAccId;
                        if(String.isNotBlank(assetEntitlementObj.Contract__c)){
                            contractIds.add(assetEntitlementObj.Contract__c);
                        }
                    }
                    update assetEntitlements;
                }
            }
            
            // Contract update
            if(isContractUpdate){

                List<String> renewalOppQuoteIds = new List<String>();
                List<String> renewalOppIds = new List<String>();
                
                List<Contract> assetContractList  = [
                    SELECT Id,Name,ContractNumber, AccountId, SBQQ__RenewalOpportunity__c, SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__c, 
                    SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Bill_To_Contact__c,SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Bill_To_Account__c, SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.SBQQ__Partner__c,SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.SBQQ__Partner__r.Name,SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Name,SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Bill_To_Account__r.Name,
                    SBQQ__Quote__c,SBQQ__Quote__r.Bill_To_Contact__c,SBQQ__Quote__r.Bill_To_Account__c, SBQQ__Quote__r.SBQQ__Partner__c,SBQQ__Quote__r.SBQQ__Partner__r.Name,SBQQ__Quote__r.Name,SBQQ__Quote__r.Bill_To_Account__r.Name
                    FROM Contract
                    WHERE Id IN: contractIds];
                if(!assetContractList.isEmpty()){
                    for(Contract assetContractObj : assetContractList){
                        assetContractObj.AccountId = destinationAccId;
                        if(String.isNotBlank(assetContractObj.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__c)){
                            renewalOppQuoteIds.add(assetContractObj.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__c);
                        }
                        if(String.isNotBlank(assetContractObj.SBQQ__RenewalOpportunity__c)){
                            renewalOppIds.add(assetContractObj.SBQQ__RenewalOpportunity__c);
                        }
                    }
                    update assetContractList;

                    // Renewal Opp Update
                    if(!renewalOppIds.isEmpty()){
                        List<Opportunity> renewalOppList = [Select Id, AccountId From Opportunity Where Id IN: renewalOppIds];
                        for(Opportunity renewalOppObj : renewalOppList){
                            renewalOppObj.AccountId = destinationAccId;
                        }
                        update renewalOppList;
                    }
                    if(!renewalOppQuoteIds.isEmpty()){
                        sendRenewalQuoteNotification(assetContractList[0]);
                        res.put('hasRenewalQuote',true);
                        /*
                        List<String> renewalAssetIds = new List<String>();
                        List<Entitlement> renewalEntitlements =  [
                            SELECT Id, AccountId, AssetId  
                            FROM Entitlement 
                            WHERE Quote__c IN: renewalOppQuoteIds];
                        if(!renewalEntitlements.isEmpty()){
                            for( Entitlement renewalEntitlementObj : renewalEntitlements){
                                renewalEntitlementObj.AccountId = destinationAccId;
                                if(String.isNotBlank(renewalEntitlementObj.AssetId)){
                                    renewalAssetIds.add(renewalEntitlementObj.AssetId);
                                }
                            }
                            update renewalEntitlements;

                            List<SBQQ__Subscription__c> subList = [SELECT Id, SBQQ__Account__c,SBQQ__Contract__c,Primary_Asset__c  FROM SBQQ__Subscription__c WHERE Entitlement_ID__c IN: renewalEntitlements];
                            if(!subList.isEmpty()){
                                for(SBQQ__Subscription__c sub: subList){
                                    sub.SBQQ__Account__c = destinationAccId;
                                    if(String.isNotBlank(sub.Primary_Asset__c)){
                                        renewalAssetIds.add(sub.Primary_Asset__c);
                                    }
                                }
                                update subList;
                            }
                            List<Asset> assetList = [
                                SELECT Id, AccountId, Entitlement_ID__c 
                                FROM Asset
                                WHERE Id IN: renewalAssetIds];
                            if(!assetList.isEmpty()){
                                for(Asset assetObj : assetList){
                                    assetObj.AccountId = destinationAccId;
                                }
                                update assetList;
                            }
                        }
                        */
                    }   
                }
            }
            
            List<EmailTemplate> emailTemplates = SBEmailService.getEmailTemplatesByName('Asset Management License Transfer Notification');
            if ( !emailTemplates.isEmpty() && ( isAsync ==  true || Test.isRunningTest()) ) {
                String userEmail = UserInfo.getUserEmail();
                List<String> assetsIdsForEmail = assestIdsStr.split(',');
                
                SBEmailModel emailModel = new SBEmailModel();
                emailModel.objectId = UserInfo.getUserId();
                emailModel.whatId = UserInfo.getUserId();
                emailModel.subject = 'Asset Management - License Transfer Notification';
                emailModel.toAddress = UserInfo.getUserEmail();
                
                String body = emailTemplates.get(0).HtmlValue;
                String finalAssetsString = '';
                if(selectedTab == 'Asset'){
                    body = body.replaceAll('\\{!TabType\\}', 'Assets');
                    List<Asset> assets = [SELECT Id, Name FROM Asset WHERE Id IN :assetsIdsForEmail];
                    for(Asset asset: assets){
                        finalAssetsString = '<a style="color: #016A9C;text-decoration: none" href="'+SSUtil.getSObjectUrl(asset.Id)+'" target="_blank">'+asset.Name+'</a><br>';
                    }
                }
                else if(selectedTab == 'Subscription'){
                    body = body.replaceAll('\\{!TabType\\}', 'Subscriptions');
                    List<SBQQ__Subscription__c> subs = [SELECT Id, Name FROM SBQQ__Subscription__c WHERE ID IN :assetsIdsForEmail];
                    for(SBQQ__Subscription__c sub: subs){
                        finalAssetsString = '<a style="color: #016A9C;text-decoration: none" href="'+SSUtil.getSObjectUrl(sub.Id)+'" target="_blank">'+sub.Name+'</a><br>';
                    }
                }else if(selectedTab == 'Contract'){
                    body = body.replaceAll('\\{!TabType\\}', 'Contracts');
                    List<Contract> contracts = [SELECT Id, Name,ContractNumber FROM Contract WHERE ID IN :assetsIdsForEmail];
                    for(Contract contract: contracts){
                        finalAssetsString = '<a style="color: #016A9C;text-decoration: none" href="'+SSUtil.getSObjectUrl(contract.Id)+'" target="_blank">'+contract.ContractNumber+'</a><br>';
                    }
                }else if(selectedTab == 'Entitlement'){
                    body = body.replaceAll('\\{!TabType\\}', 'Entitlements');
                    List<Entitlement> ents = [SELECT Id, Name FROM Entitlement WHERE ID IN :assetsIdsForEmail];
                    for(Entitlement ent: ents){
                        finalAssetsString = '<a style="color: #016A9C;text-decoration: none" href="'+SSUtil.getSObjectUrl(ent.Id)+'" target="_blank">'+ent.Name+'</a><br>';
                    }
                }
                body = body.replaceAll('\\{!SELECTED_DATA\\}', finalAssetsString);
                
                emailModel.emailBody = body;
                System.debug('SBLicenseTransfer: Transfer Complete: ' + emailTemplates.get(0).Id);
                try {
                    SBEmailService.sendEmailWithBody(emailModel);
                } catch(Exception e) {
                    System.debug('Exception occured during Email');
                    SBException.Log(e, 'Asset Management', 'Transfer Assets Send Email',
                        '', 'Asset Transfer',
                        reqDataStr.length() > 1900 ? reqDataStr.substring(0, 1900) : reqDataStr);
                }
            }
                        
        }catch(Exception e){
            Database.rollback(sp);
            SBException.Log(e, 'Asset Management', 'Transfer Assets',
                '', 'Asset Transfer',
                        reqDataStr.length() > 1900 ? reqDataStr.substring(0, 1900) : reqDataStr);
            System.debug('Exception occured during Account tranfer');
            res.put('status',false);
            res.put('error','Error Occured : ' + e + e.getStackTraceString());
        }
        return JSON.serializePretty(res);
    }

    @AuraEnabled
    public static string hasComponentAccess(String reqDataStr){
        Map<String,Object> reqData = (Map<String,Object>) JSON.deserializeUntyped(reqDataStr);
        System.debug('reqData..'+reqData);
        Map<String,Object> res = new Map<String,Object>();
        res.put('status',true);
        Boolean groupAccess = false;
        String componentName = String.valueOf(reqData.get('componentName'));
        
        String goupName  = SBSettingsHelper.fetchSBConstantValue(SBConstants.ASSET_MODULE_NAME, SBConstants.ASSET_MANAGER_GROUP);
        System.debug('goupName..'+goupName);
        groupAccess = canAccessComponent(goupName, UserInfo.getUserId());
        System.debug('groupAccess..'+groupAccess);
        if(!groupAccess && componentName == ASSET_UPDATE){
            goupName  = SBSettingsHelper.fetchSBConstantValue(SBConstants.ASSET_MODULE_NAME, SBConstants.SUPPORT_TEAM_GROUP);
            groupAccess = canAccessComponent(goupName, UserInfo.getUserId());
        }
        res.put('hasAccess',groupAccess);
        return JSON.serializePretty(res);
    }

    public static Boolean canAccessComponent(String groupName, String userId){
        Integer groupCount = [
            Select count() 
            FROM GroupMember 
            WHERE UserOrGroupId =: userId AND Group.Name=: groupName];
        return groupCount == 1 ? true : false; 
    }

    
    public static Boolean sendRenewalQuoteNotification(Contract contract){

        String emailToStr  = SBSettingsHelper.fetchSBConstantValue(SBConstants.ASSET_MODULE_NAME, SBConstants.ASSET_RENEWAL_QUOTE_NOTIFICATION_TO_LIST);        
        System.debug('emailToStr..'+emailToStr);
        List<EmailTemplate> emailTemplates = [Select Id,HtmlValue,Subject From  EmailTemplate Where Name=:SBConstants.ASSET_MANAGEMENT_RENEWAL_QUOTE_TEMP];//SBEmailService.getEmailTemplatesByName(SBConstants.ASSET_MANAGEMENT_RENEWAL_QUOTE_TEMP);
        if (!emailTemplates.isEmpty()) {
            SBEmailModel emailModel = new SBEmailModel();
            emailModel.objectId = contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Bill_To_Contact__c;
            emailModel.whatId = contract.Id;
            emailModel.subject = emailTemplates[0].Subject;     
            String body = emailTemplates.get(0).HtmlValue;
                    
            String accountDetails = '';
            if(String.isNotBlank(contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Bill_To_Account__c)){
                accountDetails = '<a style="color: #016A9C;text-decoration: none" href="'+SSUtil.getSObjectUrl(contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Bill_To_Account__c)+'" target="_blank">'+contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Bill_To_Account__r.Name+'</a>';
            }
            if(contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Bill_To_Account__c != contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.SBQQ__Partner__c && 
                String.isNotBlank(contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.SBQQ__Partner__c)){
                accountDetails = '  Partner Account: <a style="color: #016A9C;text-decoration: none" href="'+SSUtil.getSObjectUrl(contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.SBQQ__Partner__c)+'" target="_blank">'+contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.SBQQ__Partner__r.Name+'</a>';
            }
     
            body = body.replaceAll('\\{!SBQQ__Quote__r.Bill_To_Account__c\\}', accountDetails);
            
            String quoteName = '';
            if(String.isNotBlank(contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Name)){
                quoteName = '<a style="color: #016A9C;text-decoration: none" href="'+SSUtil.getSObjectUrl(contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__c)+'" target="_blank">'+contract.SBQQ__RenewalOpportunity__r.SBQQ__PrimaryQuote__r.Name+'</a>';
            }
            
            body = body.replaceAll('\\{!SBQQ__Quote__r.Name\\}', quoteName);

            String contractName = '';
            if(String.isNotBlank(contract.ContractNumber)){
                contractName = '<a style="color: #016A9C;text-decoration: none" href="'+SSUtil.getSObjectUrl(contract.Id)+'" target="_blank">'+contract.ContractNumber+'</a>';
            }
            body = body.replaceAll('\\{!Contract.Name\\}', contractName);

            emailModel.emailBody = body;
            System.debug('SBRenewalNotification: Email Template Id: ' + emailTemplates.get(0).Id);
            Organization org = [select IsSandbox from Organization where Id = :UserInfo.getOrganizationId()];   
                
            String currentUserEmail = UserInfo.getUserEmail();
            if(String.isNotBlank(emailToStr)){
                if(emailToStr.contains(currentUserEmail)){
                    emailModel.toAddress = emailToStr; 
                }else{
                    emailModel.toAddress = emailToStr + ';'+currentUserEmail; 
                }
            }else{
                emailModel.toAddress = currentUserEmail; 
            }
                
            try {
                SBEmailService.sendEmailWithBody(emailModel);
                return true;
            } catch(Exception e) {
                return false;
            }
        }
        return true;
    }
    
}