@isTest(SeeAllData = false)
public class HardwareOrderSyncAPITest {
    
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
        
        blng__TaxRule__c taxRule = new blng__TaxRule__c();
        taxRule.Name = 'some Name';
        insert taxRule;
        
        blng__BillingRule__c billingRule = new blng__BillingRule__c();
        billingRule.Name = 'test blng rule';
        billingRule.blng__InitialBillingTrigger__c = 'Order Product Activation Date';
        billingRule.blng__PartialPeriodTreatment__c = 'Separate';
        billingRule.blng__GenerateInvoices__c = 'Yes';
        billingRule.blng__Active__c = true;
        insert billingRule;
        
        blng__RevenueRecognitionRule__c revenueRecognitionRule = new blng__RevenueRecognitionRule__c();
        revenueRecognitionRule.Name = 'someName';
        revenueRecognitionRule.blng__CreateRevenueSchedule__c = 'No';
        insert revenueRecognitionRule;
        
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
        ph.Assignment_Sales_Team__c = pg.id;
        insert ph;
        
        Product2 objPrd = new Product2(Product_family__c = 'Desktop Authority', 
                                       name='AAA-BBB-PB',
                                       family='License', 
                                       SBQQ__SubscriptionTerm__c = 12, 
                                       Product_Hierarchy__c = ph.Id,
                                       SBQQ__ChargeType__c = 'One-Time',
                                       blng__BillingRule__c = billingRule.Id,
                                       blng__RevenueRecognitionRule__c = revenueRecognitionRule.id,
                                       blng__TaxRule__c = taxRule.Id,
                                       Tenant_Group__c = 'testgroup');
        insert objPrd;
        
        Pricebook2 pricebook = new Pricebook2(Name = 'Pricebook', isActive = true);
        insert pricebook;
        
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
        
        Opportunity opp = new Opportunity(Name = 'Test', StageName = '01 - Prospecting', CloseDate = System.today(), ForecastCategoryName = 'Pipeline', AccountId = acc.id, Competitor_Status__c='No Competition');
        insert opp;
        
        SBQQ__Quote__c q = new SBQQ__Quote__c (
            SBQQ__PricebookId__c = pricebook.id,
            Quote_Name__c = 'TestOrderQuote',
            Siebel_Row_Id__c ='OrderQuote',
            Quote_Number__c = 'TestOrderQuote',
            Revision__c = 1, 
            SBQQ__Primary__c = true,
            SBQQ__Account__c = acc.Id,
            SBQQ__Opportunity2__c = opp.Id,
            Bill_To_Account__c = acc.id,
            Ship_To_Account__c = acc.id,
            Active__c = true,
            Status_Siebel__c = 'draft',
            ApprovalStatus__c = 'Approved',
            Estimated_Tax__c = null,
            Oracle_VAT_Status__c = '',
            Ship_To_Tax_Area_Id__c = '',
            Bill_To_Oracle_Customer__c = '',
            VAT_Registration_Number__c = '',
            Doc_Cloud_Upload_Status__c = false,
            SBQQ__StartDate__c = Date.today(),
            SBQQ__PrimaryContact__c = con.id,
            SBQQ__Status__c = 'Draft',
            Bill_To_Contact__c = con.id,
            Ship_To_Contact__c = con.id,
            End_User_Account__c = acc.id,
            End_User_Contact__c = con.id,
            BillingDayOfMonth__c = '6'
        );
        insert q;
        
        Order order = new Order(
            Name = 'TEST_ORDER_NAME',
            AccountId = acc.id,
            Pricebook2Id = Test.getStandardPricebookId(),
            EffectiveDate = Date.today(),
            SBQQ__Quote__c = q.Id,
            blng__BillingDayOfMonth__c = '6'
        );

        insert order;
        
        PricebookEntry pbe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = objPrd.Id, Isactive = true, UnitPrice = 100);
        insert pbe;
        
        PricebookEntry pE3 = new PricebookEntry(PriceBook2id = pricebook.id, Product2Id = objPrd.Id, Isactive = true, UnitPrice = 100);
        insert pE3;
        
        OrderItem oi = new OrderItem(
            OrderId           = order.Id,
            Quantity          = 1,
            Product2Id        = objPrd.Id,
            PricebookEntryId = pbe.Id,
            SBQQ__ChargeType__c = 'One-Time',
            blng__InvoiceRunProcessingStatus__c = 'Pending Billing',
            blng__NextBillingDate__c = date.today().addDays(30),
            blng__TaxRule__c = taxRule.Id,
            UnitPrice = pbe.UnitPrice,
            blng__BillableUnitPrice__c = pbe.UnitPrice,
            ServiceDate = Date.today(),
            Hardware_Fulfillment_Required__c = true
        );
        insert oi;
        
        ServerUrl__c objSU = new ServerUrl__c(Name='HardwareOrderSync', 
                                              ServerUrl__c='https://test.pmtht.com', 
                                              APIKey__c='12000');
        insert objSU;
        
    }
	
    @isTest static void validateOrderSync(){
        Test.setMock(HttpCalloutMock.class, new BillPlanUpdateAPIMock());
        HardwareOrderSyncAPI.callHWOrderSyncAPI([SELECT Id FROM Order LIMIT 1]?.Id);
    }
}