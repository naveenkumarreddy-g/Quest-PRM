@isTest
class SBSubscriptionUtilTest {

    @testSetup static void setup() {

        Maintenance_Mode__c mm = new Maintenance_Mode__c(
            CPQ__c = false,
            Profiles__c = UserInfo.getProfileId(),
            System__c = false
        );
        insert mm;


        SBQQ.TriggerControl.disable();
        OpportunityTriggerHandler.skipTriggerProcessing = true;
        OpportunityLineItemTriggerHandler.lineitemtrigger = true;

        List<Trigger_Switch__c> triggerSwitch = new List<Trigger_Switch__c>{  
            new Trigger_Switch__c (Name = 'Asset', Trigger_Function__c = false),
			new Trigger_Switch__c (Name = 'Contract', Trigger_Function__c = false),
			new Trigger_Switch__c (Name = 'Subscription', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'OpportunityHandler ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'OpportunityHandlerLineItem', Trigger_Function__c=false),
            new Trigger_Switch__c (Name = 'TaskBeforeSwitch ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'TaskAfterSwitch ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Activity_Territory_Assignment ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Product Sales Credit', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'LeadTrigger', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'OpptyPartner', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Contact_Role_Validation', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'QuoteLineTrigger', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'CPQQuoteTrigger', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'TransferSRCResponseNamedAccountTrigger', Trigger_Function__c = false),
           new Trigger_Switch__c (Name = 'UserMappingLocationTrigger', Trigger_Function__c = false),
           new Trigger_Switch__c (Name = 'Account_Territory_Assignment', Trigger_Function__c = false)
		};
        insert triggerSwitch;

        Account a = SBTestDataFactory.createAccount('Test Account 1', 'Commercial', '123 West St', 'Milpitas', null, 'US', 'CA', '95035');
        insert a;   

        Contact con = new Contact(firstName = 'test', lastName = 'test', Email='testtest@test.com', accountId = a.Id);
        insert new List<Contact>{con};

        Opportunity opportunity = new Opportunity(Name = 'TestOpp', Competitor_Status__c='No Competition', StageName = '01 - Prospecting', CloseDate = System.today(), ForecastCategoryName = 'Pipeline', AccountId = a.id);
        insert new list<Opportunity>{opportunity};

		Product2TriggerHandler.triggerEnabled=FALSE;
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

        SBQQ__Quote__c q = new SBQQ__Quote__c (Quote_Name__c = 'TestQuote123Test', Siebel_Row_Id__c = '3000-Test', Quote_Number__c = 'TestQuote123Test', Revision__c = 1, SBQQ__Primary__c = true, SBQQ__Opportunity2__c = opportunity.Id, SBQQ__PricebookId__c = Test.getStandardPricebookId(), SBQQ__Account__c=a.Id, Bill_To_Account__c = a.id, Ship_To_Account__c = a.id, End_User_Account__c = a.Id, SBQQ__PrimaryContact__c =con.Id, End_User_Contact__c = con.Id, Bill_To_Contact__c = con.Id, Ship_To_Contact__c = con.Id, Active__c = true, SBQQ__Status__c='Draft', Status_Siebel__c = 'draft', ApprovalStatus__c = 'Approved', Estimated_Tax__c = null, Oracle_VAT_Status__c = '', Ship_To_Tax_Area_Id__c = '', Bill_To_Oracle_Customer__c = '', VAT_Registration_Number__c = '', Doc_Cloud_Upload_Status__c = false, SBQQ__StartDate__c = Date.today(), PSO_Email__c = true, Account_Region__c = 'NAM', Is_PO_Attached__c = false, Is_Signed_Quote_Attached__c = false, PO_Number__c = '12345', Business_Unit__c = 'Quest');
        insert q;

        SBQQ__QuoteLine__c qi2 = new SBQQ__QuoteLine__c (SBQQ__Quote__c = q.Id, SBQQ__Product__c = prod2.Id, SBQQ__PricingMethod__c = 'List', SBQQ__Number__c = 1, SBQQ__Quantity__c = 1, Quote_Line_Type__c = 'Professional Services', Scoping_Required__c = true);
        insert qi2;

        SBQQ__QuoteLine__c qi1 = new SBQQ__QuoteLine__c (SBQQ__Quote__c = q.Id, PPM_ID__c=qi2.Id, SBQQ__Product__c = prod.Id, SBQQ__PricingMethod__c = 'List', SBQQ__Number__c = 1, SBQQ__Quantity__c = 1, Quote_Line_Type__c = 'Professional Services', Scoping_Required__c = true);
        insert qi1;
        
        // Contract Data for Subscription Merge
        Map<String, RecordType> rtMap = Utils.getRecordTypes('Contract');
        Id rtId = rtMap.get('Contract').Id;

        // Standalone Contract
        Contract contract = SBTestDataFactory.createContract(null,a.Id,null,'Draft',12,System.today(), System.today().addYears(1).addDays(-1),null,Test.getStandardPricebookId());
        contract.Name = 'Tester';
        contract.EndDate = System.today().addYears(1).addDays(-1);
        contract.Non_Automatic_Renewal__c = true;
        contract.SBQQ__Opportunity__c = opportunity.Id;
        contract.RecordTypeId = rtId;
        contract.SBQQ__Quote__c = q.Id;
        insert contract;

        //PPM Contract
        Contract contract2 = SBTestDataFactory.createContract(null,a.Id,null,'Draft',12,System.today().addYears(1), System.today().addYears(2).addDays(-1),null,Test.getStandardPricebookId());
        contract2.Name = 'TesterPPM';
        contract2.EndDate = System.today().addYears(2).addDays(-1);
        contract2.Non_Automatic_Renewal__c = true;
        contract2.SBQQ__Opportunity__c = opportunity.Id;
        contract2.RecordTypeId = rtId;
        contract2.SBQQ__Quote__c = q.Id;
        insert contract2;

        Asset asse = new Asset(Name = 'Test Asset', Status = 'Completed', AccountId = a.Id, InstallDate = System.Today(), Product2Id = prod.Id, UsageEndDate = System.Today());
        insert asse;

        Entitlement ent2 = new Entitlement(Name='TestingPPM', AccountId=a.Id, Quote_Line__c = qi1.Id, AssetId = asse.Id, StartDate=Date.valueof(System.now().addYears(1)), EndDate=Date.valueof(System.now().addYears(2).addDays(-1)));
        insert ent2;

        Entitlement ent = new Entitlement(Name='Testing', AccountId=a.Id, Quote_Line__c = qi1.Id, Related_Entitlement__c = ent2.Id, AssetId = asse.Id, StartDate=Date.valueof(System.now()), EndDate=Date.valueof(System.now().addYears(1).addDays(-1)));
        insert ent;

        // Create Subscriptions
        SBQQ__Subscription__c standaloneSub = SBTestDataFactory.createSubscription(a.Id,null,1,prod.Id, contract.Id,System.today(),System.today().addYears(1).addDays(-1),null);
        standaloneSub.SBQQ__QuoteLine__c = qi1.Id;
        standaloneSub.Asset__c = asse.Id;
        standaloneSub.PPM_ID__c = qi2.Id;

        insert standaloneSub;

        SBQQ__Subscription__c ppmSub = SBTestDataFactory.createSubscription(a.Id,null,100,prod2.Id, contract2.Id, System.today(),System.today().addMonths(12),null);
        ppmSub.SBQQ__QuoteLine__c = qi2.Id;
        insert ppmSub;

        SBQQ.TriggerControl.enable();
    }

    @isTest static void testSubscriptionMergeProcess() {

        
        Test.startTest();

        Map<Id, Contract> contracts = new Map<Id, Contract>([SELECT Id FROM Contract WHERE Name IN ('Tester','TesterPPM')]);
        System.assertEquals(2, contracts.size(), 'Was expecting 2 contracts to test the merge process but found ' + contracts.size());
        Set<Id> ids = contracts.keySet();
        List<String> cIds = new List<String>();
        for(Id i: ids)
            cIds.add((String) i);

        SBSubscriptionUtil.mergePPMSubscriptions(cIds);
        
        Test.stopTest();
    }


    @isTest static void getIt() {
        SBSubscriptionUtil.getIt();
    }
}