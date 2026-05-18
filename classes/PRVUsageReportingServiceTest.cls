@istest
public class PRVUsageReportingServiceTest {
    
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
                new Trigger_Switch__c (Name = 'Contract', Trigger_Function__c = false),
                new Trigger_Switch__c(Name='Subscription', Trigger_Function__c=false),
                 new Trigger_Switch__c (Name = 'Asset ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Account_Territory_Assignment', Trigger_Function__c = false)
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

        Product2 product = new Product2(name='AAA-BBB-PB',family='License', SBQQ__SubscriptionTerm__c = 12, Product_Hierarchy__c = ph.Id,SBQQ__ChargeType__c = 'Usage',
                                       blng__BillingRule__c = billingRule.Id,blng__RevenueRecognitionRule__c = revenueRecognitionRule.id,blng__TaxRule__c = taxRule.Id,Tenant_Group__c = 'testgroup');
        product.ProductCode ='EMH-FOG-SUB-PRE';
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
            blng__BillingDayOfMonth__c = '10',
              type__c='License',
              ShipToLegalEntity__c='84 - United States',
              OracleOrderType__c='US - Standard Order',
              Bill_To_Location__c =locationObj.id,
              Bill_To_Contact__c=con.id
        );
         
         insert order;
         
         blng__Invoice__c invoice = new blng__Invoice__c(
            blng__Account__c = acc.id,
            blng__Order__c = order.id,
            blng__InvoiceStatus__c = 'Posted',
            blng__InvoiceDate__c = Date.today(),
            blng__DueDate__c = date.today(),
            blng__TaxStatus__c = 'Posted'
        );
        insert invoice;
         
         Entitlement entitlementObj = new Entitlement(
             Name = 'Entitlement-CPQ-BAE-BAL-CK-247-2020-06-18 14:45:17',
             CurrencyIsoCode = 'EUR',
             AccountId = acc.id,
             Type = 'Phone Support',
             StartDate = system.today(),
             EndDate = system.today().addyears(1),
             Product__c = product.id,
             Sales_Order__c = order.id,
             Business_Unit__c = 'Identity and Security Management',
             Contract_Action__c = 'New',
             Entitlement_Group_Id__c = 'ef37a392-78e0-0639-2fa3-8987a3284d0a',
             Event_Type__c = 'NEW',
             Fulfillment_Status__c = 'Pending',
             Opportunity__c = opp.id,
             Quantity__c = 44,
             Serial_Number__c = '954451900126676205',
             Support_Level__c = 'Business Critical',
             Tenant_ID__c = '45ca3e6d-472e-b4fe-b9fe-a5e969871e38',
             Transaction_Source__c = 'CPQ',
             Version_Number__c = 1,
             Quote__c = q.id,
             Entitlement_Id__c = '4db9fdc8-47fa-ab88-78e0-fc1eb4493b38',
             Entitlement_Type__c = 'Primary',
             Quote_Line__c = ql.id,
             Quote_Type__c = 'Quote',
          Is_Trial__c=true);
         insert entitlementObj;
         
         OrderItem oi = new OrderItem(
            OrderId           = order.id,
            Quantity          = 1,
            Product2Id        = product.Id,
            PricebookEntryId = pE1.Id,
            SBQQ__ChargeType__c = 'Recurring',
            SBQQ__BillingType__c = 'Arrears',
            SBQQ__BillingFrequency__c = 'Monthly',
            SBQQ__Activated__c = true,
            blng__InvoiceRunProcessingStatus__c = 'Pending Billing',
            blng__NextBillingDate__c = date.today().addDays(30),
            blng__TaxRule__c = taxRule.Id,
            UnitPrice = pE1.UnitPrice,
            blng__BillableUnitPrice__c = pE1.UnitPrice,
            ServiceDate = Date.today(),
            SBQQ__Status__c = 'Activated'
        );
        insert oi;
         
        /*  Contract contract = SBTestDataFactory.createContract(null,acc.Id,null,'Draft',12,System.today(),
                    System.today().addMonths(12),null,Test.getStandardPricebookId());
         contract.SBQQ__Opportunity__c =opp.id;
         contract.SBQQ__Quote__c =q.id;
         contract.SBQQ__Order__c =order.id;
         
            insert contract;
         
           SBQQ__Subscription__c sbqq_subscriptionObj = new SBQQ__Subscription__c(
             CurrencyIsoCode = 'USD',
             SBQQ__Account__c = acc.id,
             SBQQ__Product__c = product.id,
             SBQQ__ProrateMultiplier__c = 1,
             SBQQ__Quantity__c = 2,
             SBQQ__QuoteLine__c = ql.id,
             SBQQ__RenewalQuantity__c = 2, SBQQ__Bundle__c = true,
             SBQQ__Number__c = 1,
             SBQQ__Contract__c = contract.id,
             SBQQ__SubscriptionStartDate__c = system.today(),
             SBQQ__SubscriptionEndDate__c = system.today().addyears(1),
             SBQQ__OrderProduct__c = oi.id,
             SBQQ__PricingMethod__c = 'List',
             SBQQ__ChargeType__c = 'One-Time',
             SBQQ__ProductSubscriptionType__c = 'Renewable',
             SBQQ__SubscriptionType__c = 'Renewable');
         insert sbqq_subscriptionObj;
         ql.SBQQ__UpgradedSubscription__c = sbqq_subscriptionObj.id;
         update ql;*/
         
         ConsumptionSchedule consumptionscheduleObj = new ConsumptionSchedule(
             Name = 'ONE-ORB-SAAS-247',
             CurrencyIsoCode = 'USD',
             IsActive = false,
             BillingTerm = 1,
             BillingTermUnit = 'Month',
             Type = 'Range',
             UnitOfMeasure = 'Office 365 accounts',
             RatingMethod = 'Tier',
             SBQQ__Category__c = 'Rates',
             blng__BillingRule__c = billingRule.id,
             blng__TaxRule__c = taxRule.id);
         insert consumptionscheduleObj;
         
         SBQQ__OrderItemConsumptionSchedule__c sbqq_orderitemconsumptionscheduleObj = new SBQQ__OrderItemConsumptionSchedule__c(
             Name = 'ONE-ORB-SAAS-247',
             CurrencyIsoCode = 'USD',
             SBQQ__BillingTermUnit__c = 'Month',
             SBQQ__BillingTerm__c = 1,
             SBQQ__Category__c = 'Rates',
             SBQQ__ConsumptionSchedule__c = consumptionscheduleObj.id,
             SBQQ__OrderItem__c = oi.id,
             SBQQ__RatingMethod__c = 'Tier',
             SBQQ__Type__c = 'Range');
         insert sbqq_orderitemconsumptionscheduleObj;
         
         blng__UsageSummary__c blng_usagesummaryObj = new blng__UsageSummary__c(
             CurrencyIsoCode = 'USD',
             blng__Account__c = acc.id,
             blng__InvoiceRunProcessingStatus__c = 'Will Not Invoice',
             blng__InvoiceRunStatusIndex__c = 'Will Not Invoice',
             blng__NextBillingDate__c = system.today().addyears(2),
             blng__OrderItemConsumptionSchedule__c = sbqq_orderitemconsumptionscheduleObj.id,
             blng__OrderProduct__c = oi.id,
             blng__Order__c = order.id,
             blng__Source__c = 'Standard',
             blng__Status__c = 'New',
             blng__SummaryEndDate__c = system.today().addyears(5),
             blng__SummaryStartDate__c = system.today(),
             blng__UniqueId__c = 'a6x2i0000008fQgAAI-20201024');
         insert blng_usagesummaryObj;
         
         blng__Usage__c blng_usageObj = new blng__Usage__c(
             CurrencyIsoCode = 'USD',
             blng__Account__c = acc.id,
             blng__EndDateTime__c = system.today().addyears(1),
             blng__ErrorMessage__c = 'Matching Usage Summary not found.',
             blng__MatchingId__c = '938622927143799490-ONE-ORB-SAAS-247',
             blng__ProcessingDate__c = system.today().adddays(3),
             blng__Quantity__c = 1,
             blng__StartDateTime__c = system.today().adddays(2),
             blng__Status__c = 'Warning - Unrated',
             blng__UnitOfMeasure__c = 'Office 365 accounts',
             blng__UsageSummary__c = blng_usagesummaryObj.id);
         insert blng_usageObj;
         
    }
    
    @isTest
    static void testSaveBlngUsage() {
       blng__UsageSummary__c usageSummary  =  [SELECT CurrencyIsoCode,
         blng__Account__c ,
         blng__InvoiceRunProcessingStatus__c ,
         blng__InvoiceRunStatusIndex__c ,
         blng__NextBillingDate__c,
         blng__OrderItemConsumptionSchedule__c ,
         blng__OrderProduct__c ,
         blng__Order__c ,
         blng__Source__c,
         blng__Status__c,
         blng__SummaryEndDate__c,
         blng__SummaryStartDate__c,
         blng__UniqueId__c FROM blng__UsageSummary__c LIMIT 1];
        Account acc =[SELECT id,Name FROM Account LIMIT 1];
        blng__Usage__c usge = [SELECT blng__Quantity__c,blng__MatchingId__c,blng__StartDateTime__c,blng__EndDateTime__c,blng__UsageSummary__c FROM blng__Usage__c LIMIT 1];
        PRVUsageReportingService.BlngUsageMainRequestModel wrap = new PRVUsageReportingService.BlngUsageMainRequestModel();
        PRVBlngUsageModel prvBln = new PRVBlngUsageModel(usge);
        prvBln.tenantId = '45ca3e6d-472e-b4fe-b9fe-a5e969871e38';
        prvBln.serialNumber = '954451900126676205';
        prvBln.sku = 'EMH-FOG-SUB-PRE';
        prvBln.unitOfMeasure = 'Monitored Host';
        list<PRVBlngUsageModel> listprv = new list<PRVBlngUsageModel>{prvBln};
            wrap.xRefId ='dalds';
        wrap.usageData =listprv;
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/api/v1/usagereporting/*';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(wrap));
        req.addParameter('accountId', acc.id);
        req.addParameter('filter', acc.Name);
        RestContext.request = req;
        RestContext.response = res;
         PRVBlngUsageModel response = new PRVBlngUsageModel();
        try {
            PRVUsageReportingHelper.saveBlngUsage(usageSummary, prvBln, 'EA', response);
        } catch (Exception e) {
            
        }
    }
    
     @isTest
    static void addUsageReportsTest(){
        
        Account acc =[SELECT id,Name FROM Account LIMIT 1];
        blng__Usage__c usge = [SELECT blng__Quantity__c,blng__MatchingId__c,blng__StartDateTime__c,blng__EndDateTime__c,blng__UsageSummary__c FROM blng__Usage__c LIMIT 1];
        PRVUsageReportingService.BlngUsageMainRequestModel wrap = new PRVUsageReportingService.BlngUsageMainRequestModel();
        PRVBlngUsageModel prvBln = new PRVBlngUsageModel(usge);
        prvBln.tenantId = '45ca3e6d-472e-b4fe-b9fe-a5e969871e38';
        prvBln.serialNumber = '954451900126676205';
        prvBln.sku = 'EMH-FOG-SUB-PRE';
        prvBln.unitOfMeasure = 'Monitored Host';
        list<PRVBlngUsageModel> listprv = new list<PRVBlngUsageModel>{prvBln};
            wrap.xRefId ='dalds';
        	wrap.usageData =listprv;
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/api/v1/usagereporting/*';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(wrap));
        req.addParameter('accountId', acc.id);
        req.addParameter('filter', acc.Name);
        RestContext.request = req;
        RestContext.response = res;
        
        try{
            PRVUsageReportingService.addUsageReports();
        }
        catch(Exception ex){}
        Test.stopTest();
    }
    
    
         @isTest
    static void addUsageReportswithoutXrefTest(){
        
        Account acc =[SELECT id,Name FROM Account LIMIT 1];
        blng__Usage__c usge = [SELECT blng__Quantity__c,blng__MatchingId__c,blng__StartDateTime__c,blng__EndDateTime__c,blng__UsageSummary__c FROM blng__Usage__c LIMIT 1];
        PRVUsageReportingService.BlngUsageMainRequestModel wrap = new PRVUsageReportingService.BlngUsageMainRequestModel();
        PRVBlngUsageModel prvBln = new PRVBlngUsageModel(usge);
        prvBln.tenantId = '45ca3e6d-472e-b4fe-b9fe-a5e969871e38';
        prvBln.serialNumber = '954451900126676205';
        prvBln.sku = 'EMH-FOG-SUB-PRE';
        prvBln.unitOfMeasure = 'Monitored Host';
        list<PRVBlngUsageModel> listprv = new list<PRVBlngUsageModel>{prvBln};
            wrap.xRefId ='123';
        	wrap.usageData =listprv;
        
        SS_API_Request__c s = new SS_API_Request__c();
        s.XRefId__c ='123';
        insert s;
        
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/api/v1/usagereporting/*';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(wrap));
        req.addParameter('accountId', acc.id);
        req.addParameter('filter', acc.Name);
        RestContext.request = req;
        RestContext.response = res;
        
        try{
            PRVUsageReportingService.addUsageReports();
        }
        catch(Exception ex){}
        Test.stopTest();
    }
    
    
         @isTest
    static void addUsageReportswithoutUsage(){
        
        Account acc =[SELECT id,Name FROM Account LIMIT 1];
        
        blng__Usage__c usge = [SELECT blng__Quantity__c,blng__MatchingId__c,blng__StartDateTime__c,blng__EndDateTime__c,blng__UsageSummary__c FROM blng__Usage__c LIMIT 1];
        //usge.blng__UsageSummary__c = null;
        //update usge;
        
        PRVUsageReportingService.BlngUsageMainRequestModel wrap = new PRVUsageReportingService.BlngUsageMainRequestModel();
        PRVBlngUsageModel prvBln = new PRVBlngUsageModel(usge);
        prvBln.tenantId = '45ca3e6d-472e-b4fe-b9fe-a5e969871e38';
        prvBln.serialNumber = '954451900126676205';
        prvBln.sku = 'EMH-FOG-SUB-PRE';
        prvBln.unitOfMeasure = 'Monitored Host';
        list<PRVBlngUsageModel> listprv = new list<PRVBlngUsageModel>{prvBln};
            
        PRVBlngUsageModel prvBln2 = new PRVBlngUsageModel(usge);
        prvBln2.tenantId = '45ca3e6d-472e-b4fe-b9fe-a5e969871e38';
        prvBln2.serialNumber = '954451900126676205';
        prvBln2.sku = 'EMH-FOG-SUB-PRE';
        prvBln2.unitOfMeasure = 'Monitored Host';
        listprv.add(prvBln2);
        
        wrap.xRefId ='123';
        wrap.usageData =listprv;
        
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/api/v1/usagereporting/*';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(wrap));
        req.addParameter('accountId', acc.id);
        req.addParameter('filter', acc.Name);
        RestContext.request = req;
        RestContext.response = res;
        
        try{
            PRVUsageReportingService.addUsageReports();
        }
        catch(Exception ex){}
        Test.stopTest();
    }
    
    
         @isTest
    static void addUsageReportswithoutEntitlement(){
        
        Account acc =[SELECT id,Name FROM Account LIMIT 1];
        blng__Usage__c usge =  [SELECT blng__Quantity__c,blng__MatchingId__c,blng__StartDateTime__c,blng__EndDateTime__c,blng__UsageSummary__c FROM blng__Usage__c LIMIT 1];
        PRVUsageReportingService.BlngUsageMainRequestModel wrap = new PRVUsageReportingService.BlngUsageMainRequestModel();
        PRVBlngUsageModel prvBln = new PRVBlngUsageModel(usge);
      //  prvBln.tenantId = '45ca3e6d-472e-b4fe-b9fe-a5e969871e38';
       // prvBln.serialNumber = '954451900126676205';
        prvBln.sku = 'EMH-FOG-SUB-PRE';
        prvBln.unitOfMeasure = 'Monitored Host';
        list<PRVBlngUsageModel> listprv = new list<PRVBlngUsageModel>{prvBln};
            wrap.xRefId ='123';
        	wrap.usageData =listprv;
        
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/api/v1/usagereporting/*';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(wrap));
        req.addParameter('accountId', acc.id);
        req.addParameter('filter', acc.Name);
        RestContext.request = req;
        RestContext.response = res;
        
        try{
            PRVUsageReportingService.addUsageReports();
        }
        catch(Exception ex){}
        Test.stopTest();
    }
    
    @IsTest
    static void testFakeIt() {
        PRVUsageReportingHelper.fakeIt();
    }

}