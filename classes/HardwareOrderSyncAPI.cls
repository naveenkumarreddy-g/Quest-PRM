public class HardwareOrderSyncAPI {
    public Static final String SERVERURLNAME = 'HardwareOrderSync';
    
    @future(callout = true)
    public static void callHWOrderSyncAPI(String orderId) {        
        String ePoint = Test.isRunningTest() ?'http://HardwareOrderAPI.com/' :ServerUrl__c.getValues(SERVERURLNAME).ServerUrl__c;
        System.debug('HardwareOrderSyncAPI:callHWOrderSyncAPI:ePoint   '+ ePoint);
        String requestBody =  prepareRequest(orderId);
        System.debug('HardwareOrderSyncAPI:callHWOrderSyncAPI:requestBody   '+ requestBody);
        HttpResponse response = callBhoomiAPI ('POST',requestBody,ePoint);  
        // Parse the JSON response
        if(response.getStatusCode() != 201 && response.getStatusCode() != 200) {
            //Log the failed response
            System.debug('The status code returned was not expected: ' + response.getStatusCode() + ' ' + response.getStatus());
        } else {
            System.debug('HardwareOrderSyncAPI:callHWOrderSyncAPI:response.getBody()'+response.getBody());
        }
    }  
    
    /**
* Helper Method to call Rest API 
* @return HttpResponse                
*/ 
    public static HttpResponse callBhoomiAPI (String requestMethod,String requestBody, String endPoint){
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        HttpResponse response = new HttpResponse();
        Integer timeout = 10000;
        try{
            request.setEndpoint(endPoint);  
            request.setMethod(requestMethod);
            if(ServerUrl__c.getValues(SERVERURLNAME).APIKey__c != null){
            	timeout = integer.valueOf(ServerUrl__c.getValues(SERVERURLNAME).APIKey__c);
            }
            request.setTimeout(timeout);
            request.setHeader('Content-Type', 'application/json');
           // request.setHeader('X-ApiKey', ServerUrl__c.getValues(SERVERURLNAME).APIKey__c);
            request.setBody(requestBody);    
            response = http.send(request);
            System.debug('response ' + response);
        } catch(CalloutException ex) {
            System.debug('Exception Calling the Order Payment Api ' + ex.getMessage());
            throw new SBException('Call Out Exception');
        }
        return response;
    }
    
    public static String prepareRequest(String orderId){
        List<OrderItem> hardwareItems = [SELECT ID,Hardware_Serial_Number__c,HardwareShipDate__c FROM OrderItem WHERE OrderId =: orderId AND Hardware_Fulfillment_Required__c = true];
        String requestBody = '';
        String hwItemReq = '';
        requestBody += '{';
        requestBody += '"Order": {';
        requestBody += '"Id":"'+orderId+'",';
        requestBody += '"OrderItems": [';
        for(OrderItem oi: hardwareItems){
            hwItemReq += '{';
            hwItemReq += '"Id":"' +oi.Id+'",';
            hwItemReq += '"ShipDate":"' +oi.HardwareShipDate__c+'"';
            hwItemReq += '},';
        } 
        hwItemReq = hwItemReq.removeEnd(',');
        requestBody += hwItemReq;
        requestBody += ']}}';
        System.debug('HardwareOrderSyncAPI:prepareRequest:requestBody'+ requestBody);         
        return requestBody;
    }
    
}