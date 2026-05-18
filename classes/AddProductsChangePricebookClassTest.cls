@isTest
public class AddProductsChangePricebookClassTest {
    @testSetup
    static void setupTestData() {
        // Create Users and Accounts
        User u = TestGenerateData.createUser();
        Account testAcc1 = TestGenerateData.createAccount();
        Account testAcc2 = TestGenerateData.createAccount();
        Account testAcc3 = TestGenerateData.createAccount();

        Id pricebookId = Test.getStandardPricebookId();       
        // Create Pricebook2 (Standard Pricebook is already active by default)
        Pricebook2 customPricebook = new Pricebook2(Name = 'Custom Pricebook', IsActive = true);
        insert customPricebook;
        Pricebook2 customPricebook1 = new Pricebook2(Name = 'Custom Pricebook1', IsActive = true);
        insert customPricebook1;
        Pricebook2 customPricebook2 = new Pricebook2(Name = 'Custom Pricebook2', IsActive = true);
        insert customPricebook2;
        
        // Create Product2
        Product2 testProduct = new Product2(Name = 'Test Product', IsActive = true, Family = 'License', Description = 'Test Product');
        insert testProduct;
        
        // Create PricebookEntries for the Product2
        List<PricebookEntry> pricebookEntries = new List<PricebookEntry>{
            new PricebookEntry(Pricebook2Id = Test.getStandardPricebookId(), Product2Id = testProduct.Id, CurrencyIsoCode = 'USD', UnitPrice = 100, IsActive = true),
            new PricebookEntry(Pricebook2Id = customPricebook.Id, Product2Id = testProduct.Id, CurrencyIsoCode = 'USD', UnitPrice = 100, IsActive = true)
        };
        insert pricebookEntries;
        
        // Create Opportunities and their OpportunityLineItems
        Opportunity testOpp1 = TestGenerateData.createOpportunity(testAcc1.Id);
        Opportunity testOpp2 = TestGenerateData.createOpportunity(testAcc2.Id);
        Opportunity testOpp3 = TestGenerateData.createOpportunity(testAcc3.Id);
        
        testOpp1.Type = 'License';
        testOpp1.CurrencyIsoCode = 'USD';
        testOpp1.Pricebook2Id = pricebookId;
        update testOpp1;
        
        testOpp2.Type = 'License';
        testOpp2.CurrencyIsoCode = 'USD';
        testOpp2.Pricebook2Id = customPricebook.Id;
        update testOpp2;

        testOpp3.Type = 'License';
        testOpp3.CurrencyIsoCode = 'USD';
        update testOpp3;
        
        List<OpportunityLineItem> opportunityLineItems = new List<OpportunityLineItem>{
            new OpportunityLineItem(OpportunityId = testOpp1.Id, PriceBookEntryId = pricebookEntries[0].Id, Quantity = 1, UnitPrice = 100),
            new OpportunityLineItem(OpportunityId = testOpp2.Id, PriceBookEntryId = pricebookEntries[1].Id, Quantity = 1, UnitPrice = 100)
        };
        insert opportunityLineItems;
    }
    
    @isTest
    static void testAddProductsChangePricebookClass() {
        // Query necessary data for testing
        List<Opportunity> opportunityList = [SELECT Id, Name, CloseDate, CurrencyIsoCode, AccountId, Type, StageName, Pricebook2Id FROM Opportunity where Pricebook2Id != Null LIMIT 10];
        List<Opportunity> opportunityEmptyPriceBookList = [SELECT Id, Name, CloseDate, CurrencyIsoCode, AccountId, Type, StageName, Pricebook2Id FROM Opportunity where Pricebook2Id = Null LIMIT 1];
        List<Pricebook2> customPricebookList = [SELECT Id FROM Pricebook2 WHERE Name Like '%Custom Pricebook%' LIMIT 3];
        List<PricebookEntry> pricebookEntries = [SELECT Id, Pricebook2Id, Product2Id, CurrencyIsoCode, UnitPrice, IsActive FROM PricebookEntry WHERE Pricebook2Id IN :new List<Id>{Test.getStandardPricebookId(), customPricebookList[0].Id} LIMIT 2];
        
        // Start test context
        Test.startTest();
        
        ApexPages.StandardController controller1 = new ApexPages.StandardController(opportunityList[0]);
        AddProductsChangePricebookClass addProductsChangePricebook1 = new AddProductsChangePricebookClass(controller1);
        for(Pricebook2 customPricebook : customPricebookList){
        // Test with the first Opportunity
        setupAddProductsChangePricebook(addProductsChangePricebook1, customPricebook, pricebookEntries, 0);
        }
        ApexPages.StandardController controller2 = new ApexPages.StandardController(opportunityEmptyPriceBookList[0]);
        AddProductsChangePricebookClass addProductsChangePricebook2 = new AddProductsChangePricebookClass(controller2);
        for(Pricebook2 customPricebook : customPricebookList){
        // Test with the second Opportunity
        setupAddProductsChangePricebook(addProductsChangePricebook2, customPricebook, pricebookEntries, 1);
        }
        // Call methods for testing
        addProductsChangePricebook1.productchange();
        addProductsChangePricebook1.Pbchangedeleteproducts();
        addProductsChangePricebook1.addToShoppingCart();
        addProductsChangePricebook1.addnewToShoppingCart();
        addProductsChangePricebook1.removeFromShoppingCart();
        addProductsChangePricebook1.getpbiesoptions();
        addProductsChangePricebook1.getCountriesOptions();
        addProductsChangePricebook1.actionchain();
        
        // Simulate saving and canceling the changes
        addProductsChangePricebook1.onSave();
        addProductsChangePricebook1.onCancel();
        
        // Stop the test context
        Test.stopTest();
        
        // Assert that the OpportunityLineItems have been updated with the correct PricebookEntry and UnitPrice
        List<OpportunityLineItem> oliList = [SELECT PriceBookEntryId, UnitPrice, OpportunityId FROM OpportunityLineItem WHERE OpportunityId IN :new List<Id>{opportunityList[0].Id, opportunityList[1].Id}];
        for (OpportunityLineItem oli : oliList) {
            if (oli.OpportunityId == opportunityList[0].Id) {
                System.assertEquals(pricebookEntries[0].Id, oli.PriceBookEntryId, 'PricebookEntry on OpportunityLineItem 1 should be correct');
                System.assertEquals(100, oli.UnitPrice, 'UnitPrice on OpportunityLineItem 1 should be 100');
            } else if (oli.OpportunityId == opportunityList[1].Id) {
                System.assertEquals(pricebookEntries[1].Id, oli.PriceBookEntryId, 'PricebookEntry on OpportunityLineItem 2 should be correct');
                System.assertEquals(100, oli.UnitPrice, 'UnitPrice on OpportunityLineItem 2 should be 100');
            }
        }
    }

    // Helper method to set up the AddProductsChangePricebookClass instance
    static void setupAddProductsChangePricebook(AddProductsChangePricebookClass addProductsChangePricebook, Pricebook2 customPricebook, List<PricebookEntry> pricebookEntries, Integer rowIndex) {
        addProductsChangePricebook.selectedpricebook = customPricebook.Id;
        addProductsChangePricebook.selectedCountry2 = 'License';
        addProductsChangePricebook.toSelect = pricebookEntries[rowIndex].Id;
        addProductsChangePricebook.rowIndex = rowIndex + 1;  // 1-based index
        addProductsChangePricebook.rownumber1 = rowIndex + 1; // 1-based index
    }
}