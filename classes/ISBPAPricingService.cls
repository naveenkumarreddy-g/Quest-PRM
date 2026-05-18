global interface ISBPAPricingService {
    
    Decimal getPrice(Decimal currentPrice, String sourcePriceBookId, String targetPriceBookId, 
                     String productId, String effectiveDate, String priceCopyRuleId, String priceCopyEntryId);

}