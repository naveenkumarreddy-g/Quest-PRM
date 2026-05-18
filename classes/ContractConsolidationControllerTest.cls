@isTest
public class ContractConsolidationControllerTest {
    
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

        D40_PH_Mapping__c d = new D40_PH_Mapping__c(Solution_Name__c = 'test');
        insert d;

        Product_Group__c pg = new Product_Group__c(name = 'test', name__c = 'test');
        insert pg;

        Product_Hierarchy__c ph = new Product_Hierarchy__c(name = 'test', D40_Value__c = d.Id, Business_Unit__c = 'Platform Management', Solution_Area__c = 'Microsoft Platform Management', Level2__c = 'AD Auditing and Compliance', Level3__c = 'Auditing for SAP', Product_Group__c = pg.Id, Segment__c = 'test', assignment_sales_team__c = pg.id);
        insert ph;

        Product2 prod = new Product2(Name = 'TestProduct', ProductCode = 'TestProduct', isActive = true, Product_Class__c = 'A', Product_Hierarchy__c = ph.id, Family = 'SAAS');
        insert new List<Product2>{prod};

        PricebookEntry pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = prod.Id, Isactive=true, UnitPrice=100);
        insert new List<PricebookEntry>{pe};

        //Create Contract
        Contract contract = SBTestDataFactory.createContract(null,a.Id,null,'Draft',12,System.today(), System.today().addMonths(12),null,Test.getStandardPricebookId());
        contract.Name = 'Tester';
        contract.Non_Automatic_Renewal__c = true;
        insert contract;

        //Create subscriptions
        
        List<SBQQ__Subscription__c> subscriptions = new List<SBQQ__Subscription__c>();
        SBQQ__Subscription__c primarySubscription1 = SBTestDataFactory.createSubscription(a.Id,null,100,prod.Id, contract.Id,System.today(),System.today().addMonths(12),null);
        insert primarySubscription1;
        
        SBQQ__Subscription__c primarySubscription2 = SBTestDataFactory.createSubscription(a.Id,null,50,prod.Id, contract.Id,System.today(),System.today().addMonths(12),null);
        insert primarySubscription2;
        
        
        SBQQ.TriggerControl.enable();
    }


    @isTest
    static void test_getData() {

        Contract c = [SELECT Id, Name FROM Contract WHERE Name='Tester' LIMIT 1];
        System.assertEquals('Tester', c.Name);

        Contract c2 = ContractConsolidationController.getData((String) c.Id);
        System.assertEquals(c.Id, c2.Id);

    }

    @isTest
    static void test_getSubscriptions() {

        Contract c = [SELECT Id, Name FROM Contract WHERE Name='Tester' LIMIT 1];
        System.assertEquals('Tester', c.Name);

        List<SBQQ__Subscription__c> subs = ContractConsolidationController.getSubscriptions((String) c.Id);
        System.assert(subs.size() > 0);

    }

    @isTest
    static void test_saveData() {

        Contract c = [SELECT Id, Name FROM Contract WHERE Name='Tester' LIMIT 1];
        System.assertEquals('Tester', c.Name);

        String contractId = (String)c.Id;
        List<SBQQ__Subscription__c> subs = ContractConsolidationController.getSubscriptions((String) c.Id);                

        String jsonData = '{"contractId":"'+contractId+'","subscriptions":[{"Id":"'+subs[0].Id+'","Status__c":null,"SBQQ__Quantity__c":15,"SBQQ__RenewalQuantity__c":15,"SBQQ__TerminatedDate__c":null,"Consolidated_With__c":null,"Consolidate_Data__c":"{}"},{"Id":"'+subs[1].Id+'","Status__c":null,"SBQQ__Quantity__c":10,"SBQQ__RenewalQuantity__c":15,"SBQQ__TerminatedDate__c":null,"Consolidated_With__c":null,"Consolidate_Data__c":"{}"}]}';
        Boolean result = ContractConsolidationController.saveData(jsonData);
        System.assertEquals(true, result);

    }


}