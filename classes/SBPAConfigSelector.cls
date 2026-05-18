public class SBPAConfigSelector {
    
    public static List<Currency_Rate_Entry__c> getCurrencyConfigurations(String effectiveDate) {
        String cSoql = 'SELECT Id, Currency_Rate__r.Id, Currency_Rate__r.isActive__c, Currency_Rate__r.effective_start_date__c, Currency_Rate__r.effective_end_date__c, ';
        cSoql += 'Currency_Rate__r.international_uplift__c, Currency_Rate__r.source_currency_code__c, Currency_Rate__r.target_currency_code__c, ';
        cSoql += 'Currency_Rate__r.Conversion_Rate__c, Price_Book__r.Name, Price_Book__r.Id ';
        cSoql += 'FROM Currency_Rate_Entry__c ';
        cSoql += 'WHERE Currency_Rate__r.isActive__c = true AND Currency_Rate__r.effective_start_date__c <= ' + effectiveDate;
        cSoql += ' AND Currency_Rate__r.effective_end_date__c >= ' + effectiveDate;
        cSoql += ' ORDER BY Price_Book__r.Name';
        
        List<Currency_Rate_Entry__c> currencyList = Database.query(cSoql);
        return currencyList;
    }

    public static List<Price_Copy_Entry__c> getPriceRuleConfigurations(String effectiveDate) {
        String prSoql = 'SELECT Id, Price_Copy_Rule__r.Id, Price_Copy_Rule__r.isActive__c, Price_Copy_Rule__r.effective_start_date__c, Price_Copy_Rule__r.effective_end_date__c, ';
        prSoql += 'Price_Copy_Rule__r.custom_rule__c, Price_Copy_Rule__r.custom_rule_value__c, Price_Copy_Rule__r.product_attribute__c,   ';
        prSoql += 'Price_Copy_Rule__r.value__c, Price_Copy_Rule__r.discount_uplift__c, Price_Copy_Rule__r.discount_operator__c, ';
        prSoql += 'Price_Copy_Rule__r.discount_type__c, Price_Copy_Rule__r.rank__c, Price_List__r.Id, Price_List__r.Name,';
        prSoql += 'Price_Copy_Rule__r.Product_Attribute_Condition__c, Price_Copy_Rule__r.Product_Attribute_2__c, Price_Copy_Rule__r.Product_Value_2__c,';
        prSoql += 'Price_Copy_Rule__r.Product_Attribute_3__c, Price_Copy_Rule__r.Product_Value_3__c ';
        prSoql += 'FROM Price_Copy_Entry__c ';
        prSoql += 'WHERE Price_Copy_Rule__r.isActive__c = true AND Price_Copy_Rule__r.effective_start_date__c <= ' + effectiveDate;
        prSoql += ' AND Price_Copy_Rule__r.effective_end_date__c >= ' + effectiveDate;
        prSoql += ' ORDER BY Price_List__r.Name, Price_Copy_Rule__r.rank__c';
        
        List<Price_Copy_Entry__c> priceRuleList = Database.query(prSoql);
        return priceRuleList;
    }

    
  	public static List<Price_Exclusion_Entry__c> getPriceExclusionConfigurations(String effectiveDate) {
        String prSoql = 'SELECT Id, Price_Exclusion_Rule__r.Id, Price_Exclusion_Rule__r.isActive__c, Price_Exclusion_Rule__r.effective_start_date__c, Price_Exclusion_Rule__r.effective_end_date__c, ';
        prSoql += 'Price_Exclusion_Rule__r.custom_rule__c, Price_Exclusion_Rule__r.custom_rule_value__c, Price_Exclusion_Rule__r.product_attribute__c,   ';
        prSoql += 'Price_Exclusion_Rule__r.value__c, ';
        prSoql += 'Price_Exclusion_Rule__r.rank__c, Price_List__r.Id, Price_List__r.Name  ';
        prSoql += 'FROM Price_Exclusion_Entry__c ';
        prSoql += 'WHERE Price_Exclusion_Rule__r.isActive__c = true AND Price_Exclusion_Rule__r.effective_start_date__c <= ' + effectiveDate;
        prSoql += ' AND Price_Exclusion_Rule__r.effective_end_date__c >= ' + effectiveDate;
        prSoql += ' ORDER BY Price_List__r.Name, Price_Exclusion_Rule__r.rank__c';
        
        List<Price_Exclusion_Entry__c> priceExclusionConfigList = Database.query(prSoql);
        return priceExclusionConfigList;
    }


}