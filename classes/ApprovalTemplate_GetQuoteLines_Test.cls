@isTest(seeAllData=false) 
public class ApprovalTemplate_GetQuoteLines_Test {

    private static id quoteId = null;
    private static id quoteLineId = null;
    
    @testSetup  static void setupData() {

        Trigger_Switch__c ts1 = new Trigger_Switch__c (Name = 'Contact_Role_Validation', Trigger_Function__c = false);
        Trigger_Switch__c ts2 = new Trigger_Switch__c (Name = 'QuoteLineTrigger', Trigger_Function__c = false);
        insert new List<Trigger_Switch__c>{ts1,ts2};
            
    }

    private static void createQuote()
    {
        id rtDefault = Schema.SObjectType.Account.RecordTypeInfosByName.get('Default Account Record Type').RecordTypeId;
        
        Account enduser = new Account(Name = 'end user account', Type = 'Commercial', RecordTypeId = rtDefault);
        insert enduser;
        
        Contact c = new Contact(LastName = 'Wright', FirstName = 'Linnae', AccountId = endUser.id, phone = '405-555-1212');
        insert c;
        
        TestGenerateData.createTriggerSwitch('OpportunityHandler', true);           // if true then exit
        TestGenerateData.createTriggerSwitch('Product Sales Credit', true);         // if false then exit
        TestGenerateData.createTriggerSwitch('OpportunityHandlerLineItem', false);  // if true then exit
        
        Opportunity o = TestGenerateData.createopportunity(enduser.id);
        o.rvpe__IsDealRegistration__c = false;    //True, False
        update o;
        
        OpportunityContactRole oppContactRole = new OpportunityContactRole();
        oppContactRole.OpportunityId = o.Id;
        oppContactRole.ContactId = c.Id;
        insert oppContactRole;
        
        Pricebook2 pb = new Pricebook2(name='US PRICE LIST', CurrencyIsoCode = 'USD', isActive=True, hidden__c = true);
        insert pb;
        
        D40_PH_Mapping__c d = new D40_PH_Mapping__c();
        d.Solution_Name__c = 'test';
        insert d;
        
        Product_Group__c pg = new Product_Group__c();
        pg.name = 'test';
        pg.name__c = 'test';    // <-- in q2cdev2 this is filled in automatically but in DEVPOC it's not, and throwing a required field error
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
        ph.Assignment_Sales_Team__c = pg.Id;
        insert ph;
        
        //License, Maintenance, Professional Services, Subscription
        Product2 prdA = new Product2();
        prdA.Name = 'TestProduct';
        prdA.ProductCode = 'HOMESRCH' ;
        prdA.isActive = true;
        prdA.Product_Class__c = 'A';
        prdA.Product_Hierarchy__c = ph.id;
        insert prdA;

        PricebookEntry pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = prdA.Id, Isactive=true, UnitPrice=100);
        insert pe;
        PricebookEntry pE1 = new PricebookEntry(PriceBook2id = pb.id, Product2Id = prdA.Id, Isactive=true, UnitPrice=100);
        insert pe1;
        
        //Opportunity, Account, Primary Contact, Status, Bill to Account, End User Account, Bill to Contact and End User Contact are required fields on quote.: []
        
        SBQQ__Quote__c q = new SBQQ__Quote__c();
        q.sbqq__opportunity2__c = o.id;
        q.SBQQ__Account__c = enduser.id;
        q.SBQQ__StartDate__c = Date.today();
        q.SBQQ__PricebookId__c = pb.id;
        q.SBQQ__PrimaryContact__c = c.id;
        q.Bill_To_Account__c = enduser.id;
        q.Ship_To_Account__c = enduser.id;
        q.Bill_To_Contact__c = c.id;
        q.Ship_To_Contact__c = c.id;
        q.End_User_Account__c = enduser.id;
        q.End_User_Contact__c = c.id;
        insert q;
        quoteId = q.id;
        
        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.sbqq__quote__c = q.id;
        ql.SBQQ__Product__c = prdA.id;
        ql.SBQQ__Quantity__c = 1;
        insert ql;
        quoteLineId = ql.id;
    }
    
    public static testMethod void test_quote() 
    {
        
        CreateQuote();
        
        test.startTest();
        
        ApprovalTemplate_GetQuoteLines obj = new ApprovalTemplate_GetQuoteLines();
        obj.setQLId(quoteId);
        List<SBQQ__QuoteLine__c> lines = obj.GetQuoteLine();
        system.assert(lines.size() == 1, 'missing quote lines');
        system.assert(obj.getQLId() == quoteId, 'wrong id');
        Test.stopTest();
    }
    
}