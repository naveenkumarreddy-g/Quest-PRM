@isTest
public class IntegrationLogService_Test {

    @TestSetup
    static void makeData(){

        // Initialize Custom Settings
        Map<String,Trigger_Switch__c> triggerSwitchMap = new Map<String,Trigger_Switch__c>();
        // add in any specific triggers you want to override the default values for
        triggerSwitchMap.put('CaseTrigger',new Trigger_Switch__c(Name='CaseTrigger',Trigger_Function__c=false));
        triggerSwitchMap = SCP_TestDataFactory.createTriggerSwitches(triggerSwitchMap);

        List<Account> accounts = SCP_TestDataFactory.getAccounts('API Test', 1, true);
        Account acct = accounts[0];

        List<Contact> contacts = SCP_TestDataFactory.getContacts(acct.Id, 'API', 'Requestor', 'api.requestor@email.trash', '800111222', 1, true);
        Contact contact = contacts[0];

        // create support proudcts
        List<Support_Product__c> supportProducts = SCP_TestDataFactory.createSupportProducts();
        
        // create Atrribute
        Support_Product_Attribute__c attr = new Support_Product_Attribute__c();
        attr.Name = 'TEST-ATTRIBUTE-VERSION';
        attr.Type__c = SCP_CaseApiDomain.VERSION;
        attr.Active__c = true;
        attr.Commercial__c = true;
        attr.Siebel_Row_Id__c = 'SIEBEL' + String.valueOf(Integer.valueOf((Math.random()*1000)));
        attr.Licensing__c = true;
        attr.Support_Product__c = supportProducts[0].id;
        insert attr;

        // get any needed cases
        List<Case> cases = SCP_TestDataFactory.getTechnicalSupportCases(acct.Id, contact.Id, 'API Test Case', 'Test Case Created In API', 'en_US', 'web', 'Level 1', 1, true);

    }
    
    @IsTest
    static void testLog() {
		
		Integration_Log__c ret= IntegrationLogService.createIntegrationLogRecord(null, 
                                                         null, 
                                                         null, 
                                                         null, 
                                                         null, 
                                                         200, 
                                                         'Success', null, null, null, null, true);
		System.assert(ret != null,'Record created');
	}

    @IsTest
    static void createAccountIntegrationLogRecordAsync_Pass(){
        
        Account account = [SELECT Id FROM Account LIMIT 1];

        String requestUri = 'test.uri.test';
        Integer statusCode = 400;
        String errorMessage = 'Test error message';
        String responseBody = '{\"response\": \"response\"}';
        String requestBody = '{\"request\": \"request\"}';
        String logType = 'Quest API: Customer Support';

        Test.startTest();
            IntegrationLogService.createIntegrationLogRecordForAccount(String.valueOf(account.Id),statusCode,errorMessage,requestBody,responseBody,logType,requestURI, true);
        Test.stopTest();
        Integration_Log__c log = [SELECT Id,Status_Code__c,Message__c,Request__c,Response__c,End_Point__c,Type__c FROM Integration_Log__c WHERE Account__c = :account.Id];

        System.assertEquals(String.valueOf(statusCode), log.Status_Code__c, 'createAccountIntegrationLogRecordAsync_Pass - status code matches');
        System.assertEquals(errorMessage, log.Message__c, 'createAccountIntegrationLogRecordAsync_Pass - message matches');
        System.assertEquals(logType, log.Type__c, 'createAccountIntegrationLogRecordAsync_Pass - Type matches');
    }
    
    @IsTest
    static void createCaseIntegrationLogRecordAsync_Pass(){
        
        Case cse = [SELECT Id FROM Case LIMIT 1];

        String requestUri = 'test.uri.test';
        Integer statusCode = 400;
        String errorMessage = 'Test error message';
        String responseBody = '{\"response\": \"response\"}';
        String requestBody = '{\"request\": \"request\"}';
        String logType = 'Quest API: Customer Support';

        Test.startTest();
            IntegrationLogService.createIntegrationLogRecordFuture(cse.Id,statusCode,errorMessage,requestBody,responseBody,logType,requestURI, true, 'stack trace goes here');
        Test.stopTest();
        Integration_Log__c log = [SELECT Id,Status_Code__c,Message__c,Request__c,Response__c,End_Point__c,Type__c FROM Integration_Log__c WHERE Case__c = :cse.Id];

        System.assertEquals(String.valueOf(statusCode), log.Status_Code__c, 'createCaseIntegrationLogRecordAsync_Pass - status code matches');
        System.assertEquals(errorMessage, log.Message__c, 'createCaseIntegrationLogRecordAsync_Pass - message matches');
        System.assertEquals(logType, log.Type__c, 'createCaseIntegrationLogRecordAsync_Pass - Type matches');
    }

