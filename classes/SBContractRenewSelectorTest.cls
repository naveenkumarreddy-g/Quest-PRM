@istest
public class SBContractRenewSelectorTest {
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
    public static void queryContractsForRenewalTest()
    {
        List<Contract> contrac = [Select id FROM Contract];
        test.startTest();
        List<Contract> cont=SBContractRenewSelector.queryContractsForRenewal(contrac);
        Test.stopTest();
    }
    @istest
    public static void queryAccountTreeTest()
    {
        Account Acc = [Select id FROM Account Limit 1];
        test.startTest();
        List<Account> cont=SBContractRenewSelector.queryAccountTree(Acc.id);
        Test.stopTest();
    }
    @istest
    public static void queryContractSubscriptionsTest()
    {
        List<Contract> contrac = [Select id FROM Contract];
        List<id> contid = new List<id>();
            contid.add(contrac[0].id);
        test.startTest();
        List<SBQQ__Subscription__c> sub=SBContractRenewSelector.queryContractSubscriptions(contid);
        Test.stopTest();
    }
    
    @istest
    public static void queryContractSubscriptionsTest2()
    {
        List<Contract> contrac = [Select id FROM Contract];
        Set<String> contid = new Set<String>();
            contid.add(contrac[0].id);
        test.startTest();
        List<SBQQ__Subscription__c> sub=SBContractRenewSelector.queryContractSubscriptions(contid);
        Test.stopTest();
    }
    
    @istest
    public static void queryAccountWithoutChildrenTest()
    {
        Account Acc = [Select id FROM Account Limit 1];
        test.startTest();
        Account cont=SBContractRenewSelector.queryAccountWithoutChildren(Acc.id);
        Test.stopTest();
    }
     @istest
    public static void queryQuoteLinesTest()
    {
        SBQQ__Quote__c quote = [Select id FROM SBQQ__Quote__c Limit 1];
        test.startTest();
        List<SBQQ__QuoteLine__c> quotline=SBContractRenewSelector.queryQuoteLines(quote.id);
        Test.stopTest();
    }
    
     @istest
    public static void queryQuoteLinesForMergeTest()
    {
        SBQQ__Quote__c quote = [Select id FROM SBQQ__Quote__c Limit 1];
        test.startTest();
        List<SBQQ__QuoteLine__c> quotline=SBContractRenewSelector.queryQuoteLinesForMerge(quote.id);
        Test.stopTest();
    }
     @istest
    public static void queryQuoteLinesForAggregateResultsTest()
    {
        SBQQ__Quote__c quote = [Select id FROM SBQQ__Quote__c Limit 1];
        test.startTest();
        List<AggregateResult> quotline=SBContractRenewSelector.queryQuoteLinesForAggregateResults(quote.id);
        Test.stopTest();
    }
    
    @istest
    public static void queryOpportunityLineItemsTest()
    {
        Opportunity opp = [Select id FROM Opportunity Limit 1];
        test.startTest();
        List<OpportunityLineItem> oppline=SBContractRenewSelector.queryOpportunityLineItems(opp.id);
        Test.stopTest();
    }
    
    @istest
    public static void queryContractsWithAccountDetailsTest()
    {
        List<Contract> contrac = [Select id FROM Contract];
        string[] contac = new string[]{contrac[0].id};
        test.startTest();
        List<Contract> cont=SBContractRenewSelector.queryContractsWithAccountDetails(contac);
        Test.stopTest();
    }
    
    @istest
    public static void queryMasterContractTest()
    {
        List<Contract> contrac = [Select id FROM Contract];
        test.startTest();
        Contract cont=SBContractRenewSelector.queryMasterContract(contrac[0].id);
        Test.stopTest();
    }
	 @istest
    public static void queryContractsTest()
    {
        List<Contract> contrac = [Select id FROM Contract];
        string[] contac = new string[]{contrac[0].id};
        test.startTest();
        List<Contract> cont=SBContractRenewSelector.queryContracts(contac);
        Test.stopTest();
    }
    
     @istest
    public static void queryFinalSubscriptionsTest()
    {
        List<Contract> contrac = [Select id FROM Contract];
        set<string> contac = new set<string>();
            contac.add(contrac[0].id);
        List<SBQQ__Subscription__c> sub = [Select id FROM SBQQ__Subscription__c];
        set<string> subs = new set<string>();
        subs.add(sub[0].id);
        test.startTest();
        Map<Id,SBQQ__Subscription__c> mapsub=SBContractRenewSelector.queryFinalSubscriptions(contac,subs);
        Test.stopTest();
    }

}