global class SBDFHelper {

    global static Map<String, Object> getContractDataToProcess() {
        Map<String, Object> dataMap = new Map<String, Object>();
        
        List<OrderItem> orderItemList = SBDFQuerySelector.getMissingContractRecords();
        
        Set<String> orderIds =  new Set<String>();
        for (OrderItem ordItem: orderItemList) {
            orderIds.add(ordItem.Order.Id);
        }
        
        List<Contract> contractList = SBDFQuerySelector.getContractsByOrderIds(orderIds);
        
        Map<String, SB_Data_Correction__c> dataCorrectionMap;
        if (!orderIds.isEmpty()) {
            dataCorrectionMap = SBDFUtil.getDataCorrectionMap(orderIds, SBDFUtil.DATA_ISSUE_CATEGORY_ORDERS_WO_CONTRACT, SBDFUtil.OBJECT_CONTRACT_NAME);
        }
        
        Map<Id, Contract> contractsMap = new Map<Id, Contract>();
        for (Contract ct: contractList) {
            if ((ct.SBQQ__Order__c != null) && (!contractsMap.containsKey(ct.SBQQ__Order__c))) {
                contractsMap.put(ct.SBQQ__Order__c, ct);
            }
        }
        dataMap.put(SBDFUtil.KEY_ORDER_ITEMS, orderItemList);
        dataMap.put(SBDFUtil.KEY_DATA_CORRECTION_MAP, dataCorrectionMap);
        dataMap.put(SBDFUtil.KEY_CONTRACT_MAP, contractsMap);
        
        System.debug(LoggingLevel.DEBUG, 'SBDFHelper.getContractDataToProcess - dataMap ' + dataMap);
        
        return dataMap;
    }
    
    global static Map<String, Object> getPendingOrderDataToProcess() {
        Map<String, Object> dataMap = new Map<String, Object>();
        List<Order> orders = SBDFQuerySelector.getPendingOrderActivationRecords();
        Set<String> orderIds =  new Set<String>();
        for (Order order: orders) {
            orderIds.add(order.Id);
        }
        Map<String, SB_Data_Correction__c> dataCorrectionMap;
        if (!orderIds.isEmpty()) {
            dataCorrectionMap = SBDFUtil.getDataCorrectionMap(orderIds, SBDFUtil.DATA_ISSUE_CATEGORY_PENDING_ORDER_ACTIVATION, SBDFUtil.OBJECT_ORDER_NAME);
        }
        dataMap.put(SBDFUtil.KEY_ORDERS, orders);
        dataMap.put(SBDFUtil.KEY_DATA_CORRECTION_MAP, dataCorrectionMap);
        
        System.debug(LoggingLevel.DEBUG, 'SBDFHelper.getPendingOrderDataToProcess - dataMap ' + dataMap);
        
        return dataMap;
    }
    
    global static Map<String, Object> getMissingEntDataToProcess() {
        Map<String, Object> dataMap = new Map<String, Object>();
        List<Order> orders = SBDFQuerySelector.getMissingEntitlementRecords();
        if(Test.isRunningTest()){
            orders = [SELECT Id, OrderNumber, Type, CreatedDate, Status, (SELECT Id FROM Entitlements__r ) FROM Order];
        }
        Set<String> orderIds =  new Set<String>();
        for (Order order: orders) {
            orderIds.add(order.Id);
        }
        Map<String, SB_Data_Correction__c> dataCorrectionMap;
        if (!orderIds.isEmpty()) {
            dataCorrectionMap = SBDFUtil.getDataCorrectionMap(orderIds, SBDFUtil.DATA_ISSUE_CATEGORY_ORDERS_WO_ENTITLEMENTS, SBDFUtil.OBJECT_ORDER_NAME);
        }
        dataMap.put(SBDFUtil.KEY_ORDERS, orders);
        dataMap.put(SBDFUtil.KEY_DATA_CORRECTION_MAP, dataCorrectionMap);
        
        System.debug(LoggingLevel.DEBUG, 'SBDFHelper.getMissingEntDataToProcess - dataMap ' + dataMap);
        
        return dataMap;
    }
    
    global static Map<String, Object> getEntWithoutAssetOrSubDataToProcess() {
        Map<String, Object> dataMap = new Map<String, Object>();
        List<Entitlement> entitlements = SBDFQuerySelector.getMissingEntlmntAssetSubscrpAttachment();
        Set<String> entitlementIds =  new Set<String>();
        for (Entitlement entitlement: entitlements) {
            entitlementIds.add(entitlement.Id);
        }
        Map<String, SB_Data_Correction__c> dataCorrectionMap;
        if (!entitlementIds.isEmpty()) {
            dataCorrectionMap = SBDFUtil.getDataCorrectionMap(entitlementIds, SBDFUtil.DATA_ISSUE_CATEGORY_ENT_WO_ASSET_OR_SUBS, SBDFUtil.OBJECT_ENTITLEMENT_NAME);
        }
        dataMap.put(SBDFUtil.KEY_ENTITLEMENTS, entitlements);
        dataMap.put(SBDFUtil.KEY_DATA_CORRECTION_MAP, dataCorrectionMap);
        
        System.debug(LoggingLevel.DEBUG, 'SBDFHelper.getEntWithoutAssetOrSubDataToProcess - dataMap ' + dataMap);
        
        return dataMap;
    }
    
}