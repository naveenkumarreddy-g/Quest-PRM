@isTest
public class OrderItemTriggerHandlerTest {
    
    @testSetup static void setup() {
        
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
                new Trigger_Switch__c (Name='QuoteLineTrigger',Trigger_Function__c  =false)
                };
                    insert triggerSwitch;
        executionflowutility.doNotFireQuoteTrigger=true;
        Pricebook2 pricebook = new Pricebook2(Name = 'Pricebook', isActive = true);
        insert pricebook;
        
        D40_PH_Mapping__c d = new D40_PH_Mapping__c(Solution_Name__c = 'test');
        insert d;
        
        Product_Group__c pg = new Product_Group__c(Name = 'test', name__c = 'test');
        insert pg;
        
        Product_Hierarchy__c ph = new Product_Hierarchy__c();
        ph.name = 'test';
        ph.D40_Value__c = d.Id;
        ph.Business_Unit__c = 'Information Management'; //Filters solution area
        ph.Solution_Area__c = 'Database Management';  //Filters product family
        ph.Level2__c = 'Toad Oracle';           //Product Family, filters product interest
        ph.Level3__c = 'Toad for Oracle';       //Product Interest
        ph.Product_Group__c = pg.Id;
        ph.Segment__c = 'test';
        ph.Assignment_Sales_Team__c=pg.id;
        insert ph;
        
        Product2 product = new Product2(name='AAA-BBB-PB',family='License', SBQQ__SubscriptionTerm__c = 12, Product_Hierarchy__c = ph.Id,SBQQ__ChargeType__c = 'One-Time',
                                        blng__BillingRule__c = createBillingRule().Id,blng__RevenueRecognitionRule__c = createRevenueRecognitionRule().id,blng__TaxRule__c = createtaxRule().Id,Tenant_Group__c = 'testgroup');
        insert product;
        
