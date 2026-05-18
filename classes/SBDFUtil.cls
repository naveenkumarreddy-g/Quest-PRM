global class SBDFUtil {
    
    global static final String SBDF_MODULE = 'SBDATAFIX_MODULE';
    global static final String SBDF_NUMBER_OF_DAYS = 'SBDF_NUMBER_OF_DAYS';
    global static final String SBDF_MISSING_ENT_ADDITIONAL_CRITERIA = 'SBDF_MISSING_ENT_ADDITIONAL_CRITERIA';
    global static final String SBDF_EMAIL_RECIPIENT_LIST = 'SBDF_EMAIL_RECIPIENT_LIST';
    global final static String KEY_DATA_CORRECTION_MAP = 'DATA_CORRECTION_MAP';
    global final static String KEY_ORDERS = 'ORDERS';
    global final static String KEY_ENTITLEMENTS = 'ENTITLEMENTS';
    global final static String KEY_ORDER_ITEMS = 'ORDER_ITEMS';
    global final static String KEY_CONTRACT_MAP = 'CONTRACT_MAP';
    global final static String DATA_ISSUE_CATEGORY_ORDERS_WO_CONTRACT = 'Orders with no Contract';
    global final static String OBJECT_CONTRACT_NAME = 'Contract';
    global final static String DATA_ISSUE_CATEGORY_PENDING_ORDER_ACTIVATION = 'Pending Order Activation';
    global final static String OBJECT_ORDER_NAME = 'Order';
    global final static String DATA_ISSUE_CATEGORY_ORDERS_WO_ENTITLEMENTS = 'Orders with no Entitlements';
    global final static String DATA_ISSUE_CATEGORY_ENT_WO_ASSET_OR_SUBS = 'Entitlements without Asset or Subscription';
    global final static String OBJECT_ENTITLEMENT_NAME = 'Entitlement';
    global final static String SBDF_QUERY_LIMIT = 'SBDF_QUERY_LIMIT';

	//util method to populate the attribute values for eeach Data record
    global static SBDataMap getAttributes(String attrName, String attrType, String attrValue) {
        SBDataMap attr = new SBDataMap();
        attr.attributeName = attrName;
        attr.attributeType = attrType;
        attr.attributeValue = attrValue;
        return attr;
    }
    
    global static String getDateRangeForDataFix() {
        String lastNDays = SBSettingsHelper.fetchSBConstant(SBDF_MODULE).get(SBDF_NUMBER_OF_DAYS);
        if (String.isBlank(lastNDays)) {
            lastNDays = '90';
        }
		return lastNDays;        
    }
    
    /**
     * Get a Map of Reference_Object_Id__c and SB_Data_Correction__c based on the Category, Reference Object. 
     * @param Set<String> refObjIds Object Id
     * @param String dataIssueCategory
     * @param String objectName
     * @return Map<String, SB_Data_Correction__c>
     */
    global static Map<String, SB_Data_Correction__c> getDataCorrectionMap(Set<String> refObjIds, String dataIssueCategory, String objectName) {
        Map<String, SB_Data_Correction__c> dataCorrectionMap = new Map<String, SB_Data_Correction__c>();
        List<SB_Data_Correction__c> dataCorrections = [SELECT Id, Data_Fix_Category__c, Data_Fix_Retry_Count__c, Reference_Object_Id__c, Reference_Object_Name__c 
                                                       FROM SB_Data_Correction__c 
                                                       WHERE Reference_Object_Id__c =: refObjIds 
                                                       AND Data_Fix_Category__c =: dataIssueCategory
                                                       AND Reference_Object_Name__c =: objectName];
        
        for (SB_Data_Correction__c dataCorrection : dataCorrections) {
            dataCorrectionMap.put(dataCorrection.Reference_Object_Id__c, dataCorrection);
        }
        return dataCorrectionMap;
    }
    
    /**
     * Prepare Data Correction Obect based on Object and Data Category.
     * @param Map<String, SB_Data_Correction__c> dataCorrectionMap
     * @param List<SB_Data_Correction__c> updateDataCorrections
     * @param String refObjectId
     * @param String objectName
     * @param String dataCategory
     */
    global static void prepareDataCorrectionObject(Map<String, SB_Data_Correction__c> dataCorrectionMap, List<SB_Data_Correction__c> updateDataCorrections, String refObjectId, String objectName, String dataCategory) {
        SB_Data_Correction__c dataCorrection = dataCorrectionMap.get(refObjectId);
        if (null != dataCorrection) {
            dataCorrection.Data_Fix_Retry_Count__c++;
        } else {
            dataCorrection = new SB_Data_Correction__c();
            dataCorrection.Data_Fix_Category__c = dataCategory;
            dataCorrection.Reference_Object_Id__c = refObjectId;
            dataCorrection.Reference_Object_Name__c = objectName;
            dataCorrection.Data_Fix_Retry_Count__c = 1;
        }
        updateDataCorrections.add(dataCorrection);
    }
    
    public static Messaging.EmailFileAttachment prepareEmailAttachment(String fileName, String body) {
        System.debug(LoggingLevel.DEBUG, 'SBDFUtil:prepareEmailAttachment:fileName ' + fileName + '\nbody ' + body);
        Messaging.EmailFileAttachment csvAttachment = new Messaging.EmailFileAttachment();
        csvAttachment.setFileName(fileName);
        csvAttachment.setBody(Blob.valueOf(body));
        return csvAttachment;
    }

}