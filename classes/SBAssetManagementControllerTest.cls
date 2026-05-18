@istest
public class SBAssetManagementControllerTest {
    public static String TEST_SERIAL_NUMBER = '123456789123456789';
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
       // insert billingRule;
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
         PricebookEntry obe = SBSSTestUtils.createStandardPricebookEntry(mainProd2.Id, 'USD');
        mainProd2.TIMS_Fulfillment_Required__c = true;
        update mainProd2;
        opportunity opp = SBSSTestUtils.createOpportunity(account.Id);
        OpportunityContactRole opprole = SBSSTestUtils.createOppContactRole(opp.Id, contact.id);
        SBQQ__Quote__c quote =   SBSSTestUtils.createQuote(account.Id,opp.Id, contact.id);
        quote.SBQQ__Type__c = 'Amendment';
        quote.Process_Date__c = (Date.today()).addDays(20);
        update quote;
        Eval_Request__c evalReq = SBSSTestUtils.createEvalRequest(acc, contact.Id, null, null);
        Eval_Product__c evalProd = SBSSTestUtils.createEvalProduct(evalReq.Id, 'TEST', mainProd.Id, 'TEST', Double.valueOf('1.0'));
        Eval_Request__c evalReq2 = SBSSTestUtils.createEvalRequest(acc, contact.Id, null, null);
        Eval_Product__c evalProd2 = SBSSTestUtils.createEvalProduct(evalReq2.Id, 'TEST', mainProd2.Id, 'TEST', Double.valueOf('1.0'));
        SBSSTestUtils.createEvalSerialNumber(TEST_SERIAL_NUMBER, evalReq.Id, evalProd.Id);
        
        
        Entitlement ent = SBSSTestUtils.createEntitlement('TestEnt', '1234rfrt', evalReq.Id, TEST_SERIAL_NUMBER, account.Id, 
                                                          null, null, null, null);
        ent.Product__c = mainProd.Id;
        ent.Fulfillment_Status__c = 'Completed';
        //ent.Subscription__c = primarySubscription1.Id;
        update ent;
       
        Entitlement ent2 = SBSSTestUtils.createEntitlement('TestEnt', '1234rfrt', null, TEST_SERIAL_NUMBER, account.Id, 
                                                          null, null, null, null); 
        blng__TaxRule__c taxRule = SBSSTestUtils.createTaxRule();
        blng__RevenueRecognitionRule__c rrr = SBSSTestUtils.createRevenueRecognitionRule();
        blng__BillingRule__c br = SBSSTestUtils.createBillingRule();
        SBQQ__QuoteLine__c ql = SBSSTestUtils.createQuoteLine(quote.Id, mainProd2.Id);
        Order order = SBSSTestUtils.createOrder(quote.Id, account.Id);
         order.SBQQ__Quote__c = quote.Id;
        order.Status = GlobalConstant.ORDER_STATUS_READY_FOR_FULFILLMENT;
        order.EffectiveDate = System.today();
        update order;
        SBQQ.TriggerControl.disable();
         OrderItem oi = SBSSTestUtils.createOrderItem(mainProd2.Id, order.Id, taxRule.Id, br.id, rrr.Id);
        oi.SBQQ__QuoteLine__c = ql.Id;        
        update oi;
         
        Asset a = SBSSTestUtils.createAsset(account.Id, mainProd2.Id, oi.Id, null);
        a.Maint_Start_Date__c=system.today();
        a.Order_Product_Id__c=oi.Id;
        update a;
        
         SBQQ__Subscription__c primarySubscription1 = SBSSTestUtils.createCPQSubscription(account.Id,ql.id,mainProd2.Id,null,oi.id);
       
    
      
    }
    @istest
    public static void saveAsset()
    {
        List<asset> asset=[SELECT id,Order_Product_Id__c,Product2Id,SBQQ__QuoteLine__c,Contract__c,AccountId,
                             Quantity,SerialNumber,TIMS_License__c,Maint_Start_Date__c,Maint_End_Date__c,
                             Oracle_Order__c FROM asset];
        
        Test.starttest();
        SBAssetManagementController.saveAsset(asset);
        test.stopTest();
    }
    
     @istest
    public static void saveSub()
    {
        List<SBQQ__Subscription__c> subs=[SELECT id,SBQQ__OrderProduct__c,SBQQ__Product__c,SBQQ__QuoteLine__c,SBQQ__Contract__c,SBQQ__Account__c,
                                          SBQQ__Quantity__c,SBQQ__SubscriptionStartDate__c,SBQQ__SubscriptionEndDate__c FROM SBQQ__Subscription__c];
        Test.starttest();
        SBAssetManagementController.saveSub(subs);
        test.stopTest();
    }

}