@isTest
global class SSOnBoardingCompleteServiceTest {
    global static String TEST_SERIAL_NUMBER = '123456789123456789';
    @isTest
    static void updateEntitlementServiceTest(){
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
        
        SBQQ__Subscription__c primarySubscription1 = SBTestDataFactory.createSubscription(account.Id,null,100,mainProd.Id,null,System.today(),System.today().addMonths(12),null);
        
        Entitlement ent = SBSSTestUtils.createEntitlement('TestEnt', '1234rfrt', evalReq.Id, TEST_SERIAL_NUMBER, account.Id, 
                                                          null, null, null, null);
        ent.Product__c = mainProd.Id;
        ent.Fulfillment_Status__c = 'Completed';
        ent.Subscription__c = primarySubscription1.Id;
        update ent;
       
        Entitlement ent2 = SBSSTestUtils.createEntitlement('TestEnt', '1234rfrt', null, TEST_SERIAL_NUMBER, account.Id, 
                                                          null, null, null, null); 
        
        
    
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        PRVEntitlementModel entModel = new PRVEntitlementModel();
        //entModel.transRefId = 'Test';
        entModel.eventType = 'PROVISIONING';
        entModel.provisioningStatus = 'Completed';
        entModel.responseMessage = '';
        entModel.tenantId = '';
        entModel.instanceUrl = '';
       // entModel.licenseConfig = '';
        entModel.processedDate = (DateTime.now()).date();
        
        List<PRVEntitlementModel.SSEntitlement> entitlements = new List<PRVEntitlementModel.SSEntitlement>();
        PRVEntitlementModel.SSEntitlement enttt = new PRVEntitlementModel.SSEntitlement();
        enttt.entitlementId = String.valueOf(ent.Id);
       // enttt.serialNumber = TEST_SERIAL_NUMBER;
        enttt.subscriptionId = String.valueOf(primarySubscription1.Id);
        enttt.isOnboardingCompleted = true;
        entitlements.add(enttt);
        entModel.entitlements = entitlements;
        
        req.requestURI = '/api/v1/onboarding/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(entModel));
        RestContext.request = req;
        RestContext.response = res;
        
        
        try{
            SSOnBoardingCompleteService.setOnboading();
            SSOnBoardingCompleteService.updateOnboarding(entModel);
            entModel.entitlements = null;
            SSOnBoardingCompleteService.updateOnboarding(entModel);
             enttt.serialNumber = TEST_SERIAL_NUMBER;
            entitlements.add(enttt);
            SSOnBoardingCompleteService.updateOnboarding(entModel);
            //setReponse(RestContext.response,entModel,201);
        }
        catch(Exception ex){}
        Test.stopTest();
    }
    
   

}