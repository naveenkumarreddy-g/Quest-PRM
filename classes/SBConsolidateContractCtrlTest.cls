@istest
public class SBConsolidateContractCtrlTest {
     @testSetup
    static void setup(){
        User user = SBSSTestUtils.createSysAdminUser();

		System.runAs(user){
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
				new Trigger_Switch__c (Name = 'Contract', Trigger_Function__c = false),
				new Trigger_Switch__c (Name = 'Subscription', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Contact_Role_Validation ', Trigger_Function__c = false),
                 new Trigger_Switch__c (Name = 'QuoteLineTrigger ', Trigger_Function__c = false)
                
            };
            insert triggerSwitch;
            
            OrderItemTriggerHandler.triggerEnabled = false;
            
             Pricebook2 standardPricebook = new Pricebook2(
            //Id = Test.getStandardPricebookId(),
            IsActive = true,
            name='testpricebook'
       		 );
          insert standardPricebook;
            
            Account acc = SBSSTestUtils.createAccount();
            Contact con = SBSSTestUtils.createContact(acc.Id);
            Opportunity opp = SBSSTestUtils.createOpportunity(acc.Id);
            OpportunityContactRole oppContactRole = SBSSTestUtils.createOppContactRole(opp.Id, con.id);
            blng__BillingRule__c billingRule = SBSSTestUtils.createBillingRule();
            blng__TaxRule__c taxRule = SBSSTestUtils.createTaxRule();
            blng__RevenueRecognitionRule__c revRecRule = SBSSTestUtils.createRevenueRecognitionRule();
            Product2 product = SBSSTestUtils.createBaseBillingProduct('USD', billingRule.Id, taxRule.Id, revRecRule.Id);
            SBQQ__Quote__c q = SBSSTestUtils.createQuote(acc.Id, opp.Id, con.Id);
            q.Merged_Quote_Id__c =q.id;
            update q;
            SBQQ__QuoteLine__c ql = SBSSTestUtils.createQuoteLine(q.Id, product.Id);
            opp.SBQQ__Contracted__c = true;
            update opp;
            Order order = SBSSTestUtils.createOrder(q.Id, acc.Id);
            OrderItem oi = SBSSTestUtils.createOrderItem(product.Id, order.Id, taxRule.Id);


            oi.SBQQ__QuoteLine__c = ql.Id;
            update oi;
            order.SBQQ__Contracted__c = true;
            update order;
            
          Contract contr= new Contract();
            contr.AccountId = acc.id;
            contr.Status    = 'Draft';
            contr.StartDate = system.today();
            contr.EndDate   = system.today().addyears(1);
            contr.ContractTerm= 12;
            contr.SBQQ__Quote__c= q.id;
            contr.SBQQ__Order__c= order.id;
            contr.SBQQ__Opportunity__c= opp.id;
            contr.Ship_To_Contact__c= con.id;
            contr.Bill_To_Contact__c= con.id;
            contr.Bill_To_Account__c= acc.id;
            contr.Ship_To_Account__c= acc.id;
            contr.Pricebook2Id = standardPricebook.id;
            contr.SBQQ__AmendmentPricebookId__c = standardPricebook.id;
            contr.SBQQ__RenewalPricebookId__c = standardPricebook.id;
            insert contr;
            
            SBQQ__Subscription__c subsc = new SBQQ__Subscription__c();
            subsc.SBQQ__Contract__c =contr.id;
            subsc.SBQQ__QuoteLine__c = ql.id;
            subsc.SBQQ__Account__c =acc.id;
            subsc.SBQQ__Product__c =product.id;
            subsc.SBQQ__SubscriptionStartDate__c =system.today();
            subsc.SBQQ__Quantity__c =1;
            insert subsc;
        }
        
    }
    
