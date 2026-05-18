public without sharing  class BillPlanUpdateAPI {
	public Static final String SERVERURLNAME = 'BillPlan_Update_API';
	
	@future(callout = true)
	public static void callBillPlanUpdateAPI(String billPlanId, Integer quantity, String orderNum, String orderItemNum, String orgId) {
		String baseUrl = Test.isRunningTest() ?'http://BillPlanUpdateAPI.com/' :ServerUrl__c.getValues(SERVERURLNAME).ServerUrl__c;
		String ePoint = baseUrl + 'api/oracle/billingplan';
		System.debug('BillPlanUpdateAPI:callBillPlanUpdateAPI:ePoint   '+ ePoint);
		String requestBody =  prepareRequest(billPlanId, quantity, orderNum, orderItemNum, orgId);
		System.debug('BillPlanUpdateAPI:callBillPlanUpdateAPI:requestBody   '+ requestBody);
		HttpResponse response = callAPI ('PATCH',requestBody,ePoint);  
		// Parse the JSON response
		if(response.getStatusCode() != 201 && response.getStatusCode() != 200) {
			//Log the failed response
			System.debug('The status code returned was not expected: ' + response.getStatusCode() + ' ' + response.getStatus());
		} else {
			System.debug('BillPlanUpdateAPI:callBillPlanUpdateAPI:response.getBody()'+response.getBody());
		}
	}  
	
	/**
	* Helper Method to call Rest API 
	* @return HttpResponse                
	*/ 
	public static HttpResponse callAPI (String requestMethod,String requestBody, String endPoint){
		Http http = new Http();
		HttpRequest request = new HttpRequest();
		HttpResponse response = new HttpResponse();
		try{
			request.setEndpoint(endPoint);  
			request.setMethod(requestMethod);
			request.setHeader('Content-Type', 'application/json');
			request.setHeader('X-ApiKey', ServerUrl__c.getValues(SERVERURLNAME).APIKey__c);
			request.setBody(requestBody);    
			response = http.send(request);
			System.debug('response ' + response);
		} catch(CalloutException ex) {
			System.debug('Exception Calling the BillPlan Api ' + ex.getMessage());
			throw new SBException('Call Out Exception');
		}
		return response;
	}
	
	public static String prepareRequest(String billPlanId, Decimal quantity, String orderNum, String orderItemNum, String orgId){
		String requestBody = '';
		requestBody += '{';
		requestBody += '"PlanId":"'+billPlanId+'",';
		requestBody += '"Quantity":'+ quantity+',';
		requestBody += '"OrderNumber":"'+orderNum+'",';
		requestBody += '"OrderItemNumber":"'+orderItemNum+'",';
		requestBody += '"OrgId":"'+orgId+'"';
		requestBody += '}';
		System.debug('BillPlanUpdateAPI:prepareRequest:requestBody'+ requestBody);         
		return requestBody;
	}
}