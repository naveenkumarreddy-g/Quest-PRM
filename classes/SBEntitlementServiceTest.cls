@isTest
public class SBEntitlementServiceTest {
	
    @isTest
    public static void test1()
    {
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
                new Trigger_Switch__c (Name = 'CPQQuoteTrigger', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Account_Territory_Assignment', Trigger_Function__c = false)
        };
        insert triggerSwitch;
        Product2TriggerHandler.triggerEnabled=FALSE;                
        Account acc = new Account(Name = 'Test', City__c = 'Aliso Viejo', Phone = '235-345-4564', Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-AX4BC4');
        insert acc;            
        Contact con = new Contact();
        con.FirstName = 'test';
        con.LastName = 'test';
        con.AccountId = acc.Id;
        insert con;
        Opportunity oppSelected = new Opportunity(Name = 'Test', StageName = '01 - Prospecting', CloseDate = System.today(), ForecastCategoryName = 'Pipeline', AccountId = acc.id, Competitor_Status__c='No Competition');
        OpportunityTriggerHandler.skipTriggerProcessing = true;
        insert oppSelected;
        SBQQ__Quote__c q = SBSSTestUtils.createQuote(acc.Id, oppSelected.Id, con.Id);
        Order order = SBSSTestUtils.createOrder(q.Id, acc.Id);
        Product2 prod = SBSSTestUtils.createProduct();
        prod.Tenant_Group__c = 'TIMS';
        update prod;
        SBQQ__QuoteLine__c ql = SBSSTestUtils.createQuoteLine(q.Id, prod.Id);
        blng__TaxRule__c taxRule = SBSSTestUtils.createTaxRule();
        PricebookEntry obe = SBSSTestUtils.createStandardPricebookEntry(prod.Id, 'USD');
        blng__FinanceBook__c fb = SBSStestUtils.createFinanceBook();
        blng__LegalEntity__c le = SBSSTestUtils.createLegalEntity();
        blng__GLRule__c glr = SBSSTestUtils.createGLRule();
        blng__BillingRule__c br = SBSSTestUtils.createBillingRule();
        blng__RevenueRecognitionRule__c rrr = SBSSTestUtils.createRevenueRecognitionRule();
        blng__BillingTreatment__c bt = SBSSTestUtils.createBillingTreatment(br.Id, fb.Id, glr.Id, le.Id);
        prod.blng__BillingRule__c = br.Id;
        prod.blng__TaxRule__c = taxRule.Id;
        prod.blng__RevenueRecognitionRule__c = rrr.Id;
        SBQQ.TriggerControl.disable();
        OrderItem oi = SBSSTestUtils.createOrderItem(prod.Id, order.Id, taxRule.Id, br.Id, rrr.Id);
        oi.SBQQ__QuoteLine__c = ql.Id;
        update oi;
        SBQQ.TriggerControl.enable();
        Contract testContract = new Contract(AccountId = acc.Id, Type__c = 'Other', 
                                             StartDate = Date.today(), ContractTerm = 10,
                                            SBQQ__Order__c=order.Id);
        insert testContract;
        q.SBQQ__Type__c = SBConstants.QUOTE_TYPE_RENEWAL;
        q.SBQQ__MasterContract__c = testContract.Id;
        update q;
        SBQQ__Subscription__c sub = SBSSTestUtils.createCPQSubscription(acc.Id, ql.Id, prod.Id, testContract.Id, oi.Id);
        SBEntitlementService.createEntitlements(order.Id, SBEntitlementConstants.ENTITLEMENT_CHANNEL_PLATFORM_CPQ);
    }
    
    @isTest
    public static void test1_2()
    {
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
                new Trigger_Switch__c (Name = 'CPQQuoteTrigger', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Account_Territory_Assignment', Trigger_Function__c = false)
        };
        insert triggerSwitch;
        Product2TriggerHandler.triggerEnabled=FALSE;                
        Account acc = new Account(Name = 'Test', City__c = 'Aliso Viejo', Phone = '235-345-4564', Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-AX4BC4');
        insert acc;            
        Contact con = new Contact();
        con.FirstName = 'test';
        con.LastName = 'test';
        con.AccountId = acc.Id;
        insert con;
        Opportunity oppSelected = new Opportunity(Name = 'Test', StageName = '01 - Prospecting', CloseDate = System.today(), ForecastCategoryName = 'Pipeline', AccountId = acc.id, Competitor_Status__c='No Competition');
        OpportunityTriggerHandler.skipTriggerProcessing = true;
        insert oppSelected;
        SBQQ__Quote__c q = SBSSTestUtils.createQuote(acc.Id, oppSelected.Id, con.Id);
        q.SBQQ__Type__c = SBConstants.QUOTE_TYPE_RENEWAL;
        update q;
        Order order = SBSSTestUtils.createOrder(q.Id, acc.Id);
        Product2 prod = SBSSTestUtils.createProduct();
        prod.Tenant_Group__c = 'TIMS';
        prod.Entitlement_Service__c = 'SBEntitlementService';
        update prod;
        SBQQ__QuoteLine__c ql = SBSSTestUtils.createQuoteLine(q.Id, prod.Id);
        blng__TaxRule__c taxRule = SBSSTestUtils.createTaxRule();
        PricebookEntry obe = SBSSTestUtils.createStandardPricebookEntry(prod.Id, 'USD');
        blng__FinanceBook__c fb = SBSStestUtils.createFinanceBook();
        blng__LegalEntity__c le = SBSSTestUtils.createLegalEntity();
        blng__GLRule__c glr = SBSSTestUtils.createGLRule();
        blng__BillingRule__c br = SBSSTestUtils.createBillingRule();
        blng__RevenueRecognitionRule__c rrr = SBSSTestUtils.createRevenueRecognitionRule();
        blng__BillingTreatment__c bt = SBSSTestUtils.createBillingTreatment(br.Id, fb.Id, glr.Id, le.Id);
        prod.blng__BillingRule__c = br.Id;
        prod.blng__TaxRule__c = taxRule.Id;
        prod.blng__RevenueRecognitionRule__c = rrr.Id;
        SBQQ.TriggerControl.disable();
        OrderItem oi = SBSSTestUtils.createOrderItem(prod.Id, order.Id, taxRule.Id, br.Id, rrr.Id);
        oi.SBQQ__QuoteLine__c = ql.Id;
        update oi;
        SBQQ.TriggerControl.enable();
        Contract testContract = new Contract(AccountId = acc.Id, Type__c = 'Other', 
                                             StartDate = Date.today(), ContractTerm = 10,
                                            SBQQ__Order__c=order.Id);
        insert testContract;
        q.SBQQ__Type__c = 'NEW';
        q.SBQQ__MasterContract__c = testContract.Id;
        update q;
        SBQQ__Subscription__c sub = SBSSTestUtils.createCPQSubscription(acc.Id, ql.Id, prod.Id, testContract.Id, oi.Id);
        SBEntitlementService.createEntitlements(order.Id, SBEntitlementConstants.ENTITLEMENT_CHANNEL_PLATFORM_CPQ);
    }
    
    @isTest
    public static void test2()
    {
        Order ord = new Order(
        	Type__c = GlobalConstant.ORDER_TYPE_SAAS
        );
        SBEntitlementService.isSAASOrSHOorSubscriptionOrder(ord);
        SBEntitlementService.isSAASOrSHOorSubscriptionOrder(null);
        ord = new Order(
        	Type__c = GlobalConstant.ORDER_TYPE_HYBRID
        );
        SBEntitlementService.isSAASOrSHOorSubscriptionOrder(ord);
        ord = new Order(
        	Type__c = GlobalConstant.ORDER_TYPE_SUB
        );
        SBEntitlementService.isSAASOrSHOorSubscriptionOrder(ord);
    }
    
    @isTest
    public static void test3()
    {
        Entitlement ent = new Entitlement();
        SBEntitlementService.getAdjustedEntitlement(null, new List<Entitlement>{ent});
    }
    
    @isTest
    public static void getUpgradeAssetIdTest(){
        Test.startTest();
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
                new Trigger_Switch__c (Name = 'CPQQuoteTrigger', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Account_Territory_Assignment', Trigger_Function__c = false)
        };
        insert triggerSwitch;
        Product2TriggerHandler.triggerEnabled=FALSE;                
        Account acc = new Account(Name = 'Test', City__c = 'Aliso Viejo', Phone = '235-345-4564', Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-AX4BC4');
        insert acc;            
        Contact con = new Contact();
        con.FirstName = 'test';
        con.LastName = 'test';
        con.AccountId = acc.Id;
        insert con;
        Opportunity oppSelected = new Opportunity(Name = 'Test', StageName = '01 - Prospecting', CloseDate = System.today(), ForecastCategoryName = 'Pipeline', AccountId = acc.id, Competitor_Status__c='No Competition');
        OpportunityTriggerHandler.skipTriggerProcessing = true;
        insert oppSelected;
        SBQQ__Quote__c q = SBSSTestUtils.createQuote(acc.Id, oppSelected.Id, con.Id);
        q.SBQQ__Type__c = SBConstants.QUOTE_TYPE_RENEWAL;
        update q;
        Order order = SBSSTestUtils.createOrder(q.Id, acc.Id);
        Product2 prod = SBSSTestUtils.createProduct();
        Product2 prod2 = SBSSTestUtils.createProductWithSKU('TEST_SKU_123');
        prod.Tenant_Group__c = 'TIMS';
        update prod;
        SBQQ__QuoteLine__c ql = SBSSTestUtils.createQuoteLine(q.Id, prod.Id);
        SBQQ__QuoteLine__c ql2 = SBSSTestUtils.createQuoteLine(q.Id, prod2.Id);
        List<SBQQ__QuoteLine__c> qlList = [SELECT Id, SBQQ__UpgradedSubscription__c, SBQQ__UpgradedAsset__c FROM SBQQ__QuoteLine__c];
        SBEntitlementService.getUpgradeAssetId(qlList.get(0).Id, qlList);
        blng__TaxRule__c taxRule = SBSSTestUtils.createTaxRule();
        PricebookEntry obe = SBSSTestUtils.createStandardPricebookEntry(prod.Id, 'USD');
        blng__FinanceBook__c fb = SBSStestUtils.createFinanceBook();
        blng__LegalEntity__c le = SBSSTestUtils.createLegalEntity();
        blng__GLRule__c glr = SBSSTestUtils.createGLRule();
        blng__BillingRule__c br = SBSSTestUtils.createBillingRule();
        blng__RevenueRecognitionRule__c rrr = SBSSTestUtils.createRevenueRecognitionRule();
        blng__BillingTreatment__c bt = SBSSTestUtils.createBillingTreatment(br.Id, fb.Id, glr.Id, le.Id);
        prod.blng__BillingRule__c = br.Id;
        prod.blng__TaxRule__c = taxRule.Id;
        prod.blng__RevenueRecognitionRule__c = rrr.Id;
        SBQQ.TriggerControl.disable();
        OrderItem oi = SBSSTestUtils.createOrderItem(prod.Id, order.Id, taxRule.Id, br.Id, rrr.Id);
        oi.SBQQ__QuoteLine__c = ql.Id;
        update oi;
        Asset a = SBSSTestUtils.createAsset(acc.Id, prod.Id, oi.Id, ql.Id);
        ql.Adjusted_To__c = ql2.Id;
        ql.SBQQ__RenewedAsset__c = a.id;
        update ql;
        OrderItem oitem = [SELECT Id, SBQQ__QuoteLine__r.SBQQ__Product__r.Tenant_Group__c, SBQQ__QuoteLine__r.SBQQ__Product__r.Id 
                        FROM OrderItem LIMIT 1];
        SBEntitlementService.createEntitlements(order.Id, 'CPQ');
            String sentQuery= 'SELECT Id, Name, Entitlement_Id__c, Entitlement_Group_Id__c,Quote_Line__c, '
                               + 'Related_Entitlement__c, Sales_Order__c, Sales_Order_Item__c, Opportunity__c, '
                               + 'Subscription__c, Eval_Request__c, Business_Unit__c, '
                               + 'Product__r.ProductCode, Product__r.Name, Product__r.Entitlement_Type__c, '
                               + 'Product__r.Entitlement_Product_Code__c, Product__r.Entitlement_Service__c, '
                               + 'Product__r.Tenant_Group__c, Product__r.Provisioning_Service__c, '
                               + 'Product__r.Business_Unit__c, Product__c,  Product_Type__c, '
                               + 'AccountId,  Is_Trial__c,  '
                               + 'Serial_Number__c, Tenant_Id__c,  Instance_Url__c, Product_Config__c, TIMS_License_Number__c, '
                               + ' Quantity__c,  Passthru_Config__c, License_Config__c,'
                               + 'StartDate, EndDate, Status, Version_Number__c, '
                       + 'Unit_of_Measure__c, Type, Transaction_Source__c, Contract_Action__c  '
                               + 'FROM Entitlement ';
        List<Entitlement> entitlemets = Database.query(sentQuery);
        for (Entitlement ent : entitlemets ) {
            ent.Contract_Action__c = SBConstants.QUOTE_LINE_ACTION_UPGRADE;
            ent.StartDate = (Date.today()).adddays(5);
        }  
        update entitlemets;
        SBEntitlementService.updateParentEntitlements(new List<OrderItem>{oitem}, new Map<String, Map<String, Object>>{
            'TIMS' => new Map<String, Object>{
                'parentEntitlementList' => new List<Entitlement>{
                    new Entitlement(
                    	StartDate = (Date.today()).adddays(5)
                    )
                }
            }
        }, new Map<String, Object>{
            'TIMS' => Date.today()
        });
        SBEntitlementService.createAdjustedEntitlements(entitlemets, new List<SBQQ__QuoteLine__c>{ql});
        SBQQ.TriggerControl.enable();
        Test.stopTest();
    }
    
    @isTest
    public static void getUpgradeAssetIdTest2(){
        Test.startTest();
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
                new Trigger_Switch__c (Name = 'CPQQuoteTrigger', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Account_Territory_Assignment', Trigger_Function__c = false)
        };
        insert triggerSwitch;
        Product2TriggerHandler.triggerEnabled=FALSE;                
        Account acc = new Account(Name = 'Test', City__c = 'Aliso Viejo', Phone = '235-345-4564', Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-AX4BC4');
        insert acc;            
        Contact con = new Contact();
        con.FirstName = 'test';
        con.LastName = 'test';
        con.AccountId = acc.Id;
        insert con;
        Opportunity oppSelected = new Opportunity(Name = 'Test', StageName = '01 - Prospecting', CloseDate = System.today(), ForecastCategoryName = 'Pipeline', AccountId = acc.id, Competitor_Status__c='No Competition');
        OpportunityTriggerHandler.skipTriggerProcessing = true;
        insert oppSelected;
        SBQQ__Quote__c q = SBSSTestUtils.createQuote(acc.Id, oppSelected.Id, con.Id);
        q.SBQQ__Type__c = SBConstants.QUOTE_TYPE_RENEWAL;
        update q;
        Order order = SBSSTestUtils.createOrder(q.Id, acc.Id);
        Product2 prod = SBSSTestUtils.createProduct();
        Product2 prod2 = SBSSTestUtils.createProductWithSKU('TEST_SKU_123');
        prod.Tenant_Group__c = 'TIMS';
        update prod;
        SBQQ__QuoteLine__c ql = SBSSTestUtils.createQuoteLine(q.Id, prod.Id);
        SBQQ__QuoteLine__c ql2 = SBSSTestUtils.createQuoteLine(q.Id, prod2.Id);
        List<SBQQ__QuoteLine__c> qlList = [SELECT Id, SBQQ__UpgradedSubscription__c, SBQQ__UpgradedAsset__c FROM SBQQ__QuoteLine__c];
        SBEntitlementService.getUpgradeAssetId(qlList.get(0).Id, qlList);
        blng__TaxRule__c taxRule = SBSSTestUtils.createTaxRule();
        PricebookEntry obe = SBSSTestUtils.createStandardPricebookEntry(prod.Id, 'USD');
        blng__FinanceBook__c fb = SBSStestUtils.createFinanceBook();
        blng__LegalEntity__c le = SBSSTestUtils.createLegalEntity();
        blng__GLRule__c glr = SBSSTestUtils.createGLRule();
        blng__BillingRule__c br = SBSSTestUtils.createBillingRule();
        blng__RevenueRecognitionRule__c rrr = SBSSTestUtils.createRevenueRecognitionRule();
        blng__BillingTreatment__c bt = SBSSTestUtils.createBillingTreatment(br.Id, fb.Id, glr.Id, le.Id);
        prod.blng__BillingRule__c = br.Id;
        prod.blng__TaxRule__c = taxRule.Id;
        prod.blng__RevenueRecognitionRule__c = rrr.Id;
        SBQQ.TriggerControl.disable();
        OrderItem oi = SBSSTestUtils.createOrderItem(prod.Id, order.Id, taxRule.Id, br.Id, rrr.Id);
        oi.SBQQ__QuoteLine__c = ql.Id;
        update oi;
        OrderItem oitem = [SELECT Id, SBQQ__QuoteLine__r.SBQQ__Product__r.Tenant_Group__c, SBQQ__QuoteLine__r.SBQQ__Product__r.Id 
                        FROM OrderItem LIMIT 1];
        SSAccountModel accModel = new SSAccountModel();
        accModel.accountId = acc.Id;
        SSAddressModel addr = new SSAddressModel();
        addr.city = 'Newark';
        addr.streetAddress = 'Test';
        addr.stateProvince = 'NJ';
        addr.country = 'US';
        addr.postalCode = '12345';
        accModel.address = addr;
        Eval_Request__c evalReq2 = SBSSTestUtils.createEvalRequest(accModel, con.Id, null, null);
        Eval_Product__c evalProd2 = SBSSTestUtils.createEvalProduct(evalReq2.Id, 'TEST', prod.Id, 'TEST', Double.valueOf('1.0'));
        SBSSTestUtils.createEvalSerialNumber('123456', evalReq2.Id, evalProd2.Id);
        
        Entitlement entLocal = SBSSTestUtils.createEntitlement('TestEnt', '1234rfrt', evalReq2.Id, '123', acc.Id, 
                                                          null, null, null, null);
        list<Entitlement> entitlemets = new List<Entitlement>{entLocal};
        for (Entitlement ent : entitlemets ) {
            ent.Contract_Action__c = SBConstants.QUOTE_LINE_ACTION_UPGRADE;
            ent.StartDate = (Date.today()).adddays(5);
        }  
        update entitlemets;
        Asset a = SBSSTestUtils.createAsset(acc.Id, prod.Id, oi.Id, ql.Id);
        a.Entitlement_ID__c = entitlemets.get(0).Id;
        ql.Adjusted_To__c = ql2.Id;
        ql.SBQQ__RenewedAsset__c = a.id;
        update ql;
        SBEntitlementService.createAdjustedEntitlements(entitlemets, new List<SBQQ__QuoteLine__c>{ql});
        List<Entitlement> allEnts = [SELECT Id,Product__c FROM Entitlement];
        if(allEnts.size() > 0){
            allEnts.get(0).Product__c = prod.Id;
        }
        update allEnts;
        List<Entitlement> ent = [SELECT Id,Product__r.Tenant_Group__c,Product__r.Entitlement_Service__c,Product__r.Provisioning_Service__c,Product__r.Entitlement_Product_Code__c,
                       AccountId,Serial_Number__c,Tenant_Id__c,Product_Config__c,TIMS_License_Number__c,Passthru_Config__c,License_Config__c,Version_Number__c,Instance_Url__c,
                       Entitlement_Group_Id__c FROM Entitlement];
        SBEntitlementService.publishProvisioningRequestForTrials(ent, 'NEW', '', '');
        SBEntitlementService.publishProvisioningRequestForTrials(ent, 'NEW', '', '', true);
        SBQQ.TriggerControl.enable();
        Test.stopTest();
    }
    
   @isTest
    public static void SBEntitlementServiceCovergae1(){
       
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
                new Trigger_Switch__c (Name = 'CPQQuoteTrigger', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Account_Territory_Assignment', Trigger_Function__c = false)
        };
        insert triggerSwitch;
        Product2TriggerHandler.triggerEnabled=FALSE;                
        Account acc = new Account(Name = 'Test', City__c = 'Aliso Viejo', Phone = '235-345-4564', Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-AX4BC4');
        insert acc;            
        Contact con = new Contact();
        con.FirstName = 'test';
        con.LastName = 'test';
        con.AccountId = acc.Id;
        insert con;
        Opportunity oppSelected = new Opportunity(Name = 'Test', StageName = '01 - Prospecting', CloseDate = System.today(), ForecastCategoryName = 'Pipeline', AccountId = acc.id, Competitor_Status__c='No Competition');
        OpportunityTriggerHandler.skipTriggerProcessing = true;
        insert oppSelected;
        SBQQ__Quote__c q = SBSSTestUtils.createQuote(acc.Id, oppSelected.Id, con.Id);
        q.SBQQ__Type__c = SBConstants.QUOTE_TYPE_RENEWAL;
        update q;
        Order order = SBSSTestUtils.createOrder(q.Id, acc.Id);
        Product2 prod = SBSSTestUtils.createProduct();
        Product2 prod2 = SBSSTestUtils.createProductWithSKU('TEST_SKU_123');
        prod.Tenant_Group__c = 'TIMS';
        update prod;
        SBQQ__QuoteLine__c ql = SBSSTestUtils.createQuoteLine(q.Id, prod.Id);
        SBQQ__QuoteLine__c ql2 = SBSSTestUtils.createQuoteLine(q.Id, prod2.Id);
        List<SBQQ__QuoteLine__c> qlList = [SELECT Id, SBQQ__UpgradedSubscription__c, SBQQ__UpgradedAsset__c FROM SBQQ__QuoteLine__c];
        SBEntitlementService.getUpgradeAssetId(qlList.get(0).Id, qlList);
        blng__TaxRule__c taxRule = SBSSTestUtils.createTaxRule();
        PricebookEntry obe = SBSSTestUtils.createStandardPricebookEntry(prod.Id, 'USD');
        blng__FinanceBook__c fb = SBSStestUtils.createFinanceBook();
        blng__LegalEntity__c le = SBSSTestUtils.createLegalEntity();
        blng__GLRule__c glr = SBSSTestUtils.createGLRule();
        blng__BillingRule__c br = SBSSTestUtils.createBillingRule();
        blng__RevenueRecognitionRule__c rrr = SBSSTestUtils.createRevenueRecognitionRule();
        blng__BillingTreatment__c bt = SBSSTestUtils.createBillingTreatment(br.Id, fb.Id, glr.Id, le.Id);
        prod.blng__BillingRule__c = br.Id;
        prod.blng__TaxRule__c = taxRule.Id;
        prod.blng__RevenueRecognitionRule__c = rrr.Id;
        SBQQ.TriggerControl.disable();
        OrderItem oi = SBSSTestUtils.createOrderItem(prod.Id, order.Id, taxRule.Id, br.Id, rrr.Id);
        oi.SBQQ__QuoteLine__c = ql.Id;
        update oi;
        Asset a = SBSSTestUtils.createAsset(acc.Id, prod.Id, oi.Id, ql.Id);
        ql.Adjusted_To__c = ql2.Id;
        ql.SBQQ__RenewedAsset__c = a.id;
        update ql;
        OrderItem oitem = [SELECT Id, SBQQ__QuoteLine__r.SBQQ__Product__r.Tenant_Group__c, SBQQ__QuoteLine__r.SBQQ__Product__r.Id 
                        FROM OrderItem LIMIT 1];
        SBEntitlementService.createEntitlements(order.Id, 'CPQ');
            String sentQuery= 'SELECT Id, Name, Entitlement_Id__c, Entitlement_Group_Id__c,Quote_Line__c, '
                               + 'Related_Entitlement__c, Sales_Order__c, Sales_Order_Item__c, Opportunity__c, '
                               + 'Subscription__c, Eval_Request__c, Business_Unit__c, '
                               + 'Product__r.ProductCode, Product__r.Name, Product__r.Entitlement_Type__c, '
                               + 'Product__r.Entitlement_Product_Code__c, Product__r.Entitlement_Service__c, '
                               + 'Product__r.Tenant_Group__c, Product__r.Provisioning_Service__c, '
                               + 'Product__r.Business_Unit__c, Product__c,  Product_Type__c, '
                               + 'AccountId,  Is_Trial__c,  '
                               + 'Serial_Number__c, Tenant_Id__c,  Instance_Url__c, Product_Config__c, TIMS_License_Number__c, '
                               + ' Quantity__c,  Passthru_Config__c, License_Config__c,'
                               + 'StartDate, EndDate, Status, Version_Number__c, '
                       + 'Unit_of_Measure__c, Type, Transaction_Source__c, Contract_Action__c  '
                               + 'FROM Entitlement ';
         Test.startTest();
        List<Entitlement> entitlemets = Database.query(sentQuery);
        for (Entitlement ent : entitlemets ) {
            ent.Contract_Action__c = SBConstants.QUOTE_LINE_ACTION_UPGRADE;
            ent.StartDate = (Date.today()).adddays(5);
        }  
        update entitlemets;
        
        Entitlement entitlement = new Entitlement();  
        entitlement.Name = 'Test11';
        entitlement.AccountId = acc.Id;
        entitlement.Version_Number__c = 1.0; 
        entitlement.Entitlement_Group_Id__c = 'Test1';
        entitlement.Serial_Number__c = '123456';
        entitlement.StartDate = (DateTime.now()).date();
        entitlement.EndDate = ((DateTime.now()).addDays(30)).date();
        entitlement.EndDate = ((DateTime.now()).addDays(30)).date();
        entitlement.Product__c= prod.Id;
        insert entitlement;
        
       SBEntitlementService.createEntitlements(order.Id, 'CPQ');
        SBProvisioningService.ProvisioningEventModel abc = new SBProvisioningService.ProvisioningEventModel(
            '', '', '', new List<Entitlement>(),'', true);
        SBProvisioningService.ProvisioningEventModel abc2 = new SBProvisioningService.ProvisioningEventModel(
            '', '', '', '', '', '');
        SBProvisioningService pService = new SBProvisioningService();
        pService.publishRequest(
        	'', '', '', new List<Entitlement>(), true
        );
        Test.stopTest();
    }
    
 	@isTest 
    public static void getCoverage(){
        SBEntitlementService.getCoverage();
    }
}