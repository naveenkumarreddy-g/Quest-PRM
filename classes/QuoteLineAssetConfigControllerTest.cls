@isTest
public class QuoteLineAssetConfigControllerTest {

    @testSetup static void setup(){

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
			new Trigger_Switch__c (Name = 'Subscription', Trigger_Function__c = true),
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

        Product_Hierarchy__c ph = new Product_Hierarchy__c(name = 'test', D40_Value__c = d.Id, Business_Unit__c = 'Platform Management', Solution_Area__c = 'Microsoft Platform Management', Level2__c = 'AD Auditing and Compliance', Level3__c = 'Auditing for SAP', Product_Group__c = pg.Id, Segment__c = 'test', assignment_sales_team__c = pg.id);
        insert ph;

        Product2 prod = new Product2(Name = 'TestProduct', ProductCode = 'NHOMESRCH', isActive = true, Product_Class__c = 'A', Product_Hierarchy__c = ph.id, Family = 'Professional Services');
        insert new List<Product2>{prod};

        PricebookEntry pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = prod.Id, Isactive=true, UnitPrice=100);
        insert new List<PricebookEntry>{pe};

        Asset asse = new Asset(Name = 'TestAsset', Status = 'Completed', AccountId = a.Id, InstallDate = System.Today(), Product2Id = prod.Id, UsageEndDate = System.Today());
        insert asse;

        SBQQ__Quote__c q = new SBQQ__Quote__c (Quote_Name__c = 'TestQuote123Test', Siebel_Row_Id__c = '3000-Test', Quote_Number__c = 'TestQuote123Test', Revision__c = 1, SBQQ__Primary__c = true, SBQQ__Opportunity2__c = opportunity.Id, SBQQ__SalesRep__c = salesUser.id, SBQQ__PricebookId__c = Test.getStandardPricebookId(), SBQQ__Account__c=a.Id, Bill_To_Account__c = a.id, Ship_To_Account__c = a.id, End_User_Account__c = a.Id, SBQQ__PrimaryContact__c =con.Id, End_User_Contact__c = con.Id, Bill_To_Contact__c = con.Id, Ship_To_Contact__c = con.Id, Active__c = true, SBQQ__Status__c='Draft', Status_Siebel__c = 'draft', ApprovalStatus__c = 'Approved', Estimated_Tax__c = null, Oracle_VAT_Status__c = '', Ship_To_Tax_Area_Id__c = '', Bill_To_Oracle_Customer__c = '', VAT_Registration_Number__c = '', Doc_Cloud_Upload_Status__c = false, SBQQ__StartDate__c = Date.today(), PSO_Email__c = true, Account_Region__c = 'NAM', Is_PO_Attached__c = false, Is_Signed_Quote_Attached__c = false, PO_Number__c = '12345', Business_Unit__c = 'Quest');
        insert q;

        SBQQ__QuoteLine__c qi1 = new SBQQ__QuoteLine__c (SBQQ__Quote__c = q.Id, Asset__c=asse.Id, SBQQ__Product__c = prod.Id, SBQQ__PricingMethod__c = 'List', SBQQ__Number__c = 1, SBQQ__Quantity__c = 1, Quote_Line_Type__c = 'Professional Services', Scoping_Required__c = true);
        insert qi1;
        
    }

    @isTest static void testController() {

        Asset asse = [SELECT Id FROM Asset WHERE Name='TestAsset' LIMIT 1];
        SBQQ__Quote__c q = [SELECT Id FROM SBQQ__Quote__c LIMIT 1];
        SBQQ__QuoteLine__c ql = [SELECT Id FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c = :q.Id LIMIT 1];
        Account a = [SELECT Id FROM Account WHERE Name='Test Account 1' LIMIT 1];
        Product2 p = [SELECT Id FROM Product2 WHERE Name='TestProduct' LIMIT 1];

        Test.startTest();
        
        QuoteLineAssetConfigController.getData(ql.Id);
        QuoteLineAssetConfigController.removeRenewedAsset(ql.Id);
        QuoteLineAssetConfigController.loadAssetList(q.Id, a.Id, ql.Id, p.Id);
        QuoteLineAssetConfigController.saveAsset(ql.Id, asse.Id);


        Test.stopTest();
    }

}