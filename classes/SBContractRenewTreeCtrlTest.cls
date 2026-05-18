/**
* @author     Rajesh Mudunuri
* @date       June-11-2020
* @decription Test Class for SBContractRenewTreeCtrl,SBContractRenewService,SBContractRenewSelector
**/

@isTest
private class SBContractRenewTreeCtrlTest {
    
    static String TEST_ORDER_NAME = 'TEST_ORDER_1234';
    static String TEST_ACCOUNT_NAME = 'TEST_ACCOUNT';
    static String TEST_CONTACT_NAME = 'TEST_CONTACT';
    static String TEST_OPP_NAME = 'TEST_OPP_NAME';
    static String TEST_TAX_RULE = 'TEST_TAX_RULE';
    static String TEST_PROD_NAME = 'TEST_PROD_NAME';
    
    @testSetup
    // generate base re-usable test data
    static void setUp() {
        
        List<Trigger_Switch__c> triggerSwitch = new List<Trigger_Switch__c>{
            new Trigger_Switch__c(Name='OpportunityHandlerLineItem', Trigger_Function__c=false),
                new Trigger_Switch__c (Name = 'OpportunityHandler', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'TaskBeforeSwitch', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'TaskAfterSwitch', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Activity_Territory_Assignment', Trigger_Function__c = false),
                new Trigger_Switch__c(Name = 'Product Sales Credit', Trigger_Function__c = false),
                new Trigger_Switch__c(Name = 'LeadTrigger', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'OpptyPartner', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Oppty Forecast Product', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Contact_Role_Validation', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Contract', Trigger_Function__c = true),
                new Trigger_Switch__c (Name = 'Subscription', Trigger_Function__c = true),
                new Trigger_Switch__c (Name = 'QuoteLineTrigger ', Trigger_Function__c = false)
                };
                    insert triggerSwitch;
        
        // Create new account
        List<Account> accounts = new List<Account>();
        Account acc1 = SBTestDataFactory.createAccount('Test Account 1', 'Commercial', '123 West St', 'Milpitas', null,
                                                       'US', 'CA', '95035');
        accounts.add(acc1);
        Account acc2 = SBTestDataFactory.createAccount('Test Account 2', 'Commercial', '124 West St', 'Milpitas', null,
                                                       'US', 'CA', '95035');
        accounts.add(acc2);
        insert accounts;
        
        
       
        
        // Setting Parent in the account Hierarchy
        acc2.parentId = acc1.id;
        update acc2;
        
        // Create products
        List<Product2> products = new List<Product2>();
        // Create primary product
        Product2 primaryProduct1 = SBTestDataFactory.createProduct('Primary Product 1',null,'TEST-SKU-1',
                                                                   100,'Fixed Price',12,'Renewable','TOAD FOR ORACLE',
                                                                   'TOAD FOR ORACLE',null,'A',null);
        
        // Create support product
        Product2 PotProduct1 = SBTestDataFactory.createProduct('PotProduct 1',null,'TEST-SKU-2',
                                                               100,'Percent Of Total',12,'Renewable','TOAD FOR ORACLE',
                                                               'TOAD FOR ORACLE',null,'A',null);
                                                               /*
        primaryProduct1.product_business_unit__c ='Data Protection and Unified Endpoint Management';
        primaryProduct1.product_solution_area__c ='Data Protection';
        primaryProduct1.product_family__c ='NetVault';
        PotProduct1.product_business_unit__c ='Data Protection and Unified Endpoint Management';
        PotProduct1.product_solution_area__c ='Data Protection';
        PotProduct1.product_family__c ='NetVault';
        */
        products.add(primaryProduct1);
        products.add(PotProduct1);
        insert products;
        
        //Create Custom PriceBook
        Pricebook2 customPB = SBTestDataFactory.createPricebook('USD PRICE LIST','USD');
        
        //Create pricebook entries
        //Standard entries
        List<PricebookEntry> pricebookEntries = new List<PricebookEntry>();
        PricebookEntry standardPrimaryEntry1 = SBTestDataFactory.createPricebookEntry(10,primaryProduct1.Id,Test.getStandardPricebookId());
        PricebookEntry standardSupportEntry1 = SBTestDataFactory.createPricebookEntry(10,PotProduct1.Id,Test.getStandardPricebookId());
        //Custom entries
        PricebookEntry customPrimaryEntry1 = SBTestDataFactory.createPricebookEntry(10,primaryProduct1.Id,customPB.Id);
        PricebookEntry customSupportEntry1 = SBTestDataFactory.createPricebookEntry(10,PotProduct1.Id,customPB.Id);
        pricebookEntries.add(standardPrimaryEntry1);
        pricebookEntries.add(standardSupportEntry1);
        pricebookEntries.add(customPrimaryEntry1);
        pricebookEntries.add(customSupportEntry1);
        insert pricebookEntries;
        Opportunity renewalOpp = new Opportunity(Name = 'TestOpp', Competitor_Status__c='No Competition',StageName = '01 - Prospecting', CloseDate = System.today(), ForecastCategoryName = 'Pipeline', AccountId = acc1.Id);
        insert renewalOpp;
        
       
        

        
        //Create Contract
        Contract contract = SBTestDataFactory.createContract(null,acc1.Id,null,'Draft',12,System.today(),
                                                             System.today().addMonths(12),null,customPB.Id);
        insert contract;
        
        //contract.SBQQ__RenewalOpportunity__c = renewalOpp.Id;
        //update contract;
        
        //Create subscriptions
        List<SBQQ__Subscription__c> subscriptions = new List<SBQQ__Subscription__c>();
        SBQQ__Subscription__c primarySubscription1 = SBTestDataFactory.createSubscription(acc1.Id,null,100,primaryProduct1.Id,
                                                                                          contract.Id,System.today(),System.today().addMonths(12),null);
        SBQQ__Subscription__c supportSubscription1 = SBTestDataFactory.createSubscription(acc1.Id,null,100,PotProduct1.id,
                                                                                          contract.Id,System.today(),System.today().addMonths(12),null);
        subscriptions.add(primarySubscription1);
        subscriptions.add(supportSubscription1);
        insert subscriptions;
    }
    
    @isTest
    private static void getTreeGridDataTest(){
        //Query accounts from test set up instance
        List<Account> accounts = [SELECT Id FROM Account Order By Name];
        List<Contract> contracts = [SELECT Id,ContractNumber FROM Contract];
        List<SBQQ__Subscription__c> subscriptions = [SELECT id from SBQQ__Subscription__c];
        List<AccountTreeForTest> selectedWrappers = new List<AccountTreeForTest>();
        // Below is some simulated test data reference from Actual UI Lightning component client side
        //selectedRows = "[{"name":"000252018002h000000ADs8AAG8002h000000ADs8AAG","id":"8002h000000ADs8AAG","columnA":"Contract# 00025201","columnB":" Start Date: 5/27/2020","columnC":" EndDate: 5/26/2021","rootId":"0012h00000JK7snAAD","nodes":null}]"
        //selectedContracts = "[{"name":"000252018002h000000ADs8AAG8002h000000ADs8AAG","id":"8002h000000ADs8AAG","columnA":"Contract# 00025201","columnB":" Start Date: 5/27/2020","columnC":" EndDate: 5/26/2021","rootId":"0012h00000JK7snAAD","nodes":null}]"
        //masterContract = "8002h000000ADs8AAG,0012h00000JK7snAAD"
        //endDate = "2021-5-26"
        //masterAccount = 0012h00000JK7snAAD
        AccountTreeForTest selectedWrapper = new AccountTreeForTest();
        selectedWrapper.id = contracts[0].id;
        selectedWrapper.name = contracts[0].id;
        selectedWrapper.columnA = contracts[0].ContractNumber;
        selectedWrapper.columnB = String.valueOf(System.today().addMonths(12).addDays(1));
        selectedWrapper.columnC = String.valueOf(System.today().addMonths(24).addDays(1));
        selectedWrapper.EndDate = String.valueOf(System.today().addMonths(24).addDays(1));
        selectedWrapper.rootId = accounts[0].id;
        selectedWrapper.nodes = null;
        selectedWrappers.add(selectedWrapper);
        String selectedRows = JSON.serialize(selectedWrappers);
        String masterContract = contracts[0].id +','+ accounts[0].id;
        String endDate = String.valueOf(System.today().addMonths(24).addDays(1));
        String masterAccount = accounts[0].id;
        //Test the init instance data
        Test.startTest();
        SBContractRenewTreeCtrl.getTreeGridData(accounts[0].Id,null);
        SBContractRenewTreeCtrl.getTreeGridData(accounts[0].Id);
        SBContractRenewTreeCtrl.TreeWrapper wrap = new SBContractRenewTreeCtrl.TreeWrapper();
        wrap.knownUltimateParent = '';
        wrap.ultimateParent = '';
        
        Opportunity opp = [Select Id,Name From Opportunity];
        String masterContractId = masterContract.split(',')[0];
        String rootAccountId = masterAccount;
        try{
            SBContractRenewTreeCtrl.removeOLIForMasterContract(masterContractId,rootAccountId,opp.Id);
            SBContractRenewTreeCtrl.updateMasterContract(masterContractId,rootAccountId,opp.Id);
            SBContractRenewTreeCtrl.updateRenewalOpportunity(masterContractId,rootAccountId,opp.Id);
            SBContractRenewTreeCtrl.renewMultipleContracts(selectedRows,selectedRows,masterContract,masterAccount,endDate, opp.Id);
            SBContractRenewTreeCtrl.validateMergeContracts(selectedRows,selectedRows,masterContract,masterAccount,endDate, opp.Id);
            SBContractRenewTreeCtrl.moveContractToMasterAccount(masterContractId,rootAccountId );
            SBContractRenewTreeCtrl.getCurrentAccountWrapper(rootAccountId); 
            Account acc = SBSSTestUtils.createAccount();
            Contact con = SBSSTestUtils.createContact(acc.Id);
            Opportunity opp2 = SBSSTestUtils.createOpportunity(acc.Id);
            SBQQ__Quote__c obQ = SBSSTestUtils.createQuote(acc.Id,opp.Id,con.Id);
            
            obQ.consolidateQuote__c = true;
            update obQ;
            
           
            /*SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c(
                sbqq__quote__c = obQ.Id,
                SBQQ__Quantity__c = 1,
                Delivery_Method2__c='Electronic',
                SBQQ__StartDate__c = Date.today(),
                SBQQ__EndDate__c = date.today().addDays(180)
            );
            insert ql;*/
            
            Contract CC = New Contract();
              CC.AccountId = acc.Id;
              CC.Status = 'Draft';
              CC.SBQQ__Opportunity__c = opp2.Id;
              CC.StartDate = Date.today();
              CC.ContractTerm = 2;
              CC.SBQQ__Quote__c = obQ.Id;


              


              Insert CC;
              
              
          
          List<String> ContractIds = new List<String>();
          List<String> SubIds = new List<String>();
          SubIds.add(subscriptions[0].Id);
          ContractIds.add(CC.Id);
            SBContractRenewTreeCtrl.updateConsolidatedAssetsSub(ContractIds);
            //SBContractRenewTreeCtrl.createRenewalQuote(masterContractId,new List<String>{masterContractId}, rootAccountId );
          //  SBContractRenewTreeCtrl.removeNonSelectedSubQuoteLines(String.valueOf(obQ.Id),ContractIds,SubIds,endDate);
          
            
        }catch(Exception e){
        }
        Test.stopTest();
    }
    
  
    @isTest
    private static void getTreeGridDataTest2(){
        //Query accounts from test set up instance
        List<Account> accounts = [SELECT Id FROM Account Order By Name];
        List<Contract> contracts = [SELECT Id,ContractNumber FROM Contract];
        List<AccountTreeForTest> selectedWrappers = new List<AccountTreeForTest>();
        // Below is some simulated test data reference from Actual UI Lightning component client side
        //selectedRows = "[{"name":"000252018002h000000ADs8AAG8002h000000ADs8AAG","id":"8002h000000ADs8AAG","columnA":"Contract# 00025201","columnB":" Start Date: 5/27/2020","columnC":" EndDate: 5/26/2021","rootId":"0012h00000JK7snAAD","nodes":null}]"
        //selectedContracts = "[{"name":"000252018002h000000ADs8AAG8002h000000ADs8AAG","id":"8002h000000ADs8AAG","columnA":"Contract# 00025201","columnB":" Start Date: 5/27/2020","columnC":" EndDate: 5/26/2021","rootId":"0012h00000JK7snAAD","nodes":null}]"
        //masterContract = "8002h000000ADs8AAG,0012h00000JK7snAAD"
        //endDate = "2021-5-26"
        //masterAccount = 0012h00000JK7snAAD
        AccountTreeForTest selectedWrapper = new AccountTreeForTest();
        selectedWrapper.id = contracts[0].id;
        selectedWrapper.name = contracts[0].id;
        selectedWrapper.columnA = contracts[0].ContractNumber;
        selectedWrapper.columnB = String.valueOf(System.today().addMonths(12).addDays(1));
        selectedWrapper.columnC = String.valueOf(System.today().addMonths(24).addDays(1));
        selectedWrapper.EndDate = String.valueOf(System.today().addMonths(24).addDays(1));
        selectedWrapper.rootId = accounts[0].id;
        selectedWrapper.nodes = null;
        selectedWrappers.add(selectedWrapper);
        String selectedRows = JSON.serialize(selectedWrappers);
        String masterContract = contracts[0].id +','+ accounts[0].id;
        String endDate = String.valueOf(System.today().addMonths(24).addDays(1));
        String masterAccount = accounts[0].id;
        //Test the init instance data
        Test.startTest();
        SBContractRenewTreeCtrl.getTreeGridData(accounts[0].Id,null);
        SBContractRenewTreeCtrl.getTreeGridData(accounts[0].Id);
        SBContractRenewTreeCtrl.TreeWrapper wrap = new SBContractRenewTreeCtrl.TreeWrapper();
        wrap.knownUltimateParent = '';
        wrap.ultimateParent = '';
        
        Opportunity opp = [Select Id,Name From Opportunity];
        String masterContractId = masterContract.split(',')[0];
        String rootAccountId = masterAccount;
        try{
            Contract conObj = new Contract();
            conObj.Id = masterContractId;
            conObj.SBQQ__RenewalOpportunity__c = opp.Id;
            update conObj;
            SBContractRenewTreeCtrl.removeOLIForMasterContract(masterContractId,rootAccountId,opp.Id);
            SBContractRenewTreeCtrl.renewMultipleContracts(selectedRows,selectedRows,masterContract,masterAccount,endDate, opp.Id);
            SBContractRenewTreeCtrl.moveContractToMasterAccount(masterContractId,rootAccountId );
            RenewalAsycQueue__c asycQueue = new RenewalAsycQueue__c();
            asycQueue.RenewJobError__c = 'Teststgsts';
            asycQueue.RenewJobId__c = 'sajdh6757';
            asycQueue.RenewJobStatus__c = 'Completed';
            insert asycQueue;
            SBContractRenewTreeCtrl.createRenewalQuoteEx(masterContractId,new List<String>{masterContractId}, rootAccountId,true,String.valueOf(asycQueue.Id));
            SBContractRenewTreeCtrl.createRenewalQuoteEx(masterContractId,new List<String>{masterContractId}, rootAccountId,false,'' );
            SBContractRenewTreeCtrl.RenewQuoteWrapper renewQuoteWrapper = new SBContractRenewTreeCtrl.RenewQuoteWrapper();
            renewQuoteWrapper.createdRenewQuote = new SBQQ__Quote__c();
            renewQuoteWrapper.jobId = '';
            renewQuoteWrapper.renewalQuoteId = '';
            renewQuoteWrapper.queueId = '';
            
        }catch(Exception e){
        }
        Test.stopTest();
    }
    
    @isTest
    private static void updateRenewalErrorStatusTest(){
        Test.startTest();
        try {
            SBContractRenewTreeCtrl.updateRenewalErrorStatus('', '');
        }catch(Exception e){
            
        }
        Test.stopTest();
    }
    
    
    /*@isTest
    private static void removeNonSelectedSubQuoteLinesTest(){
        //Query accounts from test set up instance
        Test.startTest();
            List<Account> accounts = [SELECT Id FROM Account Order By Name];
            List<Contract> contracts = [SELECT Id,ContractNumber FROM Contract];
            List<SBQQ__Subscription__c> subscriptions = [SELECT Id FROM SBQQ__Subscription__c];
            List<String> contractIds = new List<String>();
            List<String> subscriptionIds = new List<String>();
            for(Contract contract : contracts){
                contractIds.add(contract.Id);
            }
            for(SBQQ__Subscription__c subscription : subscriptions){
                subscriptionIds.add(subscription.Id);
            }
            Contact con = SBSSTestUtils.createContact(accounts[0].Id);
            Opportunity renewalOpp = new Opportunity(Name = 'TestOpp', Competitor_Status__c='No Competition',StageName = '01 - Prospecting', CloseDate = System.today(), ForecastCategoryName = 'Pipeline', AccountId = accounts[0].Id);
            insert renewalOpp;
            SBQQ__Quote__c obQ = SBSSTestUtils.createQuote(accounts[0].Id,renewalOpp.Id,con.Id);
            SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c(
                sbqq__quote__c = obQ.Id,
                SBQQ__Quantity__c = 1,
                Delivery_Method2__c='Electronic',
                SBQQ__StartDate__c = Date.today(),
                SBQQ__EndDate__c = date.today().addDays(180)
            );
            insert ql;

            SBContractRenewTreeCtrl.removeNonSelectedSubQuoteLines(String.valueOf(obQ.Id),contractIds,subscriptionIds,String.Valueof(System.today()));
        Test.stopTest();
    }*/
    
    
    @isTest
    private static void getCoTermEndDateTest(){
        //Query accounts from test set up instance
        List<Account> accounts = [SELECT Id FROM Account Order By Name];
        List<Contract> contracts = [SELECT Id,ContractNumber FROM Contract];
        
        List<ContractCoTermWrapperForTest> selectedWrappers = new List<ContractCoTermWrapperForTest>();
        
        ContractCoTermWrapperForTest selectedWrapper = new ContractCoTermWrapperForTest();
        selectedWrapper.id = contracts[0].id;
        selectedWrapper.defaultValue = contracts[0].ContractNumber;
        selectedWrappers.add(selectedWrapper);
        List<Id> contractIds = new List<Id>{contracts[0].id};
            String selectedRows = JSON.serialize(selectedWrappers);
        
        //Test the init instance data
        Test.startTest();
        SBContractRenewTreeCtrl.getCoTermEndDate(contractIds,selectedRows);
        Test.stopTest();
    }
    
    //[{"id":"8002h000000ADs8AAG","defaultValue":"8002h000000ADs8AAG,0012h00000JK7snAAD"},{"id":"8002h000000AGfJAAW","defaultValue":"8002h000000AGfJAAW,0012h00000JK7snAAD"}]
    @isTest
    private static void removeOLITest(){
        Test.startTest();
        try{
            SBContractRenewTreeCtrl.removeOLI(null);
        }catch(Exception e){
        }
        Test.stopTest();
    }
    
    @isTest
    private static void updateRenewalQuoteTest(){
        Test.startTest();
       String endDate = String.valueOf(System.today().addMonths(24).addDays(1));
            Account acc1=[SELECT id FROM Account Where name='Test Account 1' LIMIT 1];
             opportunity  renewalOpp=[SELECT id FROM opportunity where AccountId =:acc1.id LIMIT 1];
            Contact contact = SBSSTestUtils.createDummyContact('');
              SBQQ__Quote__c quote =   SBSSTestUtils.createQuote(acc1.Id,renewalOpp.Id, contact.id);
        quote.SBQQ__Type__c = 'Amendment';
        quote.Process_Date__c = (Date.today()).addDays(20);
        quote.BillingDayOfMonth__c = '1';
        quote.consolidateQuote__c=true;
        
        SBQQ.TriggerControl.disable();
        update quote;
        
        Contract contract=[select id,SBQQ__Quote__c from contract limit 1];
        contract.SBQQ__Quote__c =quote.id;
        update contract;
        
        
            product2 primaryProduct1=[SELECT id FROM  product2 where name='Primary Product 1' LIMIT 1];
        SBQQ__QuoteLine__c ql = SBSSTestUtils.createQuoteLine(quote.Id, primaryProduct1.Id);
         //   SBQQ__Quote__c quote = [SELECT id from SBQQ__Quote__c Limit 1];
            //insert quote;
            String quoteId = quote.Id;
			SBQQ__Subscription__c subcs=[SELECT id,SBQQ__QuoteLine__c,SBQQ__Account__c from SBQQ__Subscription__c where SBQQ__Account__c=:acc1.id LIMIT 1];
			subcs.SBQQ__QuoteLine__c =ql.id;
         update subcs;
            SBContractRenewTreeCtrl.updateRenewalQuote(quoteId,true);
        SBContractRenewTreeCtrl.updateConsolidatedAssetsSub(new List<String>{contract.id});
        
        
			  List<String> ContractIds = new List<String>();
          List<String> SubIds = new List<String>();
          SubIds.add(subcs.Id);
          ContractIds.add(contract.Id);
		   SBContractRenewTreeCtrl.removeNonSelectedSubQuoteLines(quoteId,ContractIds,SubIds,endDate);
       ql.SBQQ__Bundle__c=true;
        ql.SBQQ__RequiredBy__c=null;
        update ql;
        SBQQ.TriggerControl.enable();
        SBContractRenewTreeCtrl.isValidPack(new Set<String> {contract.id});
			 RenewalAsycQueue__c asycQueue = new RenewalAsycQueue__c();
            insert asycQueue;
            SBContractRenewAsyncCtrl renewJob = new SBContractRenewAsyncCtrl(contract.id, null,asycQueue.Id);
            Id jobID = System.enqueueJob(renewJob);

       
        Test.stopTest();
    }
    
    @isTest
    private static void queryContractsWithAccountDetailsTest(){
        List<Contract> contracts = [SELECT Id,ContractNumber FROM Contract];
        String[] contractIds = new List<String>{contracts[0].Id};
            Test.startTest();
        try{
            SBContractRenewTreeCtrl.queryContractsWithAccountDetails(contractIds);
        }catch(Exception e){
        }
        Test.stopTest();
    }

    @isTest
    private static void getCoverage(){
        SBContractRenewTreeCtrl.getCoverage();
    }

    /*
    @istest
    public static void SBContractRenewService()
    {
        test.startTest();
        
        SBQQ.TriggerControl.disable();
        Contract contr = [Select SBQQ__Quote__c from Contract];
        Set<String> contractIdstt = new Set<String>();
        contractIdstt.add(contr.Id);
        // Boolean b = SBContractRenewTreeCtrl.isValidPack(contractIdstt);
        Account acc1=[SELECT id FROM Account Where name='Test Account 1' LIMIT 1];
        opportunity  renewalOpp=[SELECT id FROM opportunity where AccountId =:acc1.id LIMIT 1];
        
        Map<string, map<string, list<string>>> buMap = TestGenerateData_Q2C.getThreeLevelPicklist(Opportunity_Forecast_Group__c.solution_area__c, opportunity_forecast_group__c.Product_family__c);
        string bu = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, 0);
        string sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu, 0);
        string pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu, sa, 0);
        
        Opportunity_Forecast_Group__c ofg = 
            new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                              business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                              product_category__c = 'Forward Maint.', amount__c = 500.00, 
                                              opportunity__c = renewalOpp.Id);        
        insert ofg;
        
        Contact contact = SBSSTestUtils.createDummyContact('');
        SBQQ__Quote__c quote =   SBSSTestUtils.createQuote(acc1.Id,renewalOpp.Id, contact.id);
        quote.SBQQ__Type__c = 'Amendment';
        quote.Process_Date__c = (Date.today()).addDays(20);
        quote.BillingDayOfMonth__c = '1';
        quote.consolidateQuote__c=true;
        update quote;
        
        Contract contract=[select id,SBQQ__Quote__c from contract limit 1];
        contract.SBQQ__Quote__c =quote.id;
        update contract;
            
        
        QuoteLineModel obqlm = new QuoteLineModel();
        //obqlm.record = ql;
        obqlm.amountDiscountProrated = true;
        obqlm.parentGroupKey = 1;
        obqlm.parentItemKey = 1;
        obqlm.key = 1;
        obqlm.upliftable = true;
        obqlm.configurationType =  'Test';
        obqlm.configurationEvent =  'Test';
        obqlm.reconfigurationDisabled = true;
        obqlm.descriptionLocked = true;
        obqlm.productQuantityEditable = true;
        obqlm.productQuantityScale = 1;
        obqlm.dimensionType =  'Test';
        obqlm.productHasDimensions = true;
        obqlm.targetCustomerAmount = 1;
        obqlm.targetCustomerTotal = 1;
        
        QuoteLineModel[] lineItem = new QuoteLineModel[1];
        lineItem[0] = obqlm;
        
        QuoteModel obqm = new QuoteModel();
        obqm.record = quote;
        obqm.lineItems = lineItem;
        //QuoteLineGroupModel[] lineItemGroups;
        obqm.nextKey = 1;
        obqm.applyAdditionalDiscountLast = true;
        obqm.applyPartnerDiscountFirst = true;
        obqm.channelDiscountsOffList = true;
        obqm.customerTotal = 1;
        obqm.netTotal = 1;
        obqm.netNonSegmentTotal = 1;
        
        QuoteModel[] q1 = new QuoteModel[1];
        q1[0] = obqm;
        List<Contract> ccId = new List<Contract>();
        ccId.add(contract);
        SBContractRenewService obClass = new SBContractRenewService();
        //obClass.createRenewQuote(String.valueOf(obQ.Id),'');
        
        SBContractRenewService.callRenewQuoteAPI(q1,String.valueOf(quote.Id),ccId);
        SBQQ.TriggerControl.enable();
        test.stopTest();
            
    }*/
    public class ContractCoTermWrapperForTest{
        public String defaultValue {get; set;}
        public String id { get; set;}
    }
    
    Public Class AccountTreeForTest extends Nodes{
        
    }
    public virtual class Nodes {
        public String name { get; set;}
        public String columnA { get; set;}
        public String columnB { get; set;}
        public String columnC { get; set; }
        public String id { get; set;}
        public String rootId { get; set;}
        public String EndDate { get; set; }
        public List<Nodes> nodes { get; set;}
    }
    
    
}