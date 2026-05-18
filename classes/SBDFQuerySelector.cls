public class SBDFQuerySelector {
    
    private final static List<String> ORDER_STATUS = new List<String>{'10-Completed'};
    private final static String QUERY_LIMIT = SBSettingsHelper.fetchSBConstant(SBDFutil.SBDF_MODULE).get(SBDFutil.SBDF_QUERY_LIMIT);
    private final static String CREATED_DATE = SBSettingsHelper.fetchSBConstant(SBDFutil.SBDF_MODULE).get(SBDFutil.SBDF_QUERY_LIMIT);
    private static Integer noOfRecords = 0;
    private static Date createdDate =  Date.today();
    static {
        if (String.isNotBlank(QUERY_LIMIT)) {
            noOfRecords = Integer.valueOf(QUERY_LIMIT);
        }
        Integer noOfDays = Integer.valueOf(SBDFUtil.getDateRangeForDataFix());
        createdDate = Date.today().addDays(-noOfDays);
        
        System.debug(LoggingLevel.DEBUG, noOfDays + ' createdDate ' + createdDate);
    }
    public static List<Order> getPendingOrderActivationRecords() {
        String qSql = 'SELECT Id, OrderNumber, Type, Fulfillment_complete_flag__c,RecordTypeId, Status, CreatedDate FROM Order WHERE (Status =: ORDER_STATUS OR (Fulfillment_complete_flag__c = true AND Status =: ORDER_STATUS)) AND CreatedDate >= :createdDate ORDER BY CreatedDate DESC LIMIT ' + noOfRecords ;
        List<Order> orders = Database.query(qSql);
        return orders;
    }
    
    public static List<Order> getMissingEntitlementRecords() {
        
        String qSql = 'SELECT Id, OrderNumber, Type, CreatedDate, Status, (SELECT Id FROM Entitlements__r ) FROM Order WHERE Id NOT IN (SELECT Sales_Order__c FROM Entitlement WHERE Product__r.Exclude_From__c NOT IN (\'Entitlement\') AND Product__r.Tenant_Group__c !=null )  AND CreatedDate >= :createdDate ';
        String optionalCriteria = SBSettingsHelper.fetchSBConstant(SBDFutil.SBDF_MODULE).get(SBDFutil.SBDF_MISSING_ENT_ADDITIONAL_CRITERIA);
        if (String.isNotBlank(optionalCriteria)) {
            qSql += optionalCriteria;
        }

        qSql += ' LIMIT ' + noOfRecords;
        
        List<Order> orders = Database.query(qSql);
        return orders;
    }
    
    public static List<Entitlement> getMissingEntlmntAssetSubscrpAttachment() {
        String qSql = 'SELECT Id, Name, Sales_Order__r.Id, Sales_Order__r.OrderNumber, Sales_Order__r.Type, AssetId, Subscription__c, Product__r.ProductCode, Product__r.SBQQ__SubscriptionPricing__c, CreatedDate  FROM Entitlement WHERE Product__r.Exclude_From__c NOT IN (\'Entitlement\') AND Product__r.Tenant_Group__c !=null ';
        qSql += ' AND (AssetId = NULL OR Subscription__c = NULL)  AND CreatedDate >= :createdDate ORDER BY CreatedDate DESC LIMIT :noOfRecords';
        return Database.query(qSql);
    }
    
    public static List<OrderItem> getMissingContractRecords() {
        List<OrderItem> orderItemList = [SELECT ID, OrderId, Order.Id, Order.OrderNumber, Order.Status,
                                         Order.CreatedDate, Order.Order_Type__c, Order.Type,
                                         Order.SBQQ__Quote__r.SBQQ__MasterContract__c   
                                         FROM OrderItem 
                                         WHERE Order.Status = 'Activated' AND CreatedDate >= :createdDate   AND  
                                         ((Order.Type = 'New' and SBQQ__Subscription__c = '') OR 
                                          (Order.Type IN ('Amendment', 'Renewal'))) 
                                         ORDER BY CreatedDate desc limit :noOfRecords];
        return orderItemList;
    }
    
    public static List<Contract> getContractsByOrderIds(Set<String> orderIds) {
        return [SELECT Id, Name, SBQQ__Order__c FROM Contract WHERE SBQQ__Order__c =: orderIds];
    }

}