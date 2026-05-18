@isTest
public class RevisionSBQController_Test {

    public static boolean throwExceptionforcpqUtilities = false;
    
    @testSetup static void setup() {
        List<Trigger_Switch__c> triggerSwitch = new List<Trigger_Switch__c>{
            new Trigger_Switch__c(Name='OpportunityHandlerLineItem', Trigger_Function__c=false),
            new Trigger_Switch__c (Name = 'OpportunityHandler ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'TaskBeforeSwitch ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'TaskAfterSwitch ', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Activity_Territory_Assignment ', Trigger_Function__c = false),
            new Trigger_Switch__c(Name = 'Product Sales Credit', Trigger_Function__c = false),
            new Trigger_Switch__c(Name = 'LeadTrigger', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'OpptyPartner', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Contact_Role_Validation', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'Oppty Forecast Product', Trigger_Function__c = false),
            new Trigger_Switch__c (Name = 'QuoteLineTrigger', Trigger_Function__c = false)
        };
        insert triggerSwitch;
        //AccountTAHelper.skipTerritoryAssignment = true;
        OrderItemTriggerHandler.triggerEnabled = false;

        Country__c c1 = new Country__c(Name='United States',Active__c=true);
        insert c1;
        
        Account a =new Account(Name='TestAccount',City__c='Plano',Phone='235-345-4564',Zip_Postal_Code__c='75043',Siebel_Row_Id__c='1-AX4BC4',Country__c=c1.id, CurrencyISOCode='USD');
        insert a;

        Contact con = new Contact(FirstName='test', LastName='test', AccountId = a.Id);
        insert con;  

        Opportunity opp=new Opportunity(Name='TestOpp',StageName='01 - Prospecting',CloseDate=System.today(),ForecastCategoryName='Pipeline',AccountId=a.id,CurrencyISOCode='USD');
        insert opp;


        Pricebook2 pb = new Pricebook2(Name='Custom Pricebook', isActive=true, Currency__c='USD');
        insert pb;
        

        SBQQ__DiscountSchedule__c ds = new SBQQ__DiscountSchedule__c(Name='PPM AAA-BBB-PS', SBQQ__Type__c='Range', SBQQ__DiscountUnit__c='Percent', SBQQ__PriceScale__c=2);
        insert ds;

        SBQQ__DiscountTier__c dt = new  SBQQ__DiscountTier__c(SBQQ__Schedule__c=ds.Id, Name='1', SBQQ__Number__c=1, SBQQ__LowerBound__c=1, SBQQ__UpperBound__c=49, SBQQ__Discount__c=25.0000000000);
        insert dt;

        D40_PH_Mapping__c d = new D40_PH_Mapping__c();
        d.Solution_Name__c = 'test';
        insert d;

        Product_Group__c pg = new Product_Group__c();
        pg.name = 'test';
        pg.name__c = 'test';
        insert pg;

        Product_Hierarchy__c ph = new Product_Hierarchy__c();
        ph.name = 'test';
        ph.D40_Value__c = d.Id;
        ph.Business_Unit__c = 'Platform Management';
        ph.Solution_Area__c = 'Microsoft Platform Management';
        ph.Level2__c = 'AD Auditing and Compliance';
        ph.Level3__c = 'Auditing for SAP';
        ph.Assignment_Sales_Team__c = pg.Id;
        ph.Product_Group__c = pg.Id;
        ph.Segment__c = 'test';
        insert ph;

        Product2 licenseProduct = new Product2(Name='11111', ProductCode='AAA-BBB-PB', family='License', Product_Hierarchy__c = ph.id);
        Product2 renewalProduct = new Product2(Name='22222', ProductCode='AAA-BBB-PS', family='Maintenance Renewal', SBQQ__SubscriptionTerm__c = 12, SBQQ__SubscriptionPricing__c = 'Fixed Price', SBQQ__TermDiscountSchedule__c=ds.Id, Product_Hierarchy__c = ph.id);
        
        insert new List<Product2> {licenseProduct, renewalProduct};

        Id standardPBID = Test.getStandardPricebookId(); 

        List<PricebookEntry> pbEntries = new List<PricebookEntry>{
            new PricebookEntry(Pricebook2Id=standardPBID, Product2Id=licenseProduct.Id,  UnitPrice=0, CurrencyISOCode='USD', UseStandardPrice=false),
            new PricebookEntry(Pricebook2Id=standardPBID, Product2Id=renewalProduct.Id, UnitPrice=0, CurrencyISOCode='USD', UseStandardPrice=false),
            new PricebookEntry(Pricebook2Id=pb.Id, Product2Id=licenseProduct.Id,  UnitPrice=2000.00, CurrencyISOCode='USD'),
            new PricebookEntry(Pricebook2Id=pb.Id, Product2Id=renewalProduct.Id, UnitPrice=100.00, CurrencyISOCode='USD')
        };
        insert pbEntries;

        SBQQ__ProductOption__c opt = new SBQQ__ProductOption__c(SBQQ__Number__c=1,SBQQ__ConfiguredSKU__c=licenseProduct.Id, SBQQ__OptionalSKU__c=renewalProduct.Id, SBQQ__Type__c = 'Related Product');
        insert opt;

        SBQQ__Quote__c q = new SBQQ__Quote__c (
            Quote_Name__c = 'PPMQuote',
            Siebel_Row_Id__c='000000',
            Quote_Number__c = 'PPMQuote',
            Revision__c= 1, 
            SBQQ__Primary__c = true,
            SBQQ__Account__c = a.Id,
            SBQQ__Opportunity2__c= opp.Id,
            Bill_To_Account__c=a.id,
            Ship_To_Account__c=a.id,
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
            End_User_Account__c = a.id,
            End_User_Contact__c = con.id,
            CurrencyISOCode='USD'
        );
        insert q;
		System.debug('SBQQ__Quote__c--->'+ q );

        SBQQ__QuoteLine__c line = new SBQQ__QuoteLine__c (SBQQ__Quote__c=q.Id,SBQQ__Product__c=licenseProduct.Id, SBQQ__PricingMethod__c='List',SBQQ__Number__c = 1, SBQQ__Quantity__c=1);
        insert line;
    }

    static testMethod void testcreate() {

        SBQQ__Quote__c q = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c='000000' LIMIT 1];
        System.debug('SBQQ__Quote__c--->'+ q );
        Test.startTest();

        RevisionSBQController.revise(q.id);
        // CPQutil Class
        cpqUtilities.lockQuote(q.id);
        cpqUtilities.unlockQuote(q.id);
        cpqUtilities.islockedQuote(q.id);
        //cpqUtilities.invalidMethod1();
        Test.stopTest();
    }
    
    

    static testMethod void test_reviseWebQuote() {

        SBQQ__Quote__c q = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c='000000' LIMIT 1];
        q.Quote_Source__c = 'Web';
        update q;
        
        Test.startTest();

        string newId = RevisionSBQController.revise(q.id);
        
        Test.stopTest();
        
        q = [select id, quote_source__c from sbqq__quote__c where id = :newId];
        system.assert(q.Quote_Source__c == 'Channel' || q.Quote_Source__c == 'Direct', 'Revised quote cannot be web');
        
    }
    
        static testMethod void getException() {
        throwExceptionforcpqUtilities = true;
            
        SBQQ__Quote__c q = [SELECT Id FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c='000000' LIMIT 1];
        System.debug('SBQQ__Quote__c--->'+ q );
        
		Test.startTest();
        // CPQutil Class
        cpqUtilities.lockQuote(q.id);
        cpqUtilities.unlockQuote(q.id);
        cpqUtilities.islockedQuote(q.id);
        Test.stopTest();
        }


}