@isTest
public class ContractTriggerHandler_Test {
	
    @testSetup
    static void setup(){

        Maintenance_Mode__c mm = new Maintenance_Mode__c(
            CPQ__c = false,
            Profiles__c = UserInfo.getProfileId(),
            System__c = false
        );
        insert mm;


        SBQQ.TriggerControl.disable();
        OpportunityTriggerHandler.skipTriggerProcessing = true;
        OpportunityLineItemTriggerHandler.lineitemtrigger = true;

        User salesUser = TestGenerateData.createUser();

		List<Trigger_Switch__c> triggerSwitch = new List<Trigger_Switch__c>{  
            new Trigger_Switch__c (Name = 'Asset', Trigger_Function__c = false),
			new Trigger_Switch__c (Name = 'Contract', Trigger_Function__c = true),
			new Trigger_Switch__c (Name = 'Subscription', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'OpportunityHandler ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'TaskBeforeSwitch ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'TaskAfterSwitch ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Activity_Territory_Assignment ', Trigger_Function__c = false),
            new Trigger_Switch__c(Name = 'Product Sales Credit', Trigger_Function__c = false),
            new Trigger_Switch__c(Name = 'LeadTrigger', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'OpptyPartner', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Contact_Role_Validation', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'QuoteLineTrigger', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'CPQQuoteTrigger', Trigger_Function__c = true)
		};
        insert triggerSwitch;

        Account a = SBTestDataFactory.createAccount('Test Account 1', 'Commercial', '123 West St', 'Milpitas', null, 'US', 'CA', '95035');
        insert a;   

        Contact con = new Contact(firstName = 'test', lastName = 'test', Email='testtest@test.com', accountId = a.Id);
        insert new List<Contact>{con};

        Opportunity opportunity = new Opportunity(Name = 'TestOpp', Competitor_Status__c='No Competition', StageName = '01 - Prospecting', CloseDate = System.today(), ForecastCategoryName = 'Pipeline', AccountId = a.id);
        insert new list<Opportunity>{opportunity};


        D40_PH_Mapping__c d = new D40_PH_Mapping__c(Solution_Name__c = 'test');
        insert d;

        Product_Group__c pg = new Product_Group__c(name = 'test', name__c = 'test');
        insert pg;

        Product_Hierarchy__c ph = new Product_Hierarchy__c(name = 'test', D40_Value__c = d.Id, Business_Unit__c = 'Information Management', Solution_Area__c = 'Database Management', Level2__c = 'ApexSQL', Level3__c = 'ApexSQL Audit', Product_Group__c = pg.Id, Segment__c = 'test', assignment_sales_team__c = pg.id);
        insert ph;

        Product2 prod = new Product2(Name = 'TestProduct', ProductCode = 'NHOMESRCH', isActive = true, Product_Class__c = 'A', Product_Hierarchy__c = ph.id, Family = 'Professional Services');
        insert new List<Product2>{prod};

        Product2 prod2 = new Product2(Name = 'TestProduct2', ProductCode = 'NHOMESRCH2', isActive = true, Product_Class__c = 'A', Product_Hierarchy__c = ph.id, Family = 'Professional Services');
        insert new List<Product2>{prod2};

        PricebookEntry pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = prod.Id, Isactive=true, UnitPrice=100);
        insert new List<PricebookEntry>{pe};

        SBQQ__Quote__c q = new SBQQ__Quote__c (Quote_Name__c = 'TestQuote123Test', Siebel_Row_Id__c = '3000-Test', Quote_Number__c = 'TestQuote123Test', Revision__c = 1, SBQQ__Primary__c = true, SBQQ__Opportunity2__c = opportunity.Id, SBQQ__SalesRep__c = salesUser.id, SBQQ__PricebookId__c = Test.getStandardPricebookId(), SBQQ__Account__c=a.Id, Bill_To_Account__c = a.id, Ship_To_Account__c = a.id, End_User_Account__c = a.Id, SBQQ__PrimaryContact__c =con.Id, End_User_Contact__c = con.Id, Bill_To_Contact__c = con.Id, Ship_To_Contact__c = con.Id, Active__c = true, SBQQ__Status__c='Draft', Status_Siebel__c = 'draft', ApprovalStatus__c = 'Approved', Estimated_Tax__c = null, Oracle_VAT_Status__c = '', Ship_To_Tax_Area_Id__c = '', Bill_To_Oracle_Customer__c = '', VAT_Registration_Number__c = '', Doc_Cloud_Upload_Status__c = false, SBQQ__StartDate__c = Date.today(), PSO_Email__c = true, Account_Region__c = 'NAM', Is_PO_Attached__c = false, Is_Signed_Quote_Attached__c = false, PO_Number__c = '12345', Business_Unit__c = 'Quest');
        insert q;

        SBQQ__QuoteLine__c qi1 = new SBQQ__QuoteLine__c (SBQQ__Quote__c = q.Id, SBQQ__Product__c = prod.Id, SBQQ__PricingMethod__c = 'List', SBQQ__Number__c = 1, SBQQ__Quantity__c = 1, Quote_Line_Type__c = 'Professional Services', Scoping_Required__c = true);
        insert qi1;
        
        SBQQ__QuoteLine__c qi2 = new SBQQ__QuoteLine__c (SBQQ__Quote__c = q.Id, SBQQ__Product__c = prod2.Id, SBQQ__PricingMethod__c = 'List', SBQQ__Number__c = 1, SBQQ__Quantity__c = 1, Quote_Line_Type__c = 'Professional Services', Scoping_Required__c = true);
        insert qi2;

        //Create Contract
        Contract contract = SBTestDataFactory.createContract(null,a.Id,null,'Draft',12,System.today(), System.today().addMonths(12),null,Test.getStandardPricebookId());
        contract.Name = 'Tester';
        contract.Non_Automatic_Renewal__c = true;
        //contract.SBQQ__RenewalOpportunity__c = opportunity.Id;
        insert contract;

        Asset asse = new Asset(Name = 'Test Asset', Status = 'Completed', AccountId = a.Id, InstallDate = System.Today(), Product2Id = prod.Id, UsageEndDate = System.Today());
        insert asse;

        Entitlement ent2 = new Entitlement(Name='Testing', AccountId=a.Id, Quote_Line__c = qi1.Id, AssetId = asse.Id, StartDate=Date.valueof(System.now().addDays(-2)), EndDate=Date.valueof(System.now().addYears(2)));
        insert ent2;

        Entitlement ent = new Entitlement(Name='Testing', AccountId=a.Id, Quote_Line__c = qi1.Id, Related_Entitlement__c = ent2.Id, AssetId = asse.Id, StartDate=Date.valueof(System.now().addDays(-2)), EndDate=Date.valueof(System.now().addYears(2)));
        insert ent;
        
        Entitlement ent3 = new Entitlement(Name='Testing', AccountId=a.Id, Quote_Line__c = qi2.Id, AssetId = asse.Id, StartDate=Date.valueof(System.now().addDays(-2)), EndDate=Date.valueof(System.now().addYears(2)));
        insert ent3;


        //Create subscriptions
        
        List<SBQQ__Subscription__c> subscriptions = new List<SBQQ__Subscription__c>();
        SBQQ__Subscription__c primarySubscription1 = SBTestDataFactory.createSubscription(a.Id,null,100,prod.Id, contract.Id,System.today(),System.today().addMonths(12),null);
        insert primarySubscription1;
        
        primarySubscription1.SBQQ__QuoteLine__c = qi1.Id;
        primarySubscription1.Entitlement_ID__c = ent.Id;
        
        SBQQ__Subscription__c primarySubscription2 = SBTestDataFactory.createSubscription(a.Id,null,100,prod2.Id, contract.Id,System.today(),System.today().addMonths(12),null);
        primarySubscription2.Status__c=SBConstants.SUBSCRIPTION_STATUS_RENEWED;
        insert primarySubscription2;
        
        primarySubscription2.SBQQ__QuoteLine__c = qi2.Id;
        primarySubscription2.Entitlement_ID__c = ent3.Id;
        
        subscriptions.add(primarySubscription1);
        subscriptions.add(primarySubscription2);

        SBQQ.TriggerControl.enable();
	}
    
