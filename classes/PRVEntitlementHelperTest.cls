@isTest
global class PRVEntitlementHelperTest {
    
    global static String TEST_SERIAL_NUMBER = '123456789123456789';
    global static String TEST_SERIAL_NUMBER2 = '1234567891234567892';
    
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
                new Trigger_Switch__c (Name = 'Subscription', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Account_Territory_Assignment', Trigger_Function__c = false)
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
        quote.End_User_Account__c = account.Id;
        quote.End_User_Contact__c = contact.Id;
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
        ent.TIMS_License_Number__c= '111-222-333';
        ent.Event_Type__c = 'NEW';
        update ent;
       
        Entitlement ent1 = SBSSTestUtils.createEntitlement('TestEnt', '1234rfrt', evalReq.Id, TEST_SERIAL_NUMBER, 
                                        account.Id, null, null, PRVEntitlementHelper.PRODUCT_TYPE_ADDON, ent.Id);
        
        ent1.Event_Type__c = 'NEW';
        update ent1;

		Entitlement ent2 = SBSSTestUtils.createEntitlement('TestEnt', '1234rfrt', null, TEST_SERIAL_NUMBER2, account.Id, 
                                                          null, null, null, null); 

        opportunity opp2 = SBSSTestUtils.createOpportunity(account.Id);
        SBQQ__Quote__c quote2 =   SBSSTestUtils.createQuote(account.Id,opp2.Id, contact.id);
        Order ord = SBSSTestUtils.createOrder(quote2.Id, account.Id, contact.Id);
        ord.Status = GlobalConstant.ORDER_STATUS_READY_FOR_FULFILLMENT;
        ord.Type__c = GlobalConstant.ORDER_TYPE_SHO;
        update ord;
        ent2.Product__c = mainProd.Id;
        ent2.Sales_Order__c = ord.Id;
        ent2.Event_Type__c = 'NEW';
        update ent2;
                SBQQ.TriggerControl.disable();
        blng__TaxRule__c taxRule = SBSStestUtils.createTaxRule();
        Entitlement ent3 = SBSSTestUtils.createEntitlement('TestEnt', '1234rfrt', null, TEST_SERIAL_NUMBER2, 
                                        account.Id, null, null, PRVEntitlementHelper.PRODUCT_TYPE_ADDON, ent2.Id);
        ent3.Sales_Order__c = ord.Id;
        ent3.Product__c = mainProd2.Id;
        ent3.Event_Type__c = 'NEW';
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
        oi.SBQQ__DefaultSubscriptionTerm__c=12;
        oi.Custom_Subscription_Term__c = 12;
        update oi;
        SBQQ.TriggerControl.enable();
        /*ccrz__E_Product__c ccProd = SBSSTestUtils.createCCProduct(mainProd.Id);
        ccrz__E_Order__c order = SBSSTestUtils.createCCOrder(account.Id, contact.Id);
        ccrz__E_Subscription__c ccSub = SBSSTestUtils.createCCSub(account.Id, order.Id, null, null, null, null,
                                                                 null, null);*/
        SBSettingsHelper.sbConstantMap = new Map<String, List<SB_Constant__mdt>>{
                    PRVEntitlementHelper.PROVISIONING_MODULE => new List<SB_Constant__mdt>{
                        new SB_Constant__mdt(
                            MasterLabel = 'ENTITLEMENT_WELCOME_EMAIL_CRITERIA_PROD1',
                            Value__c = 'Id != null'
                        ),
                         new SB_Constant__mdt(
                            MasterLabel = 'ENTITLEMENT_WELCOME_EMAIL_CRITERIA_PROD2',
                            Value__c = ' AND Id != null'
                        ),
                         new SB_Constant__mdt(
                            MasterLabel = 'ENTITLEMENT_WELCOME_EMAIL_CRITERIA_TIMS1',
                            Value__c = ' Id != null'
                        ),
                         new SB_Constant__mdt(
                            MasterLabel = 'ENTITLEMENT_WELCOME_EMAIL_CRITERIA_TIMS2',
                            Value__c = ' AND Id != null'
                        ),
                         new SB_Constant__mdt(
                            MasterLabel = 'PROV_TRUEUP_FOR_EVENT_TYPES_CRITERIA1',
                            Value__c = ' Id != null'
                        ),
                         new SB_Constant__mdt(
                            MasterLabel = 'PROV_TRUEUP_FOR_EVENT_TYPES_CRITERIA2',
                            Value__c = ' AND Id != null'
                        ),
                         new SB_Constant__mdt(
                            MasterLabel = 'PROVISIONING_ENT_TIMS_CRITERIA1',
                            Value__c = ' Id != null'
                        ),
                         new SB_Constant__mdt(
                            MasterLabel = 'PROVISIONING_ENT_TIMS_CRITERIA2',
                            Value__c = ' AND Id != null'
                        ),
                         new SB_Constant__mdt(
                            MasterLabel = 'PROVISIONING_ENT_TIMS_CRITERIA3',
                            Value__c = ' AND Id != null'
                        ),
                         new SB_Constant__mdt(
                            MasterLabel = 'PROVISIONING_ENT_SAAS_CRITERIA1',
                            Value__c = ' Id != null'
                        ),
                         new SB_Constant__mdt(
                            MasterLabel = 'PROVISIONING_ENT_SAAS_CRITERIA2',
                            Value__c = ' AND Id != null'
                        ),
                         new SB_Constant__mdt(
                            MasterLabel = 'PROVISIONING_ENT_SAAS_CRITERIA3',
                            Value__c = ' AND Id != null'
                        ),
                         new SB_Constant__mdt(
                            MasterLabel = 'IS_TRUEUP_ENABLED_YES_OR_NO',
                            Value__c = 'YES'
                        )
                    }
                };
    }
    
    @isTest
    static void testgetEntitlementLicenseByEntId(){
        Entitlement ent = [SELECT Id FROM Entitlement LIMIT 1];
        PRVEntitlementHelper.getEntitlementLicenseByEntId(ent.Id);
    }
    
    @isTest
    static void getEntitlementLicenseTims(){
        Entitlement ent = [SELECT Id,TIMS_License_Number__c FROM Entitlement LIMIT 1];
        PRVEntitlementHelper.getEntitlementLicenseTims(ent.TIMS_License_Number__c);
    }
    
    @isTest
    static void getEntitlementLicenseTest(){
     Test.startTest();
        SBQQ.TriggerControl.disable();
    	Contact con = SBSSTestUtils.createDummyContact('');
        Account acc = SBSSTestUtils.createAccount(null, con.Id);
        List<Entitlement> ents = [SELECT Id, Contract_Action__c, AccountId FROM Entitlement WHERE Serial_Number__c =: TEST_SERIAL_NUMBER];
        Set<String> entIds = new Set<String>();
        for(Entitlement ent: ents){
            ent.AccountId = acc.id;
            entIds.add(ent.Id);
        }
        update ents;
        PRVEntitlementHelper.getEntSearchQueryForRelatedEntitlements(entIds);
        PRVEntitlementHelper.getEntitlementLicense(TEST_SERIAL_NUMBER, Double.valueOf('-2'), true);
        PRVEntitlementHelper.getEntitlementLicense(TEST_SERIAL_NUMBER, Double.valueOf('-2'));
        PRVEntitlementHelper.getEntitlementLicense(TEST_SERIAL_NUMBER, Double.valueOf('-1'));
        SBQQ.TriggerControl.enable();
        test.stopTest();
    }
    
    
    @isTest
    static void updateEntitlementLicenseTest(){
        test.startTest();
        List<Entitlement> ents = [SELECT Id,Quote__c,Activation_Date__c,Eval_Request__c FROM Entitlement WHERE Serial_Number__c =: TEST_SERIAL_NUMBER];
        SBQQ__Quote__c quote =[SELECT id from SBQQ__Quote__c limit 1];
        Order order =[SELECT id, SBQQ__Quote__c from Order limit 1];
        ents[0].Quote__c = order.SBQQ__Quote__c;
        ents[0].Sales_Order__c = order.Id;
        ents[0].Activation_Date__c = system.today().adddays(10);
        update ents[0];
        List<Eval_Request__c> eves =[SELECT id,Start_Date__c FROM Eval_Request__c];
        for(Eval_Request__c eve: eves){
            eve.Start_Date__c = system.today().adddays(-5);
        	eve.Expiration_Date__c = system.today().adddays(25);
        }
        update eves;
        
        PRVEntitlementModel entModel = new PRVEntitlementModel();
      //  entModel.transRefId = 'Test';
        entModel.eventType = 'PROVISIONING';
        entModel.provisioningStatus = 'Completed';
        entModel.responseMessage = 'test';
        entModel.tenantId = '12323232323';
        entModel.instanceUrl = 'www.test.com';
        entModel.region = 'US';
        entModel.errorType = 'abc';
        entModel.processedDate = (DateTime.now()).date();
        PRVEntitlementHelper.updateEntitlementLicense(TEST_SERIAL_NUMBER, Double.valueOf('-2'), entModel);
        List<PRVEntitlementModel.SSEntitlement> entitlements = new List<PRVEntitlementModel.SSEntitlement>();
        for(Entitlement ent: ents){
            PRVEntitlementModel.SSEntitlement entLocal = new PRVEntitlementModel.SSEntitlement();
            entLocal.entitlementId = ent.Id;
            entLocal.tenantId = '12323232323';
            entLocal.licenseConfig = new Map<String, String>{'test'=>'test'};
            entLocal.timsLicenseNumber = 'abc';
            entitlements.add(entLocal);
        }
        entModel.entitlements = entitlements;
        PRVEntitlementHelper.updateEntitlementLicense(TEST_SERIAL_NUMBER, Double.valueOf('-2'), entModel);
        test.stopTest();
    }
    
    @isTest
    static void updateEntitlementLicenseTest2(){
        test.startTest();
        List<Entitlement> ents = [SELECT Id,Quote__c,Activation_Date__c,Eval_Request__c FROM Entitlement WHERE Serial_Number__c =: TEST_SERIAL_NUMBER2];
        SBQQ__Quote__c quote =[SELECT id from SBQQ__Quote__c limit 1];
        ents[0].Quote__c = quote.id;
        ents[0].Activation_Date__c = system.today().adddays(0);
        update ents[0];
        List<Eval_Request__c> eves =[SELECT id,Start_Date__c FROM Eval_Request__c];
        for(Eval_Request__c eve: eves){
            eve.Start_Date__c = system.today().adddays(-5);
        	eve.Expiration_Date__c = system.today().adddays(25);
        }
        update eves;
        
        PRVEntitlementModel entModel = new PRVEntitlementModel();
      //  entModel.transRefId = 'Test';
        entModel.eventType = 'PROVISIONING';
        entModel.provisioningStatus = 'Completed';
        entModel.responseMessage = 'test';
        entModel.tenantId = '12323232323';
        entModel.instanceUrl = 'www.test.com';
        //entModel.licenseConfig = '{}';
        entModel.region = 'US';
        entModel.processedDate = (DateTime.now()).date();
        
        List<PRVEntitlementModel.SSEntitlement> entitlements = new List<PRVEntitlementModel.SSEntitlement>();
        for(Entitlement ent: ents){
            PRVEntitlementModel.SSEntitlement entLocal = new PRVEntitlementModel.SSEntitlement();
            entLocal.entitlementId = ent.Id;
            entLocal.tenantId = '12323232323';
            entitlements.add(entLocal);
        }
        entModel.entitlements = entitlements;
        PRVEntitlementHelper.updateEntitlementLicense(TEST_SERIAL_NUMBER2, Double.valueOf('-2'), entModel);
        test.stopTest();
    }
    
    @isTest
    static void createEntitlementForCCSubTest(){
        Eval_Product__c pp = [SELECT Id FROM Eval_Product__c LIMIT 1];
        SSCCProductModel pModel = new SSCCProductModel();
        pModel.startDate = Date.today();
        pModel.endDate = Date.today();
        pModel.quantity = 2;
        pModel.evalProductId = pp.Id;
        Product2 prod = [SELECT Id, Entitlement_Type__c, Type__c, QuantityUnitOfMeasure, Business_Unit__c, Product_Business_Unit__c FROM Product2 LIMIT 1];
        Account account = [SELECT Id FROM Account WHERE Name =: SBSSTestUtils.TEST_ACCOUNT_NAME LIMIT 1];
        Eval_Request__c evalReq = [SELECT Id FROM Eval_Request__c WHERE Account__c =: account.Id LIMIT 1];
        PRVEntitlementHelper.createEntitlementForCCSub('Test', pModel, prod, evalReq.Id, '', account.Id,
                                                      TEST_SERIAL_NUMBER, '', '', 1, '', '', '', '' , '');     
    }
    
    @isTest
    static void testSendWelcomeEmailEventIfNeeded(){
        List<Entitlement> entitlements = [SELECT Id, Fulfillment_Status__c, Sales_Order__c FROM Entitlement];
        Set<String> orderIds = new Set<String>();
        for (Entitlement ent : entitlements) {
            orderIds.add(ent.Sales_Order__c);
            ent.Fulfillment_Status__c = SBEntitlementConstants.ENTITLEMENT_STATUS_COMPLETE;
        }
        update entitlements;
        test.startTest();
        PRVEntitlementHelper.sendWelcomeEmailEventIfNeeded(orderIds);
        Test.stopTest();
    }
    
    @isTest
    static void getEntSearchQueryBySerialNoAndOrderGrpIdTest(){
        List<Entitlement> ents = [SELECT Id,Version_Number__c,Serial_Number__c FROM Entitlement WHERE Serial_Number__c =: TEST_SERIAL_NUMBER];
        test.startTest();
        List<String> notExcludedFrom = new List<String>{'Provisioning '};
            string prv = PRVEntitlementHelper.getEntSearchQueryBySerialNoAndOrderGrpId(ents[0].Serial_Number__c,integer.valueof(ents[0].Version_Number__c),notExcludedFrom);
        string prv1 = PRVEntitlementHelper.getEntSearchQueryForEntitlementIds(new set<string>{ents[0].id});
        string prv2 = PRVEntitlementHelper.getEntSearchQueryForSubscriptionIds(new set<string>{ents[0].id});
        PRVEntitlementHelper.getEntitlementLicenseByEntId(ents[0].id);
        Test.stopTest();
    }
    
    @IsTest
    static void testGetWelcomeEmailCriteriaTIMS() {
        SBSettingsHelper.sbConstantMap = new Map<String, List<SB_Constant__mdt>>{
                'PROVISIONING_MODULE' => new List<SB_Constant__mdt>{
                    new SB_Constant__mdt(
                        MasterLabel = 'ENTITLEMENT_WELCOME_EMAIL_CRITERIA_TIMS1',
                        Value__c = 'test'
                    ),
                    new SB_Constant__mdt(
                        MasterLabel = 'ENTITLEMENT_WELCOME_EMAIL_CRITERIA_TIMS2',
                        Value__c = 'Test'
                    ),
                    new SB_Constant__mdt(
                        MasterLabel = 'ENTITLEMENT_WELCOME_EMAIL_CRITERIA_PROD1',
                        Value__c = 'Test'
                    ),
                    new SB_Constant__mdt(
                        MasterLabel = 'ENTITLEMENT_WELCOME_EMAIL_CRITERIA_PROD2',
                        Value__c = 'Test'
                    ),
                    new SB_Constant__mdt(
                        MasterLabel = 'PROV_TRUEUP_FOR_EVENT_TYPES_CRITERIA1',
                        Value__c = 'Test'
                    ),
                    new SB_Constant__mdt(
                        MasterLabel = 'PROV_TRUEUP_FOR_EVENT_TYPES_CRITERIA2',
                        Value__c = 'Test'
                    ),
                    new SB_Constant__mdt(
                        MasterLabel = 'PROVISIONING_ENT_TIMS_CRITERIA1',
                        Value__c = 'Test'
                    ),
                    new SB_Constant__mdt(
                        MasterLabel = 'PROVISIONING_ENT_TIMS_CRITERIA2',
                        Value__c = 'Test'
                    ),
                    new SB_Constant__mdt(
                        MasterLabel = 'PROVISIONING_ENT_SAAS_CRITERIA1',
                        Value__c = 'Test'
                    ),
                    new SB_Constant__mdt(
                        MasterLabel = 'PROVISIONING_ENT_SAAS_CRITERIA2',
                        Value__c = 'Test'
                    ),
                    new SB_Constant__mdt(
                        MasterLabel = 'PROVISIONING_ENT_SAAS_CRITERIA3',
                        Value__c = 'Test'
                    ),
                    new SB_Constant__mdt(
                        MasterLabel = 'PROVISIONING_ENT_TIMS_CRITERIA3',
                        Value__c = 'Test'
                    )
                }
            };
        PRVEntitlementHelper.getWelcomeEmailCriteriaTIMS();
        PRVEntitlementHelper.getWelcomeEmailCriteriaProduct();
        PRVEntitlementHelper.getSAASEntCriteria();
        PRVEntitlementHelper.getTIMSEntCriteria();
        PRVEntitlementHelper.getTRUEUPEntCriteria(); 
        
        PRVEntitlementModel.CustomObjectModel cModel = new PRVEntitlementModel.CustomObjectModel();
        cModel.relatedEntitlement = null;
        cModel.ccSubscriptionId = null;
        cModel.salesOrderId = null;
        cModel.contractId = null;
        cModel.assetId = null;
        cModel.cpqSubscriptionId = null;
        cModel.opportunityId = null;
        cModel.startDate = null;
        cModel.endDate = null;
        cModel.unitOfMeasure = null;
        cModel.quantity = null;
        cModel.fulfillmentStatus = null;
        cModel.licenseConfig = null;
        cModel.accountId = null; 
        cModel.parentAccountId = null;
        cModel.entType = null;
        cModel.isMigrated = null;
        cModel.evalRequestId = null;
    }

}