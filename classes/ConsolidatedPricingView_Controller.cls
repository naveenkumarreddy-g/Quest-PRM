public class ConsolidatedPricingView_Controller {
    
    static final String STANDARD_PRICEBOOK_NAME = 'Standard Price Book';
    
    Id productId {get;set;}
    Set<Id> optionsSkuSet {get;set;}
    Map<Id, SBQQ__ProductOption__c> productOptionMap {get;set;}
    Set<Id> pricebookIdsSet {get;set;}
    
    public Product2 productRecord {get;set;}
    public Boolean isPackProduct {get;set;}
    public List<ConsolidatedPrice> consolidatedPricesList {get;set;}
    
    public ConsolidatedPricingView_Controller(ApexPages.StandardController sc) {
        this.productId = sc.getId();
        
        getProductDetails();
        checkIsPackProductAndSortOptions();
        
        if(isPackProduct)
            parseOptionProducts();
    }
    
    void getProductDetails() {
        // Ram.Induri - Added filters - SBQQ__Selected__c= true  and SBQQ__Required__c = true
        // https://jira.labs.quest.com/browse/CRMEHMT-482
        // LDW 10/29/2021 BKFX-4085 not all components are marked as required, only selected.  Removing Required filter.
        productRecord = [SELECT Id, ProductCode, (SELECT Id, Pricebook2Id FROM PricebookEntries WHERE IsActive = true AND 
                                                  Pricebook2.Name != :STANDARD_PRICEBOOK_NAME AND Pricebook2.IsActive = true),
                         (SELECT Id, SBQQ__OptionalSKU__c, SBQQ__Quantity__c,SBQQ__Selected__c,
                          SBQQ__Required__c FROM SBQQ__Options__r WHERE SBQQ__Type__c = 'Component' 
                          and SBQQ__Selected__c= true )	//  and SBQQ__Required__c = true) 
                         FROM Product2 WHERE Id = :productId LIMIT 1];
    }
    
    void checkIsPackProductAndSortOptions() {
        isPackProduct = false;
        optionsSkuSet = new Set<Id>();
        pricebookIdsSet = new Set<Id>();
        
        // create map of options to calculate quantity later
        productOptionMap = new Map<Id, SBQQ__ProductOption__c>();
        
        for(SBQQ__ProductOption__c po : productRecord.SBQQ__Options__r) {
            isPackProduct = true;
            optionsSkuSet.add(po.SBQQ__OptionalSKU__c);
            productOptionMap.put(po.SBQQ__OptionalSKU__c, po);
        }
        
        // sort pricebooks assigned to this product
        for(PricebookEntry pbe : productRecord.PricebookEntries) {
            pricebookIdsSet.add(pbe.Pricebook2Id);
        }
    }
    
    void parseOptionProducts() {
        Map<String, ConsolidatedPrice> consolidatedPriceMap = new Map<String, ConsolidatedPrice>();
        List<Product2> optionProducts = getPriceEntriesForOptions();
        for(Product2 p : optionProducts) {
            for(PricebookEntry pbe : p.PricebookEntries) {
                if(consolidatedPriceMap.get(pbe.CurrencyIsoCode + pbe.Pricebook2.Id) == null)
                    consolidatedPriceMap.put(pbe.CurrencyIsoCode + pbe.Pricebook2.Id, new ConsolidatedPrice(pbe.CurrencyIsoCode));
                ConsolidatedPrice cp = consolidatedPriceMap.get(pbe.CurrencyIsoCode + pbe.Pricebook2.Id);
                cp.addPricebookEntry(pbe, productOptionMap.get(pbe.Product2.Id));
                consolidatedPriceMap.put(pbe.CurrencyIsoCode + pbe.Pricebook2.Id, cp);
            }
        }
        consolidatedPricesList = consolidatedPriceMap.values();
    }
    
    List<Product2> getPriceEntriesForOptions() {
        return [SELECT Id, (SELECT Id, CurrencyIsoCode, UnitPrice, Product2.Id, Product2.Name,Product2.Description,
                            Product2.ProductCode, Pricebook2.Id, Pricebook2.Name FROM PricebookEntries
                            WHERE IsActive = true AND Pricebook2.Id IN :pricebookIdsSet ORDER BY Pricebook2.Name) FROM Product2 WHERE Id IN :optionsSkuSet AND IsActive = true];
    }
    
    public class ConsolidatedPrice {
        public String currencyIso {get;set;}
        public Decimal total {get;set;}
        public List<ConsolidatedPriceEntry> entries {get;set;}
        public ConsolidatedPrice(String currencyIso) {
            this.currencyIso = currencyIso;
            total = 0;
            entries = new List<ConsolidatedPriceEntry>();
        }
        
        public void addPricebookEntry(PricebookEntry pbe, SBQQ__ProductOption__c po) {
            Decimal optionTotal = pbe.UnitPrice * (po.SBQQ__Quantity__c == null ? 1 : po.SBQQ__Quantity__c);
            total += optionTotal;
            entries.add(new ConsolidatedPriceEntry(pbe, optionTotal));
        }
    }
    
    public class ConsolidatedPriceEntry {
        public PricebookEntry pbe {get;set;}
        public Decimal total {get;set;}
        public ConsolidatedPriceEntry(PricebookEntry pbe, Decimal total) {
            this.pbe = pbe;
            this.total = total;
        }
    }
}