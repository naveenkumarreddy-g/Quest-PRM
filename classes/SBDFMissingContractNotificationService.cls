global class SBDFMissingContractNotificationService implements ISBDFEmailNotificationService {
    
    
    global static Object prepareData() {
        Messaging.EmailFileAttachment csvAttachment = null;
        List<OrderItem> orderItems = SBDFQuerySelector.getMissingContractRecords();
        Map<String, Object> dataMap = SBDFHelper.getContractDataToProcess();
        Map<String, SB_Data_Correction__c> dataCorrectionMap;
        if (null != dataMap) {
            
            List<OrderItem> orderItemList = (List<OrderItem>) dataMap.get(SBDFUtil.KEY_ORDER_ITEMS);
            
            dataCorrectionMap = (Map<String, SB_Data_Correction__c>) dataMap.get(SBDFUtil.KEY_DATA_CORRECTION_MAP);
            
            Map<Id, Contract> contractsMap = (Map<Id, Contract>) dataMap.get(SBDFUtil.KEY_CONTRACT_MAP);
            Map<String, OrderItem> orderWithoutContractMap = new Map<String, OrderItem>();
            
            String header = 'Salesforce Id, OrderNumber, Created Date, Status, Retry Count \n';
            String body = header ;
            for (OrderItem ordItem: orderItems) {
                if (!contractsMap.containsKey(ordItem.Order.Id)) {
                    if (!orderWithoutContractMap.containsKey(ordItem.Order.Id)) {
                        orderWithoutContractMap.put(ordItem.Order.Id, ordItem);
                        Decimal dataFixRetryCount = 0;
                        SB_Data_Correction__c dataCorrection = dataCorrectionMap.get(ordItem.Order.Id);
                        if (null != dataCorrection && null != dataCorrection.Data_Fix_Retry_Count__c) {
                            dataFixRetryCount = dataCorrection.Data_Fix_Retry_Count__c;
                        }
                        String recordString = ordItem.Order.Id + ',' + ordItem.Order.OrderNumber + ',' + ordItem.Order.CreatedDate + ',' + ordItem.Order.Status + ',' + dataFixRetryCount + '\n';
                        body += recordString;
                    }
                }
            }
            
            System.debug('SBDFMissingContractNotificationService:prepareData:body ' + body);
            String fileName = 'Missing Contracts.csv';
            csvAttachment = SBDFUtil.prepareEmailAttachment(fileName, body);
        }
        return csvAttachment;
    }
    

    /*
    global static Object prepareData() {
        Messaging.EmailFileAttachment csvAttachment = null;
        Map<String, Object> dataMap = SBDFHelper.getContractDataToProcess();
        Map<String, SB_Data_Correction__c> dataCorrectionMap;
        List<SBDFExcelDataModal> orderWrpList = new List<SBDFExcelDataModal>();
        if (null != dataMap) {
            
            List<OrderItem> orderItems = (List<OrderItem>) dataMap.get(SBDFUtil.KEY_ORDER_ITEMS);
            
            dataCorrectionMap = (Map<String, SB_Data_Correction__c>) dataMap.get(SBDFUtil.KEY_DATA_CORRECTION_MAP);
            
            Map<Id, Contract> contractsMap = (Map<Id, Contract>) dataMap.get(SBDFUtil.KEY_CONTRACT_MAP);
            Map<String, OrderItem> orderWithoutContractMap = new Map<String, OrderItem>();
            
            for (OrderItem ordItem: orderItems) {
                if (!contractsMap.containsKey(ordItem.Order.Id)) {
                    if (!orderWithoutContractMap.containsKey(ordItem.Order.Id)) {
                        orderWithoutContractMap.put(ordItem.Order.Id, ordItem);
                        Decimal dataFixRetryCount = 0;
                        SB_Data_Correction__c dataCorrection = dataCorrectionMap.get(ordItem.Order.Id);
                        if (null != dataCorrection && null != dataCorrection.Data_Fix_Retry_Count__c) {
                            dataFixRetryCount = dataCorrection.Data_Fix_Retry_Count__c;
                        }

                        SBDFExcelDataModal orderWrpObj = new SBDFExcelDataModal();
                        orderWrpObj.orderId = ordItem.Order.Id;
                        orderWrpObj.orderNumber = ordItem.Order.OrderNumber;
                        orderWrpObj.createddate = ordItem.Order.CreatedDate.format();
                        orderWrpObj.retryCount = dataFixRetryCount;
                        orderWrpObj.orderStatus = ordItem.Order.Status;
                        orderWrpList.add(orderWrpObj);
                    }
                }
            }
            
            System.debug('SBDFMissingContractNotificationService:prepareData:orderWrpList ' + orderWrpList);
        }
        return orderWrpList;
    }
    */

}