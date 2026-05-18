@istest
public class EvalExtnRequestTriggerHandlerTest {

    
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
                 new Trigger_Switch__c (Name = 'MergeLogicInResponseTrigger ', Trigger_Function__c = false),
                 new Trigger_Switch__c (Name = 'CampaignMemberLogicInResponseTrigger ', Trigger_Function__c = false)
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
                                       blng__BillingRule__c = billingRule.Id,blng__RevenueRecognitionRule__c = revenueRecognitionRule.id,blng__TaxRule__c = taxRule.Id,Tenant_Group__c = 'testgroup',StockKeepingUnit='OGM-QOD-SAAS-TRIAL',
                                       Is_Trial_SKU__c=true);
        insert product;
		
         Product2 productKS = new Product2(name='AAA-BBB-KS',Include_on_Price_List__c = true,IsActive = true,family='Maintenance', SBQQ__SubscriptionTerm__c = 12, Product_Hierarchy__c = ph.Id,SBQQ__ChargeType__c = 'One-Time',
                                           blng__BillingRule__c = billingRule.Id,blng__RevenueRecognitionRule__c = revenueRecognitionRule.id,blng__TaxRule__c = taxRule.Id,Tenant_Group__c = 'testgroup');
        insert productKS;
         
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
        con.phone = '8633910085';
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
         
         SBQQ__ProductFeature__c pf1 = new 	SBQQ__ProductFeature__c(Name='Prepaid Maintenance - AAA-BBB-PS',SBQQ__Number__c=1,SBQQ__ConfiguredSKU__c=productKS.id,SBQQ__OptionSelectionMethod__c='Click');
        insert pf1; 
        
        sbqq__ProductOption__c opKS = new sbqq__ProductOption__c(sbqq__configuredSKU__c = product.ID, sbqq__optionalSKU__c = productKS.id, sbqq__selected__c = true, sbqq__required__c = true, sbqq__quantity__c = 1, sbqq__number__c = 1,SBQQ__Type__c='Related Product');
		insert opKS; 
         SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.SBQQ__Quote__c = q.Id;
        ql.SBQQ__Product__c = product.id;
        ql.SBQQ__Quantity__c = 1;
         ql.SBQQ__ProductOption__c=opKS.id;
        // ql.Quote_Line_Type__c = 'Perpetual License/Maint.';
        insert ql;
         
        
     }
    
    @istest
    static void EvalExtnRequestTrigger()
    {
        contact con = [SELECT id,accountid,name from contact limit 1];
         opportunity opp =[SELECT id,accountid,account.name from opportunity limit 1];
        Eval_Request__c eval_requestObj = new Eval_Request__c(
            CurrencyIsoCode = 'USD',
            Account__c = con.accountid,
            Address__c = '990 Drummond Street 1600330897',
            Approval_Status__c = 'Approved',
            City__c = 'Fremont',
            Country__c = 'United States',
            Eval_Status__c = 'New',
            Eval_Term__c = '30',
            Requested_Ship_Date__c = system.today().adddays(-2),
            Ship_To_Contact__c = con.id,
            Ship_To_Email__c = 'johndoe1600330897@quest.com',
            Ship_To_Phone__c = '8527098661',
            Start_Date__c = system.today(),
            State__c = 'CA',
            Zip_Code__c = '07102');
        insert eval_requestObj;
        
        test.startTest();
        Eval_Extn_Request__c eval_extn_requestObj = new Eval_Extn_Request__c(
            CurrencyIsoCode = 'USD',
            Approval_Status__c = 'Pending',Eval_Request__c=eval_requestObj.id,
            Extn_Reason__c = 'test',
            Extn_Term__c = '15',
            New_Expiry_Date__c = system.today().addyears(1));
        insert eval_extn_requestObj;
        eval_extn_requestObj.Extn_Reason__c='examp';
        update eval_extn_requestObj;
        
        test.stopTest();
    }
}