        PricebookEntry pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = product.Id, Isactive=true, UnitPrice=100);
        insert pe;
        PricebookEntry pE1 = new PricebookEntry(PriceBook2id = pricebook.id, Product2Id = product.Id, Isactive=true, UnitPrice=100);       //USD
        insert pe1; 
        
        //GK Start
        
        
        Product2 productTwo = new Product2(name='AAA-BBB-PS',Include_on_Price_List__c = true,IsActive = true,family='Maintenance', SBQQ__SubscriptionTerm__c = 12, Product_Hierarchy__c = ph.Id,SBQQ__ChargeType__c = 'One-Time',blng__BillingRule__c = createBillingRule().Id,blng__RevenueRecognitionRule__c = createRevenueRecognitionRule().id,blng__TaxRule__c = createtaxRule().Id,Tenant_Group__c = 'testgroup');
        insert productTwo;
        
        PricebookEntry spe2 = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = productTwo.Id, Isactive=true, UnitPrice=100);
        insert spe2;
        PricebookEntry pE2 = new PricebookEntry(PriceBook2id = pricebook.id, Product2Id = productTwo.Id, Isactive=true, UnitPrice=100);       //USD
        insert pE2; 
        
        Product2 productKS = new Product2(name='AAA-BBB-KS',Include_on_Price_List__c = true,IsActive = true,family='Maintenance', SBQQ__SubscriptionTerm__c = 12, Product_Hierarchy__c = ph.Id,SBQQ__ChargeType__c = 'One-Time',blng__BillingRule__c = createBillingRule().Id,blng__RevenueRecognitionRule__c = createRevenueRecognitionRule().id,blng__TaxRule__c = createtaxRule().Id,Tenant_Group__c = 'testgroup',
                                         Product_Type2__c='SAAS');
        insert productKS;
        
        PricebookEntry spe3 = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = productKS.Id, Isactive=true, UnitPrice=100);
        insert spe3;
        PricebookEntry pE3 = new PricebookEntry(PriceBook2id = pricebook.id, Product2Id = productKS.Id, Isactive=true, UnitPrice=100);       //USD
        insert pE3;  
        
        SBQQ__ProductFeature__c pf1 = new 	SBQQ__ProductFeature__c(Name='Prepaid Maintenance - AAA-BBB-PS',SBQQ__Number__c=1,SBQQ__ConfiguredSKU__c=productKS.id,SBQQ__OptionSelectionMethod__c='Click');
        insert pf1; 
        
        sbqq__ProductOption__c opKS = new sbqq__ProductOption__c(sbqq__configuredSKU__c = product.ID, sbqq__optionalSKU__c = productKS.id, sbqq__selected__c = true, sbqq__required__c = true, sbqq__quantity__c = 1, sbqq__number__c = 1,SBQQ__Type__c='Related Product');
        insert opKS;  
        
        sbqq__ProductOption__c op3 = new sbqq__ProductOption__c(sbqq__configuredSKU__c = productKS.ID, sbqq__optionalSKU__c = productTwo.id, sbqq__selected__c = true, sbqq__required__c = true, sbqq__quantity__c = 1, sbqq__number__c = 1,SBQQ__Type__c='Related Product');
        insert op3;          
        
        //GK End
        
        
        
        Account acc = new Account(Name = 'Test', City__c = 'Aliso Viejo', Phone = '235-345-4564', Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-AX4BC4');
        insert acc;
        
        Contact con = new Contact();
        con.FirstName = 'test';
        con.LastName = 'test';
        con.AccountId = acc.Id;
        insert con;

        Map<String, RecordType> rt = Utils.getRecordTypes('Opportunity');
        
        Opportunity opp = new Opportunity(Name = 'Test', StageName = '07 - Won & Submitted', CloseDate = System.today(), ForecastCategoryName = 'Pipeline', AccountId = acc.id, Competitor_Status__c='No Competition');
        opp.RecordTypeId = rt.get('New').Id;
        opp.EC_Begin_Shaping_VisionMatchd__c = true;
        opp.EC_Customer_Agrees_to_Discovery__c = true;
        opp.EC_Customer_Agrees_to_Fit_POC__c = true;
        opp.EC_Customer_Agrees_to_Meeting__c = true;
        opp.EC_Customer_Articulates_Why_Quest_WhyNow__c = true;
        opp.EC_Customer_Receives_FinalApprovedQuote__c = true;
        opp.EC_EB_Receives_Proposal__c = true;
        opp.EC_Initial_Mutual_Plan_Built__c = true;
        opp.EC_Key_Stakeholders_Identified__c = true;
        opp.EC_PO_Paperwork_Received__c = true;
        opp.EC_Power_Agrees_to_VisionMatchd__c = true;
        opp.EC_Technical_Win_Confirmed__c = true;
        OpportunityTriggerHandler.skipTriggerProcessing = false;
        OpportunityTriggerHandler.skipTriggerProcessing = false;
        
        insert opp;
        
        SBQQ__Quote__c q = new SBQQ__Quote__c (
            SBQQ__PricebookId__c = pricebook.id,
            Quote_Name__c = 'TestOrderQuote',
            Siebel_Row_Id__c='OrderQuote',
            Quote_Number__c = 'TestOrderQuote',
            Revision__c= 1, 
            SBQQ__Primary__c = true,
            SBQQ__Account__c = acc.Id,
            SBQQ__Opportunity2__c= opp.Id,
            Bill_To_Account__c=acc.id,
            Ship_To_Account__c=acc.id,
            Active__c=true,
            Status_Siebel__c='draft',
            ApprovalStatus__c='Approved',
            Estimated_Tax__c=null,
            Oracle_VAT_Status__c='',
            Ship_To_Tax_Area_Id__c='',
            Bill_To_Oracle_Customer__c='',
            VAT_Registration_Number__c='',
            Doc_Cloud_Upload_Status__c=false,
            SBQQ__StartDate__c=Date.today(),
            SBQQ__PrimaryContact__c = con.id,
            SBQQ__Status__c = 'Draft',
            Bill_To_Contact__c = con.id,
            Ship_To_Contact__c = con.id,
            End_User_Account__c = acc.id,
            End_User_Contact__c = con.id
        );
        insert q;
        
    }
    public static Order createOrder(Id quoteId, Id accountId){
        Order order = new Order(
            Name = 'TEST_ORDER_NAME',
            AccountId = accountId,
            Pricebook2Id = Test.getStandardPricebookId(),
            EffectiveDate = Date.today(),
            SBQQ__Quote__c = quoteId,
            type__c = 'Subscription Only',
            blng__BillingDayOfMonth__c = '1'
        );
        
        insert order;
        
        //List<Order> selectedOrders = [select id from Order];
        //System.assert(selectedOrders.size() == 1, 'Order doesn\t create');
        
        return order;
    }
    
    
    public static blng__BillingRule__c createBillingRule(){
        
        blng__BillingRule__c billingRule = new blng__BillingRule__c();
        billingRule.Name = 'test blng rule';
        billingRule.blng__InitialBillingTrigger__c = 'Order Product Activation Date';
        billingRule.blng__PartialPeriodTreatment__c = 'Separate';
        billingRule.blng__GenerateInvoices__c = 'Yes';
        billingRule.blng__Active__c = true;
        insert billingRule;
        return billingRule;
    }
    public static blng__RevenueRecognitionRule__c createRevenueRecognitionRule() {
        blng__RevenueRecognitionRule__c revenueRecognitionRule = new blng__RevenueRecognitionRule__c();
        revenueRecognitionRule.Name = 'someName';
        revenueRecognitionRule.blng__CreateRevenueSchedule__c = 'No';
        insert revenueRecognitionRule;
        return revenueRecognitionRule;
    }
    
    public static blng__TaxRule__c createtaxRule() {
        blng__TaxRule__c taxRule = new blng__TaxRule__c();
        taxRule.Name = 'some Name';
        insert taxRule;
        return taxRule;
    }
    public static OrderItem createOrderItemPS(Id productId, Id orderId, Id taxRuleId){
        PricebookEntry pbe = [SELECT Id, UnitPrice  FROM PricebookEntry WHERE Product2id = :productId AND Pricebook2Id = :Test.getStandardPricebookId() Limit 1];
        OrderItem oi = new OrderItem(
            OrderId           = orderId,
            Quantity          = 1,
            Product2Id        = productId,
            PricebookEntryId = pbe.Id,
            SBQQ__ChargeType__c = 'Recurring',
            SBQQ__BillingType__c = 'Arrears',
            SBQQ__BillingFrequency__c = 'Monthly',
            //     SBQQ__Activated__c = true,
            blng__InvoiceRunProcessingStatus__c = 'Pending Billing',
            blng__NextBillingDate__c = date.today().addDays(30),
            blng__TaxRule__c = taxRuleId,
            UnitPrice = pbe.UnitPrice,
            blng__BillableUnitPrice__c = pbe.UnitPrice,
            ServiceDate = Date.today()
            // SBQQ__Status__c = 'Activated'
        );
        insert oi;
        
        return oi;
    }
    public static OrderItem createOrderItemPB(Id productId, Id orderId, Id taxRuleId){
        
        PricebookEntry pbe = [SELECT Id, UnitPrice  FROM PricebookEntry WHERE Product2id = :productId AND Pricebook2Id = :Test.getStandardPricebookId() Limit 1];
        OrderItem oi = new OrderItem(
            OrderId           = orderId,
            Quantity          = 1,
            Product2Id        = productId,
            PricebookEntryId = pbe.Id,
            SBQQ__ChargeType__c = 'One-Time',
            
            blng__InvoiceRunProcessingStatus__c = 'Pending Billing',
            blng__NextBillingDate__c = date.today().addDays(30),
            blng__TaxRule__c = taxRuleId,
            UnitPrice = pbe.UnitPrice,
            blng__BillableUnitPrice__c = pbe.UnitPrice,
            ServiceDate = Date.today()
            //    SBQQ__Status__c = 'Activated'
        );
        insert oi;
        
        //List<OrderItem> selectedOrderItems = [select id from OrderItem];
        //System.assert(selectedOrderItems.size() == 1, 'OrderItem  doesn\t create');
        
        return oi;
    }
    
    private static testmethod void test_GKorderComplianceCheck_items() {
        
        List<SBQQ__Quote__c> quotes = [SELECT Id,SBQQ__Quote__c.SBQQ__Account__c FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'OrderQuote' LIMIT 1];
        System.assertEquals(1, quotes.size(), 'Quote could not be found for test "test_orderCreationBoomi"');
        
        List<Product2> products = [SELECT Id FROM Product2 WHERE Name = 'AAA-BBB-PB' LIMIT 1];
        System.assertEquals(1, products.size(), 'Product AAA-BBB-PB could not be found for test "test_orderCreationBoomi"');
        
        SBQQ__Quote__c q = quotes[0];
        Product2 p = products[0];
        
        Product2 ksproduct = [SELECT Id FROM Product2 WHERE Name = 'AAA-BBB-KS' LIMIT 1];
        
        Test.startTest();
        
        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.SBQQ__Quote__c = q.Id;
        ql.SBQQ__Product__c = p.id;
        ql.SBQQ__Quantity__c = 1;
        ql.Quote_Line_Type__c = 'Perpetual License/Maint.';
        insert ql;
        
        SBQQ__QuoteLine__c ql2 = new SBQQ__QuoteLine__c();
        ql2.SBQQ__Quote__c = q.Id;
        ql2.SBQQ__Product__c = ksproduct.id;
        ql2.SBQQ__Quantity__c = 1;
        ql2.SBQQ__RequiredBy__c=ql.Id;
        ql2.Quote_Line_Type__c='Forward Maintenance';
        insert ql2; 
        
        q.ApprovalStatus__c = 'Approved';
        q.SBQQ__Status__c='5 - Pending Order Creation';
        update q;        
        System.debug('Quote - '+q);
        
        blng__TaxRule__c taxRule = [SELECT Id FROM blng__TaxRule__c WHERE Name =: 'some Name' LIMIT 1];
        SBQQ__ProductFeature__c productfeatureObj = new SBQQ__ProductFeature__c(
            Name = 'Back Maintenance - PNG-TOD-PB',
            CurrencyIsoCode = 'USD',
            SBQQ__ConfiguredSKU__c = products[0].id,
            SBQQ__MaxOptionCount__c = 2,
            SBQQ__Number__c = 10);
        insert productfeatureObj;
        
        SBQQ__ProductOption__c productoptionObj = new SBQQ__ProductOption__c(
            CurrencyIsoCode = 'USD',
            SBQQ__ConfiguredSKU__c = products[0].id,
            SBQQ__Feature__c = productfeatureObj.id,
            SBQQ__Number__c = 2,
            SBQQ__OptionalSKU__c = '01t14000006CwHSAA0',
            SBQQ__Type__c = 'Related Product',
            Account_Type__c = 'Commercial',
            DL1300_MemoryCapacity_Options__c = '2TB w/16GB',
            DL4300_Hardware_Configurations__c = '5-10TB (64GB)',
            DL_Duration__c = '1 Year',
            DL_Existing_Hardware__c = 'DL4300',
            DL_Hardware_Warranty__c = 'Next Business Day',
            DL_Support_Options__c = 'Business Critical',
            DR_Duration__c = '3 Year',
            DR_Virtual_Appliance_Type__c = 'DR2000V',
            Duration__c = '3 Year',
            Hardware_Warranty_Level__c = 'Next Business Day',
            Kace_Support_Options__c = 'Business Critical',
            New_Or_Add_On__c = 'New',
            Support_Level__c = 'Business Critical',
            Shipping_Region__c = 'US',
            Is_Back_Maintainance__c = true);
        insert productoptionObj;
        Order order2 =createOrder(q.Id, q.SBQQ__Account__c);
        order2.type__c = 'Subscription Only';
        update order2;
        system.debug('order2.type__c'+ order2.type__c);
        List<OrderItem> orderitemList = new List<OrderItem>();
        blng__FinanceBook__c financebookObj = new blng__FinanceBook__c(
            Name = 'Accounting FB - Quest Software Inc',
            CurrencyIsoCode = 'USD',
            blng__Active__c = true,
            blng__FinancePeriodDuration__c = 'Monthly',
            blng__PeriodType__c = 'Accounting');
        insert financebookObj;
        blng__LegalEntity__c legalentityObj = new blng__LegalEntity__c(
            Name = 'US Entity - Quest Software Inc.',
            CurrencyIsoCode = 'USD',
            blng__Active__c = true,
            blng__Country__c = 'United States',
            ShipToLegalEntity__c = '84 - United States');
        insert legalentityObj;
        blng__GLRule__c glruleObj = new blng__GLRule__c(
            Name = 'GL Rule - US Entity - Quest Software Inc',
            CurrencyIsoCode = 'USD',
            blng__Active__c = true,
            blng__Notes__c = 'Post Invoice GL Rule');
        insert glruleObj;
        
        blng__BillingRule__c billingruleObj = new blng__BillingRule__c(
            Name = 'Billing Rule ALL - Quest Software Inc',
            CurrencyIsoCode = 'USD',
            blng__Active__c = true,
            blng__AmendmentBillCycleDateAlignment__c = 'Do not align amended Order Product',
            blng__GenerateInvoices__c = 'Yes',
            blng__InitialBillingTrigger__c = 'Order Product Activation Date',
            blng__Notes__c = 'Sales Motion - Assisted Sales',
            blng__PartialPeriodTreatment__c = 'Combine');
        insert billingruleObj;
        
        blng__BillingTreatment__c billingtreatmentObj = new blng__BillingTreatment__c(
            Name = 'Billing Treatment - Quest Software Inc',
            CurrencyIsoCode = 'USD',
            blng__Active__c = true,
            blng__BillingRule__c= billingruleObj.id,
            blng__BillingFinanceBook__c = financebookObj.id,
            blng__BillingGLRule__c = glruleObj.id,
            blng__BillingLegalEntity__c = legalentityObj.id,
            blng__CancellationRule__c = 'LIFO by Order Product Creation Date');
        insert billingtreatmentObj;
        
        OrderItem oi = createOrderItemPB(p.Id, order2.Id, taxRule.Id);
        oi.SBQQ__QuoteLine__c = ql.Id;
        update oi;
        orderitemList.add(oi);
        OrderItem oi2 = createOrderItemPS(ksproduct.Id, order2.Id, taxRule.Id);
        oi.SBQQ__QuoteLine__c = ql2.Id;
        update oi2;
        orderitemList.add(oi2);
        order2.RecordTypeId=Schema.SObjectType.order.getRecordTypeInfosByName().get('SHO').getRecordTypeId();
        update order2;
        delete oi2;
        OrderItem oi3 = createOrderItemPS(ksproduct.Id, order2.Id, taxRule.Id);
       // OrderItemTriggerHandler.fakeIt();
        OrderItemTriggerHandler.setLegalEntity(orderitemList,null);
        /* List<Order> orders = [SELECT Id,Status,Type__c,TotalAmount,Quote_Source__c,PSOProductCount__c,PSO_Required_Count__c FROM order];
Order order = orders != null ? orders[0] : null;
Order oldorder = orders != null ? orders[0] : null;
System.assert(order != null, 'Order is created');

Account BTAcc = [SELECT Id,Status__c FROM Account WHERE Name='Test' LIMIT 1];
OrderTriggerHandler.isPaymentMethodBillMe(q);
OrderTriggerHandler.isPaymentMethodCC(q);
OrderTriggerHandler.isPaymentLt10000(q,order);
OrderTriggerHandler.webOrderEligigbleForBackOffice(BTAcc, null,null,order, q);

OrderTriggerHandler.sendForComplianceCheck(new Set<Id>{order.Id});
OrderTriggerHandler.createOEOrderCase(orders,new Map<Id,order>{order.Id=>order});
OrderTriggerHandler.runAfterUpdateOnce = true;
//   order.Quote_Source__c ='Web';
order.status ='Compliance Hold';
update order;
List<orderitem> orderitems = [SELECT Id,Line_number__C, quote_line_type__c, product_code__C, sbqq__requiredby__c ,related_license_item_id__C FROM orderitem where orderid=:order.Id ];
List<orderitem> orderitemsupd= new List<orderitem>();
//    Map<Id, OrderItem> oldOrderItems=new Map<Id,OrderItem>();
for(orderitem o : orderitems){
if(o.product_code__C == 'AAA-BBB-PB')	o.Quote_Line_Type__c = 'Perpetual License/Maint.';
if(o.product_code__C == 'AAA-BBB-KS')  o.Quote_Line_Type__c = 'Forward Maintenance';
orderitemsupd.add(o);
//   oldOrderItems.put(o.Id,o);
}
if(orderitemsupd.size() > 0) update orderitemsupd;
//    OrderItemTriggerHandler.assignValuesFromQuoteLine(orderitemsupd, oldOrderItems);
system.debug('GK- orderitems: '+ orderitemsupd);*/
        
        
        Test.stopTest();
    }
    
    
}