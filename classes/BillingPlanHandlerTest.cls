@isTest(seeAllData=false)
public class BillingPlanHandlerTest {
    @testsetup
    static void setup(){
        
        List<Trigger_Switch__c> triggerSwitch = new List<Trigger_Switch__c>{
            new Trigger_Switch__c(Name = 'OpportunityHandlerLineItem', Trigger_Function__c=false),
            new Trigger_Switch__c(Name = 'OpportunityHandler ', Trigger_Function__c = false),
            new Trigger_Switch__c(Name = 'TaskBeforeSwitch ', Trigger_Function__c = false),
            new Trigger_Switch__c(Name = 'TaskAfterSwitch ', Trigger_Function__c = false),
            new Trigger_Switch__c(Name = 'Activity_Territory_Assignment ', Trigger_Function__c = false),
            new Trigger_Switch__c(Name = 'Product Sales Credit', Trigger_Function__c = false),
            new Trigger_Switch__c(Name = 'LeadTrigger', Trigger_Function__c = false),
            new Trigger_Switch__c(Name = 'OpptyPartner ', Trigger_Function__c = false),
            new Trigger_Switch__c(Name = 'Oppty Forecast Product ', Trigger_Function__c = false),
            new Trigger_Switch__c(Name = 'Contact_Role_Validation ', Trigger_Function__c = false),
            new Trigger_Switch__c(Name = 'QuoteLineTrigger',Trigger_Function__c  =false),
            new Trigger_Switch__c(Name = 'Account_Territory_Assignment', Trigger_Function__c = false)
        };
        insert triggerSwitch;
        
        ServerUrl__c objSU = new ServerUrl__c(Name='BillPlan_Update_API', 
                                              ServerUrl__c='https://test.bpht.com', 
                                              APIKey__c='testapikey');
        insert objSU;
        
        
        Country__c objCount = TestGenerateData.createCountryNull('LeadTriggerCountry');
        
        State__c objState = TestGenerateData.createState('LeadTriggerState', 'LeadTriggerState', objCount.Id);
        
        Account objAcc = TestGenerateData.createAccount('LeadTriggerAccount', '', objCount, objState);
        objAcc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
            .get('Default_Account_Record_Type').getRecordTypeId();
        objAcc.Type = 'Commercial';
        Update objAcc;
        
        D40_PH_Mapping__c d40 = new D40_PH_Mapping__c();
        d40.Solution_Name__c = 'test';
        insert d40;
        
        Product_Group__c pg = new Product_Group__c();
        pg.name = 'test';
        pg.name__c = 'test';
        insert pg;
        
        Product_Hierarchy__c ph_PM = new Product_Hierarchy__c();
        ph_PM.name = 'LeadTriggerPH';
        ph_PM.D40_Value__c = d40.Id;
        ph_pm.Business_Unit__c = 'Platform Management';
        ph_pm.Solution_Area__c = 'Microsoft Platform Management';
        ph_pm.Level2__c = 'SaaS Migration';
        ph_pm.Level3__c = 'On Demand Migration';
        ph_PM.Product_Group__c = pg.Id;
        ph_PM.Segment__c = 'LeadTriggerSegment';
        ph_PM.Assignment_Sales_Team__c = pg.id;
        insert ph_PM;
        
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
        
        Product2 objProduct = new Product2(
            Product_family__c = 'Desktop Authority', 
            Name = 'AAA-BBB-PB',
            Family = 'License', 
            SBQQ__SubscriptionTerm__c = 12, 
            Product_Hierarchy__c = ph_PM.Id,
            SBQQ__ChargeType__c = 'One-Time',
            Tenant_Group__c = 'testgroup',
        	blng__BillingRule__c = billingRule.Id,
        	blng__RevenueRecognitionRule__c = revenueRecognitionRule.Id,
        	blng__TaxRule__c = taxRule.Id);
        insert objProduct;
        
        PricebookEntry objPBE = new PricebookEntry(
            PriceBook2id = Test.getStandardPricebookId(), 
            Product2Id = objProduct.Id, 
            Isactive = true, 
            UnitPrice = 100);
        insert objPBE;
        
        Contact objCon = new Contact();
        objCon.FirstName = 'test';
        objCon.LastName = 'test';
        objCon.AccountId = objAcc.Id;
        objCon.Email = 'test@hhjjmm.com';
        insert objCon;
        
        Opportunity objOpp = new Opportunity(Name = 'Test', StageName = '01 - Prospecting',
                                             CloseDate = System.today(), ForecastCategoryName = 'Pipeline', 
                                             AccountId = objAcc.id, Competitor_Status__c='No Competition');
        OpportunityTriggerHandler.skipTriggerProcessing = false;

        insert objOpp;
        
        SBQQ__Quote__c objQt = new SBQQ__Quote__c (
            //SBQQ__PricebookId__c = objPBE.id,
            Quote_Name__c = 'TestOrderQuote',
            Siebel_Row_Id__c ='OrderQuote',
            Quote_Number__c = 'TestOrderQuote',
            Revision__c = 1, 
            SBQQ__Primary__c = true,
            SBQQ__Account__c = objAcc.Id,
            SBQQ__Opportunity2__c = ObjOpp.Id,
            Bill_To_Account__c = objAcc.id,
            Ship_To_Account__c = objAcc.id,
            Active__c = true,
            Status_Siebel__c = 'draft',
            ApprovalStatus__c = 'Approved',
            Estimated_Tax__c = null,
            Oracle_VAT_Status__c = '',
            Ship_To_Tax_Area_Id__c = '',
            Bill_To_Oracle_Customer__c='',
            VAT_Registration_Number__c = '',
            Doc_Cloud_Upload_Status__c = false,
            SBQQ__StartDate__c = Date.today(),
            SBQQ__PrimaryContact__c = objCon.id,
            SBQQ__Status__c = 'Draft',
            Bill_To_Contact__c = objCon.id,
            Ship_To_Contact__c = objCon.id,
            End_User_Account__c = objAcc.id,
            End_User_Contact__c = objCon.id,
            BillingDayOfMonth__c = '6');
        insert objQt;
        
        SBQQ__QuoteLine__c objQL = new SBQQ__QuoteLine__c();
        objQL.SBQQ__Quote__c = objQt.Id;
        objQL.SBQQ__Product__c = objProduct.id;
        objQL.SBQQ__Quantity__c = 1;
        insert objQL;
        
        Order objOrd = new Order(
            Name = 'TEST_ORDER_NAME',
            AccountId = objAcc.Id,
            Pricebook2Id = Test.getStandardPricebookId(),
            EffectiveDate = Date.today(),
            Type__c = 'Subscription Only',
            ShipToLegalEntity__c = '84 - United States',
            OracleOrderType__c = 'US - Standard Order',
        	SBQQ__Quote__c = objQt.Id,
        	blng__BillingDayOfMonth__c = '6');
        insert objOrd;
        
        OrderItem objOI = new OrderItem(
            OrderId = objOrd.Id,
            Quantity = 1,
            Product2Id = objProduct.Id,
            PricebookEntryId = objPBE.Id,
            SBQQ__ChargeType__c = 'Recurring',
            blng__TaxRule__c = taxRule.Id,
            blng__InvoiceRunProcessingStatus__c = 'Pending Billing',
            blng__NextBillingDate__c = date.today().addDays(30),
            UnitPrice = objPBE.UnitPrice,
            blng__BillableUnitPrice__c = objPBE.UnitPrice,
            ServiceDate = Date.newInstance(Date.Today().year(), Date.Today().month(), 29),
            SBQQ__QuoteLine__c = objQL.Id,
            SBQQ__BillingFrequency__c = 'Monthly',
            SBQQ__BillingType__c = 'Advance'
        );
        insert objOI;
        
        
        Billing_Plan__c objBP = new Billing_Plan__c();
        objBP.Order_Product__c = objOI.Id;
        objBP.Bill_Date__c = System.today();
        objBP.Quantity__c = 10;
        insert objBP;
    }
    static testmethod void validateSetBillingPlanDatesAdvance(){
        List<Billing_Plan__c> listOfBP = [SELECT Order_Product__c, Bill_Date__c FROM Billing_Plan__c LIMIT 1];
        BillingPlanHandler.setBillingPlanDates(listOfBP);
    }
    static testmethod void validateSetBillingPlanDatesArrears(){
        OrderItem objOI = [SELECT Id FROM OrderItem LIMIT 1];
        objOI.SBQQ__BillingType__c = 'Arrears';
        objOI.ServiceDate = System.today();
        update objOI;
        
        List<Billing_Plan__c> listOfBP = [SELECT Order_Product__c, Bill_Date__c FROM Billing_Plan__c LIMIT 1];
        BillingPlanHandler.setBillingPlanDates(listOfBP);
    }
    static testmethod void validateSendBillPlanUpdateCal(){
        Map<Id, Billing_Plan__c> mapOfBP = new Map<Id, Billing_Plan__c>
            (
                [SELECT Order_Product__c, Bill_Date__c, Quantity__c 
                 FROM Billing_Plan__c LIMIT 1]
            );
        
        Billing_Plan__c objBP = new Billing_Plan__c(Id = mapOfBP.values()[0].Id); 
        objBP.Bill_Date__c = Date.newInstance(Date.Today().year(), Date.Today().month(), 29);
        objBP.Quantity__c = 15;
        Update objBP;
        
        
        
        List<Billing_Plan__c> listOfBPUpdated = [SELECT Order_Product__c, Bill_Date__c, Quantity__c, OrgId__c,
                                                 External_Id__c, Order_Number__c, Order_Item_Number__c
                                                 FROM Billing_Plan__c LIMIT 1];
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new BillPlanUpdateAPIMock());        
        BillingPlanHandler.setBillingPlanDates(listOfBPUpdated);
        BillingPlanHandler.sendBillPlanUpdateCal(listOfBPUpdated, mapOfBP);
    	Test.stopTest();
    }
}