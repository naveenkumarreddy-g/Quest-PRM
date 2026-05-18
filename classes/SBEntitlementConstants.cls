global class SBEntitlementConstants {

    global final static String ENTITLEMENT_PRODUCT_SUPPORT = 'PREMIUM';
    global final static String ENTITLEMENT_CHANNEL_PLATFORM = 'MARKETPLACE';
    global final static String ENTITLEMENT_CHANNEL_PLATFORM_CPQ = 'CPQ';
    global final static String ENTITLEMENT_CHANNEL_PLATFORM_INTERNAL = 'INTERNAL';
    global final static String ENTITLEMENT_NAME_PREFIX = 'Entitlement-';
    
    global final static String ENTITLEMENT_EVENT_TYPE_NEW = 'NEW';
    global final static String ENTITLEMENT_EVENT_TYPE_TRIAL_EXTENSION = 'EXTEND';
    global final static String ENTITLEMENT_EVENT_TYPE_UPDATE = 'UPDATE';
    global final static String ENTITLEMENT_EVENT_TYPE_CONVERT = 'CONVERT';
    global final static String ENTITLEMENT_EVENT_TYPE_TRUEUP = 'TRUEUP';
    global final static String ENTITLEMENT_EVENT_TYPE_AMEND = 'AMEND';
    global final static String ENTITLEMENT_EVENT_TYPE_UPGRADE = 'UPGRADE';
    global final static String ENTITLEMENT_EVENT_TYPE_RENEWAL = 'RENEW';
    global final static String ENTITLEMENT_EVENT_TYPE_SUSPEND = 'SUSPEND';
    global final static String ENTITLEMENT_EVENT_TYPE_RESUME = 'RESUME';
    global final static String ENTITLEMENT_EVENT_TYPE_CANCEL = 'CANCEL';
    global final static String ENTITLEMENT_EVENT_TYPE_OFFBOARD = 'OFFBOARD';
    global final static String ENTITLEMENT_EVENT_TYPE_EXPIRED = 'EXPIRED';
    global final static String ENTITLEMENT_EVENT_TYPE_TRIAL = 'TRIAL';
    global final static String ENTITLEMENT_EVENT_TYPE_WELCOME_EMAIL = 'WELCOME_EMAIL';

    global final static String ENTITLEMENT_PRODUCT_TYPE_PRIMARY = 'PRIMARY';
    global final static String ENTITLEMENT_PRODUCT_TYPE_SUPPORT = 'SUPPORT';
    global final static String ENTITLEMENT_PRODUCT_TYPE_ADDON = 'ADD-ON';

    global final static String ENTITLEMENT_PICKLIST = 'Entitlement';
    global final static String ENTITLEMENT_SERIAL_NUMBER = 'Serial Number';
    global final static String ENTITLEMENT_TENANT_ID = 'Tenant Id';
    global final static String ENTITLEMENT_PROVISIONING = 'Provisioning';
    
    global final static String ENTITLEMENT_PROVISION_TYPE_MANUAL = 'Manual';

    global final static String ENTITLEMENT_SUBSCRIPTION_TYPE_ONETIME = 'One-Time';

    
    global final static String ENTITLEMENT_AMENDMENT_PREFIX = 'Amend/';
    global final static String ENTITLEMENT_AMENDMENT_OPPORTUNITY_STAGE = '';
    global final static String ENTITLEMENT_AMENDMENT_OPPORTUNITY_SUBTYPE = 'Marketplace';
    
    global final static String ENTITLEMENT_INVALID_SERIAL_NUMBER = 'Invalid Serial Number';
    global final static String ENTITLEMENT_TRIAL_SERVICE_TYPE = 'TrialConversion';
    global final static String ENTITLEMENT_BUY_SERVICE_TYPE = 'SubscriptionManagement';
    
    
    global static final String ENTITLEMENT_STATUS_ACTIVE = 'Active';
    global static final String ENTITLEMENT_STATUS_INACTIVE = 'Inactive';
    global static final String ENTITLEMENT_STATUS_EXPIRED = 'Expired';

    global static final String ENTITLEMENT_PREMIUM_SUPPORTTYPE = 'Premium';
    global static final String ENTITLEMENT_BACKLINE_SUPPORTTYPE = 'Premium Partner'; 
    
    global static final String ENTITLEMENT_SUPPORT_CHANNEL_PHONE = 'Phone Support';
    global static final String ENTITLEMENT_SUPPORT_CHANNEL_WEB = 'Web Support';
    
    
    global static final String ENTITLEMENT_FULFILLMENT_PENDING = 'Pending';  
    global static final String ENTITLEMENT_FULFILLMENT_AWAITING_TRUEUP = 'Awaiting Trueup';  
    global static final String ENTITLEMENT_FULFILLMENT_TRUEUP_REQUESTED = 'Trueup Requested';  
    
    global static final String ENTITLEMENT_SERVICE_URL = '/services/apexrest/api/v1/entitlement/';
    global static final String ORDER_SERVICE_URL = '/services/apexrest/api/v1/order/fulfilment/{orderId}';
    global static final String ORDER_SERVICE_URL_WELCOME_EMAIL = '/services/apexrest/api/v1/order/fulfilment/{orderId}?tims=false&notExcludedFrom=Provisioning';
    
    global static final String PROVISIONING_DEFAULT_SERVICE = 'SBProvisioningService';
    global final static String PROVISIONING_EVENT_TYPE_UPDATE = 'UPDATE';
    
    
    global final static String ENTITLEMENT_STATUS_COMPLETE = 'Completed';
    global final static String ENTITLEMENT_STATUS_PENDING = 'Pending';
    global final static String ENTITLEMENT_STATUS_REQUESTED = 'Request Sent';
    global final static String ENTITLEMENT_STATUS_FAILED = 'Failed';
    global final static String ENTITLEMENT_STATUS_CANCELLED = 'Cancelled';
    global final static String ENTITLEMENT_STATUS_OFFBOARDED = 'Offboarded';
    global final static String ENTITLEMENT_STATUS_SUSPENDED = 'Suspended';
    global final static String ENTITLEMENT_STATUS_RESUMED = 'Resumed';
    global final static String ENTITLEMENT_STATUS_EXTENSION_REQUESTED = 'Extension Requested';
    
    
    global final static String ORDER_STATUS_ACTIVATED = 'Activated';
    global final static String ORDER_ITEM_STATUS_COMPLETE = 'Complete';
    
}