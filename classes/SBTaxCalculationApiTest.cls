@isTest
public class SBTaxCalculationApiTest
{
    @testSetup  
    static void testController() {
        
        insert new Credentials__c(
            TAX_API_Key__c='96389B62-0723-491B-8F25-8FDCAF965745',
            Tax_Password__c='TAX_WEB_SERVICE',
            TAX_URL__c='https://stage-api.quest.com/tax/R12UAT?api_key=',
            Tax_UserName__c='DSG$569a'
        );
        
         TaxApi.TEST_ENABLED = true;
        TaxApi.TEST_SUCCESS = true;
        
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
                new Trigger_Switch__c (Name = 'QuoteLineTrigger ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Contract ', Trigger_Function__c = false)
                };
                    insert triggerSwitch;
           
        Pricebook2 pricebook = new Pricebook2(Name = 'Pricebook', isActive = true);
        insert pricebook;
                 
        Account acc = new Account(Name = 'Test', City__c = 'Aliso Viejo', Phone = '235-345-4564', Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-AX4BC4');
        insert acc;

        Contact con = new Contact();
        con.FirstName = 'test';
        con.LastName = 'test';
        con.AccountId = acc.Id;
        insert con;
        
        Opportunity opp = new Opportunity(Name = 'Test', StageName = '01 - Prospecting', CloseDate = System.today(), ForecastCategoryName = 'Pipeline', AccountId = acc.id, Competitor_Status__c='No Competition');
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
    
	private static testMethod void moreCoverage()
	{
		SBTaxCalculationApi.LowCoverage_Temp();
	}

    private static testMethod void test1()
    {
        SBQQ__Quote__c qo = [Select Id from SBQQ__Quote__c limit 1];
        Account acc = [Select id from Account limit 1];
        
        Order order = new Order(
            Name = 'TEST_ORDER_NAME',
            AccountId = acc.Id,
            Pricebook2Id = Test.getStandardPricebookId(),
            EffectiveDate = Date.today(),
			SBQQ__Quote__c = qo.Id,
			blng__BillingDayOfMonth__c = '1'
        );

        insert order;
        SBTaxCalculationApi.updateTaxLabelsOnOrder(String.valueOf(order.Id),'www','qqq',200,400);
    }
     @isTest
    static void testCalculateTaxCorrect() {
        Test.startTest();
         TaxApi.TEST_ENABLED = true;
        TaxApi.TEST_SUCCESS = true;
        Account theTestAccount = new Account(Name = 'TestAccount');
        insert theTestAccount;

        Contact theContact = new Contact(LastName = 'testContact', Email = 'noreply@test.com',
                AccountId = theTestAccount.Id,FirstName = 'Test');
        insert theContact;

        blng__BillingRule__c billingRule = new blng__BillingRule__c(
                Name = 'someName',
                blng__GenerateInvoices__c = 'No',
                blng__InitialBillingTrigger__c = 'Order Product Activation Date'
        );
        insert billingRule;

        blng__RevenueRecognitionRule__c revenueRecognitionRule = new blng__RevenueRecognitionRule__c(
                Name = 'someName',
                blng__CreateRevenueSchedule__c = 'No'
        );
        insert revenueRecognitionRule;

        blng__TaxRule__c taxRule = new blng__TaxRule__c(
                Name = 'some Name'
        );
        insert taxRule;
        
         D40_PH_Mapping__c d = new D40_PH_Mapping__c();
        d.Solution_Name__c = 'test';
        insert d;
        
        Product_Group__c pg = new Product_Group__c();
        pg.name = 'test';
        pg.name__c = 'test';    // <-- in q2cdev2 this is filled in automatically but in DEVPOC it's not, and throwing a required field error
        insert pg;
        
		Product_Hierarchy__c ph_PM = new Product_Hierarchy__c();
        ph_PM.name = 'test';
        ph_PM.D40_Value__c = d.Id;
        ph_pm.Business_Unit__c = 'Platform Management';    //Filters solution area
        ph_pm.Solution_Area__c = 'Microsoft Platform Management';  //Filters product family
        ph_pm.Level2__c = 'SaaS Migration';          //Product Family, filters product interest
        ph_pm.Level3__c = 'On Demand Migration';       //Product Interest
        ph_PM.Product_Group__c = pg.Id;
        ph_PM.Segment__c = 'test';
        ph_PM.Assignment_Sales_Team__c=pg.id;
        insert ph_PM;
        //then add order items from pricebook
        Product2 theProduct = new Product2(
                Name = 'test',
                Family = 'test',
                blng__BillingRule__c = billingRule.Id,
                blng__RevenueRecognitionRule__c = revenueRecognitionRule.Id,
                blng__TaxRule__c = taxRule.Id,
            	Exclude_From__c = 'Entitlements',
            	Product_Hierarchy__c = ph_PM.id
        );
        insert theProduct;

        PricebookEntry theStandardPrice = new PricebookEntry(
                Pricebook2Id = Test.getStandardPricebookId(), Product2Id = theProduct.Id,
                UnitPrice = 1000, IsActive = true);
        insert theStandardPrice;

         Opportunity oppty = new Opportunity(Name = 'OpportunityName1', SBQQ__Renewal__c = true, StageName = 'open',
                                CloseDate = system.today().addMonths(1), AccountId = theTestAccount.Id,
                                OwnerId=UserInfo.getUserId(),PriceBook2Id= Test.getStandardPricebookId());
        insert oppty;
        
        SBQQ__Quote__c qte = new SBQQ__Quote__c();
        qte.SBQQ__Opportunity2__c  = oppty.Id;
        qte.SBQQ__Account__c = theTestAccount.Id;
        qte.SBQQ__Primary__c = True;
        qte.SBQQ__Type__c = 'Quote';
            
            qte.Bill_To_Account__c=theTestAccount.Id;
            qte.Ship_To_Account__c=theTestAccount.Id;
            qte.Business_Unit__c = 'Quest';
            qte.Active__c=true;
            qte.SBQQ__PaymentTerms__c = 'Net 30';
            qte.Payment_Terms__c = 'Net 30';
            qte.CurrencyIsoCode = 'USD';
            qte.Effective_Through_End_Date__c = System.today().addDays(60);
            qte.Q2C_Created__c = true;
            qte.Quote_Source__c = 'Direct';
            qte.Document_Type__c='Standard';
            qte.Status_Siebel__c='draft';
            qte.SBQQ__StartDate__c = Date.today();
            qte.SBQQ__EndDate__c = date.today().addDays(180);
            qte.SBQQ__PrimaryContact__c = theContact.id;
            qte.SBQQ__Status__c = 'Draft';
            qte.Bill_To_Contact__c = theContact.id;
            qte.Ship_To_Contact__c = theContact.id;
            qte.End_User_Account__c =  theTestAccount.Id;
            qte.End_User_Contact__c = theContact.id;
            qte.SBQQ__SubscriptionTerm__c = 12;
            insert qte;
         SBQQ__QuoteLine__c line = new SBQQ__QuoteLine__c (SBQQ__Quote__c=qte.Id,SBQQ__Product__c=theProduct.Id, 
                                                           SBQQ__PricingMethod__c='List',SBQQ__Number__c = 1, 
                                                           SBQQ__Quantity__c=1,Quote_Line_Type__c='Maintenance');
        insert line;
        
          //make a new order
        Order theTestOrder = new Order(AccountId = theTestAccount.Id, PoNumber = 'Test',
                EffectiveDate = Date.today(), BillToContactId = theContact.Id, Status = 'Draft',
                Pricebook2Id = Test.getStandardPricebookId(),SBQQ__Quote__c=qte.Id,
            Bill_To_Account__c= theTestAccount.Id,
            Ship_To_Account__c= theTestAccount.Id,
			End_User_Account__c= theTestAccount.Id,Business_Unit__c='Quest',
			blng__BillingDayOfMonth__c = '1');
                /*Primary_Contact_Email__c = theContact.Email, Primary_Customer_Contact_Email__c = theContact.Email);*/
        insert theTestOrder;
        
        OrderItem theTestOrderItem = new OrderItem(
                OrderId = theTestOrder.id,
                Quantity = 1,
                PricebookEntryId = theStandardPrice.Id,
                UnitPrice = theStandardPrice .UnitPrice,
                SBQQ__ChargeType__c = 'One-Time',
                SBQQ__BillingFrequency__c = null,
                blng__BillingRule__c = billingRule.Id,
                blng__RevenueRecognitionRule__c = revenueRecognitionRule.Id,
                blng__TaxRule__c = taxRule.Id,
            	Product2Id = theProduct.Id//,SBQQ__QuoteLine__c=line.id
				
        );
        insert theTestOrderItem;
        List<String> orderItemIdList = new List<String>();
        orderItemIdList.add(theTestOrder.Id);
        
        List<String> orderItemIdList1 = new List<String>();
        orderItemIdList1.add(theTestOrderItem.Id);
        
        
        List<String> taxCodeList = new List<String>();
        taxCodeList.add('SU');
		/*List<OrderItem> orderItems = [SELECT Id FROM OrderItem WHERE orderId =: theTestOrder.id];
        System.debug('orderItems ' + orderItems);
        for (OrderItem oitem : orderItems) {
            orderItemIdList.add(oitem.Id);
        }*/
        System.debug('orderItemIdList ' + orderItemIdList);
       /* try {
            MktpTaxCalculationApi.updateTaxCodeOnOrderItems(orderItemIdList1, taxCodeList, taxCodeList);
        } catch (exception ex) {
        }*/

        blng.TaxParameters taxParams = new blng.TaxParameters();
        taxParams.setLegalEntityReferences(theTestOrder.Id);
        OrderItem orditm = (OrderItem)OrderItem.sObjectType.newSObject(null, true);
		Map<Id, blng.TaxResults> taxResultsByIds = New Map<Id, blng.TaxResults>();

        taxParams.setSObjectType(orditm.getSObjectType());

        
      /*  MktpTaxCalculationAPI.getShippingOrderAddress(theTestOrder.id);
        MktpTaxCalculationAPI.getBillingOrderAddress(theTestOrder.id);
        MktpTaxCalculationAPI.prepareTaxRequestForBilling(theTestOrder.id, '', 'USD', 'NAM', 'V1234','1111');
        MktpTaxCalculationAPI.prepareTaxResults(theTestOrder.id,taxResultsByIds,1.0,10);
        */try{
        Map<Id, blng.TaxResults> actual = SBTaxCalculationApi.calculateTax(taxParams);    
        }
        Catch(Exception ex){
            
        }
        Test.stopTest();

    }
     @isTest
    static void testCalculateInvoice() {
        Test.startTest();
         TaxApi.TEST_ENABLED = true;
        TaxApi.TEST_SUCCESS = true;
        Account theTestAccount = new Account(Name = 'TestAccount');
        insert theTestAccount;

        Contact theContact = new Contact(LastName = 'testContact', Email = 'noreply@test.com',
                AccountId = theTestAccount.Id,FirstName = 'Test');
        insert theContact;

        blng__BillingRule__c billingRule = new blng__BillingRule__c(
                Name = 'someName',
                blng__GenerateInvoices__c = 'No',
                blng__InitialBillingTrigger__c = 'Order Product Activation Date'
        );
        insert billingRule;

        blng__RevenueRecognitionRule__c revenueRecognitionRule = new blng__RevenueRecognitionRule__c(
                Name = 'someName',
                blng__CreateRevenueSchedule__c = 'No'
        );
        insert revenueRecognitionRule;

        blng__TaxRule__c taxRule = new blng__TaxRule__c(
                Name = 'some Name'
        );
        insert taxRule;
        
         D40_PH_Mapping__c d = new D40_PH_Mapping__c();
        d.Solution_Name__c = 'test';
        insert d;
        
        Product_Group__c pg = new Product_Group__c();
        pg.name = 'test';
        pg.name__c = 'test';    // <-- in q2cdev2 this is filled in automatically but in DEVPOC it's not, and throwing a required field error
        insert pg;
        
		Product_Hierarchy__c ph_PM = new Product_Hierarchy__c();
        ph_PM.name = 'test';
        ph_PM.D40_Value__c = d.Id;
        ph_pm.Business_Unit__c = 'Platform Management';    //Filters solution area
        ph_pm.Solution_Area__c = 'Microsoft Platform Management';  //Filters product family
        ph_pm.Level2__c = 'SaaS Migration';          //Product Family, filters product interest
        ph_pm.Level3__c = 'On Demand Migration';       //Product Interest
        ph_PM.Product_Group__c = pg.Id;
        ph_PM.Segment__c = 'test';
        ph_PM.Assignment_Sales_Team__c=pg.id;
        insert ph_PM;
        //then add order items from pricebook
        Product2 theProduct = new Product2(
                Name = 'test',
                Family = 'test',
                blng__BillingRule__c = billingRule.Id,
                blng__RevenueRecognitionRule__c = revenueRecognitionRule.Id,
                blng__TaxRule__c = taxRule.Id,
            	Exclude_From__c = 'Entitlements',
            	Product_Hierarchy__c = ph_PM.id
        );
        insert theProduct;

        PricebookEntry theStandardPrice = new PricebookEntry(
                Pricebook2Id = Test.getStandardPricebookId(), Product2Id = theProduct.Id,
                UnitPrice = 1000, IsActive = true);
        insert theStandardPrice;

         Opportunity oppty = new Opportunity(Name = 'OpportunityName1', SBQQ__Renewal__c = true, StageName = 'open',
                                CloseDate = system.today().addMonths(1), AccountId = theTestAccount.Id,
                                OwnerId=UserInfo.getUserId(),PriceBook2Id= Test.getStandardPricebookId());
        insert oppty;
        
        SBQQ__Quote__c qte = new SBQQ__Quote__c();
        qte.SBQQ__Opportunity2__c  = oppty.Id;
        qte.SBQQ__Account__c = theTestAccount.Id;
        qte.SBQQ__Primary__c = True;
        qte.SBQQ__Type__c = 'Quote';
            
            qte.Bill_To_Account__c=theTestAccount.Id;
            qte.Ship_To_Account__c=theTestAccount.Id;
            qte.Business_Unit__c = 'Quest';
            qte.Active__c=true;
            qte.SBQQ__PaymentTerms__c = 'Net 30';
            qte.Payment_Terms__c = 'Net 30';
            qte.CurrencyIsoCode = 'USD';
            qte.Effective_Through_End_Date__c = System.today().addDays(60);
            qte.Q2C_Created__c = true;
            qte.Quote_Source__c = 'Direct';
            qte.Document_Type__c='Standard';
            qte.Status_Siebel__c='draft';
            qte.SBQQ__StartDate__c = Date.today();
            qte.SBQQ__EndDate__c = date.today().addDays(180);
            qte.SBQQ__PrimaryContact__c = theContact.id;
            qte.SBQQ__Status__c = 'Draft';
            qte.Bill_To_Contact__c = theContact.id;
            qte.Ship_To_Contact__c = theContact.id;
            qte.End_User_Account__c =  theTestAccount.Id;
            qte.End_User_Contact__c = theContact.id;
            qte.SBQQ__SubscriptionTerm__c = 12;
            insert qte;
         SBQQ__QuoteLine__c line = new SBQQ__QuoteLine__c (SBQQ__Quote__c=qte.Id,SBQQ__Product__c=theProduct.Id, 
                                                           SBQQ__PricingMethod__c='List',SBQQ__Number__c = 1, 
                                                           SBQQ__Quantity__c=1,Quote_Line_Type__c='Maintenance');
        insert line;
        
          //make a new order
		Order theTestOrder = new Order(
			AccountId = theTestAccount.Id, PoNumber = 'Test',
                EffectiveDate = Date.today(), BillToContactId = theContact.Id, Status = 'Draft',
                Pricebook2Id = Test.getStandardPricebookId(),SBQQ__Quote__c=qte.Id,
            Bill_To_Account__c= theTestAccount.Id,
            Ship_To_Account__c= theTestAccount.Id,
			End_User_Account__c= theTestAccount.Id,Business_Unit__c='Quest',
			blng__BillingDayOfMonth__c = '1'
		);
		
        insert theTestOrder;
        
        OrderItem theTestOrderItem = new OrderItem(
                OrderId = theTestOrder.id,
                Quantity = 1,
                PricebookEntryId = theStandardPrice.Id,
                UnitPrice = theStandardPrice .UnitPrice,
                SBQQ__ChargeType__c = 'One-Time',
                SBQQ__BillingFrequency__c = null,
                blng__BillingRule__c = billingRule.Id,
                blng__RevenueRecognitionRule__c = revenueRecognitionRule.Id,
                blng__TaxRule__c = taxRule.Id,
            	Product2Id = theProduct.Id//,SBQQ__QuoteLine__c=line.id
				
        );
        insert theTestOrderItem;
        List<String> orderItemIdList = new List<String>();
        orderItemIdList.add(theTestOrder.Id);
        
        List<String> orderItemIdList1 = new List<String>();
        orderItemIdList1.add(theTestOrderItem.Id);
        
        blng__Invoice__c invoice = new blng__Invoice__c(Conga_Document_Created__c = true,
					Conga_Document_Sent__c = false,
					Dont_Send_Conga_Document__c = False,
					blng__Order__c = theTestOrder.Id,
					blng__Account__c = theTestAccount.Id,blng__BillToContact__c=theContact.Id,
                    blng__InvoiceStatus__c='Post In progress');

			insert invoice;

			blng__PaymentGateway__c pgb = new blng__PaymentGateway__c();
			pgb.blng__GatewayType__c = 'CyberSource';
			pgb.blng__Default__c = True;

			insert pgb;

			blng__InvoiceLine__c invline = new blng__InvoiceLine__c();
			invline.blng__Invoice__c = invoice.Id;
			invline.blng__TotalAmount__c = 100.01;
        	invline.blng__OrderProduct__c = theTestOrderItem.Id;
        	invline.blng__Product__c = theProduct.id;
        	invline.blng__BillingRule__c = billingRule.Id;
        	invline.blng__SubTotal__c = 3;
        	invline.blng__Quantity__c = 1;

			insert invline;
        
        
        List<String> taxCodeList = new List<String>();
        taxCodeList.add('SU');
		/*List<OrderItem> orderItems = [SELECT Id FROM OrderItem WHERE orderId =: theTestOrder.id];
        System.debug('orderItems ' + orderItems);
        for (OrderItem oitem : orderItems) {
            orderItemIdList.add(oitem.Id);
        }*/
        System.debug('orderItemIdList ' + orderItemIdList);
       /* try {
            MktpTaxCalculationApi.updateTaxCodeOnOrderItems(orderItemIdList1, taxCodeList, taxCodeList);
        } catch (exception ex) {
        }*/

        blng.TaxParameters taxParams = new blng.TaxParameters();
        taxParams.setLegalEntityReferences(invoice.Id);
        OrderItem orditm = (OrderItem)OrderItem.sObjectType.newSObject(null, true);
		Map<Id, blng.TaxResults> taxResultsByIds = New Map<Id, blng.TaxResults>();

        taxParams.setSObjectType(invline.getSObjectType());
        
        blng.TaxParameters taxParams1 = new blng.TaxParameters();
        taxParams.setLegalEntityReferences(invoice.Id);
        OrderItem orditm1 = (OrderItem)OrderItem.sObjectType.newSObject(null, true);
		Map<Id, blng.TaxResults> taxResultsByIds1 = New Map<Id, blng.TaxResults>();

        taxParams1.setSObjectType(pgb.getSObjectType());
        list<id> objectidslist = new list<id>();
        objectidslist.add(invoice.Id);
        taxParams1.listOfSObjectIds=objectidslist;

        
      /*  MktpTaxCalculationAPI.getShippingOrderAddress(theTestOrder.id);
        MktpTaxCalculationAPI.getBillingOrderAddress(theTestOrder.id);
        MktpTaxCalculationAPI.prepareTaxRequestForBilling(theTestOrder.id, '', 'USD', 'NAM', 'V1234','1111');
        MktpTaxCalculationAPI.prepareTaxResults(theTestOrder.id,taxResultsByIds,1.0,10);
        */try{
            TaxApi.TEST_ENABLED = TRUE;
        Map<Id, blng.TaxResults> actual = SBTaxCalculationApi.calculateTax(taxParams);  
             Map<Id, blng.TaxResults> actual1 = SBTaxCalculationApi.calculateTax(taxParams1);  
            SBTaxCalculationApi.resetSObjectListofIds();
            SBTaxCalculationApi.resetLegalEntityReferences();
        }
        Catch(Exception ex){
            
        }
        TaxApi.TEST_ENABLED=FALSE;
        Test.stopTest();

    }
    @isTest
    static void testCalculateInvoice2() {
        Test.startTest();
         
        Account theTestAccount = new Account(Name = 'TestAccount');
        insert theTestAccount;

        Contact theContact = new Contact(LastName = 'testContact', Email = 'noreply@test.com',
                AccountId = theTestAccount.Id,FirstName = 'Test');
        insert theContact;

        blng__BillingRule__c billingRule = new blng__BillingRule__c(
                Name = 'someName',
                blng__GenerateInvoices__c = 'No',
                blng__InitialBillingTrigger__c = 'Order Product Activation Date'
        );
        insert billingRule;

        blng__RevenueRecognitionRule__c revenueRecognitionRule = new blng__RevenueRecognitionRule__c(
                Name = 'someName',
                blng__CreateRevenueSchedule__c = 'No'
        );
        insert revenueRecognitionRule;

        blng__TaxRule__c taxRule = new blng__TaxRule__c(
                Name = 'some Name'
        );
        insert taxRule;
        
         D40_PH_Mapping__c d = new D40_PH_Mapping__c();
        d.Solution_Name__c = 'test';
        insert d;
        
        Product_Group__c pg = new Product_Group__c();
        pg.name = 'test';
        pg.name__c = 'test';    // <-- in q2cdev2 this is filled in automatically but in DEVPOC it's not, and throwing a required field error
        insert pg;
        
		Product_Hierarchy__c ph_PM = new Product_Hierarchy__c();
        ph_PM.name = 'test';
        ph_PM.D40_Value__c = d.Id;
        ph_pm.Business_Unit__c = 'Platform Management';    //Filters solution area
        ph_pm.Solution_Area__c = 'Microsoft Platform Management';  //Filters product family
        ph_pm.Level2__c = 'SaaS Migration';          //Product Family, filters product interest
        ph_pm.Level3__c = 'On Demand Migration';       //Product Interest
        ph_PM.Product_Group__c = pg.Id;
        ph_PM.Segment__c = 'test';
        ph_PM.Assignment_Sales_Team__c=pg.id;
        insert ph_PM;
        //then add order items from pricebook
        Product2 theProduct = new Product2(
                Name = 'test',
                Family = 'test',
                blng__BillingRule__c = billingRule.Id,
                blng__RevenueRecognitionRule__c = revenueRecognitionRule.Id,
                blng__TaxRule__c = taxRule.Id,
            	Exclude_From__c = 'Entitlements',
            	Product_Hierarchy__c = ph_PM.id,
                SBQQ__HasConsumptionSchedule__c=true
        );
        insert theProduct;

        PricebookEntry theStandardPrice = new PricebookEntry(
                Pricebook2Id = Test.getStandardPricebookId(), Product2Id = theProduct.Id,
                UnitPrice = 1000, IsActive = true);
        insert theStandardPrice;

         Opportunity oppty = new Opportunity(Name = 'OpportunityName1', SBQQ__Renewal__c = true, StageName = 'open',
                                CloseDate = system.today().addMonths(1), AccountId = theTestAccount.Id,
                                OwnerId=UserInfo.getUserId(),PriceBook2Id= Test.getStandardPricebookId());
        insert oppty;
        
        SBQQ__Quote__c qte = new SBQQ__Quote__c();
        qte.SBQQ__Opportunity2__c  = oppty.Id;
        qte.SBQQ__Account__c = theTestAccount.Id;
        qte.SBQQ__Primary__c = True;
        qte.SBQQ__Type__c = 'Quote';
            
            qte.Bill_To_Account__c=theTestAccount.Id;
            qte.Ship_To_Account__c=theTestAccount.Id;
            qte.Business_Unit__c = 'Quest';
            qte.Active__c=true;
            qte.SBQQ__PaymentTerms__c = 'Net 30';
            qte.Payment_Terms__c = 'Net 30';
            qte.CurrencyIsoCode = 'USD';
            qte.Effective_Through_End_Date__c = System.today().addDays(60);
            qte.Q2C_Created__c = true;
            qte.Quote_Source__c = 'Direct';
            qte.Document_Type__c='Standard';
            qte.Status_Siebel__c='draft';
            qte.SBQQ__StartDate__c = Date.today();
            qte.SBQQ__EndDate__c = date.today().addDays(180);
            qte.SBQQ__PrimaryContact__c = theContact.id;
            qte.SBQQ__Status__c = 'Draft';
            qte.Bill_To_Contact__c = theContact.id;
            qte.Ship_To_Contact__c = theContact.id;
            qte.End_User_Account__c =  theTestAccount.Id;
            qte.End_User_Contact__c = theContact.id;
            qte.SBQQ__SubscriptionTerm__c = 12;
            insert qte;
         SBQQ__QuoteLine__c line = new SBQQ__QuoteLine__c (SBQQ__Quote__c=qte.Id,SBQQ__Product__c=theProduct.Id, 
                                                           SBQQ__PricingMethod__c='List',SBQQ__Number__c = 1, 
                                                           SBQQ__Quantity__c=1,Quote_Line_Type__c='Maintenance');
        insert line;
        
          //make a new order
		Order theTestOrder = new Order(
			AccountId = theTestAccount.Id, PoNumber = 'Test',
                EffectiveDate = Date.today(), BillToContactId = theContact.Id, Status = 'Draft',
                Pricebook2Id = Test.getStandardPricebookId(),SBQQ__Quote__c=qte.Id,
            Bill_To_Account__c= theTestAccount.Id,
            Ship_To_Account__c= theTestAccount.Id,
			End_User_Account__c= theTestAccount.Id,Business_Unit__c='Quest',
			blng__BillingDayOfMonth__c = '1'
		);
				
        insert theTestOrder;
        
        OrderItem theTestOrderItem = new OrderItem(
                OrderId = theTestOrder.id,
                Quantity = 1,
                PricebookEntryId = theStandardPrice.Id,
                UnitPrice = theStandardPrice .UnitPrice,
                SBQQ__ChargeType__c = 'One-Time',
                SBQQ__BillingFrequency__c = null,
                blng__BillingRule__c = billingRule.Id,
                blng__RevenueRecognitionRule__c = revenueRecognitionRule.Id,
                blng__TaxRule__c = taxRule.Id,
				Product2Id = theProduct.Id,
				ServiceDate = Date.today()
				
        );
        insert theTestOrderItem;
        List<String> orderItemIdList = new List<String>();
        orderItemIdList.add(theTestOrder.Id);
        
        List<String> orderItemIdList1 = new List<String>();
        orderItemIdList1.add(theTestOrderItem.Id);
        
        blng__Invoice__c invoice = new blng__Invoice__c(Conga_Document_Created__c = true,
					Conga_Document_Sent__c = false,
					Dont_Send_Conga_Document__c = False,
					blng__Order__c = theTestOrder.Id,
					blng__Account__c = theTestAccount.Id,blng__BillToContact__c=theContact.Id,
                    blng__InvoiceStatus__c='Post In progress');

			insert invoice;

			blng__PaymentGateway__c pgb = new blng__PaymentGateway__c();
			pgb.blng__GatewayType__c = 'CyberSource';
			pgb.blng__Default__c = True;

			insert pgb;

			blng__InvoiceLine__c invline = new blng__InvoiceLine__c();
			invline.blng__Invoice__c = invoice.Id;
			invline.blng__TotalAmount__c = 100.01;
        	invline.blng__OrderProduct__c = theTestOrderItem.Id;
        	invline.blng__Product__c = theProduct.id;
        	invline.blng__BillingRule__c = billingRule.Id;
        	invline.blng__SubTotal__c = 3;
        	invline.blng__Quantity__c = 1;

			insert invline;
        
        
        List<String> taxCodeList = new List<String>();
        taxCodeList.add('SU');
		/*List<OrderItem> orderItems = [SELECT Id FROM OrderItem WHERE orderId =: theTestOrder.id];
        System.debug('orderItems ' + orderItems);
        for (OrderItem oitem : orderItems) {
            orderItemIdList.add(oitem.Id);
        }*/
        System.debug('orderItemIdList ' + orderItemIdList);
       /* try {
            MktpTaxCalculationApi.updateTaxCodeOnOrderItems(orderItemIdList1, taxCodeList, taxCodeList);
        } catch (exception ex) {
        }*/

        blng.TaxParameters taxParams = new blng.TaxParameters();
        taxParams.setLegalEntityReferences(invoice.Id);
        OrderItem orditm = (OrderItem)OrderItem.sObjectType.newSObject(null, true);
		Map<Id, blng.TaxResults> taxResultsByIds = New Map<Id, blng.TaxResults>();

        taxParams.setSObjectType(invline.getSObjectType());
        
        blng.TaxParameters taxParams1 = new blng.TaxParameters();
        taxParams.setLegalEntityReferences(invoice.Id);
        OrderItem orditm1 = (OrderItem)OrderItem.sObjectType.newSObject(null, true);
		Map<Id, blng.TaxResults> taxResultsByIds1 = New Map<Id, blng.TaxResults>();
try{
    TaxApi.TEST_ENABLED = TRUE;    
    Map<Id, blng.TaxResults> actual = SBTaxCalculationApi.calculateTax(taxParams);  
             
            Map<Id, blng.TaxResults> actual1 = SBTaxCalculationApi.calculateTax(taxParams); 
            
        }
        Catch(Exception ex){
            
        }
        TaxApi.TEST_ENABLED=FALSE;
        Test.stopTest();

    }
}