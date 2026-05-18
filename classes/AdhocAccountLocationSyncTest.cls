@IsTest
private class AdhocAccountLocationSyncTest {

    testmethod static void testAccLocSync() {

		test.startTest();
        Id qteId = getQuoteId();
        List <id> i = new List<Id>();
        i.add(qteId);
        
        AdhocAccountLocationSync.invokedByTestClass=true;
        AdhocAccountLocationSync.AccountSync(i);
        test.stopTest();
            
    }
   static Id getQuoteId(){
               List<SBQQ__Quote__c> quotes = [SELECT Id FROM SBQQ__Quote__c];
        SBQQ__Quote__c quote = quotes != null ? quotes[0] : null;
        return quote.Id;
    }
    @TestSetup
    static void makeData(){

        insert new ServerUrl__c(
	        Name='AdhocAccountSync',            
            ServerUrl__c='https://stage2-boomi.quest.com/ws/simple/getSFAccount',   
            APIKey__c='15000'
        );
        insert new ServerUrl__c(
	        Name='AdhocContactSync',            
            ServerUrl__c='https://stage2-boomi.quest.com/ws/simple/getSFContact',
            APIKey__c='15000'
        );
        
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
            new Trigger_Switch__c (Name = 'Contact_Role_Validation ', Trigger_Function__c = false)
        };
        insert triggerSwitch;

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

        ph.Assignment_Sales_Team__c = pg.Id;

        insert ph;

        blng__BillingRule__c billingRule = new blng__BillingRule__c(
            Name = 'Test Billing Rule',
            blng__InitialBillingTrigger__c = 'Order Product Activation Date',
            blng__PartialPeriodTreatment__c = 'Separate',
            blng__GenerateInvoices__c = 'Yes',
            blng__Active__c = True
        );
        insert billingRule;

        blng__TaxRule__c taxRule = new blng__TaxRule__c	(
            Name = 'Test Tax Rule',
            blng__Active__c = True,
            blng__TaxableYesNo__c = 'No'
        );
        insert taxRule;

        blng__RevenueRecognitionRule__c revRecRule = new blng__RevenueRecognitionRule__c(
            Name = 'Test RevRec Rule',
            blng__Active__c = True,
            blng__CreateRevenueSchedule__c = 'No'
        );
        insert revRecRule;

        Product2 product = new Product2(
            name='AAA-BBB-PB',
            ProductCode = 'AAA-BBB-PB',
            family='License',
            SBQQ__SubscriptionType__c = 'Renewable',
            SBQQ__SubscriptionPricing__c = 'Fixed Price', 
            SBQQ__SubscriptionTerm__c = 12,
            Product_Hierarchy__c = ph.Id, 
            blng__TaxRule__c = taxRule.Id,
            blng__RevenueRecognitionRule__c = revRecRule.Id,
            blng__BillingRule__c = billingRule.Id,
            SBQQ__ChargeType__c = 'Recurring',
            SBQQ__BillingType__c = 'Arrears',
            SBQQ__BillingFrequency__c = 'Monthly'
        );
        insert product;

        PricebookEntry pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = product.Id, Isactive=true, UnitPrice=100);
        insert pe;
        PricebookEntry pE1 = new PricebookEntry(PriceBook2id = pricebook.id, Product2Id = product.Id, Isactive=true, UnitPrice=100);       //USD
        insert pe1; 

        
        Account acc = new Account(Name = 'Test', City__c = 'Aliso Viejo', Phone = '235-345-4564', Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-AX4BC4');
        insert acc;

        Contact con = new Contact();
        con.FirstName = 'test';
        con.LastName = 'test';
        con.AccountId = acc.Id;
        insert con;
        
        Opportunity opp = new Opportunity(Name = 'Test', StageName = '01 - Prospecting', CloseDate = System.today(), ForecastCategoryName = 'Pipeline', AccountId = acc.id, Competitor_Status__c='No Competition');
        OpportunityTriggerHandler.skipTriggerProcessing = true;
        insert opp;

        OpportunityContactRole oppContactRole = new OpportunityContactRole(ContactId=con.Id,OpportunityId=opp.Id,Role='Business User',IsPrimary=true);
        insert oppContactRole;

        Opportunity oppSelected = [select id, CurrencyIsoCode from Opportunity where id = :opp.Id];
        System.debug('CurrencyIsoCode ' +opp.CurrencyIsoCode);
        
        
        //Account acc = new Account(Name = 'Test', City__c = 'Aliso Viejo', Phone = '235-345-4564', Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-AX4BC4');
		//for (Location__c l : [select id, name, state_name__c, country__c, country_name__c from location__c where account__c =: acct.id])
		country__c usa = new country__c(name = 'United States', active__c = true);
        insert usa;
        state__c oklahoma = new state__c(name = 'Oklahoma', val__c = 'OK', country__c = usa.id);
        insert oklahoma;

        Location__c l = new Location__c();
		l.Street__c = '123 main street';
        l.Name='123 main street';
        l.Location_Name__c='123 main street';
        l.Account__c=acc.id;
        l.City__c = 'mustang';
        l.State_Province__c = oklahoma.id;
        l.Country__c = usa.id;
        l.Zip_Postal_Code__c = '73064';
        insert l;
        
            
        // 1 way
        SBQQ__Quote__c q = new SBQQ__Quote__c (
            SBQQ__PricebookId__c = pricebook.id,
            SBQQ__PriceBook__c = pricebook.id,
            SBQQ__Primary__c = true,
            SBQQ__Type__c = 'Quote',
            SBQQ__Account__c = acc.Id,
            SBQQ__Opportunity2__c= oppSelected.Id,
            Bill_To_Account__c=acc.id,
            Ship_To_Account__c=acc.id,
            Business_Unit__c = 'Quest',
            Active__c=true,
            SBQQ__PaymentTerms__c = 'Net 30',
            Payment_Terms__c = 'Net 30',
            CurrencyIsoCode = oppSelected.CurrencyIsoCode,
            Effective_Through_End_Date__c = System.today().addDays(60),
            Q2C_Created__c = true,
            Quote_Source__c = 'Direct',
            Document_Type__c='Standard',
            Status_Siebel__c='draft',
            SBQQ__StartDate__c = Date.today(),
            SBQQ__EndDate__c = System.today().addDays(180),
            SBQQ__PrimaryContact__c = con.id,
            SBQQ__Status__c = 'Draft',
            Bill_To_Contact__c = con.id,
            Ship_To_Contact__c = con.id,
            End_User_Account__c = acc.id,
            End_User_Contact__c = con.id,
            Bill_To_Location__c = l.Id,
            Ship_To_Location__c=l.Id,
            End_User_Location__c=l.Id,
            SBQQ__SubscriptionTerm__c = 12
        );
        insert q;
    }
}