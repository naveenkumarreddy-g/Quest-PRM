@istest
public class SBCongaPDFAttachmentTest {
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
         
          blng__TaxRule__c taxRule = new blng__TaxRule__c();
        taxRule.Name = 'some Name';
        insert taxRule;

        Product2 product = new Product2(name='AAA-BBB-PB',family='License', SBQQ__SubscriptionTerm__c = 12, Product_Hierarchy__c = ph.Id,SBQQ__ChargeType__c = 'One-Time',
                                       blng__BillingRule__c = billingRule.Id,blng__RevenueRecognitionRule__c = revenueRecognitionRule.id,blng__TaxRule__c = taxRule.Id,Tenant_Group__c = 'testgroup');
        insert product;

        PricebookEntry pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = product.Id, Isactive=true, UnitPrice=100);
        insert pe;
        PricebookEntry pE1 = new PricebookEntry(PriceBook2id = pricebook.id, Product2Id = product.Id, Isactive=true, UnitPrice=100);       //USD
        insert pe1; 

        //GK Start
        
        
        Account acc = new Account(Name = 'Test', City__c = 'Aliso Viejo', Phone = '235-345-4564', Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-AX4BC4');
        insert acc;

        Contact con = new Contact();
        con.FirstName = 'test';
        con.LastName = 'test';
        con.AccountId = acc.Id;
        con.email='test@quest.com';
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
            End_User_Contact__c = con.id,
            Business_Unit__c='One Identity'
        );
        insert q;
         
         SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.SBQQ__Quote__c = q.Id;
        ql.SBQQ__Product__c = product.id;
        ql.SBQQ__Quantity__c = 1;
        // ql.Quote_Line_Type__c = 'Perpetual License/Maint.';
        insert ql;
         
         Country__c countryObj = new Country__c(
             Name = 'United States',
             CurrencyIsoCode = 'USD',
             Active__c = true,
             Country_Code__c = 'US',
             Order_By__c = 1,
             Siebel_Row_Id__c = '1+66+228',
             Global_Geographic_Region__c = 'NAM',
             Country_Calling_Code__c = '+1',
             ISO2__c = 'US',
             ISO3__c = 'USA',
             Sales_Region_LVL1__c = 'NAM',
             Sales_Region_LVL2__c = 'US',
             Default_User_Organization__c = '84 - United States');
         insert countryObj;
         
         State__c stateObj = new State__c(
             Name = 'Washington',
             CurrencyIsoCode = 'USD',
             Order_By__c = 49,
             Siebel_Row_Id__c = '0-2883',
             VAL__c = 'WA',
             Country__c=countryObj.id,
             Global_Geographic_Sub_Region__c = 'US_COMMERCIAL');
         insert stateObj;
         
         Location__c locationObj = new Location__c(
             Name = '2401 Utah Ave S, SEATTLE, Washington, 98134, United States',
             CurrencyIsoCode = 'USD',
             Account__c = acc.id,
             City__c = 'SEATTLE',
             Country__c = countryObj.id,
             Integration_Id__c = 'Loc-3828078$Act-52541$84',
             Location_Name__c = 'STARBUCKS COFFEE CO',
             Read_Only__c = true,
             State_Province__c = stateObj.id,
             Street__c = '2401 Utah Ave S',
             Zip_Postal_Code__c = '98134');
         insert locationObj;
         
          Order order = new Order(
            Name = 'TEST_ORDER_NAME',
            AccountId = acc.id,
            Pricebook2Id = pricebook.id,
            EffectiveDate = Date.today(),
            SBQQ__Quote__c = q.id,
              type__c='License',
              ShipToLegalEntity__c='84 - United States',
              OracleOrderType__c='US - Standard Order',
              Bill_To_Location__c =locationObj.id,
              Bill_To_Contact__c = con.id,
              Business_Unit__c = 'One Identity',
              CurrencyIsoCode ='USD',
              blng__BillingDayOfMonth__c = '1'
        );
         
         insert order;
         
         blng__Invoice__c invoice = new blng__Invoice__c(
            blng__Account__c = acc.id,
            blng__Order__c = order.id,
            blng__InvoiceStatus__c = 'Posted',
            blng__InvoiceDate__c = Date.today(),
            blng__DueDate__c = date.today(),
            blng__TaxStatus__c = 'Posted',
            SB_Order__c = order.Id
        );
        insert invoice;
         
        
         
         /*
         APXTConga4__Conga_Template__c apxtconga4_conga_templateObj = new APXTConga4__Conga_Template__c(
             CurrencyIsoCode = 'USD',
             APXTConga4__Name__c = 'OI GENERIC TEMPLATE',
             APXTConga4__Template_Type__c = 'Document');
         insert apxtconga4_conga_templateObj;
         */
          Blob b64 = EncodingUtil.base64Decode('tesdtsetsasd');
    
            Attachment attachment = new Attachment(Name ='Quest Standard Invoice', Body=b64, ParentId=invoice.Id);
            insert attachment;
         OrderItem oi = new OrderItem(
            OrderId           = order.Id,
            Quantity          = 1,
            Product2Id        = product.Id,
            PricebookEntryId = pe1.Id,
            SBQQ__ChargeType__c = 'Recurring',
            SBQQ__BillingType__c = 'Arrears',
            SBQQ__BillingFrequency__c = 'Monthly',
            SBQQ__Activated__c = true,
            blng__InvoiceRunProcessingStatus__c = 'Pending Billing',
            blng__NextBillingDate__c = date.today().addDays(30),
            blng__TaxRule__c = taxRule.Id,
            UnitPrice = pe.UnitPrice,
            blng__BillableUnitPrice__c = pe.UnitPrice,
            ServiceDate = Date.today(),
            SBQQ__Status__c = 'Activated',
            SBQQ__DefaultSubscriptionTerm__c = 12
        );
       insert oi;
           blng__InvoiceLine__c invoiceLine = new blng__InvoiceLine__c(
            blng__Invoice__c = invoice.Id,
            blng__Quantity__c =oi.Quantity,
            blng__CalculatedQuantity__c = oi.Quantity,
            blng__Product__c = oi.Product2Id,
            blng__OrderProduct__c = oi.id,
            blng__InvoiceLineStatus__c = 'Posted',
            blng__ChargeType__c = 'Recurring',
            blng__BillingFrequency__c = 'Monthly',
            blng__StartDate__c = Date.today(),
            blng__ChargeDate__c = date.today(),
            blng__EndDate__c = date.today().addDays(30),
            blng__UnitPrice__c = oi.blng__BillableUnitPrice__c,
            blng__Subtotal__c = oi.blng__BillableUnitPrice__c,
            blng__TotalAmount__c = oi.blng__BillableUnitPrice__c,
            blng__BillingRule__c =billingRule.Id,
            blng__TaxRule__c = oi.blng__TaxRule__c
        );
       insert invoiceLine;

    }
    
    @istest
    public static void generateAndEmailInvoicesFutureTest()
    {
         SB_Invoice_Template__c sb_invoice_templateObj = new SB_Invoice_Template__c(
             Name = 'OI GENERIC TEMPLATE',
             CurrencyIsoCode = 'USD',
             Header_Company_Address__c = 'One Identity LLC',
             Footer_Payment_Bank_Info__c = 'JP Morgan Chase Bank',
             Footer_Remit_To__c = 'Remit To:',
             Company__c = 'One Identity',
             Country__c = 'United States');
         insert sb_invoice_templateObj;
        
        blng__Invoice__c invoice =[SELECT id FROM blng__Invoice__c LIMIT 1];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new SBCongaPDFAttachmentMock());
        SBCongaPDFAttachment.generateAndEmailInvoicesFuture(new list<string>{invoice.id});
        Test.stopTest();
    }
    
      @istest
    public static void generateAndEmailInvoicesFuture2Test()
    {
         SB_Invoice_Template__c sb_invoice_templateObj = new SB_Invoice_Template__c(
            
             CurrencyIsoCode = 'USD',
             Header_Company_Address__c = 'One Identity LLC',
             Footer_Payment_Bank_Info__c = 'JP Morgan Chase Bank',
             Footer_Remit_To__c = 'Remit To:',
             Company__c = 'One Identity',
             Country__c = 'United States');
         insert sb_invoice_templateObj;
        
        blng__Invoice__c invoice =[SELECT id FROM blng__Invoice__c LIMIT 1];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new SBCongaPDFAttachmentMock());
        SBCongaPDFAttachment.generateAndEmailInvoicesFuture(new list<string>{invoice.id});
        Test.stopTest();
    }
    @istest
    public static void generateAndEmailInvoicesTest()
    {
        List<blng__Invoice__c> invoiceList = [SELECT Id, blng__Account__c,
            blng__Order__c,SB_Order__r.Bill_To_Contact__c,SB_Order__r.Bill_To_Contact_Email__c,
            blng__InvoiceStatus__c ,
            blng__InvoiceDate__c,
            blng__DueDate__c,
            blng__TaxStatus__c FROM blng__Invoice__c];
        System.debug('invoiceList >>>'+invoiceList);
        List<blng__InvoiceLine__c> invoiceLines = [SELECT Id,blng__OrderProduct__r.OrderId,
            blng__Invoice__c ,blng__OrderProduct__r.Order.Bill_To_Location__r.Country__r.Name,
            blng__Quantity__c,blng__OrderProduct__r.Order.Business_Unit__c,
            blng__CalculatedQuantity__c,blng__OrderProduct__r.Order.CurrencyIsoCode,
            blng__Product__c,
            blng__OrderProduct__c,
            blng__InvoiceLineStatus__c,
            blng__ChargeType__c ,
            blng__BillingFrequency__c,
            blng__StartDate__c,
            blng__ChargeDate__c,
            blng__EndDate__c,
            blng__UnitPrice__c,
            blng__Subtotal__c,
            blng__TotalAmount__c,
            blng__BillingRule__c ,
            blng__TaxRule__c FROM blng__InvoiceLine__c WHERE blng__Invoice__c = :invoiceList[0].id];
         System.debug('invoiceLines >>>'+invoiceLines);
        SB_Invoice_Template__c InvoiceTemplate = new SB_Invoice_Template__c(
             Name = 'OI GENERIC TEMPLATE',
             CurrencyIsoCode = 'USD',
             Header_Company_Address__c = 'One Identity LLC',
             Footer_Payment_Bank_Info__c = 'JP Morgan Chase Bank',
             Footer_Remit_To__c = 'Remit To:',
             Company__c = 'One Identity',
             Country__c = 'United States');
        insert InvoiceTemplate;
        List<String> invoiceIds = new List<String>();
        invoiceIds.add(invoiceList[0].Id);
        //List<APXTConga4__Conga_Template__c> templateConga = [SELECT Id FROM APXTConga4__Conga_Template__c];
        String congaTemplateId = 'VISUALFORCE';
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new SBCongaPDFAttachmentMock());
        SBCongaPDFAttachment.generateAndEmailInvoices(invoiceIds);
        SBCongaPDFAttachment.attachingPDFToInvoice(invoiceList[0].Id,String.valueof(InvoiceTemplate.Id), String.valueof(InvoiceTemplate.Id), congaTemplateId,'Invoice_','USD');
        Test.stopTest();
    }

}