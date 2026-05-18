public inherited sharing class SBAssetManagementController {
    public SBAssetManagementController() {}

    @Auraenabled
    public static String saveAsset(List<sObject> assetList){   

        String PRODUCT_TYPE_PRIMARY = 'Primary';
        String PRODUCT_TYPE_ADDON = 'Add-on';
        String PRODUCT_TYPE_SUPPORT = 'Support';
        Set<String> ALLOWED_PRODUCT_TYPES = new Set<String>{PRODUCT_TYPE_PRIMARY, PRODUCT_TYPE_ADDON, PRODUCT_TYPE_SUPPORT};
        String channelPlatform = SBEntitlementConstants.ENTITLEMENT_CHANNEL_PLATFORM_CPQ;
        System.debug('assetList : '+ assetList);
        Map<String,Object> res = new Map<String,Object>();
        res.put('status', true);
        List<Sobject> newAssetList = new List<Sobject>();
        List<String> quoteLineIds = new List<String>();
        List<String> orderProdIds = new List<String>();
        List<String> productIds = new List<String>();
        List<String> contractIds = new List<String>();
        List<String> accountIds = new List<String>();

        for(Asset assetObj : (List<Asset>)assetList){
            System.debug('assetObj : '+ assetObj);
            if(String.isNotBlank(assetObj.Order_Product_Id__c)){
                orderProdIds.add(assetObj.Order_Product_Id__c);
            }
            if(String.isNotBlank(assetObj.Product2Id)){
                productIds.add(assetObj.Product2Id);
            }
            if(String.isNotBlank(assetObj.SBQQ__QuoteLine__c)){
                quoteLineIds.add(assetObj.SBQQ__QuoteLine__c);
            }
            if(String.isNotBlank(assetObj.Contract__c)){
                contractIds.add(assetObj.Contract__c);
            }
            if(String.isNotBlank(assetObj.AccountId)){
                accountIds.add(assetObj.AccountId);
            }
            
        }

        Map<Id,SBQQ__QuoteLine__c> quoteLines = new Map<Id,SBQQ__QuoteLine__c>([
            SELECT 
                Id,
                Name,
                SBQQ__Quote__c,
                SBQQ__Quote__r.SBQQ__Account__c,
                SBQQ__Product__c,
                SBQQ__Product__r.Entitlement_Type__c,
                SBQQ__ProductCode__c,
                SBQQ__CustomerPrice__c,
                SBQQ__Quantity__c
            FROM  SBQQ__QuoteLine__c
            WHERE Id IN: quoteLineIds
        ]);

        Map<Id,OrderItem> orderItemList = new Map<Id,OrderItem>([
            SELECT 
                Id,
                OrderId,
                OrderItemNumber,
                Product2Id,
                Product2.ProductCode,
                Product2.Entitlement_Type__c,
                Order.AccountId,
                Quantity
            FROM  OrderItem
            WHERE Id IN: orderProdIds
        ]);

        Map<Id,Product2> productList = new Map<Id,Product2>([
            SELECT 
                Id,
                ProductCode,
                Entitlement_Type__c
            FROM  Product2
            WHERE Id IN: productIds
        ]);

        Map<Id,Contract> contractList = new Map<Id,Contract>([
            SELECT 
                Id
            FROM  Contract
            WHERE Id IN: contractIds
        ]);

        Map<Id,Account> accountList = new Map<Id,Account>([
            SELECT 
                Id
            FROM  Account
            WHERE Id IN: accountIds
        ]);

        //Asset latestAsset = [Select Id, Name From Asset ORDER BY Name desc limit 1];
        //Integer assetName = Integer.valueOf(latestAsset.Name);

        List<SBQQ__Subscription__c> newSubList = new List<SBQQ__Subscription__c>();


        for(Asset assetObj : (List<Asset>)assetList){
            System.debug('assetObj : '+ assetObj);
             
            SBQQ__QuoteLine__c quoteLineObj = String.isNotBlank(assetObj.SBQQ__QuoteLine__c) ?
                 quoteLines.get(assetObj.SBQQ__QuoteLine__c) : null;
            
            OrderItem orderItemObj = String.isNotBlank(assetObj.Order_Product_Id__c) ?
                orderItemList.get(assetObj.Order_Product_Id__c) : null; 
            
            Product2 productObj = String.isNotBlank(assetObj.Product2Id) ?
                productList.get(assetObj.Product2Id) : null; 

            Contract contractObj = String.isNotBlank(assetObj.Contract__c) ?
                contractList.get(assetObj.Contract__c) : null; 

            Account accountObj = String.isNotBlank(assetObj.AccountId) ?
                accountList.get(assetObj.AccountId) : null; 

            
            String productName;
            String entitlementType;
            
            Asset newAsset = new Asset();
           //newAsset = assetObj;
            //newAsset.Maint_End_Date__c = Date.newInstance(2099, 12, 31);
            //newAssetList.add(newAsset);
            
            
            if(assetObj.Quantity != null){
                newAsset.Quantity = assetObj.Quantity;
            }
            if(assetObj.SerialNumber != null){
                newAsset.SerialNumber = assetObj.SerialNumber;
            }
            if(String.isNotBlank(assetObj.TIMS_License__c)){
                newAsset.TIMS_License__c = assetObj.TIMS_License__c;
            }
            if(assetObj.Maint_Start_Date__c != null){
                newAsset.Maint_Start_Date__c = assetObj.Maint_Start_Date__c;
            }
            if(assetObj.Maint_End_Date__c != null){
                newAsset.Maint_End_Date__c = assetObj.Maint_End_Date__c;
            }
            if(assetObj.Oracle_Order__c != null){
                newAsset.Oracle_Order__c = assetObj.Oracle_Order__c;
            }
            String quoteId;
            String orderId;
            if(quoteLineObj != null){
                quoteId = quoteLineObj.SBQQ__Quote__c;
                newAsset.Name = quoteLineObj.Name;
                newAsset.SBQQ__QuoteLine__c = quoteLineObj.Id;
                newAsset.AccountId = quoteLineObj.SBQQ__Quote__r.SBQQ__Account__c;
                newAsset.Product2Id = quoteLineObj.SBQQ__Product__c;
                newAsset.Quantity = quoteLineObj.SBQQ__Quantity__c;
                //newAsset.Price = quoteLineObj.SBQQ__CustomerPrice__c;
                // newAsset.PurchaseDate = Date.today();
                //newAsset.Description = 'Allocated Spaces';
                productName = quoteLineObj.SBQQ__ProductCode__c;
                entitlementType = quoteLineObj.SBQQ__Product__r.Entitlement_Type__c;
                
            }else if(orderItemObj != null){
                orderId = orderItemObj.OrderId;
                newAsset.SBQQ__OrderProduct__c = orderItemObj.Id;
                newAsset.Name = String.valueOf(orderItemObj.OrderItemNumber);
                newAsset.AccountId = orderItemObj.Order.AccountId;
                newAsset.Product2Id = orderItemObj.Product2Id;
                newAsset.Quantity = orderItemObj.Quantity;
                //newAsset.Price = quoteLineObj.SBQQ__CustomerPrice__c;
               // newAsset.PurchaseDate = Date.today();
               productName = orderItemObj.Product2.ProductCode;
               entitlementType = orderItemObj.Product2.Entitlement_Type__c;
            }else{
                newAsset.Name = String.valueOf(Datetime.now().getTime());
                newAsset.AccountId = assetObj.AccountId;
                newAsset.Product2Id = assetObj.Product2Id;
                productName = productObj.ProductCode;
                entitlementType = productObj.Entitlement_Type__c;
            }
            newAsset.Status = 'Purchased';
            insert newAsset;
           
            // Subsctiption creation
            SBQQ__Subscription__c sub = new SBQQ__Subscription__c();
            sub.SBQQ__Account__c = newAsset.AccountId;
            if(String.isNotBlank(newAsset.SBQQ__QuoteLine__c)){
                sub.SBQQ__QuoteLine__c = newAsset.SBQQ__QuoteLine__c;
            }
            if( String.isNotBlank(newAsset.SBQQ__OrderProduct__c)){ 
                sub.SBQQ__OrderProduct__c = newAsset.SBQQ__OrderProduct__c;
            }
            sub.SBQQ__Quantity__c = newAsset.Quantity;
            sub.SBQQ__Product__c = newAsset.Product2Id;
            if(String.isNotBlank(assetObj.Contract__c)){
                sub.SBQQ__Contract__c = assetObj.Contract__c;
            }else{
                Contract contract = new Contract();
                contract.AccountId = newAsset.AccountId;
                if(String.isNotBlank(quoteId))
                    contract.SBQQ__Quote__c = quoteId;
                contract.Status = 'Draft';
                contract.ContractTerm = 12;
                contract.StartDate = newAsset.Maint_Start_Date__c;
                if(String.isNotBlank(orderId))
                    contract.SBQQ__Order__c = orderId;
                insert contract;
                sub.SBQQ__Contract__c = contract.Id;
            }
            sub.SBQQ__SubscriptionStartDate__c = newAsset.Maint_Start_Date__c;
            sub.SBQQ__SubscriptionEndDate__c = newAsset.Maint_End_Date__c;
            sub.Primary_Asset__c = newAsset.Id;
            insert sub;

            // Create Entitlement
            Entitlement entitlement = new Entitlement();  
            entitlement.Name = 'Entitlement-CPQ-'+ productName +'-'+DateTime.now();
            entitlement.AccountId = newAsset.AccountId;
            entitlement.Version_Number__c = 1.0; 
            entitlement.Subscription__c = sub.Id;
            entitlement.Quantity__c = newAsset.Quantity;
            if(!ALLOWED_PRODUCT_TYPES.contains(entitlementType)){
               entitlementType = PRODUCT_TYPE_PRIMARY;                                                     
            }
            entitlement.StartDate = newAsset.Maint_Start_Date__c;
            entitlement.EndDate = Date.newInstance(2099, 12, 31);
            insert entitlement;

            sub.Entitlement_ID__c = entitlement.Id;
            update sub;

            //newSubList.add(sub);

            /*
            newAsset.Product2Id = oi.Product2Id;
            newAsset.Quantity = 2;
            newAsset.Price = 300;
            newAsset.PurchaseDate = Date.today();
            newAsset.Status = 'Purchased';
            newAsset.Description = 'Allocated Spaces';
            newAsset.Name = 'Membership Inclusive Training';
            newAsset.SBQQ__OrderProduct__c = oi.Id;
            newAsset.SBQQ__QuoteLine__c = ql.id;
            insert a;   
            */    
            newAssetList.add(newAsset);
        }
        if(!newAssetList.isEmpty()){
            //insert newAssetList;
            res.put('assetList', newAssetList);
        }
        return JSON.serialize(res);
    }

    @Auraenabled
    public static String saveSub(List<sObject> subList){   
        System.debug('subList : '+ subList);
        String PRODUCT_TYPE_PRIMARY = 'Primary';
        String PRODUCT_TYPE_ADDON = 'Add-on';
        String PRODUCT_TYPE_SUPPORT = 'Support';
        Set<String> ALLOWED_PRODUCT_TYPES = new Set<String>{PRODUCT_TYPE_PRIMARY, PRODUCT_TYPE_ADDON, PRODUCT_TYPE_SUPPORT};
        String channelPlatform = SBEntitlementConstants.ENTITLEMENT_CHANNEL_PLATFORM_CPQ;
        Map<String,Object> res = new Map<String,Object>();
        res.put('status', true);
        List<Sobject> newSubList = new List<Sobject>();
        List<String> quoteLineIds = new List<String>();
        List<String> orderProdIds = new List<String>();
        List<String> productIds = new List<String>();
        List<String> contractIds = new List<String>();
        List<String> accountIds = new List<String>();

        for(SBQQ__Subscription__c subObj : (List<SBQQ__Subscription__c>)subList){
            System.debug('subObj : '+ subObj);
            if(String.isNotBlank(subObj.SBQQ__OrderProduct__c)){
                orderProdIds.add(subObj.SBQQ__OrderProduct__c);
            }
            if(String.isNotBlank(subObj.SBQQ__Product__c)){
                productIds.add(subObj.SBQQ__Product__c);
            }
            if(String.isNotBlank(subObj.SBQQ__QuoteLine__c)){
                quoteLineIds.add(subObj.SBQQ__QuoteLine__c);
            }
            if(String.isNotBlank(subObj.SBQQ__Contract__c)){
                contractIds.add(subObj.SBQQ__Contract__c);
            }
            if(String.isNotBlank(subObj.SBQQ__Account__c)){
                accountIds.add(subObj.SBQQ__Account__c);
            }
        }

        Map<Id,SBQQ__QuoteLine__c> quoteLines = new Map<Id,SBQQ__QuoteLine__c>([
            SELECT 
                Id,
                Name,
                SBQQ__Quote__c,
                SBQQ__Quote__r.SBQQ__Account__c,
                SBQQ__Product__c,
                SBQQ__Product__r.Entitlement_Type__c,
                SBQQ__ProductCode__c,
                SBQQ__CustomerPrice__c,
                SBQQ__Quantity__c
            FROM  SBQQ__QuoteLine__c
            WHERE Id IN: quoteLineIds
        ]);

        Map<Id,OrderItem> orderItemList = new Map<Id,OrderItem>([
            SELECT 
                Id,
                OrderItemNumber,
                Product2Id,
                Product2.ProductCode,
                Product2.Entitlement_Type__c,
                Order.AccountId,
                Quantity
            FROM  OrderItem
            WHERE Id IN: orderProdIds
        ]);

        Map<Id,Product2> productList = new Map<Id,Product2>([
            SELECT 
                Id,
                ProductCode,
                Entitlement_Type__c
            FROM  Product2
            WHERE Id IN: productIds
        ]);

        Map<Id,Contract> contractList = new Map<Id,Contract>([
            SELECT 
                Id
            FROM  Contract
            WHERE Id IN: contractIds
        ]);

        Map<Id,Account> accountList = new Map<Id,Account>([
            SELECT 
                Id
            FROM  Account
            WHERE Id IN: accountIds
        ]);


        for(SBQQ__Subscription__c subObj : (List<SBQQ__Subscription__c>)subList){
            System.debug('subObj : '+ subObj);
             
            SBQQ__QuoteLine__c quoteLineObj = String.isNotBlank(subObj.SBQQ__QuoteLine__c) ?
                 quoteLines.get(subObj.SBQQ__QuoteLine__c) : null;
            
            OrderItem orderItemObj = String.isNotBlank(subObj.SBQQ__OrderProduct__c) ?
                orderItemList.get(subObj.SBQQ__OrderProduct__c) : null; 
            
            Product2 productObj = String.isNotBlank(subObj.SBQQ__Product__c) ?
                productList.get(subObj.SBQQ__Product__c) : null; 

            Contract contractObj = String.isNotBlank(subObj.SBQQ__Contract__c) ?
                contractList.get(subObj.SBQQ__Contract__c) : null; 

            Account accountObj = String.isNotBlank(subObj.SBQQ__Account__c) ?
                accountList.get(subObj.SBQQ__Account__c) : null; 
            
            
            
            String productName;
            String entitlementType;

            SBQQ__Subscription__c newSub = new SBQQ__Subscription__c();
            
            if(subObj.SBQQ__Quantity__c != null){
                newSub.SBQQ__Quantity__c = subObj.SBQQ__Quantity__c;
            }
            if(subObj.SBQQ__SubscriptionStartDate__c != null){
                newSub.SBQQ__SubscriptionStartDate__c = subObj.SBQQ__SubscriptionStartDate__c;
            }
            if(subObj.SBQQ__SubscriptionEndDate__c != null){
                newSub.SBQQ__SubscriptionEndDate__c = subObj.SBQQ__SubscriptionEndDate__c;
            }

            if(quoteLineObj != null){
                newSub.SBQQ__QuoteLine__c = quoteLineObj.Id;
                newSub.SBQQ__Account__c = quoteLineObj.SBQQ__Quote__r.SBQQ__Account__c;
                newSub.SBQQ__Product__c = quoteLineObj.SBQQ__Product__c;
                newSub.SBQQ__Quantity__c = quoteLineObj.SBQQ__Quantity__c;
            
                productName = quoteLineObj.SBQQ__ProductCode__c;
                entitlementType = quoteLineObj.SBQQ__Product__r.Entitlement_Type__c;
                
            }else if(orderItemObj != null){
                newSub.SBQQ__OrderProduct__c = orderItemObj.Id;
                newSub.SBQQ__Account__c = orderItemObj.Order.AccountId;
                newSub.SBQQ__Product__c = orderItemObj.Product2Id;
                newSub.SBQQ__Quantity__c = orderItemObj.Quantity;
                
                productName = orderItemObj.Product2.ProductCode;
                entitlementType = orderItemObj.Product2.Entitlement_Type__c;
            }else{
                newSub.SBQQ__Account__c = subObj.SBQQ__Account__c;
                newSub.SBQQ__Product__c = subObj.SBQQ__Product__c;
                productName = productObj.ProductCode;
                entitlementType = productObj.Entitlement_Type__c;
            }
            if(String.isNotBlank(subObj.SBQQ__Contract__c)){
                newSub.SBQQ__Contract__c = subObj.SBQQ__Contract__c;
            }
            
            insert newSub;

            // Create Entitlement
            Entitlement entitlement = new Entitlement();  
            entitlement.Name = 'Entitlement-CPQ-'+ productName +'-'+DateTime.now();
            entitlement.AccountId = newSub.SBQQ__Account__c;
            entitlement.Version_Number__c = 1.0; 
            entitlement.Subscription__c = newSub.Id;
            entitlement.Quantity__c = newSub.SBQQ__Quantity__c;
            if(!ALLOWED_PRODUCT_TYPES.contains(entitlementType)){
                entitlementType = PRODUCT_TYPE_PRIMARY;                                                     
            }
            entitlement.StartDate = newSub.SBQQ__SubscriptionStartDate__c;
            entitlement.EndDate = Date.newInstance(2099, 12, 31);
            insert entitlement;

            newSub.Entitlement_ID__c = entitlement.Id;
            update newSub;
            newSubList.add(newSub);
        }
        if(!newSubList.isEmpty()){
            //insert newAssetList;
            res.put('subList', newSubList);
        }
        //insert newSubList;
        return JSON.serialize(res);
    }
}