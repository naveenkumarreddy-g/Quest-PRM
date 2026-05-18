@isTest class OrderTriggerHandlerTest {
    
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
            new Trigger_Switch__c (Name='QuoteLineTrigger',Trigger_Function__c  =false),
            new Trigger_Switch__c (Name = 'Account_Territory_Assignment', Trigger_Function__c = false)
        };
        insert triggerSwitch;
        
        ServerUrl__c objSU = new ServerUrl__c(Name='Order_Payment_API', 
                                              ServerUrl__c='https://test.bpht.com', 
                                              APIKey__c='testapikey');
        insert objSU;
        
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

        Product2 product = new Product2(Product_family__c = 'Desktop Authority', name='AAA-BBB-PB',family='License', SBQQ__SubscriptionTerm__c = 12, Product_Hierarchy__c = ph.Id,SBQQ__ChargeType__c = 'One-Time',
                                       blng__BillingRule__c = createBillingRule().Id,blng__RevenueRecognitionRule__c = createRevenueRecognitionRule().id,blng__TaxRule__c = createtaxRule().Id,Tenant_Group__c = 'testgroup');
        insert product;

        PricebookEntry pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = product.Id, Isactive=true, UnitPrice=100);
        insert pe;
        PricebookEntry pE1 = new PricebookEntry(PriceBook2id = pricebook.id, Product2Id = product.Id, Isactive=true, UnitPrice=100);       //USD
        insert pe1; 

        //GK Start
        
         
        Product2 productTwo = new Product2(Product_family__c = 'Desktop Authority', name='AAA-BBB-PS',Include_on_Price_List__c = true,IsActive = true,family='Maintenance', SBQQ__SubscriptionTerm__c = 12, Product_Hierarchy__c = ph.Id,SBQQ__ChargeType__c = 'One-Time',blng__BillingRule__c = createBillingRule().Id,blng__RevenueRecognitionRule__c = createRevenueRecognitionRule().id,blng__TaxRule__c = createtaxRule().Id,Tenant_Group__c = 'testgroup');
        insert productTwo;

        PricebookEntry spe2 = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = productTwo.Id, Isactive=true, UnitPrice=100);
        insert spe2;
        PricebookEntry pE2 = new PricebookEntry(PriceBook2id = pricebook.id, Product2Id = productTwo.Id, Isactive=true, UnitPrice=100);       //USD
        insert pE2; 
         
        Product2 productKS = new Product2(Product_family__c = 'Desktop Authority', name='AAA-BBB-KS',Include_on_Price_List__c = true,IsActive = true,family='Maintenance', SBQQ__SubscriptionTerm__c = 12, Product_Hierarchy__c = ph.Id,SBQQ__ChargeType__c = 'One-Time',blng__BillingRule__c = createBillingRule().Id,blng__RevenueRecognitionRule__c = createRevenueRecognitionRule().id,blng__TaxRule__c = createtaxRule().Id,Tenant_Group__c = 'testgroup');
        insert productKS;

        PricebookEntry spe3 = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = productKS.Id, Isactive=true, UnitPrice=100);
        insert spe3;
        PricebookEntry pE3 = new PricebookEntry(PriceBook2id = pricebook.id, Product2Id = productKS.Id, Isactive=true, UnitPrice=100);       //USD
        insert pE3;  
         
        SBQQ__ProductFeature__c pf1 = new   SBQQ__ProductFeature__c(Name='Prepaid Maintenance - AAA-BBB-PS',SBQQ__Number__c=1,SBQQ__ConfiguredSKU__c=productKS.id,SBQQ__OptionSelectionMethod__c='Click');
        insert pf1; 
        
        sbqq__ProductOption__c opKS = new sbqq__ProductOption__c(sbqq__configuredSKU__c = product.ID, sbqq__optionalSKU__c = productKS.id, sbqq__selected__c = true, sbqq__required__c = true, sbqq__quantity__c = 1, sbqq__number__c = 1,SBQQ__Type__c='Related Product');
        insert opKS;  
         
        sbqq__ProductOption__c op3 = new sbqq__ProductOption__c(sbqq__configuredSKU__c = productKS.ID, sbqq__optionalSKU__c = productTwo.id, sbqq__selected__c = true, sbqq__required__c = true, sbqq__quantity__c = 1, sbqq__number__c = 1,SBQQ__Type__c='Related Product');
        insert op3;          
        
        //GK End
       
        Country__c country = new Country__c(Name='Test' , Global_Geographic_Region__c ='APJ',Active__c=True);
        insert country;
        
        Account acc = new Account (Name = 'Test', City__c = 'Aliso Viejo',Country__c=country.id, Phone = '235-345-4564', Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-AX4BC4');
        insert acc;

        Contact con = new Contact();
        con.FirstName = 'test';
        con.LastName = 'test';
        con.AccountId = acc.Id;
        con.Email = 'test@gmail.com';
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
            End_User_Contact__c = con.id,
            BillingDayOfMonth__c = '6'
        );
        insert q;

    }


    private static testmethod void test_orderComplianceCheck() {

        List<SBQQ__Quote__c> quotes = [SELECT Id,SBQQ__Account__c FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'OrderQuote' LIMIT 1];
        System.assertEquals(1, quotes.size(), 'Quote could not be found for test "test_orderCreationBoomi"');

        List<Product2> products = [SELECT Id FROM Product2 WHERE Name = 'AAA-BBB-PB' LIMIT 1];
        System.assertEquals(1, products.size(), 'Product AAA-BBB-PB could not be found for test "test_orderCreationBoomi"');

        SBQQ__Quote__c q = quotes[0];
        Product2 p = products[0];

        Test.startTest();

        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.SBQQ__Quote__c = q.Id;
        ql.SBQQ__Product__c = p.id;
        ql.SBQQ__Quantity__c = 1;
        insert ql;

        q.ApprovalStatus__c = 'Approved';
        q.SBQQ__Status__c='5 - Pending Order Creation';
        q.BillingDayOfMonth__c = '6';
        update q;        
        System.debug('Quote - '+q);

    //    q.SBQQ__Ordered__c=true;
    //    update q;
        blng__TaxRule__c taxRule = [SELECT Id FROM blng__TaxRule__c WHERE Name =: 'some Name' LIMIT 1];
        Order order2 =createOrder(q.Id, q.SBQQ__Account__c);
        OrderItem oi = createOrderItemPB(p.Id, order2.Id, taxRule.Id);
        oi.SBQQ__QuoteLine__c = ql.Id; 
        update oi;
        
        List<Order> orders = [SELECT Id,Status,TotalAmount,Quote_Source__c,PSOProductCount__c,PSO_Required_Count__c FROM order];
        Order order = orders != null ? orders[0] : null;
        System.assert(order != null, 'Order is created');

        Account BTAcc = [SELECT Id,Status__c FROM Account WHERE Name='Test' LIMIT 1];
        OrderTriggerHandler.isPaymentMethodBillMe(q);
        OrderTriggerHandler.isPaymentMethodCC(q);
        OrderTriggerHandler.isPaymentLt10000(q,order);
        BTAcc.Status__c = 'Approved';
        update BTAcc;
        OrderTriggerHandler.webOrderEligigbleForBackOffice(BTAcc, BTAcc, BTAcc, order, q);

        OrderTriggerHandler.sendForComplianceCheck(new Set<Id>{order.Id});

        OrderTriggerHandler.runAfterUpdateOnce = true;
        order.Quote_Source__c ='Web';
        order.status ='10-Completed';
        update order;


        Test.stopTest();
    }

        private static testmethod void test_GKorderComplianceCheck_items() {

        List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'OrderQuote' LIMIT 1];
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
        q.Order_Fulfillment_Type__c = GlobalConstant.ORDER_TYPE_LICENSE;
        update q;        
        System.debug('Quote - '+q);

        blng__TaxRule__c taxRule = [SELECT Id FROM blng__TaxRule__c WHERE Name =: 'some Name' LIMIT 1];
        Order order2 =createOrder(q.Id, q.SBQQ__Account__c);
                OrderItem oi = createOrderItemPB(p.Id, order2.Id, taxRule.Id);
                oi.SBQQ__QuoteLine__c = ql.Id;
                update oi;
        OrderItem oi2 = createOrderItemPS(ksproduct.Id, order2.Id, taxRule.Id);
                oi.SBQQ__QuoteLine__c = ql2.Id;
                update oi2;
        

        List<Order> orders = [SELECT Id,Status,Type__c,TotalAmount,Quote_Source__c,PSOProductCount__c,PSO_Required_Count__c FROM order];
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
             if(o.product_code__C == 'AAA-BBB-PB')  o.Quote_Line_Type__c = 'Perpetual License/Maint.';
             if(o.product_code__C == 'AAA-BBB-KS')  o.Quote_Line_Type__c = 'Forward Maintenance';
             orderitemsupd.add(o);
          //   oldOrderItems.put(o.Id,o);
         }
         if(orderitemsupd.size() > 0) update orderitemsupd;
     //    OrderItemTriggerHandler.assignValuesFromQuoteLine(orderitemsupd, oldOrderItems);
        system.debug('GK- orderitems: '+ orderitemsupd);


        Test.stopTest();
    }

    private static testmethod void test_orderComplianceCheck2() {

        List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'OrderQuote' LIMIT 1];
        System.assertEquals(1, quotes.size(), 'Quote could not be found for test "test_orderCreationBoomi"');

        List<Product2> products = [SELECT Id FROM Product2 WHERE Name = 'AAA-BBB-PB' LIMIT 1];
        System.assertEquals(1, products.size(), 'Product AAA-BBB-PB could not be found for test "test_orderCreationBoomi"');

        SBQQ__Quote__c q = quotes[0];
        Product2 p = products[0];

        Test.startTest();

        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.SBQQ__Quote__c = q.Id;
        ql.SBQQ__Product__c = p.id;
        ql.SBQQ__Quantity__c = 1;
        insert ql;

        q.ApprovalStatus__c = 'Approved';
        q.SBQQ__Status__c='5 - Pending Order Creation';
        q.BillingDayOfMonth__c = '6';
        update q;        
        System.debug('Quote - '+q);

        q.SBQQ__Ordered__c=true;
        //update q;
        
        createOrder(q.Id, q.SBQQ__Account__c);

        List<Order> orders = [SELECT Id,Status,TotalAmount,Quote_Source__c,PSOProductCount__c,PSO_Required_Count__c FROM order];
        Order order = orders != null ? orders[0] : null;
        Order oldorder = orders != null ? orders[0] : null;
        System.assert(order != null, 'Order is created');

        Account BTAcc = [SELECT Id,Status__c FROM Account WHERE Name='Test' LIMIT 1];
        OrderTriggerHandler.isPaymentMethodBillMe(q);
        OrderTriggerHandler.isPaymentMethodCC(q);
        OrderTriggerHandler.isPaymentLt10000(q,order);
        OrderTriggerHandler.webOrderEligigbleForBackOffice(BTAcc, null,null,order, q);

        OrderTriggerHandler.sendForComplianceCheck(new Set<Id>{order.Id});

        OrderTriggerHandler.runAfterUpdateOnce = true;
     //   order.Quote_Source__c ='Web';
        order.status ='Compliance Hold';
        update order;


        Test.stopTest();
    }

    
    private static testmethod void test_orderWebQuote() {

        List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'OrderQuote' LIMIT 1];
        System.assertEquals(1, quotes.size(), 'Quote could not be found for test "test_orderCreationBoomi"');

        List<Product2> products = [SELECT Id FROM Product2 WHERE Name = 'AAA-BBB-PB' LIMIT 1];
        System.assertEquals(1, products.size(), 'Product AAA-BBB-PB could not be found for test "test_orderCreationBoomi"');

        SBQQ__Quote__c q = quotes[0];
        Product2 p = products[0];

        Test.startTest();

        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.SBQQ__Quote__c = q.Id;
        ql.SBQQ__Product__c = p.id;
        ql.SBQQ__Quantity__c = 1;
        insert ql;

        q.Quote_Source__c = 'Web';
        q.ApprovalStatus__c = 'Approved';
        q.SBQQ__Status__c='5 - Pending Order Creation';
        q.BillingDayOfMonth__c = '6';
        update q;        
        system.debug('Quote - ' + q);
        
        q.SBQQ__Ordered__c=true;
        //update q;
		
        Order objOrd = createOrder(q.Id, q.SBQQ__Account__c);
        
        blng__TaxRule__c taxRule = [SELECT Id FROM blng__TaxRule__c WHERE Name =: 'some Name' LIMIT 1];
		OrderItem oi = createOrderItemPB(p.Id, objOrd.Id, taxRule.Id);
           
        List<Order> orders = [select Id,Status from order];
        Order order = orders != null ? orders[0] : null;
        System.assert(order != null, 'Order is created');

        Opportunity o = [Select Id from Opportunity limit 1];

        OrderTriggerHandler.runAfterUpdateOnce = true;

        order.Quote_Source__c ='Web';
        order.status ='10-Completed';
        order.OpportunityId = o.Id;
        update order;

        boolean retVal=    Q2CUtility.oracleOrderTypeValidation(order,q);
        System.assert(retVal != null,'Oracle type valid');
        Map<Id,Order> oldOrder = new Map<Id,Order>();
        oldOrder.put(order.Id,order);
        OrderTriggerHandler.setOpportunityToBooked(new List<Order>{order},oldOrder);

        Test.stopTest();
    }


    private static testmethod void test_orderCreationBoomi() {

        List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'OrderQuote' LIMIT 1];
        System.assertEquals(1, quotes.size(), 'Quote could not be found for test "test_orderCreationBoomi"');

        List<Product2> products = [SELECT Id FROM Product2 WHERE Name = 'AAA-BBB-PB' LIMIT 1];
        System.assertEquals(1, products.size(), 'Product AAA-BBB-PB could not be found for test "test_orderCreationBoomi"');

        SBQQ__Quote__c q = quotes[0];
        Product2 p = products[0];

        Test.startTest();

        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.sbqq__quote__c = q.Id;
        ql.SBQQ__Product__c = p.id;
        ql.SBQQ__Quantity__c = 1;
        insert ql;
        

        q.ApprovalStatus__c = 'Approved';
        q.SBQQ__Status__c='5 - Pending Order Creation';
        q.BillingDayOfMonth__c = '6';
        update q;        
        System.debug('Quote - ' + q);

        q.SBQQ__Ordered__c=true;
        //update q;
        
        createOrder(q.Id, q.SBQQ__Account__c);
         
        List<Order> orders = [select Id FROM order];
        Order order = orders != null ? orders[0] : null;
        System.assert(order != null, 'Order is created');

        
        OrderTriggerHandler.runAfterUpdateOnce = true;
        order.status ='4-Submit to Oracle';
        update order;
		Test.stopTest();

    }


    static testMethod void orderCreateAndCancel() {

        List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'OrderQuote' LIMIT 1];
        System.assertEquals(1, quotes.size(), 'Quote could not be found for test "orderCreateAndCancel"');

        List<Product2> products = [SELECT Id FROM Product2 WHERE Name = 'AAA-BBB-PB' LIMIT 1];
        System.assertEquals(1, products.size(), 'Product AAA-BBB-PB could not be found for test "orderCreateAndCancel"');

        SBQQ__Quote__c q = quotes[0];
        q.BillingDayOfMonth__c = '6';
        update q;
        Product2 p = products[0];

        Test.startTest();

        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.sbqq__quote__c = q.Id;
        ql.SBQQ__Product__c = p.id;
        ql.SBQQ__Quantity__c = 1;
        insert ql;
        

        q.SBQQ__Ordered__c = true;
        //update q;
        
		Order objOrd = createOrder(q.Id, q.SBQQ__Account__c);
        
        blng__TaxRule__c taxRule = [SELECT Id FROM blng__TaxRule__c WHERE Name =: 'some Name' LIMIT 1];
		OrderItem oi = createOrderItemPB(p.Id, objOrd.Id, taxRule.Id);
        
        List<Order> orders = [SELECT Id, Status FROM Order WHERE SBQQ__Quote__c=:q.Id LIMIT 1];
        System.assertNotEquals(0, orders.size(), 'No orders created for "orderCreateAndCancel"');

        Test.stopTest();

        OrderTriggerHandler.runAfterUpdateOnce = true;
        Order o = orders[0];
        o.Status = '11-Cancelled';

        update o;
    }

    
    @isTest
    static void testSetOrderStatusAfterInsert() {
        
        List<Order> orders = [SELECT Id,Status,Type__c,TotalAmount,Quote_Source__c,PSOProductCount__c,PSO_Required_Count__c FROM order];
        if (!orders.isEmpty()) {
            Order order = orders != null ? orders[0] : null;
            order.Quote_Source__c = 'Web';
            update order;
            Map<Id, Order> oldOrders =  new  Map<Id, Order>{order.Id=>order};
                Test.startTest();
            OrderTriggerHandler.setOrderStatusAfterInsert(orders, oldOrders);
            Test.stopTest();
        }
    }
    
       @isTest
    static void testSetOrderStatusCancelAfterApproval() {
        
        
        List<Order> orders = [SELECT Id,Status,Type__c,TotalAmount,Quote_Source__c,PSOProductCount__c,PSO_Required_Count__c FROM order];
        if (!orders.isEmpty()) {
            Order order = orders != null ? orders[0] : null;
            order.Status = '1-Prof. Services Approved';
            update order;
             order.Status = '11-Cancelled';
             update order;
            
        } 
    }
    
 public static Order createOrder(Id quoteId, Id accountId){
        Order order = new Order(
            Name = 'TEST_ORDER_NAME',
            AccountId = accountId,
            Pricebook2Id = Test.getStandardPricebookId(),
            EffectiveDate = Date.today(),
            SBQQ__Quote__c = quoteId,
            blng__BillingDayOfMonth__c = '6'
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
//Product2 product = new Product2(name='AAA-BBB-PB',family='License', SBQQ__SubscriptionTerm__c = 12, Product_Hierarchy__c = ph.Id,SBQQ__ChargeType__c = 'One-Time',
  //     blng__BillingRule__c = createBillingRule().Id,blng__RevenueRecognitionRule__c = createRevenueRecognitionRule().id,blng__TaxRule__c = createtaxRule().Id);
//        insert product;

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
            SBQQ__SubscriptionTerm__c = 12,
            SBQQ__DefaultSubscriptionTerm__c = 12,
            SBQQ__ProductSubscriptionType__c= 'Renewable',
            SBQQ__SubscriptionPricing__c ='Fixed Price',
            SBQQ__SubscriptionType__c = 'Renewable',
            ServiceDate = Date.today()
           // SBQQ__Status__c = 'Activated'
        );
        insert oi;

        //List<OrderItem> selectedOrderItems = [select id from OrderItem];
        //System.assert(selectedOrderItems.size() == 1, 'OrderItem  doesn\t create');

        return oi;
    }
  public static OrderItem createOrderItemPB(Id productId, Id orderId, Id taxRuleId){
//Product2 product = new Product2(name='AAA-BBB-PB',family='License', SBQQ__SubscriptionTerm__c = 12, Product_Hierarchy__c = ph.Id,SBQQ__ChargeType__c = 'One-Time',
  //     blng__BillingRule__c = createBillingRule().Id,blng__RevenueRecognitionRule__c = createRevenueRecognitionRule().id,blng__TaxRule__c = createtaxRule().Id);
//        insert product;

        PricebookEntry pbe = [SELECT Id, UnitPrice  FROM PricebookEntry WHERE Product2id = :productId AND Pricebook2Id = :Test.getStandardPricebookId() Limit 1];
        OrderItem oi = new OrderItem(
            OrderId           = orderId,
            Quantity          = 1,
            Product2Id        = productId,
            PricebookEntryId = pbe.Id,
            SBQQ__ChargeType__c = 'One-Time',
//            SBQQ__BillingType__c = 'Arrears',
//            SBQQ__BillingFrequency__c = 'Monthly',
        //    SBQQ__Activated__c = true,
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
    
     private static testmethod void test_GKorderComplianceCheck_items2() {

        List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'OrderQuote' LIMIT 1];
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
         set<id> orderidlist = new set<id>();
        //Order order2 =createOrder(q.Id, q.SBQQ__Account__c);
          Order order3 = new Order(
            Name = 'TEST_ORDER_NAME',
            AccountId = q.SBQQ__Account__c,
            Pricebook2Id = Test.getStandardPricebookId(),
            EffectiveDate = Date.today(),
            SBQQ__Quote__c = q.Id,
            type__c='License',
          	blng__BillingDayOfMonth__c = '6');
         insert order3;
         list<Order> ordernewList = new list<Order>();
         ordernewList.add(order3);
         Map<id,Order> ordermap = new Map<id,Order> ();
         order3.type__c='License';
         order3.AccountId=q.SBQQ__Account__c;
         ordermap.put(order3.id,order3);
        // update order3;
        
                OrderItem oi = createOrderItemPB(p.Id, order3.Id, taxRule.Id);
                oi.SBQQ__QuoteLine__c = ql.Id;
                update oi;
        OrderItem oi2 = createOrderItemPS(ksproduct.Id, order3.Id, taxRule.Id);
                oi.SBQQ__QuoteLine__c = ql2.Id;
                update oi2;
         orderidlist.add(order3.Id);

        List<Order> orders = [SELECT Id,Status,Type__c,TotalAmount,Quote_Source__c,PSOProductCount__c,PSO_Required_Count__c FROM order];
        Order order = orders != null ? orders[0] : null;
        Order oldorder = orders != null ? orders[0] : null;
        System.assert(order != null, 'Order is created');

        Account BTAcc = [SELECT Id,Status__c FROM Account WHERE Name='Test' LIMIT 1];
        OrderTriggerHandler.isPaymentMethodBillMe(q);
        OrderTriggerHandler.isPaymentMethodCC(q);
        OrderTriggerHandler.isPaymentLt10000(q,order);
        OrderTriggerHandler.webOrderEligigbleForBackOffice(BTAcc, null,null,order, q);

        OrderTriggerHandler.sendForComplianceCheck(new Set<Id>{order.Id});
        //OrderTriggerHandler.createOEOrderCase(orders,new Map<Id,order>{order.Id=>order});ordermap,ordernewList
        OrderTriggerHandler.createOEOrderCase(ordernewList,ordermap);
        OrderTriggerHandler.runAfterUpdateOnce = true;
         
     //   order.Quote_Source__c ='Web';
        order.status ='Compliance Hold';
        update order;
         List<orderitem> orderitems = [SELECT Id,Line_number__C, quote_line_type__c, product_code__C, sbqq__requiredby__c ,related_license_item_id__C FROM orderitem where orderid=:order.Id ];
         List<orderitem> orderitemsupd= new List<orderitem>();
     //    Map<Id, OrderItem> oldOrderItems=new Map<Id,OrderItem>();
         for(orderitem o : orderitems){
             if(o.product_code__C == 'AAA-BBB-PB')  o.Quote_Line_Type__c = 'Perpetual License/Maint.';
             if(o.product_code__C == 'AAA-BBB-KS')  o.Quote_Line_Type__c = 'Forward Maintenance';
             orderitemsupd.add(o);
          //   oldOrderItems.put(o.Id,o);
         }
         if(orderitemsupd.size() > 0) update orderitemsupd;
     //    OrderItemTriggerHandler.assignValuesFromQuoteLine(orderitemsupd, oldOrderItems);
        system.debug('GK- orderitems: '+ orderitemsupd);


        Test.stopTest();
    }
    
    private static testmethod void test_GKorderComplianceCheck_items3() {
        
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
        
        blng__PaymentGateway__c paymentgatewayObj = new blng__PaymentGateway__c(
            Name = 'CyberSource Quest',
            CurrencyIsoCode = 'USD',
            blng__Active__c = true,
            blng__Default__c = true,
            blng__GatewayType__c = 'CyberSource',
            csblng__MerchantId__c = '********',
            csblng__MerchantReference__c = '*****',
            csblng__TestMode__c = true,
            csblng__TransactionSecurityKey__c = 'E8X7+56P3wFk7MHJ+SppGfaWZ4uT8Y3K3Go3DqPpir1GCZVJoOwJEw30CSvC1zjJjeh+BR2o1uf8WVbdMWr5IscrKC2OYFFdmjiHiraagkGNYw1CZsbrMcq4uxNr7ZILWF/nfOv+rW+CIdQ0foBk5rNlEKiMZUiGi2apO6kIKi4NrT1YKFw0Q2f2zqKiRrM90de4D2G5SEL/OZPRQl0vGjzmCWmpxekM1acfwiaDEAOIlabOjv3W1pmTX1UhIJMcGWVLACLBJ4V3ZfvBPAdNgkHlE2SMoaGRB5DfEq1sI6n/rDMd5ALPJprDd1T18Vf5DPDh6Xo7RkLR/ncbfkb64g==');
        insert paymentgatewayObj;
        
        blng__PaymentMethod__c paymentmethodObj = new blng__PaymentMethod__c(
            CurrencyIsoCode = 'USD',
            blng__Active__c = true,
            blng__BillingCity__c = 'city1',
            blng__BillingCountry__c = 'United States',
            blng__BillingEmail__c = 'jd@jd.com',
            blng__BillingFirstName__c = 'John',
            blng__BillingLastName__c = 'D',
            blng__BillingStateProvince__c = 'CA',
            blng__BillingStreet__c = 'street1',
            blng__BillingZipPostal__c = '123456789',
            blng__CardExpirationMonth__c = '03',
            blng__CardExpirationYear__c = '2021',
            blng__CardNumber__c = '4111111111111111',
            blng__CardType__c = 'Visa',
            blng__GatewayResponse__c = 'Successful transaction',
            blng__Nameoncard__c = 'jd',
            blng__PaymentGatewayToken__c = '5885232288606551403011',
            blng__PaymentGateway__c = paymentgatewayObj.id,
            blng__PaymentType__c = 'Credit Card',
        blng__Account__c=q.SBQQ__Account__c);
        insert paymentmethodObj;
        Order order2 = new Order(
            Name = 'TEST_ORDER_NAME',
            AccountId = q.SBQQ__Account__c,
            Pricebook2Id = Test.getStandardPricebookId(),
            EffectiveDate = Date.today(),
            SBQQ__Quote__c = q.Id,
            type__c='License',
        Status ='Pending Credit Card Details',Quote_Source__c='Web',
        Billing_Payment_Method__c=paymentmethodObj.id,
        blng__BillingDayOfMonth__c = '6');
         insert order2;
        
        system.debug('order2.type__c'+ order2.type__c);
        List<OrderItem> orderitemList = new List<OrderItem>();
        
        contact con =[SELECT id FROM Contact LIMIT 1];
        OrderItem oi = createOrderItemPB(p.Id, order2.Id, taxRule.Id);
        oi.SBQQ__QuoteLine__c = ql.Id;
        
        update oi;
        orderitemList.add(oi);
        OrderItem oi2 = createOrderItemPS(ksproduct.Id, order2.Id, taxRule.Id);
        oi2.SBQQ__QuoteLine__c = ql2.Id;
        oi2.SBQQ__RequiredBy__c = oi.id;
        oi2.Quote_Line_Type__c ='Term License/Maint.';
        update oi2;
        
        order2.type__c = 'License';
      //  order2.Status ='11-Cancelled';
        update order2;
    }
    
     private static testmethod void test_GKorderComplianceCheck_items4() {
        
        List<SBQQ__Quote__c> quotes = [SELECT Id,SBQQ__Quote__c.SBQQ__Account__c,SBQQ__Opportunity2__c FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'OrderQuote' LIMIT 1];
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
        
        blng__PaymentGateway__c paymentgatewayObj = new blng__PaymentGateway__c(
            Name = 'CyberSource Quest',
            CurrencyIsoCode = 'USD',
            blng__Active__c = true,
            blng__Default__c = true,
            blng__GatewayType__c = 'CyberSource',
            csblng__MerchantId__c = '********',
            csblng__MerchantReference__c = '*****',
            csblng__TestMode__c = true,
            csblng__TransactionSecurityKey__c = 'E8X7+56P3wFk7MHJ+SppGfaWZ4uT8Y3K3Go3DqPpir1GCZVJoOwJEw30CSvC1zjJjeh+BR2o1uf8WVbdMWr5IscrKC2OYFFdmjiHiraagkGNYw1CZsbrMcq4uxNr7ZILWF/nfOv+rW+CIdQ0foBk5rNlEKiMZUiGi2apO6kIKi4NrT1YKFw0Q2f2zqKiRrM90de4D2G5SEL/OZPRQl0vGjzmCWmpxekM1acfwiaDEAOIlabOjv3W1pmTX1UhIJMcGWVLACLBJ4V3ZfvBPAdNgkHlE2SMoaGRB5DfEq1sI6n/rDMd5ALPJprDd1T18Vf5DPDh6Xo7RkLR/ncbfkb64g==');
        insert paymentgatewayObj;
        
        blng__PaymentMethod__c paymentmethodObj = new blng__PaymentMethod__c(
            CurrencyIsoCode = 'USD',
            blng__Active__c = true,
            blng__BillingCity__c = 'city1',
            blng__BillingCountry__c = 'United States',
            blng__BillingEmail__c = 'jd@jd.com',
            blng__BillingFirstName__c = 'John',
            blng__BillingLastName__c = 'D',
            blng__BillingStateProvince__c = 'CA',
            blng__BillingStreet__c = 'street1',
            blng__BillingZipPostal__c = '123456789',
            blng__CardExpirationMonth__c = '03',
            blng__CardExpirationYear__c = '2021',
            blng__CardNumber__c = '4111111111111111',
            blng__CardType__c = 'Visa',
            blng__GatewayResponse__c = 'Successful transaction',
            blng__Nameoncard__c = 'jd',
            blng__PaymentGatewayToken__c = '5885232288606551403011',
            blng__PaymentGateway__c = paymentgatewayObj.id,
            blng__PaymentType__c = 'Credit Card',
        blng__Account__c=q.SBQQ__Account__c);
        insert paymentmethodObj;
        Order order2 = new Order(
            Name = 'TEST_ORDER_NAME',
            AccountId = q.SBQQ__Account__c,
            Pricebook2Id = Test.getStandardPricebookId(),
            EffectiveDate = Date.today(),
            SBQQ__Quote__c = q.Id,
            type__c='License',
        Status ='Activated',Quote_Source__c='Web',
        Billing_Payment_Method__c=paymentmethodObj.id,OpportunityId=q.SBQQ__Opportunity2__c, blng__BillingDayOfMonth__c = '6');
         insert order2;
        
        system.debug('order2.type__c'+ order2.type__c);
        List<OrderItem> orderitemList = new List<OrderItem>();
        
        contact con =[SELECT id FROM Contact LIMIT 1];
        OrderItem oi = createOrderItemPB(p.Id, order2.Id, taxRule.Id);
        oi.SBQQ__QuoteLine__c = ql.Id;
        
        update oi;
        orderitemList.add(oi);
        OrderItem oi2 = createOrderItemPS(ksproduct.Id, order2.Id, taxRule.Id);
        oi2.SBQQ__QuoteLine__c = ql2.Id;
        oi2.SBQQ__RequiredBy__c = oi.id;
        oi2.Quote_Line_Type__c ='Term License/Maint.';
        update oi2;
        
        order2.type__c = 'License';
        order2.Status ='10-Completed';
         map<id,order> oldmap= new map<id,order>();
         oldmap.put(order2.id,order2);
        update order2;
      //  OrderTriggerHandler.setOpportunityToBooked(new List<order>{order2},null);
         order2.Status ='11-Cancelled';
         order2.type__c='License';
         update order2;
         // OrderTriggerHandler.activateMigratedCreditCardOrder(new List<order>{order2});
        
    }
  
     private static testmethod void test_GKorderComplianceCheck_items5() {
        
        List<SBQQ__Quote__c> quotes = [SELECT Id,SBQQ__Quote__c.SBQQ__Account__c,SBQQ__Opportunity2__c FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'OrderQuote' LIMIT 1];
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
        
        blng__PaymentGateway__c paymentgatewayObj = new blng__PaymentGateway__c(
            Name = 'CyberSource Quest',
            CurrencyIsoCode = 'USD',
            blng__Active__c = true,
            blng__Default__c = true,
            blng__GatewayType__c = 'CyberSource',
            csblng__MerchantId__c = '********',
            csblng__MerchantReference__c = '*****',
            csblng__TestMode__c = true,
            csblng__TransactionSecurityKey__c = 'E8X7+56P3wFk7MHJ+SppGfaWZ4uT8Y3K3Go3DqPpir1GCZVJoOwJEw30CSvC1zjJjeh+BR2o1uf8WVbdMWr5IscrKC2OYFFdmjiHiraagkGNYw1CZsbrMcq4uxNr7ZILWF/nfOv+rW+CIdQ0foBk5rNlEKiMZUiGi2apO6kIKi4NrT1YKFw0Q2f2zqKiRrM90de4D2G5SEL/OZPRQl0vGjzmCWmpxekM1acfwiaDEAOIlabOjv3W1pmTX1UhIJMcGWVLACLBJ4V3ZfvBPAdNgkHlE2SMoaGRB5DfEq1sI6n/rDMd5ALPJprDd1T18Vf5DPDh6Xo7RkLR/ncbfkb64g==');
        insert paymentgatewayObj;
        
        blng__PaymentMethod__c paymentmethodObj = new blng__PaymentMethod__c(
            CurrencyIsoCode = 'USD',
            blng__Active__c = true,
            blng__BillingCity__c = 'city1',
            blng__BillingCountry__c = 'United States',
            blng__BillingEmail__c = 'jd@jd.com',
            blng__BillingFirstName__c = 'John',
            blng__BillingLastName__c = 'D',
            blng__BillingStateProvince__c = 'CA',
            blng__BillingStreet__c = 'street1',
            blng__BillingZipPostal__c = '123456789',
            blng__CardExpirationMonth__c = '03',
            blng__CardExpirationYear__c = '2021',
            blng__CardNumber__c = '4111111111111111',
            blng__CardType__c = 'Visa',
            blng__GatewayResponse__c = 'Successful transaction',
            blng__Nameoncard__c = 'jd',
            blng__PaymentGatewayToken__c = '5885232288606551403011',
            blng__PaymentGateway__c = paymentgatewayObj.id,
            blng__PaymentType__c = 'Credit Card',
        blng__Account__c=q.SBQQ__Account__c);
        insert paymentmethodObj;
        Order order2 = new Order(
            Name = 'TEST_ORDER_NAME',
            AccountId = q.SBQQ__Account__c,
            Pricebook2Id = Test.getStandardPricebookId(),
            EffectiveDate = Date.today(),
            SBQQ__Quote__c = q.Id,
            type__c='License',
        Status ='Activated',Quote_Source__c='Web',
        Billing_Payment_Method__c=paymentmethodObj.id,OpportunityId=q.SBQQ__Opportunity2__c,blng__BillingDayOfMonth__c = '6');
         insert order2;
        
        system.debug('order2.type__c'+ order2.type__c);
        List<OrderItem> orderitemList = new List<OrderItem>();
        
        contact con =[SELECT id FROM Contact LIMIT 1];
        OrderItem oi = createOrderItemPB(p.Id, order2.Id, taxRule.Id);
        oi.SBQQ__QuoteLine__c = ql.Id;
        
        update oi;
        orderitemList.add(oi);
        OrderItem oi2 = createOrderItemPS(ksproduct.Id, order2.Id, taxRule.Id);
        oi2.SBQQ__QuoteLine__c = ql2.Id;
        oi2.SBQQ__RequiredBy__c = oi.id;
        oi2.Quote_Line_Type__c ='Term License/Maint.';
        update oi2;
        
        order2.type__c = 'License';
        order2.Status ='Ready for Fulfillment';
         map<id,order> oldmap= new map<id,order>();
         oldmap.put(order2.id,order2);
        update order2;
        OrderTriggerHandler.setOpportunityToBooked(new List<order>{order2},null);
         order2.Status ='11-Cancelled';
         order2.type__c='License';
         update order2;
          OrderTriggerHandler.cancellation(new List<order>{order2},oldmap);
        
         Order ordNew = new Order(
            Type__c = GlobalConstant.ORDER_TYPE_PROF_SERVICE,
            Customer_Interfaced__c = true
         );
         ordNew.PaymentTerms__c = 'Credit Card';
         OrderTriggerHandler.handleAutoBook(new List<Order>{ordNew});
         
         ordNew.PaymentTerms__c = 'Credit Card2';
         ordNew.BillToLegalEntity__c = '462 - Brazil';
         OrderTriggerHandler.handleAutoBook(new List<Order>{ordNew});
         OrderTriggerHandler.autoBookOnChange(new List<Order>{order2}, new Map<Id, Order>{order2.Id => new Order(Auto_Book__c = true)});
         order2.Auto_Book__c = true;
         OrderTriggerHandler.autoBookOnChange(new List<Order>{order2}, new Map<Id, Order>{order2.Id => new Order(Auto_Book__c = false)});
         
    }
    
    private static testmethod void test_setOrdCancelNotifyEmailMessages() {
        
        List<SBQQ__Quote__c> quotes = [SELECT Id,SBQQ__Quote__c.SBQQ__Account__c,SBQQ__Opportunity2__c FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'OrderQuote' LIMIT 1];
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
        q.End_User_Account__c = q.SBQQ__Account__c;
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
        
        blng__PaymentGateway__c paymentgatewayObj = new blng__PaymentGateway__c(
            Name = 'CyberSource Quest',
            CurrencyIsoCode = 'USD',
            blng__Active__c = true,
            blng__Default__c = true,
            blng__GatewayType__c = 'CyberSource',
            csblng__MerchantId__c = '********',
            csblng__MerchantReference__c = '*****',
            csblng__TestMode__c = true,
            csblng__TransactionSecurityKey__c = 'E8X7+56P3wFk7MHJ+SppGfaWZ4uT8Y3K3Go3DqPpir1GCZVJoOwJEw30CSvC1zjJjeh+BR2o1uf8WVbdMWr5IscrKC2OYFFdmjiHiraagkGNYw1CZsbrMcq4uxNr7ZILWF/nfOv+rW+CIdQ0foBk5rNlEKiMZUiGi2apO6kIKi4NrT1YKFw0Q2f2zqKiRrM90de4D2G5SEL/OZPRQl0vGjzmCWmpxekM1acfwiaDEAOIlabOjv3W1pmTX1UhIJMcGWVLACLBJ4V3ZfvBPAdNgkHlE2SMoaGRB5DfEq1sI6n/rDMd5ALPJprDd1T18Vf5DPDh6Xo7RkLR/ncbfkb64g==');
        insert paymentgatewayObj;
        
        blng__PaymentMethod__c paymentmethodObj = new blng__PaymentMethod__c(
            CurrencyIsoCode = 'USD',
            blng__Active__c = true,
            blng__BillingCity__c = 'city1',
            blng__BillingCountry__c = 'United States',
            blng__BillingEmail__c = 'jd@jd.com',
            blng__BillingFirstName__c = 'John',
            blng__BillingLastName__c = 'D',
            blng__BillingStateProvince__c = 'CA',
            blng__BillingStreet__c = 'street1',
            blng__BillingZipPostal__c = '123456789',
            blng__CardExpirationMonth__c = '03',
            blng__CardExpirationYear__c = '2021',
            blng__CardNumber__c = '4111111111111111',
            blng__CardType__c = 'Visa',
            blng__GatewayResponse__c = 'Successful transaction',
            blng__Nameoncard__c = 'jd',
            blng__PaymentGatewayToken__c = '5885232288606551403011',
            blng__PaymentGateway__c = paymentgatewayObj.id,
            blng__PaymentType__c = 'Credit Card',
        blng__Account__c=q.SBQQ__Account__c);
        insert paymentmethodObj;
        Order order2 = new Order(
            Name = 'TEST_ORDER_NAME',
            AccountId = q.SBQQ__Account__c,
            Pricebook2Id = Test.getStandardPricebookId(),
            EffectiveDate = Date.today(),
            SBQQ__Quote__c = q.Id,
            End_User_Account__c = q.SBQQ__Account__c,
            type__c='License',
            Status ='Activated',Quote_Source__c='Web',
            Billing_Payment_Method__c=paymentmethodObj.id,
            OpportunityId=q.SBQQ__Opportunity2__c,
            blng__BillingDayOfMonth__c = '6');
        insert order2;
        
        system.debug('order2.type__c'+ order2.type__c);
        List<OrderItem> orderitemList = new List<OrderItem>();
        
        contact con =[SELECT id FROM Contact LIMIT 1];
        OrderItem oi = createOrderItemPB(p.Id, order2.Id, taxRule.Id);
        oi.SBQQ__QuoteLine__c = ql.Id;
        
        update oi;
        orderitemList.add(oi);
        OrderItem oi2 = createOrderItemPS(ksproduct.Id, order2.Id, taxRule.Id);
        oi2.SBQQ__QuoteLine__c = ql2.Id;
        oi2.SBQQ__RequiredBy__c = oi.id;
        oi2.Quote_Line_Type__c ='Term License/Maint.';
        update oi2;
        
        order2.type__c = 'License';
        order2.Status ='Ready for Fulfillment';
        map<id,order> oldmap= new map<id,order>();
        oldmap.put(order2.id,order2);
        update order2;
        
        
         List<Messaging.SingleEmailMessage> lstMsgs = new List<Messaging.SingleEmailMessage>(); 
         
         map<string,OrderCancelNotification__mdt> ordCancelNotifyMetaDataMap = new  map<string,OrderCancelNotification__mdt>(); 
         list<OrderCancelNotification__mdt> ordCanclNotifyMetaData = [select Default_Contact_Id__c, EndUserRegion__c, Template_Id__c, toAddress__c  from OrderCancelNotification__mdt];  
         
         
         for(OrderCancelNotification__mdt ordCancelMetaData: ordCanclNotifyMetaData ){
             ordCancelNotifyMetaDataMap.put(ordCancelMetaData.EndUserRegion__c,ordCancelMetaData);
             
         }
        Order ord = [SELECT Id, End_User_Region__c FROM Order LIMIT 1];
        OrderTriggerHandler.setOrdCancelNotifyEmailMessages(ord, ordCancelNotifyMetaDataMap, lstMsgs);
        order2.Status ='Activated';
        update order2;
    }
    private static testmethod void test_getOrgId() {
        OrderTriggerHandler.getOrgId('', '', '');
    }
    private static testmethod void test_sendPaymentUpdateCal() {
        List<SBQQ__Quote__c> quotes = [SELECT Id,SBQQ__Account__c FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'OrderQuote' LIMIT 1];
        System.assertEquals(1, quotes.size(), 'Quote could not be found for test "test_orderCreationBoomi"');

        List<Product2> products = [SELECT Id FROM Product2 WHERE Name = 'AAA-BBB-PB' LIMIT 1];
        System.assertEquals(1, products.size(), 'Product AAA-BBB-PB could not be found for test "test_orderCreationBoomi"');

        SBQQ__Quote__c q = quotes[0];
        Product2 p = products[0];
        
        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.SBQQ__Quote__c = q.Id;
        ql.SBQQ__Product__c = p.id;
        ql.SBQQ__Quantity__c = 1;
        ql.SBQQ__StartDate__c = Date.today();
        ql.SBQQ__EndDate__c = Date.today().addYears(3);
        insert ql;
        
        blng__PaymentGateway__c paymentgatewayObj = new blng__PaymentGateway__c(
            Name = 'CyberSource Quest',
            CurrencyIsoCode = 'USD',
            blng__Active__c = true,
            blng__Default__c = true,
            blng__GatewayType__c = 'CyberSource',
            csblng__MerchantId__c = '********',
            csblng__MerchantReference__c = '*****',
            csblng__TestMode__c = true,
            csblng__TransactionSecurityKey__c = 'E8X7+56P3wFk7MHJ+SppGfaWZ4uT8Y3K3Go3DqPpir1GCZVJoOwJEw30CSvC1zjJjeh+BR2o1uf8WVbdMWr5IscrKC2OYFFdmjiHiraagkGNYw1CZsbrMcq4uxNr7ZILWF/nfOv+rW+CIdQ0foBk5rNlEKiMZUiGi2apO6kIKi4NrT1YKFw0Q2f2zqKiRrM90de4D2G5SEL/OZPRQl0vGjzmCWmpxekM1acfwiaDEAOIlabOjv3W1pmTX1UhIJMcGWVLACLBJ4V3ZfvBPAdNgkHlE2SMoaGRB5DfEq1sI6n/rDMd5ALPJprDd1T18Vf5DPDh6Xo7RkLR/ncbfkb64g==');
        insert paymentgatewayObj;
        
        blng__PaymentMethod__c paymentmethodObj = new blng__PaymentMethod__c(
            CurrencyIsoCode = 'USD',
            blng__Active__c = true,
            blng__BillingCity__c = 'city1',
            blng__BillingCountry__c = 'United States',
            blng__BillingEmail__c = 'jd@jd.com',
            blng__BillingFirstName__c = 'John',
            blng__BillingLastName__c = 'D',
            blng__BillingStateProvince__c = 'CA',
            blng__BillingStreet__c = 'street1',
            blng__BillingZipPostal__c = '123456789',
            blng__CardExpirationMonth__c = '03',
            blng__CardExpirationYear__c = '2021',
            blng__CardNumber__c = '4111111111111111',
            blng__CardType__c = 'Visa',
            blng__GatewayResponse__c = 'Successful transaction',
            blng__Nameoncard__c = 'jd',
            blng__PaymentGatewayToken__c = '5885232288606551403011',
            blng__PaymentGateway__c = paymentgatewayObj.id,
            blng__PaymentType__c = 'Credit Card',
        	blng__Account__c = q.SBQQ__Account__c);
        insert paymentmethodObj;
        
        blng__TaxRule__c taxRule = [SELECT Id FROM blng__TaxRule__c WHERE Name =: 'some Name' LIMIT 1];
        Order objOrd = createOrder(q.Id, q.SBQQ__Account__c);
        objOrd.Auto_Payment__c = true;
        objOrd.Type__c = 'License';
		objOrd.Billing_Payment_Method__c = paymentmethodObj.Id;
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new SBOrderPaymentAPIMock());     
        Update objOrd;
        OrderTriggerHandler.complianceHoldMapNextStatus(objOrd);
        Map<Id, Order> oldOrder = new Map<Id, Order>();
        oldOrder.put(objOrd.Id, new Order(Id=objOrd.Id, Type__c = 'Professional Service'));
        OrderTriggerHandler.createOEOrderCase(new List<Order>{objOrd}, oldOrder);
        Test.stopTest();
    }


}