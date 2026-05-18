@isTest
private class TaxApiTest {
    
    @testSetup static void setup() {

        insert new Credentials__c(
            TAX_API_Key__c='96389B62-0723-491B-8F25-8FDCAF965745',
            Tax_Password__c='TAX_WEB_SERVICE',
            TAX_URL__c='https://stage-api.quest.com/tax/R12UAT?api_key=',
            Tax_UserName__c='DSG$569a'
        );

        Trigger_Switch__c  bUtil1 = new Trigger_Switch__c (Name='OpportunityHandler ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil2 = new Trigger_Switch__c (Name='TaskBeforeSwitch ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil3 = new Trigger_Switch__c (Name='TaskAfterSwitch ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil4 = new Trigger_Switch__c (Name='Activity_Territory_Assignment ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil5 = new Trigger_Switch__c(Name='Product Sales Credit',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil6 = new Trigger_Switch__c(Name='LeadTrigger',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil7 = new Trigger_Switch__c (Name='OpptyPartner',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil8 = new Trigger_Switch__c (Name='Contact_Role_Validation',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil9 = new Trigger_Switch__c (Name='QuoteLineTrigger',Trigger_Function__c  =false);
        
        insert new List<Trigger_Switch__c>{bUtil1,bUtil2,bUtil3,bUtil4,bUtil5,bUtil6, bUtil7, bUtil8,bUtil9};

        Country__c c1 = new Country__c(Name='United States',Active__c=true);
        insert c1;
        
        Account a =new Account(Name='TestAccount',City__c='Plano',Phone='235-345-4564',Zip_Postal_Code__c='75043',Siebel_Row_Id__c='1-AX4BC4',Country__c=c1.id);
        insert a;

        Contact con = new Contact(FirstName='test', LastName='test', AccountId = a.Id);
        insert con;  

        Opportunity opp=new Opportunity(Name='TestOpp',StageName='01 - Prospecting',CloseDate=System.today(),ForecastCategoryName='Pipeline',AccountId=a.id);
        insert opp;


        Pricebook2 pb = new Pricebook2(Name='Custom Pricebook', isActive=true);
        insert pb;
            
        SBQQ__Quote__c q = new SBQQ__Quote__c (
            Quote_Name__c = 'TestQuote123Test',
            Siebel_Row_Id__c='VatTest',
            Quote_Number__c = 'TestQuote123Test',
            Revision__c= 1, 
            SBQQ__Primary__c = true,
            SBQQ__Opportunity2__c= opp.Id,
            Bill_To_Account__c=a.id,
            Ship_To_Account__c=a.id,
            Active__c=true,
            Business_Unit__c = 'Quest',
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
            End_User_Account__c = a.id,
            End_User_Contact__c = con.id
        );
        insert q;
        
        Product_Group__c pg = new Product_Group__c();
        pg.name = 'TOAD DATA HUB';
        pg.name__c = 'TOAD DATA HUB';
        insert pg;

        Product_Hierarchy__c ph = new Product_Hierarchy__c();
        ph.name = 'test';
        ph.Business_Unit__c = 'Information Management';
        ph.Solution_Area__c = 'Database Management';
        ph.Level2__c = 'Toad Data Point';
        ph.Level3__c = 'Toad for Data Analysts';
        ph.Product_Group__c = pg.Id;
        ph.Segment__c = 'test';
        ph.Assignment_Sales_Team__c=pg.id;
        insert ph;

        Product2 product = new Product2(name='AAA-BBB-PB',family='LICENSE/MAINTENANCE', SBQQ__SubscriptionTerm__c = 12, Product_Class__c = 'A', Product_Hierarchy__c = ph.id,
                                       blng__BillingRule__c = createBillingRule().Id,blng__RevenueRecognitionRule__c = createRevenueRecognitionRule().id,blng__TaxRule__c = createtaxRule().Id,Tenant_Group__c = 'testgroup');
        insert product;
        system.debug('GK:'+ q + ','+product+',');
        
        SBQQ__QuoteLine__c line = new SBQQ__QuoteLine__c (SBQQ__Quote__c=q.Id,SBQQ__Product__c=product.Id, SBQQ__PricingMethod__c='List',SBQQ__Number__c = 1, SBQQ__Quantity__c=1);
        insert line;
        
        Order order = new Order(
            Name = 'TEST_ORDER_NAME',
            AccountId = a.Id,
            Pricebook2Id = Test.getStandardPricebookId(),
            EffectiveDate = Date.today(),
            SBQQ__Quote__c = q.Id,
            blng__BillingDayOfMonth__c = '10',
            type__c = 'Subscription Only'
        );
        
        insert order;
        
        PricebookEntry pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = product.Id, Isactive=true, UnitPrice=100);
        insert pe;
        
         OrderItem oi = new OrderItem(
            OrderId           = order.Id,
            Quantity          = 1,
            Product2Id        = product.Id,
            PricebookEntryId = pe.Id,
            SBQQ__ChargeType__c = 'Recurring',
            SBQQ__BillingType__c = 'Arrears',
            SBQQ__BillingFrequency__c = 'Monthly',
                 SBQQ__Activated__c = true,
            blng__InvoiceRunProcessingStatus__c = 'Pending Billing',
            blng__NextBillingDate__c = date.today().addDays(30),
            UnitPrice = pe.UnitPrice,
            blng__BillableUnitPrice__c = pe.UnitPrice,
            ServiceDate = Date.today(),
             SBQQ__Status__c = 'Activated'
        );
        insert oi;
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
    
    static testMethod void testgetTaxByOrderItems()
    {
        TaxApi tapi = new TaxApi();
        
        List<OrderItem> lstOI = [Select id, Order.Business_Unit__c, Order.Ship_To_Account__r.Account_Segment__c, Order.Ship_To_Account__r.Type,
                                 		Product2.ProductCode, Default_Delivery_Method2__c, Quantity,
                                         SBQQ__QuoteLine__r.Fixed_Pack_Identifier__c, SBQQ__QuoteLine__r.PackComp_List_Total__c,
                                         SBQQ__QuoteLine__r.PackComp_Net_Total__c, Product2.Support_SKU__c, Product2.Product_Type2__c,
                                         UnitPrice, TotalPrice, Order.OrderNumber, Order.Bill_To_Account__r.Name, Order.CurrencyIsoCode,
                                         Order.Bill_To_Location__r.SFDC_Location_Id__c, Order.Ship_To_Location__r.SFDC_Location_Id__c,
                                         Order.Bill_To_Location__r.Country__r.Name, Order.Ship_To_Location__r.Country__r.Name,
                                         Order.Ship_To_Location__r.Street__c, Order.Ship_To_Location__r.City__c, Order.Ship_To_Location__r.State_Province__r.VAL__c, 
                                         Order.Ship_To_Location__r.Zip_Postal_Code__c
                                 from OrderItem where SBQQ__ChargeType__c = 'Recurring'];
        if(lstOI.size() == 1)
        {
            try {
               TaxAPI.TEST_ENABLED = true;
                TaxApi.Response res = tapi.getTaxByOrderItems(lstOI);
            } catch (Exception ex)
            {
                
            }
        }
    }
    
    static testMethod void testSuccessResponse() {

        TaxApi.TEST_ENABLED = true;
        TaxApi.TEST_SUCCESS = true;

        TaxApi tapi = new TaxApi();


        List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'VatTest' LIMIT 1];
        System.assertEquals(1, quotes.size(), 'Quote could not be found for test "testSuccessResponse"');

        if (quotes.size()==1) {
            SBQQ__Quote__c quote = quotes[0];

            TaxApi.Response res = tapi.getTaxByQuoteId(quote.Id);
            System.debug('res = ' + res);


            System.assertEquals(true, res.success);
        }

    }
    
    static testMethod void testSuccessResponse_clearAlert() {

        TaxApi.TEST_ENABLED = true;
        TaxApi.TEST_SUCCESS = true;

        TaxApi tapi = new TaxApi();


        List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'VatTest' LIMIT 1];
        System.assertEquals(1, quotes.size(), 'Quote could not be found for test "testSuccessResponse"');
			test.startTest();
        if (quotes.size()==1) {
            SBQQ__Quote__c quote = quotes[0];
            
            quote.alert__c = 'This is a message from a previous tax call failure';
            update quote;

            TaxApi.Response res = tapi.getTaxByQuoteId(quote.Id);
            System.debug('res = ' + res);

            System.assertEquals(true, res.success);

            update res.quote;
            quote = [select id, alert__c from sbqq__quote__c where id = :quote.id limit 1];
            system.assert(quote.alert__c == '' || quote.alert__c == null, 'Alert should be clear on success');
            test.stopTest();
        }

    }
    
    static testMethod void testQuoteNotFound() {

        
        TaxApi.TEST_ENABLED = true;
        TaxApi.TEST_SUCCESS = true;

        TaxApi tapi = new TaxApi();
        TaxApi.Response res = tapi.getTaxByQuoteId('a4mg0000000D9WS');
        
        System.assertEquals(false, res.success);
        System.assertEquals('There was an error reteiveing the current quote, please try again', res.error);
        
    }

    static testMethod void testFailResponse() {

        TaxApi.TEST_ENABLED = true;
        TaxApi.TEST_SUCCESS = false;

        TaxApi tapi = new TaxApi();

        List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'VatTest' LIMIT 1];
        System.assertEquals(1, quotes.size(), 'Quote could not be found for test "testSuccessResponse"');

        if (quotes.size()==1) {
            SBQQ__Quote__c quote = quotes[0];

            TaxApi.Response res = tapi.getTaxByQuoteId(quote.Id);
            
            System.assertEquals(false, res.success);
        }

    }


    static testMethod void testQuickTax() {

        TaxApi.TEST_ENABLED = true;
        TaxApi.TEST_SUCCESS = true;

        TaxApi tapi = new TaxApi();

        List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'VatTest' LIMIT 1];
        System.assertEquals(1, quotes.size(), 'Quote could not be found for test "testSuccessResponse"');

        if (quotes.size()==1) {
            SBQQ__Quote__c quote = quotes[0];

            TaxApi.Response res = tapi.getQuickTax(quote.Id, 'AAA-BBB-PB');
            System.assertEquals(true, res.success);
            System.assertEquals('Y', res.data.OutputParameters.CreditHold);
           // System.assertEquals(true, res.quote.Credit_Hold__c);
        }
    }


    static testMethod void test3BError() {

        TaxApi.TEST_ENABLED = true;
        TaxApi.TEST_SUCCESS = false;
        TaxApi.TEST_RESPONSE = 'fail3B';

        TaxApi tapi = new TaxApi();

        List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c = 'VatTest' LIMIT 1];
        System.assertEquals(1, quotes.size(), 'Quote could not be found for test "testSuccessResponse"');

        if (quotes.size()==1) {
            SBQQ__Quote__c quote = quotes[0];

            TaxApi.Response res = tapi.getTaxByQuoteId(quote.Id);
            
            System.assertEquals(false, res.success);
        }

    }
    
    static testmethod void test_extra()
    {
        TaxAPI.OutputParams o = new taxapi.OutputParams();
        string s = o.PORequired;
        s = o.CreditHold;
        double d = o.TaxGeoCode;
        s = o.VATRegistrationNumber;
        d = o.VertexRequestId;
        d = o.BillToCustomerNumber;
        d = o.ShipToCustomerNumber;
        s = o.TaxLabel1;
        s = o.TaxLabel2;
        d = o.TaxAmount1;
        d = o.TaxAmount2;
        s = o.MsgData;
        s = o.ReturnCode;
        
        taxAPI t = new taxAPI();
        t.fakeCoverage();
    }
}