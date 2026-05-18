/*
* Author: RafterOne 
* Description: Order Payment API from SFDC to Oracle
* Date: 20-Nov-2023
* Test Class: 
* */
     
public without sharing class SBOrderPaymentAPI {
    
    public Static final String SERVERURLNAME = 'Order_Payment_API';
    
    @future(callout = true)
    public static void callorderPaymentAPI(String orderNumber, Boolean autoPayment, String paymentMethodName, Integer orgId) {        
        String baseUrl = Test.isRunningTest() ?'http://OrderPaymentAPI.com/' :ServerUrl__c.getValues(SERVERURLNAME).ServerUrl__c;
        String ePoint = baseUrl + 'api/oracle/order/' + orderNumber;
        System.debug('SBOrderPaymentAPI:callorderPaymentAPI:ePoint   '+ ePoint);
        String requestBody =  prepareRequest(orderNumber, autoPayment, paymentMethodName, orgId);
        System.debug('SBOrderPaymentAPI:callorderPaymentAPI:requestBody   '+ requestBody);
        HttpResponse response = callAPI ('PUT',requestBody,ePoint);  
        // Parse the JSON response
        if(response.getStatusCode() != 201 && response.getStatusCode() != 200) {
            //Log the failed response
            System.debug('The status code returned was not expected: ' + response.getStatusCode() + ' ' + response.getStatus());
        } else {
            System.debug('SBOrderPaymentAPI:callorderPaymentAPI:response.getBody()'+response.getBody());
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
            System.debug('Exception Calling the Order Payment Api ' + ex.getMessage());
            throw new SBException('Call Out Exception');
        }
        return response;
    }
    
    public static String prepareRequest(String orderNumber, Boolean autoPayment, String paymentMethodName, Integer orgId){
        String requestBody = '';
        requestBody += '{';
        requestBody += '"OrderNumber":"'+orderNumber+'",';
        requestBody += '"AutoPayment":' +autoPayment+',';
        requestBody += '"PaymentMethod":"'+paymentMethodName+'",';
        requestBody += '"OrgId":'+ orgId;
        requestBody += '}';
        System.debug('SBOrderPaymentAPI:prepareRequest:requestBody'+ requestBody);         
        return requestBody;
    }
}