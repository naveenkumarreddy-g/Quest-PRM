global class SSConstants {
	global static final Integer SUCCESS = 200;
	global static final Integer ACCEPTED = 202;
    global static final Integer BAD_REQUEST = 400;
    global static final Integer NOT_FOUND = 404;
    global static final Integer INTERNAL_SERVER_ERROR = 500;
    
    global static final String SUCCESS_STRING = 'SUCCESS';
    global static final String ERROR_STRING = 'ERROR';
    
    
    global static final String INTERNAL_PLATFORM_SOURCE = 'Internal Eval Request Creation';//'Internal';
    
    global static final String STATUS_PROVISIONING_COMPLETED = 'Completed';
    
    global static final String EVAL_STATUS_IN_EVAL = 'In Eval';
    global static final String EVAL_STATUS_IN_PARTIAL_EVAL = 'In Partial Eval';
    global static final String EVAL_STATUS_IN_EXTN_REQUESTED = 'Eval Extn Requested';
    global static final String EVAL_STATUS_IN_EVAL_EXTN = 'In Eval Extn';
    global static final String EVAL_STATUS_OFFBOARDED_EXTN = 'Offboard Extension';
    
    
    global static final String CPQ_QUOTE_APPROVED = '2 - Approved by Mgmt';
    global static final String CPQ_QUOTE_PENDING_ORDER = '5 - Pending Order Creation';
    global static final List<String> OPEN_QUOTE_STATUSES = new List<String>{
        'Draft', '1- Waiting Mgmt Approval', '2 - Approved by Mgmt', 
            '3 - Sent to Customer', '4 - Received from Customer', '5 - Pending Order Creation'
    };
    
    //Quote related constants
    global static final String QUOTE_TYPE_NEW = 'Quote';
    global static final String QUOTE_TYPE_AMENDMENT = 'Amendment';
    global static final String QUOTE_TYPE_RENEWAL = 'Renewal';

    //Transaction Type related constants
    global static final String TRANSACTION_TYPE_CONVERT = 'Convert';
    global static final String TRANSACTION_TYPE_NEW = 'Buy';
    global static final String TRANSACTION_TYPE_AMENDMENT = 'Amend';
    global static final String TRANSACTION_TYPE_RENEWAL = 'Renew';
    
    global static final String CART_TYPE_NEW = 'NEW';
    global static final String CART_TYPE_AMEND = 'AMEND';
    global static final String CART_TYPE_RENEW = 'RENEW';
    
    
    //Cart Constants
    global static final String CART_QUOTE_TYPE_SS = 'SS Quote';
    global static final String CART_QUOTE_DEFAULT_TERM = 'Net 30';
    global static final String CART_QUOTE_DEFAULT_TERM_CC = 'Due on receipt ';
    global static final String CART_QUOTE_DEFAULT_STATUS = 'Approved';
    
}