@isTest(seeALLData= False)
public class Export_CPQQuoteLineItems_Controller_Test{
    @testSetup
    static void setup(){
        Account acc = createAccount();
        Contact con = createContact(acc.Id);
        Opportunity opp = createOpportunity(acc.Id);
        Pricebook2 pbMaster = new Pricebook2(name = 'Master', CurrencyIsoCode = 'USD', isActive = True, hidden__c = true);
        insert pbMaster;
        
        
    }
    public static Account createAccount(){
        country__c usa = new country__c(name = 'United States', active__c = true);
        insert usa;
        state__c oklahoma = new state__c(name = 'Oklahoma', val__c = 'OK', country__c = usa.id);
        insert oklahoma;
        
        Account acc = new Account(
            Name = 'TEST_ACCOUNT_NAME',
            City__c = 'Aliso Viejo',
            Phone = '235-345-4564',
            Zip_Postal_Code__c = '75043',
            Siebel_Row_Id__c = '1-AX4BC4',
            State__c = oklahoma.Id,
            Country__c = usa.Id,
            billingcountry = usa.name,
            billingstate = oklahoma.name
        );
        insert acc;
        return acc;
    }
    public static Contact createContact(Id accountId){
        Contact con = new Contact(
            FirstName = 'TEST_CONTACT_NAME',
            LastName = 'contact',
            AccountId = accountId
        );
        insert con;
        return con;
    }
    public static Opportunity createOpportunity(Id accountId){
        Opportunity opp = new Opportunity(
            Name = 'TEST_OPP_NAME',
            StageName = '01 - Prospecting',
            CloseDate = date.today(),
            ForecastCategoryName = 'Pipeline',
            AccountId = accountId,
            Competitor_Status__c='No Competition'
        );
        OpportunityTriggerHandler.skipTriggerProcessing = true;
        insert opp;
        return opp;
    }
    public static Product2 createProduct(){
        Product2 product = new Product2(
            Name='TEST_PROD_NAME',
            ProductCode = 'Billing Base Product '+'USD',
            family='License',
            CurrencyIsoCode = 'USD',//Use always usd
            IsActive = true,
            Start_Date__c = date.newInstance(1900, 1, 1),
            Start_of_Support__c   = date.newInstance(1900, 1, 1),
            End_Date__c = date.newInstance(2199, 1, 1),
            End_of_Support__c = date.newInstance(2199, 1, 1),
            Product_Business_Unit__c = 'Data Protection and Unified Endpoint Management',
            Product_Solution_Area__c = 'Data Protection',
            Product_Family__c = 'Rapid Recovery',
            Product_Interest__c = 'AppAssure',
            SBQQ__ChargeType__c = 'Usage',
            Tenant_Group__c = 'testgroup'
        );
        Product2TriggerHandler.triggerEnabled=False;
        insert product;
        PriceBook2 pb = [Select Id, name From PriceBook2 where Name = 'Master' and CurrencyIsoCode = 'USD' Limit 1];
        
        PricebookEntry customPriceBookEntry = new PricebookEntry(
            Pricebook2Id = pb.Id,
            Product2Id = product.Id,
            UnitPrice = 100.00,
            UseStandardPrice = false,
            CurrencyIsoCode = 'USD',
            IsActive = true
        );
        insert customPriceBookEntry;
        
        return product;
    }
    
    public static SBQQ__Quote__c createQuote(Id accountId, Id opportunityId, Id contactId){
        SBQQ__Quote__c q = new SBQQ__Quote__c (
            SBQQ__PricebookId__c =  Test.getStandardPricebookId(),
            SBQQ__Primary__c = true,
            SBQQ__Type__c = 'Quote',
            SBQQ__Account__c = accountId,
            SBQQ__Opportunity2__c= opportunityId,
            Bill_To_Account__c=accountId,
            Ship_To_Account__c=accountId,
            Business_Unit__c = 'Quest',
            Active__c=true,
            CurrencyIsoCode = 'USD',
            Effective_Through_End_Date__c = System.today().addDays(60),
            Q2C_Created__c = true,
            Quote_Source__c = 'Direct',
            Document_Type__c='Standard',
            SBQQ__StartDate__c = Date.today(),
            SBQQ__EndDate__c = date.today().addDays(180),
            SBQQ__PrimaryContact__c = contactId,
            SBQQ__Status__c = 'Draft',
            Bill_To_Contact__c = contactId,
            Ship_To_Contact__c = contactId,
            End_User_Account__c = accountId,
            End_User_Contact__c = contactId
        );
        insert q;
        return q;
    }
    public static SBQQ__QuoteLine__c createQuoteLine(Id quoteId, Id productId){
        SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c(
            sbqq__quote__c = quoteId,
            SBQQ__Product__c = productId,
            SBQQ__Quantity__c = 1,
            Delivery_Method2__c='Electronic',
            SBQQ__StartDate__c = Date.today(),
            SBQQ__EndDate__c = date.today().addDays(180),
            SBQQ__Description__c = 'Test Product',
            Default_Delivery_Method2__c = 'Electronic',
            SBQQ__Number__c = 1,
            Maintenance_Duration__c = 3,
            Output_List_Price__c = 100.00,
            Discount_for_Template__c = '10%',
            Output_Net_Price__c = 100.00,
            Extended_Total_for_Output__c = 120.00,
            CurrencyIsoCode = 'USD'
        );
        insert ql;
        return ql;
    }
    
    
    static testMethod void testcreate(){
        Account testAcc = [SELECT Id FROM Account LIMIT 1];
        Contact testCon = [SELECT Id FROM Contact WHERE AccountId = :testAcc.Id LIMIT 1];
        Opportunity testOpp = [SELECT Id FROM Opportunity WHERE AccountId = :testAcc.Id LIMIT 1];
        // Create a Quote using the queried data
        SBQQ__Quote__c cpq = createQuote(testAcc.Id, testOpp.Id, testCon.Id);
		String quoteId = cpq.Id;     
        Test.startTest();
        PageReference testPage = Page.ExportCPQQuoteLineItems;
        testPage.getParameters().put('id',cpq.id);
        Test.setCurrentPage(testPage);
        ApexPages.StandardController sc = new ApexPages.StandardController(cpq);
        Export_CPQQuoteLineItems_Controller controller=new Export_CPQQuoteLineItems_Controller(sc);
        controller.QuoteId = quoteId;        
        Test.stopTest();
    }
}