public class QuoteLineAssetConfigController {
    public QuoteLineAssetConfigController() {}

    @AuraEnabled
    public static SBQQ__QuoteLine__c getData(String id){
        
        System.debug('Id = ' + id);

        return [SELECT Id, Name, SBQQ__Product__c,  Quote_Line_Type__c, Product_Type2__c, Renewed_Asset__c, Asset__c, SBQQ__RenewedSubscription__c
                FROM SBQQ__QuoteLine__c
                WHERE Id=:id LIMIT 1];

    }

    @AuraEnabled
    public static boolean removeRenewedAsset(String id){
        
        System.debug('Id = ' + id);

        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.Id = id;
        ql.Asset__c = null;

        try {
            update ql;
            return true;
        } catch (DMLException ex) {
            System.debug('QuoteLineAssetConfigController.removeAsset :: ex = ' + ex.getMessage());
            return false;
        }

    }

    @AuraEnabled
    public static List<Asset> loadAssetList(String quoteId, String accountId, String quoteLineId, String productId){

        try {
            // include list
            Set<Id> productIds = new Set<Id>();

            // Get list of products that support the current line
            Map<Id, Product2> supportedByProducts = new Map<Id, Product2>([SELECT Id FROM Product2 WHERE SBQQ__RenewalProduct__c =:productId]);
            System.debug('supportedByProducts size = '+supportedByProducts.size());
            if (!supportedByProducts.isEmpty())
                productIds.addAll(supportedByProducts.keySet());

                System.debug(LoggingLevel.DEBUG, 'QuoteLineAssetConfigController.loadAssetList :: supportedByProducts = ' + supportedByProducts);
            

            // expand supported by products to include the extra configured support products.


            // Get asset list
            System.debug(productIds);
           List<Asset> result =  [SELECT Id, Name, Status, ProductCode, Maint_Curr_Start_Date__c, Maint_End_Date__c, Maint_Start_Date__c, Quote__c, Original_License_Order__c,
                                    (SELECT Id, Name, Status__c, SBQQ__StartDate__c, SBQQ__EndDate__c  FROM Subscriptions__r ORDER BY SBQQ__EndDate__c DESC LIMIT 10)
                                    FROM Asset
                                    WHERE AccountId = :accountId
                                    AND Product2Id IN :productIds
                                    ORDER BY Maint_End_Date__c DESC
                                    LIMIT 1000];

            System.debug(LoggingLevel.DEBUG, 'QuoteLineAssetConfigController.loadAssetList :: result = ' + result);
            return result;


        } catch (Exception e) {
            System.debug('Error: '+e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
    }

    
    @AuraEnabled
    public static boolean saveAsset(string quoteLineId, string assetId){
        try {

            SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
            ql.Id = quoteLineId;
            ql.Asset__c = assetId;

            update ql;
            return true;

        } catch (Exception e) {
            System.debug(LoggingLevel.DEBUG, 'QuoteLineAssetConfigController.saveAsset :: ex = '+ e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
    }


}