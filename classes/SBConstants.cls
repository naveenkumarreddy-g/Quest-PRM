global class SBConstants {
    //Quote related constants
    global static final String QUOTE_TYPE_NEW = 'Quote';
    global static final String QUOTE_TYPE_AMENDMENT = 'Amendment';
    global static final String QUOTE_TYPE_RENEWAL = 'Renewal';

    global static final String QUOTE_LINE_ACTION_UPGRADE = 'Upgrade';
    global static final String QUOTE_LINE_ACTION_SWAP = 'Swap';
    global static final String QUOTE_LINE_ACTION_EXPAND = 'Expand Quantity';
    global static final String QUOTE_LINE_ACTION_DECREASE = 'Decrease Quantity';
    global static final String QUOTE_LINE_ACTION_CONVERT = 'Converted';
    global static final String QUOTE_LINE_ACTION_NEW = 'New';
    global static final String QUOTE_LINE_ACTION_RENEW = 'Renew';
    
    
    //Transaction Type related constants
    global static final String TRANSACTION_TYPE_CONVERT = 'Convert';
    global static final String TRANSACTION_TYPE_NEW = 'NEW';
    global static final String TRANSACTION_TYPE_AMENDMENT = 'Amend';
    global static final String TRANSACTION_TYPE_RENEWAL = 'Renew';
    
    //Product specific Constants
    
    //Entitlement Constants
    global static final String ENTITLEMENT_SUPPORT_TYPE_PREMIUM = 'Premium';
    global static final String ENTITLEMENT_SUPPORT_TYPE_BACKLINE = 'Premium Partner';
    
    //Asset Status
    global static final String ASSET_STATUS_UPGRADE = 'Upgraded';
    global static final String ASSET_STATUS_SWAP = 'Swapped';
    global static final String ASSET_STATUS_CANCEL = 'Cancelled';
    global static final String ASSET_STATUS_RENEW = 'Renewed';
    
    global final static String ASSET_MODULE_NAME = 'Asset Management';
    global final static String ASSET_MANAGER_GROUP = 'ASSET_MANAGER_GROUP';
    global final static String SUPPORT_TEAM_GROUP = 'SUPPORT_TEAM_GROUP';
    global final static String ASSET_RENEWAL_QUOTE_NOTIFICATION_TO_LIST = 'ASSET RENEWAL QUOTE NOTIFICATION TO LIST';
    global final static String ASSET_MANAGEMENT_RENEWAL_QUOTE_TEMP = 'Asset Management Renewal Quote Notification';
    
    //Auto Renewal Settings
    global final static String AUTO_RENEWAL_CUSTOM_METADATA_MODULE = 'AUTO RENEWAL';
    global final static String AUTO_RENEWAL_CRITERIA_DEFAULT = 'AUTO_RENEWAL_CRITERIA_DEFAULT';
    global final static String AUTO_RENEWAL_CRITERIA_DATE_RANGE = 'AUTO_RENEWAL_CRITERIA_DATE_RANGE';
    global final static String AUTO_RENEWAL_CRITERIA_QUOTE_STATUS = 'AUTO_RENEWAL_CRITERIA_QUOTE_STATUS';
    global final static String AUTO_RENEWAL_CRITERIA_OPTIONAL = 'AUTO_RENEWAL_CRITERIA_OPTIONAL';
    global final static String AUTO_RENEWAL_MAX_QUEUEABLE_JOB_COUNT = 'AUTO_RENEWAL_MAX_QUEUEABLE_JOB_COUNT';
    global final static String AUTO_RENEWAL_BATCH_SIZE_PER_QUEUED_JOB = 'AUTO_RENEWAL_BATCH_SIZE_PER_QUEUED_JOB';
    global final static String AUTO_RENEWAL_MAX_COUNT_PER_CHILD_BATCH = 'AUTO_RENEWAL_MAX_COUNT_PER_CHILD_BATCH';
    global final static String AUTO_RENEWAL_BATCH_JOB_LIMIT_RECORDS = 'AUTO_RENEWAL_BATCH_JOB_LIMIT_RECORDS';
    global final static String AUTO_RENEWAL_SERVICE = 'AUTO_RENEWAL_SERVICE';
    global final static String AUTO_RENEWAL_QUOTE_PO = 'AUTO_RENEWAL_QUOTE_PO';
    global final static String AUTO_RENEWAL_QUOTE_COMMENTS = 'AUTO_RENEWAL_QUOTE_COMMENTS';
    
    
    global final static String CHANNEL_TO_DIRECT_CRITERIA_DEFAULT = 'CHANNEL_TO_DIRECT_CRITERIA_DEFAULT';
    global final static String CHANNEL_TO_DIRECT_CRITERIA_DATE_RANGE = 'CHANNEL_TO_DIRECT_CRITERIA_DATE_RANGE';
    global final static String CHANNEL_TO_DIRECT_CRITERIA_QUOTE_STATUS = 'CHANNEL_TO_DIRECT_CRITERIA_QUOTE_STATUS';
    global final static String CHANNEL_TO_DIRECT_CRITERIA_OPTIONAL = 'CHANNEL_TO_DIRECT_CRITERIA_OPTIONAL';
    global final static String CHANNEL_TO_DIRECT_LIMIT_RECORDS = 'CHANNEL_TO_DIRECT_LIMIT_RECORDS';
    global final static String CHANNEL_TO_DIRECT_QUOTE_COMMENTS  = 'CHANNEL_TO_DIRECT_QUOTE_COMMENTS';
    global final static String CHANNEL_TO_DIRECT_QUOTE_EMAIL_RECEPIENTS  = 'CHANNEL_TO_DIRECT_QUOTE_EMAIL_RECEPIENTS';
    global final static String CHANNEL_TO_DIRECT_QUOTE_EMAIL_BODY  = 'CHANNEL_TO_DIRECT_QUOTE_EMAIL_BODY';
    global final static String CHANNEL_TO_DIRECT_QUOTE_PO_NUMBER  = 'CHANNEL_TO_DIRECT_QUOTE_PO_NUMBER';
    global final static String CHANNEL_TO_DIRECT_QUOTE_STATUS  = 'CHANNEL_TO_DIRECT_QUOTE_STATUS';
    global final static String CHANNEL_TO_DIRECT_QUOTE_SOURCE  = 'CHANNEL_TO_DIRECT_QUOTE_SOURCE';
    
    global final static String PRICE_APP_SYNC_CMD_MODULE = 'PRICING_APP_SYNC';
    
    global final static String PARTIAL_RENEWAL_PACK_LINES_SKU = 'PARTIAL RENEWAL PACK LINES SKU';
    global final static String PARTIAL_RENEWAL_PACK_MODULE_NAME = 'PARTIAL RENEWAL PACK';

    global final static String PAYMENT_GATEWAY_INC = 'CYBERSOURCE INC';
    global final static String PAYMENT_GATEWAY_BV = 'CYBERSOURCE BV';
    global final static String PAYMENT_GATEWAY_INC_PROFILE = 'NAM';
    global final static String PAYMENT_GATEWAY_BV_PROFILE = 'ROW';

    global final static String CARD_EXPIRATION_MODULE_NAME = 'CARD EXPIRATION DAYS';
    global final static String CARD_EXPIRATION_DAYS = 'CARD EXPIRATION DAYS';
    
    global final static String SUBSCRIPTION_STATUS_RENEWED = 'Renewed';
    global final static String SUBSCRIPTION_STATUS_CANCELLED_PREFIX = 'cancelled';
    
    //Oppty Splits / Forecast Groups
    global final static string BU_PlatformMgmt = 'Platform Management';
    global final static string BU_OneIdentity = 'Identity and Security Management';

    global final static string SPLIT_NONCORE = 'Non-Core';
    global final static string SPLIT_CORE = 'Core';

    global final static string SALES_CREDIT_CORE = 'Core';
    global final static string SALES_CREDIT_NONCORE = 'Non-Core';
    
    global final static string BusinessUnit_OneIdentity = 'One Identity';
    global final static string BusinessUnit_Quest = 'Quest';
    
    global final static String OrderTypeProfessionalService = 'Professional Service';

}