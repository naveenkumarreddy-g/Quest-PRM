/**
 * Global Constants
 * CRC: TODO this should be moved to custom metadata or custom settings
 */
public class GlobalConstant {

	public static final string OPP_STAGE_CLOSED_WON = '07 - Won & Submitted';
	public static final string OPP_STAGE_BOOKED = '08 - Closed-Won';

	public static final Decimal QUOTE_CURRENT_VERSION = Q2C_Settings__c.getOrgDefaults().Current_Quote_Version__c;

	public static final string QUOTE_STATUS_PENDING_ORDER ='5 - Pending Order Creation';
	public static final string QUOTE_STATUS_CREATED_ORDER ='6 - Created Order';
	public static final string QUOTE_STATUS_CANCELED ='7 - Cancelled';
	public static final string QUOTE_STATUS_UNDER_REVIEW ='9 - Under OM Review';
	public static final string QUOTE_STATUS_APPROVED_BY_MNGMT ='2 - Approved by Mgmt';

	public static final string ORDER_RT_SHO = 'SHO';
	public static final string ORDER_RT_HYBRID = 'Hybrid';
	public static final string ORDER_RT_PSO = 'PSO Detail';
	public static final string ORDER_RT = 'Order';
	
	public static final string ORDER_TYPE_SAAS = 'SAAS Only';
	public static final string ORDER_TYPE_SHO = 'SHO';
	public static final string ORDER_TYPE_SUB = 'Subscription Only';
	public static final String ORDER_TYPE_PROF_SERVICE='Professional Service';
	public static final String ORDER_TYPE_LICENSE='License';
	public static final string ORDER_TYPE_HYBRID = 'Hybrid';


	public static final Set<String> ORDER_TYPES_SAAS_HYBRID_SUB = new Set<String>{
		ORDER_TYPE_SAAS, ORDER_TYPE_SHO, ORDER_TYPE_SUB, ORDER_TYPE_HYBRID
	};


	public static final string QUOTE_LINE_TYPE_SAAS = 'SAAS Software';
	public static final string QUOTE_LINE_TYPE_LICENSE_SUB = 'OnPremise Subscription';
	public static final String PRODUCT_TYPE_SAAS='SAAS';
	public static final String PRODUCT_TYPE_LICENSESUB='LICENSE SUB';

	public static final string ORDER_STATUS_DRAFT='Draft';
	public static final string ORDER_STATUS_OPEN ='Open';
	public static final string ORDER_STATUS_ACTIVATED ='Activated';
	public static final string ORDER_STATUS_COMPLIANCE_HOLD ='Compliance Hold';
	public static final string ORDER_STATUS_COMPLIANCE_PASSED ='Compliance Passed';
	public static final string ORDER_STATUS_SUBMIT_TO_ORACLE='4-Submit to Oracle';
	public static final string ORDER_STATUS_PROF_SERV_APPROVED ='1-Prof. Services Approved';
	public static final string ORDER_STATUS_COMPLIANCE_OVERRIDE='Compliance Override';
	public static final string ORDER_STATUS_COMPLIANCE_FAILED ='Compliance Failed';
	public static final string ORDER_STATUS_RECEIVED_BY_OP = '1-Received by O.P.';
	public static final string ORDER_STATUS_COMPLETED = '10-Completed';
	public static final string ORDER_STATUS_CANCELLED = '11-Cancelled';
	public static final String ORDER_STATUS_NO_CREDIT_CARD_ON_FILE = 'Pending Credit Card Details';
	public static final String ORDER_STATUS_READY_FOR_FULFILLMENT = 'Ready for Fulfillment';
	public static final String ORDER_STATUS_FULFILLMENT_IN_PROGRESS = 'Fulfillment in Progress';
	public static final String ORDER_STATUS_FULFILLMENT_COMPLETED = 'Fulfillment Completed';
	public static final String ORDER_STATUS_FULFILLMENT_FAILED = 'Fulfillment Failed';
	public static final String ORDER_STATUS_SUBMISSION_REQUESTED = 'Submission Requested';
	public static final String ORDER_STATUS_SUBMISSION_COMPLETED = 'Submission Completed';
	public static final String ORDER_STATUS_PENDING_HARDWARE_FULFILLMENT = 'Pending Hardware Fulfillment';

	public static String PAYMENT_METHOD_CREDIT_CARD = 'Credit Card';
	public static String INVOICE_GROUPING = 'Invoice Group ID';

	public static String INVOICE_RUN_STATUS = 'Pending Billing';


	public static final Set<String> ORDER_SHO_SKU_TYPES = new Set<String>{'SAAS', 'Subscription'};

	public static final string OPP_STAGE_CANCELED = 'Closed Lost';
	public static final string OPP_FORECAST_CANCELED = 'Omitted';

	public static final string GROUP_PSO='PSO_Ops';


	public static final String DEFAULT_ORACLE_ORDER_TYPE='US - Standard Order';

	public static final String TENANT_GROUP_TIMS = 'TIMS';
	
	public static final String ORDER_CANCELLATION = 'ORDER_CANCELLATION';
	public static final String ORDER_CANCELLATION_REASON = 'ORDER_CANCELLATION_REASON';
	public static final String ORDER_CANCELLATION_TYPES_FOR_KESTREL = 'ORDER_CANCELLATION_TYPES_FOR_KESTREL';
	public static final String ORDER_CANCELLED_STATUS = 'ORDER_CANCELLED_STATUS';
	public static final String VALID_ORDER_STATUS_FOR_ACTIVATION = 'VALID_ORDER_STATUS_FOR_ACTIVATION';
	
	public static final String SS_TRIAL_API = 'SS_TRIAL_API';
	public static final String DEFAULT_ACCOUNT_NAME = 'DEFAULT_ACCOUNT_NAME';

}