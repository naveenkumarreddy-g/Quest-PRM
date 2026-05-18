@isTest
global class SBSSTestUtilsTest {

    global static String TEST_SERIAL_NUMBER = '123456789123456789';
    
    @isTest
    static void testMethodMain(){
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
        Eval_Request__c evalReq = SBSSTestUtils.createEvalRequest(acc, contact.Id, null, null);
        Eval_Product__c evalProd = SBSSTestUtils.createEvalProduct((String)evalReq.Id, 'TEST', 'TEST', 'TEST', Double.valueOf('1.0'));
        SBSSTestUtils.createEvalSerialNumber(TEST_SERIAL_NUMBER, evalReq.Id, evalProd.Id);
        Entitlement ent = SBSSTestUtils.createEntitlement('TestEnt', '1234rfrt', evalReq.Id, TEST_SERIAL_NUMBER, account.Id, 
                                                          null, null, null, null);
        SBSSTestUtils.createEntitlement('TestEnt', '1234rfrt', evalReq.Id, TEST_SERIAL_NUMBER, 
                                        account.Id, null, null, PRVEntitlementHelper.PRODUCT_TYPE_ADDON, ent.Id);
        
        Product2 mainProd = SBSSTestUtils.createProduct();
        /*ccrz__E_Product__c ccProd = SBSSTestUtils.createCCProduct(mainProd.Id);
        ccrz__E_Order__c order = SBSSTestUtils.createCCOrder(account.Id, contact.Id);
        ccrz__E_Subscription__c ccSub = SBSSTestUtils.createCCSub(account.Id, order.Id, null, null, null, null,
                                                                 null, null);*/
        blng__Invoice__c inv = SBSSTestUtils.createBlngInvoice(account.Id);
        SBSSTestUtils.createInvoiceLines(null, inv.Id);
    }
    
}