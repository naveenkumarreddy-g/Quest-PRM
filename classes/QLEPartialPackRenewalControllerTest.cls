@isTest class QLEPartialPackRenewalControllerTest {
    
    @testSetup static void setup() {

        Maintenance_Mode__c mm = new Maintenance_Mode__c(
            CPQ__c = false,
            Profiles__c = UserInfo.getProfileId(),
            System__c = false
        );
        insert mm;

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
            new Trigger_Switch__c (Name='QuoteLineTrigger',Trigger_Function__c  =false),
            new Trigger_Switch__c (Name='CPQQuoteTrigger',Trigger_Function__c  =false)
        };
        insert triggerSwitch;
        executionflowutility.doNotFireQuoteTrigger=true;
        Pricebook2 pricebook = new Pricebook2(Name = 'Pricebook', isActive = true);
        insert pricebook;

        D40_PH_Mapping__c d = new D40_PH_Mapping__c(Solution_Name__c = 'test');
        insert d;
        
        Product_Group__c pg = new Product_Group__c(Name = 'test', name__c = 'test');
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
        ph.Assignment_Sales_Team__c=pg.id;
        insert ph;

        Id brId = createBillingRule();
        Id rrId = createRevenueRecognitionRule();
        Id trId = createtaxRule();

        List<Product2> products = new List<Product2>{
            createProduct('AAA-AAA-KS', ph.Id, brId, rrId, trId),
            createProduct('AAA-BBB-PS', ph.Id, brId, rrId, trId),
            createProduct('AAA-CCC-PS', ph.Id, brId, rrId, trId)
        };
        insert products;
        System.debug(products);
        /*
        List<PricebookEntry> pes = new List<PricebookEntry>{
            new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = products[0].Id, Isactive=true, UnitPrice=0),
            new PricebookEntry(PriceBook2id = pricebook.id, Product2Id = products[0].Id, Isactive=true, UnitPrice=0),
            new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = products[1].Id, Isactive=true, UnitPrice=100),
            new PricebookEntry(PriceBook2id = pricebook.id, Product2Id = products[1].Id, Isactive=true, UnitPrice=100),
            new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = products[2].Id, Isactive=true, UnitPrice=200),
            new PricebookEntry(PriceBook2id = pricebook.id, Product2Id = products[2].Id, Isactive=true, UnitPrice=200)
        };
        insert pes;
        */
        Country__c country = new Country__c(Name='Test' , Global_Geographic_Region__c ='APJ',Active__c=True);
        insert country;
        
        Account acc = new Account (Name = 'Test', City__c = 'Aliso Viejo',Country__c=country.id, Phone = '235-345-4564', Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-AX4BC4');
        insert acc;

        Contact con = new Contact();
        con.FirstName = 'test';
        con.LastName = 'test';
        con.AccountId = acc.Id;
        insert con;

        
        Opportunity opp = new Opportunity(Name = 'Test', StageName = '01 - Prospecting', CloseDate = System.today(), ForecastCategoryName = 'Pipeline', AccountId = acc.id, Competitor_Status__c='No Competition');
        OpportunityTriggerHandler.skipTriggerProcessing = false;

        insert opp;

        SBQQ__Quote__c q = new SBQQ__Quote__c (
            SBQQ__PricebookId__c = pricebook.id,
            Quote_Name__c = 'TestOrderQuote',
            Siebel_Row_Id__c='OrderQuote',
            Quote_Number__c = 'TestOrderQuote',
            Revision__c= 1, 
            SBQQ__Primary__c = true,
            SBQQ__Account__c = acc.Id,
            SBQQ__Opportunity2__c= opp.Id,
            Bill_To_Account__c=acc.id,
            Ship_To_Account__c=acc.id,
            Active__c=true,
            Status_Siebel__c='draft',
            ApprovalStatus__c='Approved',
            Estimated_Tax__c=null,
            Doc_Cloud_Upload_Status__c=false,
            SBQQ__StartDate__c=Date.today(),
            SBQQ__PrimaryContact__c = con.id,
            SBQQ__Status__c = 'Draft',
            Bill_To_Contact__c = con.id,
            Ship_To_Contact__c = con.id,
            End_User_Account__c = acc.id,
            End_User_Contact__c = con.id
        );
        insert q;

        SBQQ__QuoteLine__c newQuoteLine = new SBQQ__QuoteLine__c (
            SBQQ__Quote__c = q.Id,
            SBQQ__Product__c = products[0].Id,
            SBQQ__Quantity__c =  1,
            SBQQ__OriginalPrice__c = 10 ,
            SBQQ__StartDate__c = System.today(),
            SBQQ__SubscriptionTerm__c = 12,
            SBQQ__ChargeType__c = 'Recurring',
            SBQQ__BillingType__c = 'Advance',
            SBQQ__BillingFrequency__c = 'Monthly',
            SBQQ__ListPrice__c =1000,
            SBQQ__Discount__c =10.0,
            //SBQQ__PricebookEntryId__c = pEntry.Id,
            SBQQ__EndDate__c=System.today()+30        
        );
        insert newQuoteLine;

        SBQQ__QuoteLine__c newQuoteLine2 = new SBQQ__QuoteLine__c (
            SBQQ__Quote__c = q.Id,
            SBQQ__RequiredBy__c = newQuoteLine.Id,
            SBQQ__Product__c = products[1].Id,
            SBQQ__Quantity__c =  1,
            SBQQ__OriginalPrice__c = 10 ,
            SBQQ__StartDate__c = System.today(),
            SBQQ__SubscriptionTerm__c = 12,
            SBQQ__ChargeType__c = 'Recurring',
            SBQQ__BillingType__c = 'Advance',
            SBQQ__BillingFrequency__c = 'Monthly',
            SBQQ__ListPrice__c =1000,
            SBQQ__Discount__c =10.0,
            //SBQQ__PricebookEntryId__c = pEntry.Id,
            SBQQ__EndDate__c=System.today()+30        
        );
        insert newQuoteLine2;

        SBQQ__QuoteLine__c newQuoteLine3 = new SBQQ__QuoteLine__c (
            SBQQ__Quote__c = q.Id,
            SBQQ__RequiredBy__c = newQuoteLine.Id,
            SBQQ__Product__c = products[2].Id,
            SBQQ__Quantity__c =  1,
            SBQQ__OriginalPrice__c = 10 ,
            SBQQ__StartDate__c = System.today(),
            SBQQ__SubscriptionTerm__c = 12,
            SBQQ__ChargeType__c = 'Recurring',
            SBQQ__BillingType__c = 'Advance',
            SBQQ__BillingFrequency__c = 'Monthly',
            SBQQ__ListPrice__c =1000,
            SBQQ__Discount__c =10.0,
            //SBQQ__PricebookEntryId__c = pEntry.Id,
            SBQQ__EndDate__c=System.today()+30        
        );
        insert newQuoteLine3;



    }

    public static Product2 createProduct(String code, Id phId, Id brId, Id rrId, Id trId) {
        return new Product2(name=code,family='Maintenance', SBQQ__SubscriptionTerm__c = 12, Product_Hierarchy__c = phId,SBQQ__ChargeType__c = 'One-Time',
                                blng__BillingRule__c = brId,blng__RevenueRecognitionRule__c = rrId,blng__TaxRule__c = trId,Tenant_Group__c = 'testgroup');
    }

    public static Id createBillingRule(){

        blng__BillingRule__c billingRule = new blng__BillingRule__c();
        billingRule.Name = 'test blng rule';
        billingRule.blng__InitialBillingTrigger__c = 'Order Product Activation Date';
        billingRule.blng__PartialPeriodTreatment__c = 'Separate';
        billingRule.blng__GenerateInvoices__c = 'Yes';
        billingRule.blng__Active__c = true;
        insert billingRule;
        return billingRule.Id;
    }
    public static Id createRevenueRecognitionRule() {
        blng__RevenueRecognitionRule__c revenueRecognitionRule = new blng__RevenueRecognitionRule__c();
        revenueRecognitionRule.Name = 'someName';
        revenueRecognitionRule.blng__CreateRevenueSchedule__c = 'No';
        insert revenueRecognitionRule;
        return revenueRecognitionRule.Id;
    }

    public static Id createtaxRule() {
        blng__TaxRule__c taxRule = new blng__TaxRule__c();
        taxRule.Name = 'some Name';
        insert taxRule;
        return taxRule.Id;
    }


    private static testmethod void test_getData() {
        SBQQ__QuoteLine__c line = [SELECT Id FROM SBQQ__QuoteLine__c WHERE SBQQ__RequiredBy__c = null LIMIT 1];

        SBQQ__QuoteLine__c lineData = QLEPartialPackRenewalController.getData(line.Id);
        System.assert(lineData!=null);
    }


    private static testmethod void test_partialRenew() {

        SBQQ__Quote__c q = [SELECT Id FROM SBQQ__Quote__c LIMIT 1];
        SBQQ__QuoteLine__c parentLine = [SELECT Id FROM SBQQ__QuoteLine__c WHERE SBQQ__RequiredBy__c = null LIMIT 1];

        List<SBQQ__QuoteLine__c> lines = QLEPartialPackRenewalController.getLines(parentLine.Id);
        System.assertEquals(2, lines.size());
        System.debug(lines);
        List<Id> deletes = new List<Id>();
        List<Id> keeps = new List<Id>();

        deletes.add(lines[0].Id);
        keeps.add(lines[1].Id);

        Boolean result = QLEPartialPackRenewalController.partialRenew(deletes, keeps, q.Id);
        System.assertEquals(true, result);
    }
}