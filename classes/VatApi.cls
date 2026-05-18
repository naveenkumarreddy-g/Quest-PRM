/**
 * Vat Api
 *
 * @author Cory Caines <cory.caines@quest.com>
 */

public class VatApi {

	/**
	 * Test Flags
	 */
	public static Boolean TEST_ENABLED = false;
	public static Boolean TEST_SUCCESS = true;

	/**
	 * Dev Responses
	 */
	public Boolean devSuccess = true;
	public Map<String, String> devResponses = new Map<String, String>{
		'success' => '{"VAT" : ["QQ123456789"], "statusCode":"200", "message": ""}',
		'fail'    => '{"VAT" : [], "statusCode":"400", "message": "There was an error"}'
	};


	/**
	 * Request / Response 
	 */
	public class RequestParams {
		public String AccountId {get; set;}
	}

	public class Request {
		public String endpoint;
		public String method;
		public RequestParams params {get; set;}
		public string body;
	}

	public class ResponseData {
		public List<String> VAT {get; set;}
		public Integer statusCode {get; set;}
		public String message {get; set;}
	}

	public class Response {
		public string raw;
		public Boolean success;
		public String error;
		public ResponseData data {get; set;}
	}

	public SObject settings;
	public String endpoint {get { return (String)this.settings.get('VAT_API_URL__c'); }}
	public String token {get { return (String)this.settings.get('VAT_API_TOKEN__c'); }}

	/**
	 * Constructor
	 */
	public VatApi() {

		// Set test flags
		if (VatApi.TEST_ENABLED){ this.devSuccess = VatApi.TEST_SUCCESS;}

		this.loadSettings();
	}	

	/**
	 * Get load the api settings
	 */
	public SObject loadSettings() {

		this.settings = (SObject) Credentials__c.getOrgDefaults();
		return this.settings;
	}

	/**
	 * Endpoint methods
	 */
	public Response getVatByQuoteId(Id quoteId) {
	//	List<SBQQ__Quote__c> quotes = [SELECT Id, Bill_To_Account__r.Siebel_Row_Id__c FROM SBQQ__Quote__c WHERE Id=:quoteId LIMIT 1];
		List<SBQQ__Quote__c> quotes = [SELECT Id, Bill_To_Account__r.SFDC_Account_ID__c FROM SBQQ__Quote__c WHERE Id=:quoteId LIMIT 1];
        if (quotes.size() == 1) {
			SBQQ__Quote__c quote = quotes[0];
			// get siebel row id
		/*	if (quote.Bill_To_Account__r != null && quote.Bill_To_Account__r.Siebel_Row_Id__c != null) {
				return this.getVatByAccountId(quote.Bill_To_Account__r.Siebel_Row_Id__c);
			}
		*/
            if (quote.Bill_To_Account__r != null && quote.Bill_To_Account__r.SFDC_Account_ID__c != null) {
				return this.getVatByAccountId(quote.Bill_To_Account__r.SFDC_Account_ID__c);
			}
		}

		return this.error('Unable to retrieve VAT information');
	}	

	public Response getVatByAccountId(String accountId) {

		Request req = new Request();
		req.method = 'POST';

		RequestParams params = new RequestParams();
		params.AccountId = accountId;
		req.params = params;

		return this.call(req);
	}


	private Response call(Request request) {
		HttpRequest httpRequest = this.buildRequest(request);

		HttpResponse httpRes;

		if (VatApi.TEST_ENABLED == false) {
			httpRes = this.invokeRequest(httpRequest);	
		} else {
			httpRes = new HttpResponse();
			httpRes.setStatusCode((this.devSuccess == true ? 200 : 500));
			httpRes.setBody((this.devSuccess == true ? this.devResponses.get('success') : this.devResponses.get('fail')));
		}

		return this.handleResponse(httpRes);
	}

	private Response error(String message) {
		Response res= new Response();
		res.success = false;
		res.error = message;
		return res;
	}

	private HttpRequest buildRequest(Request request) {

		HttpRequest req = new HttpRequest();
		req.setTimeout(120000);	
		req.setEndpoint((request.endpoint != null ? request.endpoint : this.endpoint));
		req.setMethod((request.method != null ? request.method : 'GET'));


		req.setHeader('Content-Type', 'application/json');
		req.setHeader('Accept', 'application/json');
		req.setHeader('X-ApiKey', this.token);
		req.setBody(JSON.serialize(request.params));

		System.debug(LoggingLevel.DEBUG, 'VatApi.buildRequest :: req =' + req);
		return req;
	}

	private HttpResponse invokeRequest(HttpRequest request) {

		Http httpProtocol = new Http();
		HttpResponse response = httpProtocol.send(request);
		return response;

	}

	private Response handleResponse (HttpResponse httpRes) {
		Response res = new Response();
		
		System.debug(LoggingLevel.DEBUG, 'VatApi.handleResponse :: httpRes =' + httpRes);
		System.debug(LoggingLevel.DEBUG, 'VatApi.handleResponse :: httpRes.code =' + httpRes.getStatusCode() + ' ::: ' + httpRes.getStatus());
		System.debug(LoggingLevel.DEBUG, 'VatApi.handleResponse :: httpRes.body =' + httpRes.getBody());

		String result = httpRes.getBody();
		Integer statusCode = httpRes.getStatusCode();

		res.raw = result;
		res.success = (statusCode == 200 ? true : false);

		ResponseData data = (ResponseData)JSON.deserialize(result, ResponseData.class);
		if (data.VAT == null || data.VAT.size() == 0 )
			res.success = false;

		res.data = data;

		return res;
	}


}