    @IsTest
    static void createSupportProductIntegrationLogRecordAsync_Pass(){
        
        Support_Product__c supportProduct = [SELECT Id FROM Support_Product__c LIMIT 1];
        String requestUri = 'test.uri.test';
        Integer statusCode = 400;
        String errorMessage = 'Test error message';
        String responseBody = '{\"response\": \"response\"}';
        String requestBody = '{\"request\": \"request\"}';
        String logType = 'Quest API: Customer Support';

        Test.startTest();
            IntegrationLogService.createIntegrationLogRecordFuture(supportProduct.Id,statusCode,errorMessage,requestBody,responseBody,logType,requestURI, true, 'stack trace goes here');
        Test.stopTest();
        Integration_Log__c log = [SELECT Id,Status_Code__c,Message__c,Request__c,Response__c,End_Point__c,Type__c FROM Integration_Log__c WHERE SCP_Support_Product__c = :supportProduct.Id];

        System.assertEquals(String.valueOf(statusCode), log.Status_Code__c, 'createSupportProductIntegrationLogRecordAsync_Pass - status code matches');
        System.assertEquals(errorMessage, log.Message__c, 'createSupportProductIntegrationLogRecordAsync_Pass - message matches');
        System.assertEquals(logType, log.Type__c, 'createSupportProductIntegrationLogRecordAsync_Pass - Type matches');
    }

    @IsTest
    static void createSupportProductAttributeIntegrationLogRecordAsync_Pass(){
        
        Support_Product_Attribute__c attribute = [SELECT Id FROM Support_Product_Attribute__c LIMIT 1];
        String requestUri = 'test.uri.test';
        Integer statusCode = 400;
        String errorMessage = 'Test error message';
        String responseBody = '{\"response\": \"response\"}';
        String requestBody = '{\"request\": \"request\"}';
        String logType = 'Quest API: Customer Support';

        Test.startTest();
            IntegrationLogService.createIntegrationLogRecordFuture(attribute.Id,statusCode,errorMessage,requestBody,responseBody,logType,requestURI, true, 'stack trace goes here');
        Test.stopTest();
        Integration_Log__c log = [SELECT Id,Status_Code__c,Message__c,Request__c,Response__c,End_Point__c,Type__c FROM Integration_Log__c WHERE SCP_Support_Product_Attribute__c = :attribute.Id];

        System.assertEquals(String.valueOf(statusCode), log.Status_Code__c, 'createSupportProductAttributeIntegrationLogRecordAsync_Pass - status code matches');
        System.assertEquals(errorMessage, log.Message__c, 'createSupportProductAttributeIntegrationLogRecordAsync_Pass - message matches');
        System.assertEquals(logType, log.Type__c, 'createSupportProductAttributeIntegrationLogRecordAsync_Pass - Type matches');
    }
    
    @IsTest
    static void createSupportProductAttributeIntegrationLogRecordAsync_NullSobjectId_Pass(){
        
        String requestUri = 'test.uri.test';
        Integer statusCode = 400;
        String errorMessage = 'Test error message';
        String responseBody = '{\"response\": \"response\"}';
        String requestBody = '{\"request\": \"request\"}';
        String logType = 'Quest API: Customer Support';

        Test.startTest();
            IntegrationLogService.createIntegrationLogRecordFuture(null,statusCode,errorMessage,requestBody,responseBody,logType,requestURI, true, 'stack trace goes here');
        Test.stopTest();
        Integration_Log__c log = [SELECT Id,Status_Code__c,Message__c,Request__c,Response__c,End_Point__c,Type__c FROM Integration_Log__c LIMIT 1];

        System.assertEquals(String.valueOf(statusCode), log.Status_Code__c, 'createSupportProductAttributeIntegrationLogRecordAsync_Pass - status code matches');
        System.assert(log.Message__c.startsWith(errorMessage), 'createSupportProductAttributeIntegrationLogRecordAsync_Pass - message matches');
        System.assertEquals(logType, log.Type__c, 'createSupportProductAttributeIntegrationLogRecordAsync_Pass - Type matches');
    }

    @IsTest
    static void createSupportProductAttributeIntegrationLogRecordAsync_InvalidSobject_Pass(){
        
        Account account = [SELECT Id FROM Account LIMIT 1];
        String requestUri = 'test.uri.test';
        Integer statusCode = 400;
        String errorMessage = 'Test error message';
        String responseBody = '{\"response\": \"response\"}';
        String requestBody = '{\"request\": \"request\"}';
        String logType = 'Quest API: Customer Support';

        Test.startTest();
            IntegrationLogService.createIntegrationLogRecordAsync(account.Id,statusCode,errorMessage,requestBody,responseBody,logType,requestURI, true, 'stack trace goes here');
        Test.stopTest();
        Integration_Log__c log = [SELECT Id,Status_Code__c,Message__c,Request__c,Response__c,End_Point__c,Type__c FROM Integration_Log__c LIMIT 1];

        System.assertEquals(String.valueOf(statusCode), log.Status_Code__c, 'createSupportProductAttributeIntegrationLogRecordAsync_Pass - status code matches');
        System.assert(log.Message__c.startsWith(errorMessage), 'createSupportProductAttributeIntegrationLogRecordAsync_Pass - message matches');
        System.assertEquals(logType, log.Type__c, 'createSupportProductAttributeIntegrationLogRecordAsync_Pass - Type matches');
    }
    
    @IsTest
    static void miscCoverage()
    {
        Test.startTest();
        IntegrationLogService.createOrderIntegrationLogRecordAsync(null, 1, 'some message', 'some request', 'some response', null, 'some endpoint', true);
        IntegrationLogService.createIntegrationLogRecordAsync(null, null, null, null, null, 0, 'message', 'request', 'response', null, 'endpoint', true);
        IntegrationLogService.createIntegrationLogRecordForOrder(null, null, 'message', 'request', 'response', null, 'endpoint', true);
        Test.stopTest();
    }
    
}