public class SBDiscountTierPriceController {
    
    public List<SBQQ__DiscountTier__c> discountTiers{get;set;}
    public Decimal Listprice{get;set;}
    public product2 product{get;set;}
    public PricebookEntry productprice{get;set;}
    public SBDiscountTierPriceController(ApexPages.StandardController sc) {
        try{
            string productId     =  ApexPages.currentPage().getParameters().get('productId');
            string pricebookEntryId     =  ApexPages.currentPage().getParameters().get('pricebookEntryId');
            if(productId==null)
            {
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'No record found'));
            }
            product =[SELECT id,Name,SBQQ__DiscountSchedule__c,Minimum_Purchase_Quantity__c FROM product2 WHERE Id=:productId limit 1];
                            discountTiers = [SELECT Name,SBQQ__LowerBound__c,SBQQ__UpperBound__c,SBQQ__Discount__c,CurrencyIsoCode
                             FROM SBQQ__DiscountTier__c WHERE SBQQ__Schedule__c =:product.SBQQ__DiscountSchedule__c
                             ORDER BY SBQQ__LowerBound__c ASC];
            
            
            productprice =[SELECT id,UnitPrice,CurrencyIsoCode FROM PricebookEntry WHERE id=:pricebookEntryId];
            Listprice= productprice.UnitPrice;
        }
        catch(exception e)
        {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,'No record found'));           
        }
    }
    
    public List<SBDiscountTiersWrap> discountTiersWrapper = new List<SBDiscountTiersWrap>();
    
    public List<SBDiscountTiersWrap> getDiscounttierswrapper(){
        
        discountTiersWrapper = new List<SBDiscountTiersWrap>();
        if(discountTiers!=null){
            Integer counter = 0;
            Integer totalDiscountTears = discountTiers.size();
            Decimal minumumProductQuantitiy = product.Minimum_Purchase_Quantity__c;
            for(SBQQ__DiscountTier__c dsi:discountTiers)
            {
                SBDiscountTiersWrap eachdsi = new SBDiscountTiersWrap();
                eachdsi.TierName = dsi.Name;
                if(minumumProductQuantitiy != null){ 
                   	if(minumumProductQuantitiy > dsi.SBQQ__LowerBound__c &&  minumumProductQuantitiy < dsi.SBQQ__UpperBound__c){
                    	dsi.SBQQ__LowerBound__c = minumumProductQuantitiy;
                    }else if(minumumProductQuantitiy >= dsi.SBQQ__UpperBound__c){
                        continue;
                    }
                }
                eachdsi.Lower = dsi.SBQQ__LowerBound__c;
                if(totalDiscountTears == ++counter){
                    eachdsi.upper = dsi.SBQQ__UpperBound__c;
                }else{
                    eachdsi.upper = (dsi.SBQQ__UpperBound__c - 1);
                }
                
                eachdsi.PricePerTier = string.valueOf((Listprice *((100-dsi.SBQQ__Discount__c ))/100).setScale(2))+' '+productprice.get('CurrencyIsoCode');
                discountTiersWrapper.add(eachdsi);
                
            }
        }  
        return discountTiersWrapper;
    }
    
    public class SBDiscountTiersWrap{
        public string TierName {get; set;}
        public Decimal Lower {get; set;}
        public Decimal upper {get; set;}
        public string PricePerTier {get; set;}
    }
    
}