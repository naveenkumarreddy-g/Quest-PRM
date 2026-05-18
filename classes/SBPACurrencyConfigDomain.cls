public class SBPACurrencyConfigDomain {
    
    public static Map<String, object> getCurrencyConversionRule(List<Currency_Rate_Entry__c> currencyList, String targetPriceBookId) {
		Map<String, object> currConverterMap = null;
        for (Currency_Rate_Entry__c currencyEntry : currencyList) {
            String priceBookId = currencyEntry.Price_Book__r.Id;
            system.debug('priceBookId'+priceBookId);
            system.debug('priceBookId'+currencyEntry.Price_Book__r.Id);
            if (priceBookId.equalsIgnoreCase(targetPriceBookId)) {
                currConverterMap = new Map<String, Object>();
                currConverterMap.put('currencyRateEntryId', currencyEntry.Id);
                currConverterMap.put('internationalUplift', currencyEntry.Currency_Rate__r.international_uplift__c);
                currConverterMap.put('targetCurrencyCode', currencyEntry.Currency_Rate__r.target_currency_code__c);
                currConverterMap.put('conversionRate', currencyEntry.Currency_Rate__r.Conversion_Rate__c);
                currConverterMap.put('priceBookName', currencyEntry.Price_Book__r.Name);
                currConverterMap.put('priceBookId', currencyEntry.Price_Book__r.Id);
                currConverterMap.put('currencyConfigId', currencyEntry.Currency_Rate__r.Id);
                break;
            }           
        }
        return currConverterMap;
    }

}