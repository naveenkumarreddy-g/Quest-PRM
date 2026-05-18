@isTest
public class SBUpdateContactOnOrderControllerTest {
	@isTest
    public static void getInitialContactnOrderValuesTest(){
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
        order.Type__c = 'SHO';
        update order;
        SBQQ.TriggerControl.enable();
        SBEntitlementService.createEntitlements(order.Id, SBEntitlementConstants.ENTITLEMENT_CHANNEL_PLATFORM_CPQ);
        Contact con2 = new Contact();
        con2.FirstName = 'test2';
        con2.LastName = 'test2';
        con2.AccountId = acc.Id;
        insert con2;
        SBQQ.TriggerControl.disable();
        blng__Invoice__c invoice = new blng__Invoice__c(
            blng__Account__c = acc.id,
            SB_Order__c = order.id,
            blng__InvoiceStatus__c = 'Posted',
            blng__InvoiceDate__c = Date.today(),
            blng__DueDate__c = date.today(),
            blng__TaxStatus__c = 'Posted'
        );
        insert invoice;
        SBQQ.TriggerControl.enable();
        SBUpdateContactOnOrderController.getInitialContactnOrderValues(invoice.Id);
        SBUpdateContactOnOrderController.updateSelectedValuesAndPublishUpdateEvent('ChangeContact', invoice.Id, null, con2.Id, '', '');
    }
    
    @isTest
    public static void getInitialContactnOrderValuesTest2(){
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
        order.Type__c = 'SHO';
        update order;
        SBQQ.TriggerControl.enable();
        SBEntitlementService.createEntitlements(order.Id, SBEntitlementConstants.ENTITLEMENT_CHANNEL_PLATFORM_CPQ);
        Contact con2 = new Contact();
        con2.FirstName = 'test2';
        con2.LastName = 'test2';
        con2.AccountId = acc.Id;
        insert con2;
        SBQQ.TriggerControl.disable();
        blng__Invoice__c invoice = new blng__Invoice__c(
            blng__Account__c = acc.id,
            SB_Order__c = order.id,
            blng__InvoiceStatus__c = 'Posted',
            blng__InvoiceDate__c = Date.today(),
            blng__DueDate__c = date.today(),
            blng__TaxStatus__c = 'Posted'
        );
        insert invoice;
        SBQQ.TriggerControl.enable();
        SBUpdateContactOnOrderController.getInitialContactnOrderValues(invoice.Id);
        SBUpdateContactOnOrderController.updateSelectedValuesAndPublishUpdateEvent('UpdateEmail', invoice.Id, null, con2.Id, '', 'test@gmail.com');
    }
    
    @isTest
    public static void getInitialContactnOrderValuesTest3(){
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
        order.Type__c = 'SHO';
        update order;
        SBQQ.TriggerControl.enable();
        SBEntitlementService.createEntitlements(order.Id, SBEntitlementConstants.ENTITLEMENT_CHANNEL_PLATFORM_CPQ);
        Contact con2 = new Contact();
        con2.FirstName = 'test2';
        con2.LastName = 'test2';
        con2.AccountId = acc.Id;
        insert con2;
        SBQQ.TriggerControl.disable();
        blng__Invoice__c invoice = new blng__Invoice__c(
            blng__Account__c = acc.id,
            SB_Order__c = order.id,
            blng__InvoiceStatus__c = 'Posted',
            blng__InvoiceDate__c = Date.today(),
            blng__DueDate__c = date.today(),
            blng__TaxStatus__c = 'Posted'
        );
        insert invoice;
        SBQQ.TriggerControl.enable();
        SBUpdateContactOnOrderController.getInitialContactnOrderValues(invoice.Id);
        SBUpdateContactOnOrderController.updateSelectedValuesAndPublishUpdateEvent('UpdateEmail', invoice.Id, con2.Id, null, 'test@gmail.com', '');
    }
}