    @istest
    public static void getCurrentAccountWrapperTest()
    {
        Account acc =[SELECT Id FROM ACCOUNT LIMIT 1];
        test.startTest();
        SBContractRenewTreeCtrl.CurrentAccountWrapper sbcont=SBConsolidateContractCtrl.getCurrentAccountWrapper(acc.id);
        test.stopTest();
    }
  @istest
    public static void createConsolidatedQuoteTest()
    {
          opportunity opp =[SELECT id from opportunity limit 1];
        test.starttest();
           String  ContractCoTermWrapper = SBConsolidateContractCtrl.createConsolidatedQuote(opp.id,String.valueof(system.today()),string.valueof(system.today().addyears(1)));
        test.stopTest();
    }
    @istest 
    public static void sendSuccessEmailTest()
    {
        SBQQ__Quote__c quote = [SELECT id from SBQQ__Quote__c limit 1];
        test.startTest();
        SBConsolidateContractCtrl.sendSuccessEmail(quote.id);
        test.stopTest();
    }
     @istest 
    public static void queryQuoteLinesTest()
    {
        SBQQ__Quote__c quote = [SELECT id from SBQQ__Quote__c order by createddate  limit 1];
        test.startTest();
        List<SBQQ__QuoteLine__c> quotlines = SBConsolidateContractCtrl.queryQuoteLines(quote.id);
        SBConsolidateContractCtrl.ContractCoTermWrapper sbwrap = new SBConsolidateContractCtrl.ContractCoTermWrapper();
        sbwrap.startDate = string.valueOf(system.today());
        sbwrap.endDate = string.valueOf(system.today());
        sbwrap.defaultValue = 'sampltext';
        sbwrap.id = string.valueOf(quote.id);
        test.stopTest();
    }
     @istest 
    public static void buildExtensionQuoteTest()
    {
        SBQQ__Quote__c quote = [SELECT id from SBQQ__Quote__c order by createddate  limit 1];
        test.startTest();
        String quotlinesString = SBConsolidateContractCtrl.buildExtensionQuote(quote.id,String.valueof(system.today()),string.valueof(system.today().addyears(1)));
        test.stopTest();
    }
    
    @istest 
    public static void queueContractsToTerminateTest()
    {
        SBQQ__Quote__c quote = [SELECT id from SBQQ__Quote__c order by createddate  limit 1];
         List<Contract> contrac = [Select id FROM Contract];
        List<String> contractIds = new List<String>();
        contractIds.add(contrac[0].id);
        Test.setMock(HttpCalloutMock.class, new SBmockCallout());
        test.startTest();
        String quotlinesString = SBConsolidateContractCtrl.queueContractsToTerminate(quote.id,contractIds,String.valueof(system.today()),string.valueof(system.today().addyears(1)));
        test.stopTest();
    }
    
    @istest
    public static void getHttpRequestTest()
    {
        SBQQ__Quote__c quote = [SELECT id from SBQQ__Quote__c order by createddate  limit 1];
         Contract contrac = [Select id FROM Contract limit 1];
        Test.setMock(HttpCalloutMock.class, new SBmockCallout());
        test.startTest(); 
        HttpRequest quotlinesString = SBConsolidateContractCtrl.getHttpRequest(contrac.id,quote.id,String.valueof(system.today()));
        test.stopTest();
    }
    
     @istest 
    public static void getCoTermEndDateTest()
    {
        
        
         List<Account> accounts = [SELECT Id FROM Account Order By Name];
        List<Contract> contracts = [SELECT Id,ContractNumber FROM Contract];
        
        List<ContractCoTermWrapperForTest> selectedWrappers = new List<ContractCoTermWrapperForTest>();
        
        ContractCoTermWrapperForTest selectedWrapper = new ContractCoTermWrapperForTest();
        selectedWrapper.id = contracts[0].id;
        selectedWrapper.defaultValue = contracts[0].ContractNumber;
        selectedWrappers.add(selectedWrapper);
        List<Id> contractIds = new List<Id>{contracts[0].id};
            String selectedRows = JSON.serialize(selectedWrappers);
        //contractIds.add(contrac[0].id);
        test.startTest();
         SBConsolidateContractCtrl.getCoTermEndDate(contractIds,selectedRows);
        test.stopTest();
    }
     public class ContractCoTermWrapperForTest{
        public String defaultValue {get; set;}
        public String id { get; set;}
    }
}