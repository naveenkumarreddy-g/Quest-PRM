global class SBDFMissingEntNotificationService implements ISBDFEmailNotificationService {

    
    global static Object prepareData() {
        Messaging.EmailFileAttachment csvAttachment = null;
        Map<String, Object> dataMap = SBDFHelper.getMissingEntDataToProcess();
        Map<String, SB_Data_Correction__c> dataCorrectionMap;
        if (null != dataMap) {
            List<Order> orders = (List<Order>) dataMap.get(SBDFUtil.KEY_ORDERS);
            dataCorrectionMap = (Map<String, SB_Data_Correction__c>) dataMap.get(SBDFUtil.KEY_DATA_CORRECTION_MAP);
            Set<String> orderIds =  new Set<String>();
            for (Order order: orders) {
                orderIds.add(order.Id);
            }
            
            String header = 'Salesforce Id, OrderNumber, Created Date, Status, Retry Count \n';
            String body = header ;
            for (Order order : orders) {
                Decimal dataFixRetryCount = 0;
                SB_Data_Correction__c dataCorrection = dataCorrectionMap.get(order.Id);
                if (null != dataCorrection && null != dataCorrection.Data_Fix_Retry_Count__c) {
                    dataFixRetryCount = dataCorrection.Data_Fix_Retry_Count__c;
                }
                String recordString = order.Id + ',' + order.OrderNumber + ',' + order.CreatedDate + ',' + order.Status + ',' + dataFixRetryCount + '\n';
                body += recordString;
            }
            System.debug('SBDFMissingEntNotificationServiceimplements:prepareData:body ' + body);
            
            String fileName= 'Missing Entitlements.csv';            
            csvAttachment = SBDFUtil.prepareEmailAttachment(fileName, body);
        }
        return csvAttachment;
    }
    

    /*
    global static Object prepareData() {
        Messaging.EmailFileAttachment csvAttachment = null;
        Map<String, Object> dataMap = SBDFHelper.getMissingEntDataToProcess();
        Map<String, SB_Data_Correction__c> dataCorrectionMap;
        List<SBDFExcelDataModal> orderWrpList = new List<SBDFExcelDataModal>();
        if (null != dataMap) {
            List<Order> orders = (List<Order>) dataMap.get(SBDFUtil.KEY_ORDERS);
            dataCorrectionMap = (Map<String, SB_Data_Correction__c>) dataMap.get(SBDFUtil.KEY_DATA_CORRECTION_MAP);
            Set<String> orderIds =  new Set<String>();
            for (Order order: orders) {
                orderIds.add(order.Id);
            }
            
            for (Order order : orders) {
                Decimal dataFixRetryCount = 0;
                SB_Data_Correction__c dataCorrection = dataCorrectionMap.get(order.Id);
                if (null != dataCorrection && null != dataCorrection.Data_Fix_Retry_Count__c) {
                    dataFixRetryCount = dataCorrection.Data_Fix_Retry_Count__c;
                }

                SBDFExcelDataModal orderWrpObj = new SBDFExcelDataModal();
                orderWrpObj.orderId = order.Id;
                orderWrpObj.orderNumber = order.OrderNumber;
                orderWrpObj.createddate = order.CreatedDate.format();
                orderWrpObj.retryCount = dataFixRetryCount;
                orderWrpObj.orderStatus = order.Status;
                orderWrpList.add(orderWrpObj);
            }
            System.debug('SBDFMissingEntNotificationServiceimplements:prepareData:orderWrpList ' + orderWrpList);
        }
        return orderWrpList;
    }
    */
    
}