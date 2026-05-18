@isTest
public class TestQuoteDiscountScheduleViewController {

    @testSetup static void setup() {

        List<Trigger_Switch__c> triggerSwitch = new List<Trigger_Switch__c>{
            new Trigger_Switch__c(Name='OpportunityHandlerLineItem', Trigger_Function__c=false),
                new Trigger_Switch__c (Name = 'OpportunityHandler ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'TaskBeforeSwitch ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'TaskAfterSwitch ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Activity_Territory_Assignment ', Trigger_Function__c = false),
                new Trigger_Switch__c(Name = 'Product Sales Credit', Trigger_Function__c = false),
                new Trigger_Switch__c(Name = 'LeadTrigger', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'OpptyPartner ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Contact_Role_Validation ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name = 'Oppty Forecast Product ', Trigger_Function__c = false),
                new Trigger_Switch__c (Name='QuoteLineTrigger',Trigger_Function__c  =false),
                new Trigger_Switch__c (Name='Asset',Trigger_Function__c  =false)
                };
        insert triggerSwitch;


        Country__c c1 = new Country__c(Name='United States',Active__c=true);
        insert c1;

        Account a =new Account(Name='TestAccount',City__c='Plano',Phone='235-345-4564',Zip_Postal_Code__c='75043',Siebel_Row_Id__c='1-AX4BC4',Country__c=c1.id, CurrencyISOCode='USD');
        insert a;

        Account p = new account(recordTypeid = Sobjecttype.Account.getRecordTypeInfosByName().get('Partner Account Record Type').getRecordTypeId(),
            				name = 'Test Distributor', billingStreet = '123 main street', billingCity = 'anytown', 
                           phone = '405-555-1212', billingCountry = 'United States',
                           billingState = 'Oklahoma', billingpostalcode = '12345', partner_level__c = 'Gold');
        insert p;
        
        Contact con = new Contact(FirstName='test', LastName='test', AccountId = a.Id);
        insert con;  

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
        ph.Product_Group__c = pg.Id;
        ph.Segment__c = 'test';
        ph.Assignment_Sales_Team__c = pg.id;
        insert ph;

        Product2 licenseProduct = new Product2(Name='11111', ProductCode='AAA-BBB-PB', family='License', Product_Hierarchy__c = ph.id);
        Product2 renewalProduct = new Product2(Name='22222', ProductCode='AAA-BBB-PS', family='Maintenance Renewal', SBQQ__SubscriptionTerm__c = 12, SBQQ__SubscriptionPricing__c = 'Fixed Price', Product_Hierarchy__c = ph.id);

        Product2 packProduct = new Product2(Name='3333', ProductCode='BBB-AAA-PK', family='License', Product_Hierarchy__c = ph.id);
        Product2 packRenewalProduct = new Product2(Name='4444', ProductCode='BBB-AAA-KS', family='Maintenance Renewal', SBQQ__SubscriptionTerm__c = 12, SBQQ__SubscriptionPricing__c = 'Fixed Price', Product_Hierarchy__c = ph.id);
        Product2 packRenewalComponent = new Product2(Name='11111', ProductCode='BBB-AXX-PB', family='License', Product_Hierarchy__c = ph.id);

        insert new List<Product2> {licenseProduct, renewalProduct, packProduct, packRenewalProduct, packRenewalComponent};

        Product_Discount_Schedule__c pds = new Product_Discount_Schedule__c(Discount_Schedule__c=ds.Id, Product__c=renewalProduct.Id);
        Product_Discount_Schedule__c pds2 = new Product_Discount_Schedule__c(Discount_Schedule__c=ds.Id, Product__c=packRenewalProduct.Id);
        insert new List<Product_Discount_Schedule__c> {pds, pds2};

        Id standardPBID = Test.getStandardPricebookId(); 

        List<PricebookEntry> pbEntries = new List<PricebookEntry>{
            new PricebookEntry(Pricebook2Id=standardPBID, Product2Id=licenseProduct.Id,  UnitPrice=10.00, CurrencyISOCode='USD', UseStandardPrice=false),
            new PricebookEntry(Pricebook2Id=standardPBID, Product2Id=renewalProduct.Id, UnitPrice=10.00, CurrencyISOCode='USD', UseStandardPrice=false),
            new PricebookEntry(Pricebook2Id=standardPBID, Product2Id=packProduct.Id, UnitPrice=10.00, CurrencyISOCode='USD', UseStandardPrice=false),
            new PricebookEntry(Pricebook2Id=standardPBID, Product2Id=packRenewalProduct.Id, UnitPrice=10.00, CurrencyISOCode='USD', UseStandardPrice=false),
            new PricebookEntry(Pricebook2Id=standardPBID, Product2Id=packRenewalComponent.Id, UnitPrice=10.00, CurrencyISOCode='USD', UseStandardPrice=false),

            new PricebookEntry(Pricebook2Id=pb.Id, Product2Id=licenseProduct.Id,  UnitPrice=2000.00, CurrencyISOCode='USD'),
            new PricebookEntry(Pricebook2Id=pb.Id, Product2Id=renewalProduct.Id, UnitPrice=100.00, CurrencyISOCode='USD'),
            new PricebookEntry(Pricebook2Id=pb.Id, Product2Id=packProduct.Id, UnitPrice=0, CurrencyISOCode='USD'),
            new PricebookEntry(Pricebook2Id=pb.Id, Product2Id=packRenewalProduct.Id, UnitPrice=1500.00, CurrencyISOCode='USD'),
            new PricebookEntry(Pricebook2Id=pb.Id, Product2Id=packRenewalComponent.Id, UnitPrice=88.00, CurrencyISOCode='USD')
        };
        insert pbEntries;

        // create ppm feature and options for PK and PS
        SBQQ__ProductFeature__c ppmFeature = new SBQQ__ProductFeature__c(SBQQ__Number__c=1, Name='Prepaid Maintenance - BBB-AAA-PK', SBQQ__ConfiguredSKU__c = packProduct.Id, SBQQ__MinOptionCount__c=0, SBQQ__MaxOptionCount__c=1, SBQQ__OptionSelectionMethod__c='Click');
        insert ppmFeature;

        SBQQ__ProductOption__c opt = new SBQQ__ProductOption__c(SBQQ__Number__c=1, SBQQ__ConfiguredSKU__c=licenseProduct.Id, SBQQ__OptionalSKU__c=renewalProduct.Id, SBQQ__Type__c = 'Related Product');
        SBQQ__ProductOption__c opt1 = new SBQQ__ProductOption__c(SBQQ__Number__c=2, SBQQ__ConfiguredSKU__c=packProduct.Id, SBQQ__OptionalSKU__c=packRenewalProduct.Id, SBQQ__Feature__c = ppmFeature.Id, SBQQ__Type__c = 'Related Product');
        SBQQ__ProductOption__c opt2 = new SBQQ__ProductOption__c(SBQQ__Number__c=3, SBQQ__ConfiguredSKU__c=packRenewalProduct.Id, SBQQ__OptionalSKU__c=packRenewalComponent.Id, SBQQ__Type__c = 'Component', SBQQ__Required__c=true);    
        insert new List<SBQQ__ProductOption__c> {opt, opt1, opt2};


        Opportunity opp=new Opportunity(Name='TestOpp',StageName='01 - Prospecting',CloseDate=System.today(),ForecastCategoryName='Pipeline',AccountId=a.id,CurrencyISOCode='USD',Pricebook2Id=pb.Id);
        insert opp;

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
            CurrencyISOCode='USD',
            Quote_Source__c = 'Channel',
            sbqq__partner__c = p.id
        );
        insert q;

        SBQQ__QuoteLine__c line1 = new SBQQ__QuoteLine__c (SBQQ__Quote__c=q.Id,SBQQ__Product__c=licenseProduct.Id, SBQQ__PricingMethod__c='List',SBQQ__Number__c = 1, SBQQ__Quantity__c=1, sbqq__listprice__c = 100, sbqq__termdiscountschedule__c = ds.id);
        SBQQ__QuoteLine__c line2 = new SBQQ__QuoteLine__c (SBQQ__Quote__c=q.Id,SBQQ__Product__c=packProduct.Id, SBQQ__PricingMethod__c='List',SBQQ__Number__c = 2, SBQQ__Quantity__c=1, sbqq__listprice__c = 100, sbqq__termdiscountschedule__c = ds.id);
        insert new List<SBQQ__QuoteLine__c> {line1, line2};

    }

