@isTest
global class SSSerialnumberServiceTest {
    
    global static String TEST_SERIAL_NUMBER = '123456789123456789';
    
    @isTest
    static void serialNumNTenantIdTest(){
        SSSerialnumberService.getSerialNumber('');
        SSSerialnumberService.getTenantId('');
    }
    
    @testSetup
    static void setup(){
        Contact contact = SBSSTestUtils.createDummyContact('');
        Account account = SBSSTestUtils.createAccount(null, contact.Id);
        SSAccountModel acc = new SSAccountModel();
        acc.accountId = account.Id;
        SSAddressModel addr = new SSAddressModel();
        addr.city = 'Newark';
        addr.streetAddress = 'Test';
        addr.stateProvince = 'NJ';
        addr.country = 'US';
        addr.postalCode = '12345';
        acc.address = addr;
        Product2 mainProd = SBSSTestUtils.createProduct();
        Eval_Request__c evalReq = SBSSTestUtils.createEvalRequest(acc, contact.Id, null, null);
        Eval_Product__c evalProd = SBSSTestUtils.createEvalProduct(evalReq.Id, 'TEST', mainProd.Id, 'TEST', Double.valueOf('1.0'));
        SBSSTestUtils.createEvalSerialNumber(TEST_SERIAL_NUMBER, evalReq.Id, evalProd.Id);
        SBSSTestUtils.createEntitlement('TestEnt', '1234rfrt', evalReq.Id, TEST_SERIAL_NUMBER, account.Id, null, null, null, null);
    }

    @isTest
    static void generateSerialNumberForEvalRequestAndProductTest(){
        Account account = [SELECT Id FROM Account WHERE Name =: SBSSTestUtils.TEST_ACCOUNT_NAME LIMIT 1];
        Eval_Request__c evalReq = [SELECT Id FROM Eval_Request__c WHERE Account__c =: account.Id];
        Eval_Product__c evalProd = [SELECT Id FROM Eval_Product__c WHERE Eval_Request__c =: evalReq.Id];
        SSSerialnumberService.generateSerialNumberForEvalRequestAndProduct(evalReq, evalProd, 'Test', null);
    }
    
    
    @isTest
    static void activateEvalSerialNumbersOfEvalRequest(){
        Account account = [SELECT Id FROM Account WHERE Name =: SBSSTestUtils.TEST_ACCOUNT_NAME LIMIT 1];
        Eval_Request__c evalReq = [SELECT Id FROM Eval_Request__c WHERE Account__c =: account.Id];
        SSSerialnumberService.activateEvalSerialNumbersOfEvalRequest(evalReq);
    }
    
}