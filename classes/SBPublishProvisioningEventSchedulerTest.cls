@istest
public class SBPublishProvisioningEventSchedulerTest {
     public static String TEST_SERIAL_NUMBER = '123456789123456789';
    public static String TEST_SERIAL_NUMBER2 = '1234567891234567892';
    
    @testSetup
    static void setup(){
        List<Trigger_Switch__c> triggerSwitch = new List<Trigger_Switch__c>{
            new Trigger_Switch__c(Name='OpportunityHandlerLineItem', Trigger_Function__c=false),
                new Trigger_Switch__c (Name = 'OpportunityHandler ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'TaskBeforeSwitch ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'TaskAfterSwitch ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Activity_Territory_Assignment ', Trigger_Function__c = false),
                new Trigger_Switch__c(Name = 'Product Sales Credit', Trigger_Function__c = false),
                new Trigger_Switch__c(Name = 'LeadTrigger', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'OpptyPartner ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Oppty Forecast Product ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Contact_Role_Validation ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'QuoteLineTrigger', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Asset', Trigger_Function__c = true),
                new Trigger_Switch__c (Name = 'Contract', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Subscription', Trigger_Function__c = false)
        };
        insert triggerSwitch;
        List<Maintenance_Mode__c> maintenance = new List<Maintenance_Mode__c>{new Maintenance_Mode__c(Profiles__c=UserInfo.getProfileId(),name=UserInfo.getProfileId())};
           insert maintenance;
        blng__BillingRule__c billingRule = new blng__BillingRule__c(
                Name = 'someName',
                blng__GenerateInvoices__c = 'No',
                blng__InitialBillingTrigger__c = 'Order Product Activation Date'
        );
        insert billingRule;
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
        Product2 mainProd2 = SBSSTestUtils.createProductWithSKU('TEST SKU 123');
        mainProd2.TIMS_Fulfillment_Required__c = true;
        mainProd2.Tenant_Group__c='MPM ON DEMAND';
        update mainProd2;
        opportunity opp = SBSSTestUtils.createOpportunity(account.Id);
        OpportunityContactRole opprole = SBSSTestUtils.createOppContactRole(opp.Id, contact.id);
        SBQQ__Quote__c quote =   SBSSTestUtils.createQuote(account.Id,opp.Id, contact.id);
       /* quote.SBQQ__Type__c = 'Amendment';
        quote.Process_Date__c = (Date.today()).addDays(20);
        update quote;*/
        Eval_Request__c evalReq = SBSSTestUtils.createEvalRequest(acc, contact.Id, null, null);
        Eval_Product__c evalProd = SBSSTestUtils.createEvalProduct(evalReq.Id, 'TEST', mainProd.Id, 'TEST', Double.valueOf('1.0'));
        Eval_Request__c evalReq2 = SBSSTestUtils.createEvalRequest(acc, contact.Id, null, null);
        Eval_Product__c evalProd2 = SBSSTestUtils.createEvalProduct(evalReq2.Id, 'TEST', mainProd2.Id, 'TEST', Double.valueOf('1.0'));
        SBSSTestUtils.createEvalSerialNumber(TEST_SERIAL_NUMBER, evalReq.Id, evalProd.Id);
        
        Entitlement ent = SBSSTestUtils.createEntitlement('TestEnt', '1234rfrt', evalReq.Id, TEST_SERIAL_NUMBER, account.Id, 
                                                          null, null, null, null);
        ent.Product__c = mainProd.Id;
        ent.Fulfillment_Status__c = 'Completed';
        update ent;
       
        SBSSTestUtils.createEntitlement('TestEnt', '1234rfrt', evalReq.Id, TEST_SERIAL_NUMBER, 
                                        account.Id, null, null, PRVEntitlementHelper.PRODUCT_TYPE_ADDON, ent.Id);

		Entitlement ent2 = SBSSTestUtils.createEntitlement('TestEnt', '1234rfrt', null, TEST_SERIAL_NUMBER2, account.Id, 
                                                          null, null, null, null); 
        SBQQ.TriggerControl.disable();
        Order ord = SBSSTestUtils.createOrder(quote.Id, account.Id, contact.Id);
        ord.Status = GlobalConstant.ORDER_STATUS_READY_FOR_FULFILLMENT;
        update ord;
        ent2.Product__c = mainProd.Id;
        ent2.Sales_Order__c = ord.Id;
        update ent2;
        blng__TaxRule__c taxRule = SBSStestUtils.createTaxRule();
        Entitlement ent3 = SBSSTestUtils.createEntitlement('TestEnt', '1234rfrt', null, TEST_SERIAL_NUMBER2, 
                                        account.Id, null, null, PRVEntitlementHelper.PRODUCT_TYPE_ADDON, ent2.Id);
        ent3.Sales_Order__c = ord.Id;
        ent3.Product__c = mainProd2.Id;
        update ent3;
        PricebookEntry obe = SBSSTestUtils.createStandardPricebookEntry(mainProd2.Id, 'USD');
        blng__FinanceBook__c fb = SBSStestUtils.createFinanceBook();
        blng__LegalEntity__c le = SBSSTestUtils.createLegalEntity();
        blng__GLRule__c glr = SBSSTestUtils.createGLRule();
        blng__BillingRule__c br = SBSSTestUtils.createBillingRule();
        blng__RevenueRecognitionRule__c rrr = SBSSTestUtils.createRevenueRecognitionRule();
        blng__BillingTreatment__c bt = SBSSTestUtils.createBillingTreatment(br.Id, fb.Id, glr.Id, le.Id);
        mainProd2.blng__BillingRule__c = br.Id;
        mainProd2.blng__TaxRule__c = taxRule.Id;
        mainProd2.blng__RevenueRecognitionRule__c = rrr.Id;
        SBQQ__QuoteLine__c ql = SBSSTestUtils.createQuoteLine(quote.Id, mainProd2.Id);
        OrderItem oi = SBSSTestUtils.createOrderItem(mainProd2.Id, ord.Id, taxRule.Id, br.Id, rrr.Id);
        oi.SBQQ__QuoteLine__c = ql.Id;
        update oi;
        SBQQ.TriggerControl.enable();
        /*ccrz__E_Product__c ccProd = SBSSTestUtils.createCCProduct(mainProd.Id);
        ccrz__E_Order__c order = SBSSTestUtils.createCCOrder(account.Id, contact.Id);
        ccrz__E_Subscription__c ccSub = SBSSTestUtils.createCCSub(account.Id, order.Id, null, null, null, null,
                                                                 null, null);*/
    }
    
    @istest
    public static void sbPublishProvisioningMethod()
    {
         String sch = '0 0 13 ? * MON-FRI';
        Test.startTest();
		SBPublishProvisioningEventScheduler sh = new SBPublishProvisioningEventScheduler();
		system.schedule('Scheduled Example Test', sch, sh);
		Test.stopTest();
    }
    

}