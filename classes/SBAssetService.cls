public without sharing class SBAssetService {
    
    public class AccountsFromHierarchyModel{
        public Set<String> accountIds {set; get;}
        public Set<String> lastLevelChildAccountIds {set; get;}
    }
    
    public static String getParentAccountId(String accountId){
        Account mainAcc = [SELECT Id, InSituCah__Ultimate_Parent__r.InSituCah__Account__c FROM Account WHERE Id =: accountId];
        String parentAccountId = '';
        if(String.isNotBlank(mainAcc.InSituCah__Ultimate_Parent__r.InSituCah__Account__c)){
            parentAccountId = mainAcc.InSituCah__Ultimate_Parent__r.InSituCah__Account__c;
        }
        if(String.isBlank(parentAccountId)){
            String queryString = 'SELECT parentId';
            Integer maxParentLevel = 5;
            String parentQueryString = 'parentId';
            for(Integer i=0; i<maxParentLevel; i++){
                parentQueryString = 'parent.'+parentQueryString;
                queryString += ','+parentQueryString;
            }
            queryString += ' FROM Account WHERE Id =: accountId LIMIT 1';
            Account account = Database.query(queryString);
            parentAccountId = accountId;
            if(account.parentId != null){
                parentAccountId = account.parentId;
            }
            if(account.parent.parentId != null){
                parentAccountId = account.parent.parentId;
            }
            if(account.parent.parent.parentId != null){
                parentAccountId = account.parent.parent.parentId;
            }
            if(account.parent.parent.parent.parentId != null){
                parentAccountId = account.parent.parent.parent.parentId;
            }
            if(account.parent.parent.parent.parent.parentId != null){
                parentAccountId = account.parent.parent.parent.parent.parentId;
            }
            if(account.parent.parent.parent.parent.parent.parentId != null){
                parentAccountId = account.parent.parent.parent.parent.parent.parent.parentId;
            }
        }
        System.debug('Parent Acc Id: '+parentAccountId);
        return parentAccountId;
    }
    
    public static AccountsFromHierarchyModel getAllAccountsFromHierarchy(String accountId,
                                      Boolean includeFromHierarchy){
        AccountsFromHierarchyModel model = new AccountsFromHierarchyModel();                                  
        model.accountIds = new Set<String>();
        model.lastLevelChildAccountIds = new Set<String>();                                  
        if(includeFromHierarchy){
            model.accountIds.add(getParentAccountId(accountId));
            Set<String> childAccs = new Set<String>();
            childAccs.addAll(model.accountIds);
            AccountsFromHierarchyModel accountInfo = getAllChildAccounts(model.accountIds, childAccs, 1);
            return accountInfo;
        }else{
            model.accountIds.add(accountId);
        }
        return model;                                  
    }
    
    public static AccountsFromHierarchyModel getAllChildAccounts(Set<String> accountIds, Set<String> childAccountIds, Integer level){
        AccountsFromHierarchyModel model = new AccountsFromHierarchyModel(); 
        model.accountIds = accountIds;
        model.lastLevelChildAccountIds = childAccountIds;      
        List<Account> accounts = [SELECT Id FROM Account WHERE parentId IN :childAccountIds];
        Set<String> childAccounts = new Set<String>();
        if(accounts != null && accounts.size() > 0){
            for(Integer i=0; i<accounts.size(); i++){
                childAccounts.add(accounts.get(i).Id);
            }
        }
        if(childAccounts.size() > 0 && level <= 10){
        	model.accountIds.addAll(childAccounts);
            model = getAllChildAccounts(model.accountIds, childAccounts, level + 1);
        }
        
        return model;
    }
    
    public static Set<String> getRelatedProductSKUs(Set<String> productSKUs, Set<String> newSKus){
        Set<String> newSkusFound = new Set<String>();
        List<Product2> childSupportProducts = [SELECT Id, Support_SKU__c, ProductCode FROM Product2 WHERE ProductCode IN :newSKus AND Support_SKU__c  != ''];
        for(Product2 prod: childSupportProducts){
            if(!productSKUs.contains(prod.Support_SKU__c)){
                newSkusFound.add(prod.Support_SKU__c);
            }
        }
        System.debug('ProductSKUs:' + productSKUs);
        System.debug('newSkusFound:' + newSkusFound);
        productSKUs.addAll(newSkusFound);
        if(newSKUsFound.size() > 0){
            productSKUs = getRelatedProductSKUs(productSKUs, newSKUsFound);
        }
        return productSKUs;
    }
    
    
    public static Set<String> getRelatedProductSKUsFromQuoteLines(String quoteId, Set<String> productSKUs, Set<String> newSKus){
        Set<String> newSkusFound = new Set<String>();
        List<SBQQ__QuoteLine__c> childQuoteLines = [SELECT Id, SBQQ__Product__c, SBQQ__Product__r.ProductCode, SBQQ__RequiredBy__c FROM SBQQ__QuoteLine__c 
                                                    WHERE SBQQ__RequiredBy__r.SBQQ__Product__r.ProductCode IN :newSKus AND SBQQ__Quote__c =: quoteId];
        for(SBQQ__QuoteLine__c child: childQuoteLines){
            if(!productSKUs.contains(child.SBQQ__Product__r.ProductCode)){
                newSkusFound.add(child.SBQQ__Product__r.ProductCode);
            }
        }
        System.debug('ProductSKUs QL:' + productSKUs);
        System.debug('newSkusFound QL:' + newSkusFound);
        productSKUs.addAll(newSkusFound);
        if(newSKUsFound.size() > 0){
            productSKUs = getRelatedProductSKUsFromQuoteLines(quoteId, productSKUs, newSKUsFound);
        }
        return productSKUs;
    }
    
    public static void subsumeAssets(String orderId){
        Order order = [SELECT Id, CreatedDate, OrderCreatedDate__c, SBQQ__Quote__c, Quote_Number__c, Sales_Rep__c  FROM Order WHERE Id =: orderId];
        List<OrderItem> orderItems = [SELECT Id, SBQQ__QuoteLine__c, SBQQ__QuoteLine__r.ELA_Subsumed_Asset_Ids__c FROM OrderItem WHERE OrderId =: order.Id];
        Set<String> assetIds = new Set<String>();
        for(OrderItem orderItem: orderItems){
            String subsumedAssets = orderItem.SBQQ__QuoteLine__r.ELA_Subsumed_Asset_Ids__c;
            if(String.isNotBlank(subsumedAssets)){
                List<String> sAssets = subsumedAssets.split(',');
                for(String sAsset: sAssets){
                    if(String.isNotBlank(sAsset)){
                        assetIds.add(sAsset.trim());
                    }
                }
            }
        }
        System.debug('SBAssetService: Subsume Assets: '+assetIds);
        List<Asset> assets = [SELECT Id, Status, SBQQ__SubscriptionQuoteLine__c, Audit__c, Audit_Comments__c,
                              Audit_Date__c, Auditor_Login__c, Product2Id, Product2.ProductCode, SBQQ__OrderProduct__r.OrderId,
                              SBQQ__OrderProduct__r.SBQQ__QuoteLine__r.SBQQ__Quote__c 
                              FROM Asset WHERE Id IN :assetIds];
        
        Map<String, Set<String>> orderToSKUs = new Map<String, Set<String>>();
        Map<String, String> orderToQuote = new Map<String, String>();
        Set<String> nullAssetIds = new Set<String>();
        for(Asset asset: assets){
            if(!orderToSKUs.containsKey(asset.SBQQ__OrderProduct__r.OrderId)){
                orderToSKUs.put(asset.SBQQ__OrderProduct__r.OrderId, new Set<String>());
            }
            orderToQuote.put(asset.SBQQ__OrderProduct__r.OrderId, asset.SBQQ__OrderProduct__r.SBQQ__QuoteLine__r.SBQQ__Quote__c);
            orderToSKUs.get(asset.SBQQ__OrderProduct__r.OrderId).add(asset.Product2.ProductCode);
            if(asset.SBQQ__OrderProduct__r.OrderId == null){
                nullAssetIds.add(asset.Id);
            }
        }
        
        // Parse through each order, get related prods and do the stuff
        
        Set<String> openQuotes = new Set<String>();
        List<String> OPEN_QUOTE_STATUSES = SSConstants.OPEN_QUOTE_STATUSES;
        
        for(String orderIdLocal: orderToSKUs.keySet()){
            
            //Store Related Subscriptions info along with parsing
            Set<String> subProdIds = new Set<String>();
            Set<String> subContracts = new Set<String>();
            Set<String> actualOppIds = new Set<String>();
            Set<String> renewedOppIds = new Set<String>();
            
            Set<String> assetProdIds = new Set<String>();
            
            Set<String> subSKUs = orderToSKUs.get(orderIdLocal);
        	System.debug('SBAssetService: OrderId: '+orderIdLocal);
            Set<String> finalSKUs = getRelatedProductSKUs(subSKUs, new Set<String>(subSKUs));
            Set<String> finalQLSKUs = getRelatedProductSKUsFromQuoteLines(orderToQuote.get(orderIdLocal), subSKUs, new Set<String>(subSKUs));
            finalSKUs.addAll(finalQLSKUs);
        	System.debug('SBAssetService: Subsume Asset Products: '+finalSKUs);
            String finalQuery = 'SELECT Id, Status, SBQQ__SubscriptionQuoteLine__c, Audit__c, Audit_Comments__c,'+
                              'Audit_Date__c, Auditor_Login__c, Product2Id, Product2.ProductCode, SBQQ__OrderProduct__r.OrderId,'+  
                                       'SBQQ__OrderProduct__r.Order.OpportunityId  FROM Asset WHERE Product2.ProductCode IN :finalSKUs';
            if(orderIdLocal != null){
                finalQuery += ' AND SBQQ__OrderProduct__r.OrderId = :orderIdLocal';
            }else{
                finalQuery += ' AND Id IN :nullAssetIds';
            }
            List<Asset> assetsLocal = Database.query(finalQuery);
            for(Asset asset: assetsLocal){
                assetProdIds.add(asset.Product2Id);
                asset.Status = 'ELA- Asset Subsumed';
                asset.Audit__c = true;
                asset.Audit_Comments__c = 'Asset was subsumed as a result of Quote: '+order.Quote_Number__c;
                asset.Audit_Date__c = order.OrderCreatedDate__c;
                asset.Auditor_Login__c = order.Sales_Rep__c;
                if(String.isNotBlank(asset.SBQQ__OrderProduct__r.Order.OpportunityId)){
                    actualOppIds.add(asset.SBQQ__OrderProduct__r.Order.OpportunityId);
                }
            }
            update assetsLocal;
            
            String subsQuery = 'SELECT Id, Primary_Asset__c, SBQQ__Product__c, SBQQ__Contract__c, SBQQ__Contract__r.SBQQ__Opportunity__c , SBQQ__Contract__r.SBQQ__RenewalOpportunity__c '+ 
                                                'FROM SBQQ__Subscription__c WHERE SBQQ__Product__r.ProductCode IN :finalSKUs';
            if(orderIdLocal != null){
                subsQuery += ' AND SBQQ__OrderProduct__r.OrderId = :orderIdLocal';
            }else{
                subsQuery += ' AND Primary_Asset__c IN :nullAssetIds';
            }
            List<SBQQ__Subscription__c> subs = Database.query(subsQuery);
            for(SBQQ__Subscription__c sub: subs){
                subProdIds.add(sub.SBQQ__Product__c);
                subContracts.add(sub.SBQQ__Contract__c);
                if(String.isNotBlank(sub.SBQQ__Contract__r.SBQQ__Opportunity__c)){
                    actualOppIds.add(sub.SBQQ__Contract__r.SBQQ__Opportunity__c);
                }
                if(String.isNotBlank(sub.SBQQ__Contract__r.SBQQ__RenewalOpportunity__c)){
                    renewedOppIds.add(sub.SBQQ__Contract__r.SBQQ__RenewalOpportunity__c);
                }
                sub.SBQQ__RenewalQuantity__c = 0;
            }
            
            List<Contract> subContractList = [SELECT Id, SBQQ__PreserveBundleStructureUponRenewals__c, 
                                              Renewal_Automation_Enabled__c FROM Contract WHERE Id IN :subContracts];
            for(Contract con: subContractList){
                con.SBQQ__PreserveBundleStructureUponRenewals__c = false;
                con.Renewal_Automation_Enabled__c = false;
            }
            System.debug('SBAssetService: Subsume sub  constracts: '+subContractList);
            update subContractList;
            
            System.debug('SBAssetService: Subsume Subs: '+subs);
            update subs;
            
            //Renewal Opportunities stuff
            List<SBQQ__Subscription__c> renewalSubs = [SELECT Id, SBQQ__Product__c, SBQQ__Contract__c, SBQQ__Contract__r.SBQQ__Opportunity__c 
                                                       FROM SBQQ__Subscription__c WHERE SBQQ__Product__c IN :subProdIds AND SBQQ__Contract__r.SBQQ__Opportunity__c IN :renewedOppIds];
            Set<String> renewalSubProdIds = new Set<String>();
            Set<String> renewalSubContracts = new Set<String>();
            for(SBQQ__Subscription__c sub: renewalSubs){
                renewalSubProdIds.add(sub.SBQQ__Product__c);
                renewalSubContracts.add(sub.SBQQ__Contract__c);
                sub.SBQQ__RenewalQuantity__c = 0;
            }
            update renewalSubs;
            
            List<SBQQ__QuoteLine__c> openQuoteLines = [SELECT Id, SBQQ__Quote__c, SBQQ__Quote__r.SBQQ__Opportunity2__c FROM SBQQ__QuoteLine__c 
                                                       WHERE (SBQQ__Quote__r.SBQQ__Opportunity2__c IN :renewedOppIds OR SBQQ__Quote__r.SBQQ__Opportunity2__c IN :actualOppIds)  
                                                       AND (SBQQ__Product__c IN :assetProdIds OR SBQQ__Product__c IN :subProdIds) AND 
                                                       SBQQ__Quote__r.SBQQ__Status__c IN :OPEN_QUOTE_STATUSES];
            for(SBQQ__QuoteLine__c openQuoteLine: openQuoteLines){
                openQuotes.add(openQuoteLine.SBQQ__Quote__c);
            }
            
        }
        
        List<SB_Constant__mdt> consts = [SELECT Id,DeveloperName, MasterLabel, Module_Name__c ,Value__c FROM SB_Constant__mdt WHERE MasterLabel = 'ELA_Asset_Subsume_Open_Quote_Noti_Emails'];
        String ccEmails = '';
        if(consts.size() > 0){
            ccEmails = consts.get(0).Value__c;
        }
        System.debug('SBAssetService: openQuotes: '+openQuotes);
        //Send mail for these open Quotes - need to review and fix
        List<SBQQ__Quote__c> quotes = [SELECT Id, Name, Sales_Rep_Email__c, SBQQ__SalesRep__c FROM SBQQ__Quote__c WHERE Id IN :openQuotes];
        for(SBQQ__Quote__c quote: quotes){
            List<EmailTemplate> emailTemplates = SBEmailService.getEmailTemplatesByName('ELA Asset Subsume Open Quote');
            if (!emailTemplates.isEmpty()) {
                SBEmailModel emailModel = new SBEmailModel();
                emailModel.objectId = quote.SBQQ__SalesRep__c;
                emailModel.whatId = quote.Id;
                emailModel.subject = 'ELA Asset Subsume - Open Quote Notification';
                emailModel.toAddress = quote.Sales_Rep_Email__c;
                if(String.isNotBlank(ccEmails)){
                    emailModel.ccAddress = ccEmails;
                }
                
                String body = emailTemplates.get(0).HtmlValue;
                String quoteName = '';
                if(String.isNotBlank(quote.Name)){
                    quoteName = '<a style="color: #016A9C;text-decoration: none" href="'+SSUtil.getSObjectUrl(quote.Id)+'" target="_blank">'+quote.Name+'</a>';
                }
                body = body.replaceAll('\\{!SBQQ__Quote__r.Name\\}', quoteName);
                
                String subsumedQuoteName = '';
                if(String.isNotBlank(order.Quote_Number__c)){
                    subsumedQuoteName = '<a style="color: #016A9C;text-decoration: none" href="'+SSUtil.getSObjectUrl(order.SBQQ__Quote__c)+'" target="_blank">'+order.Quote_Number__c+'</a>';
                }
                body = body.replaceAll('\\{!ELA_SUBSUMED_ASSET_QUOTE\\}', subsumedQuoteName);
                
                emailModel.emailBody = body;
                System.debug('SBAssetService: Email Template Id: ' + emailTemplates.get(0).Id);
                Organization org = [select IsSandbox from Organization where Id = :UserInfo.getOrganizationId()];
                
                try {
                    SBEmailService.sendEmailWithBody(emailModel);
                } catch(Exception e) {
                    
                }
            }
        }
    }
}