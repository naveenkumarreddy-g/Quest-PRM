@isTest
public class SBOrderCancelControllerTest {
	@testSetup
    public static void setup(){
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

        Map<String, RecordType> rt = Utils.getRecordTypes('Opportunity');
        Opportunity oppSelected = new Opportunity(Name = 'Test', StageName = '07 - Won & Submitted', CloseDate = System.today(), ForecastCategoryName = 'Pipeline', AccountId = acc.id, Competitor_Status__c='No Competition');
        
        oppSelected.RecordTypeId = rt.get('New').Id;
        oppSelected.EC_Begin_Shaping_VisionMatchd__c = true;
        oppSelected.EC_Customer_Agrees_to_Discovery__c = true;
        oppSelected.EC_Customer_Agrees_to_Fit_POC__c = true;
        oppSelected.EC_Customer_Agrees_to_Meeting__c = true;
        oppSelected.EC_Customer_Articulates_Why_Quest_WhyNow__c = true;
        oppSelected.EC_Customer_Receives_FinalApprovedQuote__c = true;
        oppSelected.EC_EB_Receives_Proposal__c = true;
        oppSelected.EC_Initial_Mutual_Plan_Built__c = true;
        oppSelected.EC_Key_Stakeholders_Identified__c = true;
        oppSelected.EC_PO_Paperwork_Received__c = true;
        oppSelected.EC_Power_Agrees_to_VisionMatchd__c = true;
        oppSelected.EC_Technical_Win_Confirmed__c = true;
        
        OpportunityTriggerHandler.skipTriggerProcessing = true;
        insert oppSelected;
        SBQQ__Quote__c q = SBSSTestUtils.createQuote(acc.Id, oppSelected.Id, con.Id);
        q.SBQQ__Type__c = SBConstants.QUOTE_TYPE_RENEWAL;
        q.ApprovalStatus__c='Approved';
        update q;
        Order order = SBSSTestUtils.createOrder(q.Id, acc.Id);
        Product2 prod = SBSSTestUtils.createProduct();
        prod.Tenant_Group__c = 'TIMS';
        prod.Entitlement_Service__c = 'SBEntitlementService';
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
        SBQQ.TriggerControl.enable();
        Contract testContract = new Contract(AccountId = acc.Id, Type__c = 'Other',SBQQ__Opportunity__c= oppSelected.id,
                                             StartDate = Date.today(), ContractTerm = 10,
                                            SBQQ__Order__c=order.Id);
        insert testContract;
        
        
        q.SBQQ__Type__c = 'NEW';
        q.SBQQ__MasterContract__c = testContract.Id;
        update q;
         Entitlement e = new Entitlement();        
            e.Quote_Line__c = ql.id;
            e.Quote__c = q.id;
            e.Contract_Action__c = 'Upgrade';
            e.name = 'my test entitlement';
            e.AccountId = acc.id;
        	e.Sales_Order__c=order.id;
            insert e;
        SBQQ__Subscription__c sub = SBSSTestUtils.createCPQSubscription(acc.Id, ql.Id, prod.Id, testContract.Id, oi.Id);
        
        testContract.SBQQ__RenewalOpportunity__c=oppSelected.id;
         update testContract;
    }
    
    @isTest
    public static void mainTest(){
        test.startTest();
        Order ord = [SELECT Id FROM Order LIMIT 1];
        Opportunity opp=[SELECT id FROM Opportunity LIMIT 1];
        SBOrderCancelController.userHasPermissionForOrderCancellation();
        SBOrderCancelController.hasCancelOrderPermission();
        SBOrderCancelController.cancelOrder(ord.Id, 'Test', 'Draft');
        SBOrderCancelController.cancelInvoicesIfAny(ord.Id,system.today(),'Draft');
        SBOrderCancelController.cancelOppty(opp.id,'Unresponsive','Activated');
       
        test.stopTest();
    }
     
   
}