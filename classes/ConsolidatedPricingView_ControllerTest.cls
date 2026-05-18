@isTest
public class ConsolidatedPricingView_ControllerTest {

    @isTest
    static void testConstructor() {
        Product2 testProduct = new Product2(Name='Test');
        insert testProduct;
        Product2 testOptionSku = new Product2(Name='Option', IsActive = true);
        insert testOptionSku;
        SBQQ__ProductOption__c testOption = new SBQQ__ProductOption__c(SBQQ__Number__c = 1, SBQQ__Type__c = 'Component', SBQQ__Selected__c= true ,SBQQ__Required__c = true,SBQQ__ConfiguredSKU__c = testProduct.Id, SBQQ__OptionalSKU__c = testOptionSku.Id);
        insert testOption;
        
        Pricebook2 testPricebook = new Pricebook2(Name = 'testPricebook', IsActive = true);
        insert testPricebook;
		
		List<PricebookEntry> standardPbEntries = new List<PricebookEntry>();
		List<PricebookEntry> testPbEntries = new List<PricebookEntry>();
        standardPbEntries.add(new PricebookEntry(CurrencyIsoCode = 'USD', UnitPrice = 1, Product2Id = testProduct.Id, Pricebook2Id = Test.getStandardPricebookId(), IsActive = true));
        standardPbEntries.add(new PricebookEntry(CurrencyIsoCode = 'USD', UnitPrice = 1, Product2Id = testOptionSku.Id, Pricebook2Id = Test.getStandardPricebookId(), IsActive = true));
        testPbEntries.add(new PricebookEntry(CurrencyIsoCode = 'USD', UnitPrice = 1, Product2Id = testProduct.Id, Pricebook2Id = testPricebook.Id, IsActive = true));
        testPbEntries.add(new PricebookEntry(CurrencyIsoCode = 'USD', UnitPrice = 10, Product2Id = testOptionSku.Id, Pricebook2Id = testPricebook.Id, IsActive = true));
        insert standardPbEntries;
		insert testPbEntries;

        Test.startTest();
        ConsolidatedPricingView_Controller testController = new ConsolidatedPricingView_Controller(new ApexPages.StandardController(testProduct));
        Test.stopTest();
        
        System.assertEquals(10, testController.consolidatedPricesList[0].Total);
    }


}