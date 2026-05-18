public class SBPAExclusionConfigDomain {
    
    public static List<Map<String, object>> getExclusionRule(List<Price_Exclusion_Entry__c> priceExclusionConfigList, String targetPriceBookId) {
		List<Map<String, object>> selectedPriceExclusionConfigList = new List<Map<String, object>>();
        for (Price_Exclusion_Entry__c priceExclusionConfig : priceExclusionConfigList) {
            String priceBookId = priceExclusionConfig.Price_List__r.Id;
            //System.debug('Price book id for the rule ' + priceBookId + ', target price book id ' + targetPriceBookId);
            if (priceBookId.equalsIgnoreCase(targetPriceBookId)) {
                Map<String, Object> priceExclusionConfigMap = new Map<String, Object>();
                priceExclusionConfigMap.put('customRule', priceExclusionConfig.Price_Exclusion_Rule__r.custom_rule__c);
                priceExclusionConfigMap.put('customRuleValue', priceExclusionConfig.Price_Exclusion_Rule__r.custom_rule_value__c);
                priceExclusionConfigMap.put('productAttribute', priceExclusionConfig.Price_Exclusion_Rule__r.product_attribute__c);
                priceExclusionConfigMap.put('attributeValue', priceExclusionConfig.Price_Exclusion_Rule__r.value__c);
                priceExclusionConfigMap.put('rank', priceExclusionConfig.Price_Exclusion_Rule__r.rank__c);
                priceExclusionConfigMap.put('priceBookName', priceExclusionConfig.Price_List__r.Name);
                priceExclusionConfigMap.put('priceBookId', priceExclusionConfig.Price_List__r.Id);
                priceExclusionConfigMap.put('priceExclusionConfigId', priceExclusionConfig.Price_Exclusion_Rule__r.Id);
                selectedPriceExclusionConfigList.add(priceExclusionConfigMap);
            }           
        }
        return selectedPriceExclusionConfigList;
    }


     public static List<Map<String, object>> getProductExclusionRules(List<Price_Exclusion_Entry__c> priceExclusionConfigList, String targetPriceBookId, Product2 product) {
		List<Map<String, object>> selectedPriceExclusionConfigList = new List<Map<String, object>>();
        for (Price_Exclusion_Entry__c priceExclusionConfig : priceExclusionConfigList) {
            String priceBookId = priceExclusionConfig.Price_List__r.Id;
            if (String.isNotBlank(priceBookId) && priceBookId.equalsIgnoreCase(targetPriceBookId)) {
                
                String productAttribute = priceExclusionConfig.Price_Exclusion_Rule__r.product_attribute__c;
              	if (String.isBlank(productAttribute))
                    productAttribute = '';
                
                String productAttributeValue = priceExclusionConfig.Price_Exclusion_Rule__r.value__c;
                if (String.isBlank(productAttributeValue))
                    productAttributeValue = '';
                
                String customRule = priceExclusionConfig.Price_Exclusion_Rule__r.custom_rule__c;
                if (String.isBlank(customRule))
                    customRule = '';

                String customRuleValue = priceExclusionConfig.Price_Exclusion_Rule__r.custom_rule_value__c;
                if (String.isBlank(customRuleValue))
                    customRuleValue = '';
                
                Boolean isPriceRuleApplicable = false;

				isPriceRuleApplicable = SBPAExclusionConfigDomain.checkIfExclusionRuleApplicable(productAttribute, productAttributeValue, customRule, customRuleValue, product);                  
                
                if (isPriceRuleApplicable) {
                    Map<String, Object> priceExclusionConfigMap = new Map<String, Object>();          
	                priceExclusionConfigMap.put('productAttribute', productAttribute);
    	            priceExclusionConfigMap.put('attributeValue', productAttributeValue);
                    priceExclusionConfigMap.put('customRule', customRule);
                    priceExclusionConfigMap.put('customRuleValue', customRuleValue);
                    
                    priceExclusionConfigMap.put('rank', priceExclusionConfig.Price_Exclusion_Rule__r.rank__c);
                    priceExclusionConfigMap.put('priceBookName', priceExclusionConfig.Price_List__r.Name);
                    priceExclusionConfigMap.put('priceBookId', priceExclusionConfig.Price_List__r.Id);
                    priceExclusionConfigMap.put('priceExclusionConfigId', priceExclusionConfig.Price_Exclusion_Rule__r.Id);
                    selectedPriceExclusionConfigList.add(priceExclusionConfigMap);
                }
            }           
        }
        return selectedPriceExclusionConfigList;
    }
    
    public static Boolean checkIfvalueMatchesForPicklist(String value, String userSelectedValue, String fieldName){
        if (!String.isBlank(value)) {
            List<Map<String, String>> productFamilies =  SBPriceBookConfigurationCX.getPickListValueAndLabels('Product2', fieldName);
            String apiLabel = '';
            for(Map<String, String> productFamilyMap: productFamilies){
                if(productFamilyMap.get('value').equalsIgnoreCase(value)){
                    apiLabel = productFamilyMap.get('label');
                }
            }
            if (value.equalsIgnoreCase(userSelectedValue) || (String.isNotBlank(apiLabel) && apiLabel.equalsIgnoreCase(userSelectedValue))) {
                return true;
            }
        }
        return false;
    }
    
    public static Boolean checkIfExclusionRuleApplicable(String productAttribute, String productAttributeValue, String customRule, 
                                                     String customRuleValue, Product2 product) {
        Boolean isExclusionRuleApplicable = false;
        if (productAttribute.equalsIgnoreCase('PRODUCT FAMILY')) {
            if(checkIfvalueMatchesForPicklist(product.Product_Family__c, productAttributeValue, 'Product_Family__c')){
                isExclusionRuleApplicable = true;
            }
        }else if (productAttribute.equalsIgnoreCase('FAMILY')) {
            if(checkIfvalueMatchesForPicklist(product.Family, productAttributeValue, 'Family')){
                isExclusionRuleApplicable = true;
            }
        }
        else if (productAttribute.equalsIgnoreCase('PRODUCT GROUP')) {
            String productGroup = product.Product_Group__c;
            if (!String.isBlank(productGroup)) {
                if (productGroup.equalsIgnoreCase(productAttributeValue)) {
                    isExclusionRuleApplicable = true;
                }
            }            
        }
        else if (productAttribute.equalsIgnoreCase('PRODUCT SKU')) {
            String sku = product.ProductCode;
            if (!String.isBlank(sku)) {
                if (sku.equalsIgnoreCase(productAttributeValue)) {
                    isExclusionRuleApplicable = true;
                }
            }            
        }
        else if (productAttribute.equalsIgnoreCase('PRODUCT INTEREST')) {
            String productInterest = product.Product_Interest__c;
            if (!String.isBlank(productInterest)) {
                if (productInterest.equalsIgnoreCase(productAttributeValue)) {
                    isExclusionRuleApplicable = true;
                }
            }            
        }
        else if (productAttribute.equalsIgnoreCase('PRODUCT DESCRIPTION')) {
            String productDescription = product.Description;
            if (!String.isBlank(productDescription)) {
                if (productDescription.containsIgnoreCase(productAttributeValue)) {
                    isExclusionRuleApplicable = true;
                }
            }
        }                                                 
        else if (productAttribute.equalsIgnoreCase('ENTIRE PRICELIST')) {
            isExclusionRuleApplicable = true;
        }
        else if (productAttribute.equalsIgnoreCase('SOLUTION AREA')) {
            String productSolutionArea = product.Solution_Area__c;
            if(String.isBlank(productSolutionArea)){
                productSolutionArea = product.Product_Solution_Area__c;
            }
            if (!String.isBlank(productSolutionArea)) {
                if (productSolutionArea.equalsIgnoreCase(productAttributeValue)) {
                    isExclusionRuleApplicable = true;
                }
            }
        }
        /*
         * SELECT Id, IsActive, Product_Family__c, Family, Level2_Name__c, Product_Group__c, ProductCode, 
         * Product_Interest__c, Level3_Name__c, Business_Unit__c, Product_Business_Unit__c, Product_Class__c, 
         * Product_Division__c, Product_Hierarchy__r.Id, Product_Hierarchy__r.Name 
         * FROM PRODUCT2 
         * Where Product_Family__c like '%TOAD%' LIMIT 10
         * 
         */                                                 
                                                         
        
        return isExclusionRuleApplicable;            
    }   

}