    @isTest
    static void testInsertMstaContractFlag() {
        Account testAccount = new Account(Name = 'test');
        insert testAccount;
        
        Test.startTest();
        insert new Contract(AccountId = testAccount.Id, Type__c = 'MSTA', StartDate = Date.today(), ContractTerm = 10);
        Test.stopTest();
        
        testAccount = [SELECT Id, Has_MSTA_Contract__c FROM Account WHERE Id = :testAccount.Id];
        System.assert(testAccount.Has_MSTA_Contract__c);
    }    

    @isTest
    static void testUpdateMstaContractFlag() {
        Account testAccount = new Account(Name = 'test');
        insert testAccount;
        Contract testContract = new Contract(AccountId = testAccount.Id, Type__c = 'Other', StartDate = Date.today(), ContractTerm = 10);
        insert testContract;
        
        Test.startTest();
        testContract.Type__c = 'MSTA';
        update testContract;
        Test.stopTest();
        
        testAccount = [SELECT Id, Has_MSTA_Contract__c FROM Account WHERE Id = :testAccount.Id];
        System.assert(testAccount.Has_MSTA_Contract__c);
   }

    @isTest
    static void testAutoRenew() {
		set<string> ConId=new set<string>();
		Contract c = [select Id,Non_Automatic_Renewal__c from contract where name='Tester' LIMIT 1];
        c.Non_Automatic_Renewal__c = false;
        ConId.add(c.id);
        update c;
        
		ContractTriggerHandler.partialRenewCheck(ConId);
    }
    
    @IsTest
    static void testBuildQueueUpdates() {
        String queuePrefix = Renewal_Batch_Queue__c.SObjectType.getDescribe().getKeyPrefix();
		Id queueId = Id.valueOf(queuePrefix + '000000000001');
    
    
        Contract newC = [SELECT Id, Renewal_Creation_Status__c,Last_Queue_Item__c, Queue_Status__c, Renewal_Creation_Error__c  FROM Contract LIMIT 1];
        newC.Renewal_Creation_Status__c = 'Failed';
        newC.Last_Queue_Item__c = queueId;
        newC.Renewal_Creation_Error__c = 'Long error text for testing';
    
        Map<Id, Contract> newMap = new Map<Id, Contract>{ newC.Id => newC };
    	ContractTriggerHandler.buildRenewalQueueUpdates(newMap);
    }
    

}