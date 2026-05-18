@isTest(Seealldata = false)
public without sharing class TestOpportunity{
    
    ////
    @testSetup
    static void TestData() {
        Country__c country = new Country__c (Name='United States', Active__c = true);
        insert country;
        
        State__c state = new State__c (Name = 'Oklahoma', Country__c = country.id);
        insert state;
        
        // Create Record Types and other test data
        RecordType recordType1 = new RecordType(
            Name = 'Test Record Type 1',
            SObjectType = 'Opportunity'
        );
        
        RecordType recordType2 = new RecordType(
            Name = 'Contract',
            SObjectType = 'Contract'
        );
        OpportunityTriggerHandler.skipTriggerProcessing=false;
        
        Trigger_Switch__c OpptyForecastProductTrigger = new Trigger_Switch__c(
            Name = 'Oppty Forecast Product',
            Trigger_Function__c = false // Enable the trigger
        );
        insert OpptyForecastProductTrigger;
        Trigger_Switch__c ContractTriggerSwitch = new Trigger_Switch__c(
            Name = 'Contract',
            Trigger_Function__c = false // Enable the trigger
        );
        insert ContractTriggerSwitch;
        Trigger_Switch__c OpptyPartnerSwitch = new Trigger_Switch__c(
            Name = 'OpptyPartner',
            Trigger_Function__c = false // Enable the trigger
        );
        insert OpptyPartnerSwitch;
    }
    
    
    public static void turnOnNameAssignment()
    {
        Trigger_Switch__c settings = Trigger_Switch__c.getInstance('DomainCriteriaAssignment');
        
        if(settings == null) {
            settings = new Trigger_Switch__c();
            settings.Name = 'DomainCriteriaAssignment';
            settings.Trigger_Function__c = false;
            insert settings;
        }
        else if (!settings.Trigger_Function__c)
        {
            settings.Trigger_Function__c = false;
            update settings;
        }
        
    }
    
    private static testMethod void OpportunityTriggeronInsert()
    {
        Country__c con= [select id, name from Country__c where name = 'United States'];
        state__c st= [select id, name from State__c where name = 'Oklahoma'];
        Account a = createAccount(con,st);
        a.name = 'this is a really long account name to see if the opportunity name exceeds the limit';
        update a;
        
        Contact c = createContact(a.id);
        User u = TestGenerateData.getSalesOpUser();
        
        Account a2 = new Account();
        a2.name = 'DELL partner';
        a2.City__c='Plano';
        a2.Phone='235-345-1212';
        a2.Zip_Postal_Code__c='75025';
        a2.country__c=con.id;
        a2.state__c=st.id;
        a2.Partner__c = true;
        insert a2;
        
        RecordType rTypePartner = [Select id, Name from RecordType Where Name='Partner Account Record Type'];
        Account aPartner = new Account(Name='Partner Account',City__c='Edmond',Phone='405-555-1212',recordtypeid = rtypepartner.id, billingcity = 'Edmond', BillingState = 'Oklahoma', BillingCountry = 'United States', BillingStreet = '123 main', billingpostalcode = '73034');
        insert aPartner;
        
        Opportunity opp2=new Opportunity(Name='TestOpp2',StageName='01 - Prospecting',CloseDate=system.today().addDays(14),AccountId=a.id);
        insert opp2;        
        
        Opportunity_Partners__c testOP1 = new Opportunity_Partners__c(); 
        testOP1.Partners__c = aPartner.id;
        testOP1.Opportunity__c = opp2.id;
        testOP1.Partner_Role__c = 'Influencer';
        testOP1.Primary__c = true;
        insert testOP1;        
        
        Contract rc = new contract();
        rc.recordtypeid = Schema.SObjectType.Contract.getRecordTypeInfosByName().get('Contract').getRecordTypeId();
        rc.sbqq__renewalOwner__c = u.id;
        rc.accountid = a.Id;
        rc.SBQQ__RenewalOpportunity__c = opp2.id;
        rc.Type__c = 'Other';
        rc.StartDate = Date.today();
        rc.ContractTerm = 12;
        rc.SBQQ__RenewalTerm__c = 12;
        rc.SBQQ__Opportunity__c=opp2.Id;
        insert rc;
        
        Test.startTest();
        
        Opportunity o = new Opportunity();
        o.name = 'test';
        o.stageName = '01 - Prospecting';
        o.accountId = a.id;
        o.closeDate = system.today();
        o.Opportunity_Close_date_from_lead__c = system.today();
        o.LeadSource = 'Deal Registration';
        o.Created_from_Lead__c = true;
        o.Distributor__c = a2.id;
        o.License_Amount__c = 500;
        o.currencyisocode = 'EUR';
        o.OwnerId=u.Id;
        o.SBQQ__RenewedContract__c=rc.Id;
        o.SBQQ__Renewal__c=true;
        insert o;
        
        // Assert Opportunity is inserted correctly
        Opportunity insertedOpp = [SELECT Id, Name, AccountId FROM Opportunity WHERE Id = :o.Id];
        System.assertNotEquals(null, insertedOpp, 'Opportunity should be inserted');
        System.assertEquals(a.id, insertedOpp.AccountId, 'Opportunity should be related to the correct account');
    }
    
    private static testMethod void OpportunityTriggeronUpdate()
    {
        Country__c con= [select id, name from Country__c where name = 'United States'];
        state__c st= [select id, name from State__c where name = 'Oklahoma'];
        Account a = createAccount(con,st);
        a.name = 'this is a really long account name to see if the opportunity name exceeds the limit';
        update a;
        Contact c = createContact(a.id);
        User u = TestGenerateData.getSalesOpUser();
        
        Account a2 = new Account();
        a2.name = 'DELL partner';
        a2.City__c='Plano';
        a2.Phone='235-345-1212';
        a2.Zip_Postal_Code__c='75025';
        a2.country__c=con.id;
        a2.state__c=st.id;
        a2.Partner__c = true;
        insert a2;
        
        Test.startTest();
        
        Opportunity o = new Opportunity();
        o.name = 'test';
        o.stageName = '01 - Prospecting';
        o.accountId = a.id;
        o.CloseDate = system.today();
        o.Opportunity_Close_date_from_lead__c = system.today();
        o.LeadSource = 'Deal Registration';
        o.type = 'Subscription';
        o.Created_from_Lead__c = true;
        o.Distributor__c = a2.id;
        o.currencyisocode = 'EUR';
        o.OwnerId=u.Id;
        o.amount=50.00;
       	insert o;
        
        OpportunityTriggerHandler.runAfterUpdateOnce = true;
        executionFlowUtility.RenewalOpptyOwnerIsRunning = true;
        
        o.stageName = 'Closed Lost';
        o.Lost_Reason__c='Cleanup';
        o.Win_Lost_Comment__c = 'hi';
        o.amount = 10000.00;
        update o;
        
        // Assert the Opportunity is updated
        Opportunity updatedOpp = [SELECT Id, StageName, Lost_Reason__c FROM Opportunity WHERE Id = :o.Id];
        System.assertEquals('Closed Lost', updatedOpp.StageName, 'Stage name should be "Closed Lost"');
        System.assertEquals('Cleanup', updatedOpp.Lost_Reason__c, 'Lost Reason should be "Cleanup"');
    }
    
    private static testMethod void OpportunityTriggeronUpdate_amtUSD()
    {
        Country__c con= [select id, name from Country__c where name = 'United States'];
        state__c st= [select id, name from State__c where name = 'Oklahoma'];
        Account a = createAccount(con,st);
        a.name = 'this is a really long account name to see if the opportunity name exceeds the limit';
        update a;
        Contact c = createContact(a.id);
        User u = TestGenerateData.getSalesOpUser();
        
        Account a2 = new Account();
        a2.name = 'DELL partner';
        a2.City__c='Plano';
        a2.Phone='235-345-1212';
        a2.Zip_Postal_Code__c='75025';
        a2.country__c=con.id;
        a2.state__c=st.id;
        a2.Partner__c = true;
        insert a2;
        
        Test.startTest();
        
        Opportunity o = new Opportunity();
        o.name = 'test';
        o.stageName = '01 - Prospecting';
        o.accountId = a.id;
        o.CloseDate = system.today();
        o.Opportunity_Close_date_from_lead__c = system.today();
        o.LeadSource = 'Deal Registration';
        o.type = 'Subscription';
        o.Created_from_Lead__c = true;
        o.Distributor__c = a2.id;
        o.currencyisocode = 'USD';
        o.OwnerId=u.Id;
        o.amount=50.00;
       	insert o;
        
		o = [select id, amount, amount_usd__c, opty_amount__c from opportunity where id = :o.id limit 1];
        system.assert(o.amount == 50 && o.amount_usd__c == 50 && o.opty_amount__c == 50, 'Amount USD is wrong after insert');
        
        o.stageName = 'Closed Lost';
        o.Lost_Reason__c='Cleanup';
        o.Win_Lost_Comment__c = 'hi';
        o.amount = 10000.00;
        update o;
        
        // Assert the Opportunity is updated
		o = [select id, amount, amount_usd__c, opty_amount__c from opportunity where id = :o.id limit 1];
        system.assert(o.amount == 10000 && o.amount_usd__c == 10000 && o.opty_amount__c == 10000, 'Amount USD is wrong after update');
        
    }
    
    private static testMethod void OpportunityTriggerTest()
    {
        Country__c con= [select id, name from Country__c where name = 'United States'];
        state__c st= [select id, name from State__c where name = 'Oklahoma'];
        Account a = createAccount(con,st);
        a.name = 'this is a really long account name to see if the opportunity name exceeds the limit';
        update a;
        Contact c = createContact(a.id);
        User u = TestGenerateData.getSalesOpUser();
        
        Account a2 = new Account();
        a2.name = 'DELL partner';
        a2.City__c='Plano';
        a2.Phone='235-345-1212';
        a2.Zip_Postal_Code__c='75025';
        a2.country__c=con.id;
        a2.state__c=st.id;
        a2.Partner__c = true;
        insert a2;
        
        Contract rc = new contract();
        rc.recordtypeid = Schema.SObjectType.Contract.getRecordTypeInfosByName().get('Contract').getRecordTypeId();
        rc.sbqq__renewalOwner__c = u.id;
        rc.accountid = a.Id;
        rc.Type__c = 'Other';
        rc.StartDate = Date.today();
        rc.ContractTerm = 12;
        rc.SBQQ__RenewalTerm__c = 12;
        insert rc;
        
        Test.startTest();
        
        Opportunity o = new Opportunity();
        o.name = 'test';
        o.stageName = '01 - Prospecting';
        o.accountId = a.id;
        o.CloseDate = system.today();
        o.Opportunity_Close_date_from_lead__c = system.today();
        o.LeadSource = 'Deal Registration';
        o.type = 'Subscription';
        o.Created_from_Lead__c = true;
        o.Distributor__c = a2.id;
        o.License_Amount__c = 500;
        o.currencyisocode = 'EUR';
        o.OwnerId=u.Id;
        o.SBQQ__RenewedContract__c=rc.Id;
        o.SBQQ__Renewal__c=true;
        insert o;
        
        o.name = 'Test update';
        update o;
        
        OpportunityTriggerHandler.runAfterUpdateOnce = false;
        executionFlowUtility.RenewalOpptyOwnerIsRunning = true;
        
        o.name = 'Test update twice';
        update o;
        
        delete o;
        undelete o;
    }
    
    private static testMethod void testChangeCloseDate_LDW()
    {
        Country__c con= [select id, name from Country__c where name = 'United States'];
        state__c st= [select id, name from State__c where name = 'Oklahoma'];
        Account a = createAccount(con,st);
        a.name = 'this is a really long account name to see if the opportunity name exceeds the limit';
        update a;
        Contact c = createContact(a.id);
        User u = TestGenerateData.createUser();
        u.IsActive=true;
        update u;
        
        Account a2 = new Account();
        a2.name = 'DELL partner';
        a2.City__c='Plano';
        a2.Phone='235-345-1212';
        a2.Zip_Postal_Code__c='75025';
        a2.Siebel_Row_Id__c='1-AX4BC0';
        a2.country__c=con.id;
        a2.state__c=st.id;
        a2.Partner__c = true;
        insert a2;
        
        Test.startTest();
        
        Opportunity o = new Opportunity();
        o.name = 'test';
        o.stageName = '01 - Prospecting';
        o.accountId = a.id;
        o.closeDate = system.today()-2;
        o.Opportunity_Close_date_from_lead__c = system.today();
        o.LeadSource = 'Deal Registration';
        o.type = 'Subscription';
        o.Created_from_Lead__c = true;
        o.Distributor__c = a2.id;
        o.License_Amount__c = 500;
        o.currencyisocode = 'EUR';
        o.OwnerId=u.Id;
        insert o;
        
        Map<string, map<string, list<string>>> buMap = Utils.getThreeLevelPicklist(Opportunity_Forecast_Group__c.solution_area__c, opportunity_forecast_group__c.Product_family__c);
        string bu = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, 0);
        string sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu, 0);
        string pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu, sa, 0);
        
        Opportunity_Forecast_group__c fg = new Opportunity_Forecast_Group__c(sales_rep__c = UserInfo.getuserid(), sales_credit_Team__c = 'Core', 
                                                                             business_unit__c = bu, solution_area__c = sa, product_family__c = pf, 
                                                                             product_category__c = 'PSO', amount__c = 100.00, 
                                                                             opportunity__c = o.id);  
        insert fg;
        
        OpportunityTriggerHandler.runAfterUpdateOnce = true;

        o.CloseDate = system.today()+2;
        o.Lost_Reason__c = 'Duplicate';
        o.Win_Lost_Comment__c = 'hi';
        update o;
        
        // Assert Opportunity update
        Opportunity updatedOpp = [SELECT Id, CloseDate, Lost_Reason__c FROM Opportunity WHERE Id = :o.Id];
        System.assertEquals(system.today()+2, updatedOpp.CloseDate, 'Opportunity CloseDate should be updated to two days from today');
        System.assertEquals('Duplicate', updatedOpp.Lost_Reason__c, 'Lost Reason should be "Duplicate"');
        
        test.stopTest();
    }
    
    public static Account createAccount(country__c c, state__c s) { 
        Account a = new Account();
        a.name = 'test';
        a.billingstreet = '123 main street';
        a.billingcity = 'Plano';
        a.Phone='235-345-4564';
        a.billingpostalcode = '75025';
        a.billingcountry = c.name;
        a.billingstate = s.name;
        insert a;
        return a;
    }
    
    public static Contact createContact(Id accountId) {    
        Contact c = new Contact();
        c.firstName = 'test';
        c.lastName = 'test';
        c.accountId = accountId;
        insert c;
        return c;
    }
    
        public static Country__c createCountry(){
        Country__c c=new Country__c();
        c.Name='United States';
        c.Active__c=true;
        insert c;
        return c;
        
    }
    
        public static State__c createState(Id countryId){
        State__c s=new State__C();
        s.name='Texas';
        s.Country__c=countryid;
        insert s;
        return s;
    }
        public static Opportunity createOpportunity(Id accountId, id ownerId) {    
        Opportunity o = new Opportunity();
        o.name = 'test';
        o.stageName = '01 - Prospecting';
        o.accountId = accountId;
        o.closeDate = system.today();
        o.LeadSource = 'Deal Registration';
        o.ownerid = ownerid;
        insert o;
        return o;
    }
    
        public static Pricebook2 createPricebook() {
        Pricebook2 p = new Pricebook2();
        p.name = 'Quest Price Book - All Products';
        insert p;
        return p;
    }
    
        public static PricebookEntry createPricebookEntry(Pricebook2 pb, Product2 prod) {

        //LDW 12/14/18 Need to also add to the standard pricebook - I think this may be a recent change since this code has always worked.
        PricebookEntry pbeStd = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = prod.id, Isactive=true, UnitPrice=100);
        insert pbeStd;
        
        PricebookEntry pbe = new PricebookEntry();
        pbe.pricebook2Id = pb.id;
        pbe.Product2Id = prod.id;
        pbe.IsActive = true;
        pbe.CurrencyIsoCode = 'USD';
        pbe.UnitPrice = 100;
        insert pbe;
        return pbe;
    }
    
        public static OpportunityContactRole createOpportunityContactRole(Id oppId, Id cId) {  
        OpportunityContactRole ocr = new OpportunityContactRole();
        ocr.opportunityId = oppId;
        ocr.contactId = cId;
        ocr.role = 'Business User';
        insert ocr;
        return ocr;
    }
    
    public static Opportunity CreateOpptyWithProduct(string productFamily)
    {
        Country__c con=createCountry();
        state__c st=createState(con.id);
        Account a = createAccount(con,st);
        Contact c = createContact(a.id);
        User u = TestGenerateData.getSalesOpUser();
        
        Opportunity o = createOpportunity(a.id, u.id);
        OpportunityContactRole ocr = createOpportunityContactRole(o.id, c.id);

        system.debug('*** ldw passed 1');
        
        //Products        
        Pricebook2 p = createPricebook();
        o.PriceBook2Id = p.id;
        o.ownerid = u.id;
        o.type = 'Subscription';
        o.CloseDate = Date.parse('1/1/2030');
        update o;
        
        system.debug('*** ldw passed 2');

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
        ph.assignment_sales_team__c = pg.id;
        insert ph;
        
        Product2 p2 = new Product2();
        p2.name = productFamily + ' Product';
        p2.Family = productFamily;
        p2.Description = 'Linnaes test product';
        p2.product_hierarchy__c = ph.id;
        //p2.Default_Delivery_method__c = 'None';
        insert p2;

        system.debug('*** ldw testCreateOpptyWithProduct ' + p2);
        system.debug('*** ldw testCreateOpptyWithProduct productFamily ' + productFamily);
        
        //PricebookEntry pbe = createPricebookEntry(p.id, p2.id);
        PricebookEntry pbe = createPricebookEntry(p, p2);

        Product2 check = [select id, family from product2 where id = :p2.id];
        if (check.family != productFamily)
        {
            system.debug('*** ldw resetting product family from ' + check.family + ' to ' + productFamily);
            check.family = productFamily;
            update check;
        }
        
        pbe = [select id, pricebook2.name, product2.name, product2.family, product2.description, isactive, currencyisocode, unitprice from pricebookentry where id = :pbe.id];
        
        system.debug('*** ldw testCreateOpptyWithProduct pbe.product2.family ' + pbe.product2.family);
        system.debug('*** ldw testCreateOpptyWithProduct pbe.product2.name ' + pbe.product2.name);
        system.debug('*** ldw testCreateOpptyWithProduct pbe.product2.description ' + pbe.product2.description);
        
        OpportunityLineItem oli = new OpportunityLineItem();
        oli.opportunityId = o.id;
        oli.PricebookEntryId = pbe.id;
        oli.Quantity = 1;
        oli.Revenue_Type__c = 'Other';
        oli.UnitPrice = 100.00;
        insert oli;
    
        return o;        
    }
       
}