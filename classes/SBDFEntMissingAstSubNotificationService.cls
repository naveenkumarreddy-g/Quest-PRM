global class SBDFEntMissingAstSubNotificationService implements ISBDFEmailNotificationService {

    
    global static Object prepareData() {
        Messaging.EmailFileAttachment csvAttachment = null;
        
        Map<String, Object> dataMap = SBDFHelper.getEntWithoutAssetOrSubDataToProcess();
        Map<String, SB_Data_Correction__c> dataCorrectionMap;
        String header = 'Entitlement Id, Order Id, OrderNumber, Created Date, Type, Retry Count \n';
        String body = header;
        if (null != dataMap) {
            List<Entitlement> entitlements = (List<Entitlement>) dataMap.get(SBDFUtil.KEY_ENTITLEMENTS);
            dataCorrectionMap = (Map<String, SB_Data_Correction__c>) dataMap.get(SBDFUtil.KEY_DATA_CORRECTION_MAP);
            
            for (Entitlement entitlement : entitlements) {
                
                System.debug(',' + entitlement.Id + ',' + entitlement.Name + ',' + entitlement.Product__r.ProductCode);
                
                Decimal dataFixRetryCount = 0;
                SB_Data_Correction__c dataCorrection = dataCorrectionMap.get(entitlement.Id);
                if (null != dataCorrection && null != dataCorrection.Data_Fix_Retry_Count__c) {
                    dataFixRetryCount = dataCorrection.Data_Fix_Retry_Count__c;
                }
                
                String recordString = entitlement.Id + ',' + entitlement.Sales_Order__r.Id + ',' + entitlement.Sales_Order__r.OrderNumber + ',' + entitlement.CreatedDate + ',' + entitlement.Sales_Order__r.Type + ',' + dataFixRetryCount + '\n';
                body += recordString;
            }
            System.debug('SBDFEntMissingAstSubNotificationService:prepareData:body ' + body);
            
            String fileName= 'Missing Entitlement Asset Subscription.csv';
            csvAttachment = SBDFUtil.prepareEmailAttachment(fileName, body);
        }
        return csvAttachment;
    }
    

    /*global static Object  prepareData() {
        Messaging.EmailFileAttachment csvAttachment = null;
        
        Map<String, Object> dataMap = SBDFHelper.getEntWithoutAssetOrSubDataToProcess();
        Map<String, SB_Data_Correction__c> dataCorrectionMap;
        String header = 'Entitlement Id, Order Id, OrderNumber, Created Date, Type, Retry Count \n';
        List<SBDFExcelDataModal> entitlementWrpList = new List<SBDFExcelDataModal>();
        if (null != dataMap) {
            List<Entitlement> entitlements = (List<Entitlement>) dataMap.get(SBDFUtil.KEY_ENTITLEMENTS);
            dataCorrectionMap = (Map<String, SB_Data_Correction__c>) dataMap.get(SBDFUtil.KEY_DATA_CORRECTION_MAP);
            for (Entitlement entitlement : entitlements) {
                
                System.debug(',' + entitlement.Id + ',' + entitlement.Name + ',' + entitlement.Product__r.ProductCode);
                
                Decimal dataFixRetryCount = 0;
                SB_Data_Correction__c dataCorrection = dataCorrectionMap.get(entitlement.Id);
                if (null != dataCorrection && null != dataCorrection.Data_Fix_Retry_Count__c) {
                    dataFixRetryCount = dataCorrection.Data_Fix_Retry_Count__c;
                }

                SBDFExcelDataModal entitlementWrpObj = new SBDFExcelDataModal();
                entitlementWrpObj.recordId = entitlement.Id;
                entitlementWrpObj.orderId = entitlement.Sales_Order__r.Id;
                entitlementWrpObj.orderNumber = entitlement.Sales_Order__r.OrderNumber;
                entitlementWrpObj.createddate = entitlement.CreatedDate.format();
                entitlementWrpObj.retryCount = dataFixRetryCount;
                entitlementWrpObj.orderType = entitlement.Sales_Order__r.Type;
                entitlementWrpList.add(entitlementWrpObj);

            }
            System.debug('SBDFEntMissingAstSubNotificationService:prepareData:entitlementWrpList ' + entitlementWrpList);
        }
        return entitlementWrpList;
    }*/
}