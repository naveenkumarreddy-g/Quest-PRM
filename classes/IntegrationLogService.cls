public inherited sharing class IntegrationLogService{
    @future
    public static void  createOrderIntegrationLogRecordAsync(
            String sOrderId,
            Integer statusCode,
            String sMessage,
            String sRequest,
            String sResponse,
            String sType,
            String sEndpoint,
            Boolean isInsert){
        Integration_Log__c  tempIntegrationDebugLog = new Integration_Log__c (
                Order__c = sOrderId,
                Status_Code__c = ''+statusCode,
                Message__c = sMessage,
                Request__c = sRequest,
                Response__c = sResponse,
                End_Point__c = sEndpoint,
                Type__c = sType
        );
        if(isInsert){
            insert tempIntegrationDebugLog;
        }

    }
    @future
    public static void  createIntegrationLogRecordAsync(String sContactId,
            String sQuoteId,
            String sQuoteDocId,
            String sAgreementId,
            String sAttachId,
            Integer statusCode,
            String sMessage,
            String sRequest,
            String sResponse,
            String sType,
            String sEndpoint,
            Boolean isInsert){
        Integration_Log__c  tempIntegrationDebugLog = new Integration_Log__c (
                Contact__c = sContactId,
                CPQ_Quote__c    = sQuoteId,
                Quote_Document__c = sQuoteDocId,
                Agreement__c =sAgreementId,
                Attachment_Id__c  = sAttachId,
                Status_Code__c = ''+statusCode,
                Message__c = sMessage,
                Request__c = sRequest,
                Response__c = sResponse,
                End_Point__c = sEndpoint,
                Type__c = sType
        );
        if(isInsert){
            insert tempIntegrationDebugLog;
        }

    }

    public static Integration_Log__c  createIntegrationLogRecord(String sContactId,
            String sQuoteId,
            String sQuoteDocId,
            String sAgreementId,
            String sAttachId,
            Integer statusCode,
            String sMessage,
            String sRequest,
            String sResponse,
            String sType,
            String sEndpoint,
            Boolean isInsert){
        Integration_Log__c  tempIntegrationDebugLog = new Integration_Log__c (
                Contact__c = sContactId,
                CPQ_Quote__c    = sQuoteId,
                Quote_Document__c = sQuoteDocId,
                Agreement__c =sAgreementId,
                Attachment_Id__c  = sAttachId,
                Status_Code__c = ''+statusCode,
                Message__c = sMessage,
                Request__c = sRequest,
                Response__c = sResponse,
                End_Point__c = sEndpoint,
                Type__c = sType
        );
        if(isInsert){
            insert tempIntegrationDebugLog;
        }
        return tempIntegrationDebugLog;
    }
    public static Integration_Log__c  createIntegrationLogRecordForAccount(String accountId,

            Integer statusCode,
            String sMessage,
            String sRequest,
            String sResponse,
            String sType,
            String sEndpoint,
            Boolean isInsert){
        Integration_Log__c  tempIntegrationDebugLog = new Integration_Log__c (
                Account__c = accountId,
                Status_Code__c = ''+statusCode,
                Message__c = sMessage,
                Request__c = sRequest,
                Response__c = sResponse,
                End_Point__c = sEndpoint,
                Type__c = sType
        );
        if(isInsert){
            insert tempIntegrationDebugLog;
        }
        return tempIntegrationDebugLog;
    }
    public static Integration_Log__c  createIntegrationLogRecordForOrder(String orderId,

            Integer statusCode,
            String sMessage,
            String sRequest,
            String sResponse,
            String sType,
            String sEndpoint,
            Boolean isInsert){
        Integration_Log__c  tempIntegrationDebugLog = new Integration_Log__c (
                Order__c = orderId,
                Status_Code__c = ''+statusCode,
                Message__c = sMessage,
                Request__c = sRequest,
                Response__c = sResponse,
                End_Point__c = sEndpoint,
                Type__c = sType
        );
        if(isInsert){
            insert tempIntegrationDebugLog;
        }
        return tempIntegrationDebugLog;
    }

    /**
     * @description future method to create a integration log record.  currently supports
     *              Case, Support_Product__c, and Support_Product_Attribute__c objects
     * @params objectId
     *         statusCode
     *         message
     *         request
     *         response
     *         logType
     *         endpoint
     *         isInsert
     * @return none
     * ** this code is used all over but future can't call future, so rather then rewriting everything else, redirecting this.
     **/
    public static void  createIntegrationLogRecordAsync(Id objectId, Integer statusCode, String message,String request,
                                                        String response, String logType,String endpoint, Boolean isInsert,
                                                      String additionalInfo) {
		if (system.isFuture())
        {
            System.debug(statusCode);
            System.debug(message);
            System.debug(additionalInfo);
            createIntegrationLogRecord(objectId, statusCode, message, request, response, logType, endpoint, isInsert, additionalInfo);
        } else {
            createIntegrationLogRecordFuture(objectId, statusCode, message, request, response, logType, endpoint, isInsert, additionalInfo);
        }
    }

    @future
    public static void  createIntegrationLogRecordFuture(Id objectId, Integer statusCode, String message,String request,
                                                        String response, String logType,String endpoint, Boolean isInsert,
                                                      String additionalInfo) {
        System.debug(statusCode);
        System.debug(message);
        System.debug(additionalInfo);
        createIntegrationLogRecord(objectId, statusCode, message, request, response, logType, endpoint, isInsert, additionalInfo);
	}
    
    public static Integration_Log__c createIntegrationLogRecord(Id objectId, Integer statusCode, String message,String request,
                                                        String response, String logType,String endpoint, Boolean isInsert,
                                                               String additionalInfo) {
        
        string thisMsg = message;
        string thisAddtlInfo = additionalInfo;

        Integration_Log__c  log = new Integration_Log__c (
            Status_Code__c = String.valueOf(statusCode),
            Request__c = request,
            Response__c = response,
            End_Point__c = endpoint,
            Type__c = logType
        );

        if(String.isBlank(String.valueOf(objectId))) {
            thisMsg += ' Invalid sObjectId ' + objectId;
        }
        else {
            Schema.SObjectType objectType = objectId.getSobjectType();

            // set the right lookup based on the object type of the passed in Id
            if(objectType == Schema.Case.getSObjectType()) {
                log.Case__c = objectId;
            }
            else if(objectType == Schema.Support_Product__c.getSObjectType()) {
                log.SCP_Support_Product__c = objectId;
            }
            else if(objectType == Schema.Support_Product_Attribute__c.getSObjectType()) {
                log.SCP_Support_Product_Attribute__c = objectId;
            }
            else if(objectType == Schema.Knowledge__kav.getSObjectType()) {
                log.Knowledge__c = objectId;
            }
            else {
                thisMsg += ' Invalid sObjectId ' + objectId;
            }
        }
        
        //BKFX-5768 message is too long, failing to capture entitlement check failures
        if (thisMsg.length() > 255)
        {
            thisAddtlInfo = thisMsg + '\r\n\r\n' + thisAddtlInfo;
            thisMsg = thisMsg.left(255);
        }
        log.Message__c = thisMsg;
        log.SCP_Additional_Info__c = thisAddtlInfo;

        if(isInsert){
            if (log.message__c.length() > 255)
            {
                log.SCP_Additional_Info__c = log.message__c + '\r\n\r\n' + log.SCP_Additional_Info__c;
                log.Message__c = log.Message__c.left(255);
            }

            insert log;
        }
        
        return log;
    }

}