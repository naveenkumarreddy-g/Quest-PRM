@RestResource(urlMapping='/api/v1/order/return/*')
global without sharing class SBReturnOrderAPI {
    
    @HttpPost
    global static void returnOrder(String objectId, Date returnDate) {
        RestResponse res = RestContext.response;
        if (res == null) {
            res = new RestResponse();
        }
        System.debug(LoggingLevel.DEBUG, 'SBReturnOrderAPI:returnOrder - objectId ' + objectId);
        System.debug(LoggingLevel.DEBUG, 'SBReturnOrderAPI:returnOrder - returnDate ' + returnDate);
        res.addHeader('Content-Type', 'application/json');
        String msg = '';
        if (null == returnDate) {
            returnDate = Date.today();
        }
        if (String.isNotBlank(objectId)) {
            Id objId = Id.valueOf(objectId);
            if(objId.getSobjectType() == Order.SObjectType)  {
                System.debug(LoggingLevel.DEBUG, 'SBReturnOrderAPI:returnOrder - Order ' + objectId);
            	SBRMAService.returnOrder(objectId, returnDate);    
            } 
            if(objId.getSobjectType() == Contract.SObjectType) {
                System.debug(LoggingLevel.DEBUG, 'SBReturnOrderAPI:returnOrder - contract ' + objectId);
                SBRMAService.returnOrderByContract(objectId, returnDate);
            }
            msg = 'RMA request has been processed successfully!';
        } else {
            msg = 'Object Id(Order/Contract) is Required';
            res.statusCode = 400; 
        }
        res.responseBody = Blob.valueOf(JSON.serialize(msg, true));
        
    }  

}