    @isTest static void testLoadPPMSchedule() {

        SBQQ__Quote__c q = [SELECT Id, partner_level__c, (select id, sbqq__number__c from SBQQ__LineItems__r order by sbqq__number__c) FROM SBQQ__Quote__c WHERE Siebel_Row_Id__c='000000' LIMIT 1];
		
        system.debug('*** ldw partner level = ' + q.partner_level__c);
        Test.startTest();

        
        //Create current quarter discount matrix
        Pricebook2 pb = [select id from pricebook2 where Name='Custom Pricebook'];
        Test.setCurrentPageReference(new PageReference('Page.DiscountMatrix'));
     	DiscountMatrixController cont = new DiscountMatrixcontroller();   
        cont.loadPage();
        cont.selectedQuarter = 'Current Quarter';
		cont.selectedRetailPB = pb.id;      
        cont.selectMatrix();
		cont.createMatrices();
        
        PageReference ref = Page.QuoteDiscountScheduleView;
        Test.setCurrentPageReference(ref);

        ApexPages.currentPage().getParameters().put('qid', q.Id);
        QuoteDiscountScheduleViewController dsvc = new QuoteDiscountScheduleViewController();
        dsvc.showPercentageSaved = true;

        dsvc.psSkuMap.put(q.sbqq__lineitems__r[0].id, q.sbqq__lineitems__r[1].id);
        dsvc.loadDiscountSchedule();
        
        Test.stopTest();
    }

}