public class SBPAPriceRuleConfigDomain {
    
    public class ProductAttributeAndValue{
        public String productAttribute{set; get;}
        public String productAttributeValue{set; get;}
        
        public ProductAttributeAndValue(String productAttribute, String productAttributeValue){
            this.productAttribute = productAttribute;
            this.productAttributeValue = productAttributeValue;
        }
    }

     public static List<Map<String, object>> getProductPriceRule(List<Price_Copy_Entry__c> priceConfigList, String targetPriceBookId, Product2 product) {
		List<Map<String, object>> selectedPriceConfigList = new List<Map<String, object>>();
        for (Price_Copy_Entry__c priceRuleConfig : priceConfigList) {
            String priceBookId = priceRuleConfig.Price_List__r.Id;
            if (priceBookId != null && priceBookId.equalsIgnoreCase(targetPriceBookId)) {
                
                List<ProductAttributeAndValue> productAttributeNValues = new List<ProductAttributeAndValue>();
                String productAttributeCondition = priceRuleConfig.Price_Copy_Rule__r.Product_Attribute_Condition__c;
                if(String.isBlank(productAttributeCondition)){
                    productAttributeCondition = 'AND';
                }
                
                String productAttribute = priceRuleConfig.Price_Copy_Rule__r.product_attribute__c;
              	if (String.isBlank(productAttribute))
                    productAttribute = '';
                
                String productAttributeValue = priceRuleConfig.Price_Copy_Rule__r.value__c;
                if (String.isBlank(productAttributeValue))
                    productAttributeValue = '';
                
                String productAttribute2 = priceRuleConfig.Price_Copy_Rule__r.product_attribute_2__c;
              	if (String.isBlank(productAttribute2))
                    productAttribute2 = '';
                
                String productAttributeValue2 = priceRuleConfig.Price_Copy_Rule__r.product_value_2__c;
                if (String.isBlank(productAttributeValue2))
                    productAttributeValue2 = '';
                
                String productAttribute3 = priceRuleConfig.Price_Copy_Rule__r.product_attribute_3__c;
              	if (String.isBlank(productAttribute3))
                    productAttribute3 = '';
                
                String productAttributeValue3 = priceRuleConfig.Price_Copy_Rule__r.product_value_3__c;
                if (String.isBlank(productAttributeValue3))
                    productAttributeValue3 = '';
                
                if(String.isNotBlank(productAttribute)){
                    productAttributeNValues.add(new ProductAttributeAndValue(productAttribute, productAttributeValue));
                }
                if(String.isNotBlank(productAttribute2)){
                	productAttributeNValues.add(new ProductAttributeAndValue(productAttribute2, productAttributeValue2));
                }
                if(String.isNotBlank(productAttribute3)){
                	productAttributeNValues.add(new ProductAttributeAndValue(productAttribute3, productAttributeValue3));
                }
                
                String customRule = priceRuleConfig.Price_Copy_Rule__r.custom_rule__c;
                if (String.isBlank(customRule))
                    customRule = '';

                String customRuleValue = priceRuleConfig.Price_Copy_Rule__r.custom_rule_value__c;
                if (String.isBlank(customRuleValue))
                    customRuleValue = '';
                
                Boolean isPriceRuleApplicable = false;

				isPriceRuleApplicable = SBPAPriceRuleConfigDomain.checkIfPriceRuleApplicable(productAttributeNValues, productAttributeCondition, customRule, customRuleValue, product);                  
                
                if (isPriceRuleApplicable) {
                    Map<String, Object> priceRuleConfigMap = new Map<String, Object>();          
	                priceRuleConfigMap.put('productAttribute', productAttribute);
    	            priceRuleConfigMap.put('attributeValue', productAttributeValue);
                    priceRuleConfigMap.put('productAttribute2', productAttribute2);
    	            priceRuleConfigMap.put('attributeValue2', productAttributeValue2);
                    priceRuleConfigMap.put('productAttribute3', productAttribute3);
    	            priceRuleConfigMap.put('attributeValue3', productAttributeValue3);       
	                priceRuleConfigMap.put('productAttributeCondition', productAttributeCondition);
                    priceRuleConfigMap.put('customRule', customRule);
                    priceRuleConfigMap.put('customRuleValue', customRuleValue);
                    
                    priceRuleConfigMap.put('discountUplift', priceRuleConfig.Price_Copy_Rule__r.discount_uplift__c);
                    priceRuleConfigMap.put('discountOperator', priceRuleConfig.Price_Copy_Rule__r.discount_operator__c);
	                priceRuleConfigMap.put('discountType', priceRuleConfig.Price_Copy_Rule__r.discount_type__c);
    
                    priceRuleConfigMap.put('rank', priceRuleConfig.Price_Copy_Rule__r.rank__c);
                    priceRuleConfigMap.put('priceBookName', priceRuleConfig.Price_List__r.Name);
                    priceRuleConfigMap.put('priceBookId', priceRuleConfig.Price_List__r.Id);
                    priceRuleConfigMap.put('priceRuleConfigId', priceRuleConfig.Price_Copy_Rule__r.Id);
                	priceRuleConfigMap.put('priceCopyEntryId', priceRuleConfig.Id);
                    selectedPriceConfigList.add(priceRuleConfigMap);
                }
            }           
        }
        return selectedPriceConfigList;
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
    
    public static Boolean checkIfPriceRuleApplicable(List<ProductAttributeAndValue> productAttributeNValues, String productAttributeCondition, String customRule, 
                                                     String customRuleValue, Product2 product) {
        Boolean isPriceRuleApplicable = null;
        
        for(ProductAttributeAndValue pav: productAttributeNValues){
            Boolean isLocalPriceRuleApplicable = false;
            String productAttribute = pav.productAttribute;
            String productAttributeValue = pav.productAttributeValue;
            if (productAttribute.equalsIgnoreCase('PRODUCT FAMILY')) {
                if(checkIfvalueMatchesForPicklist(product.Product_Family__c, productAttributeValue, 'Product_Family__c')){
                    isLocalPriceRuleApplicable = true;
                }
            }else if (productAttribute.equalsIgnoreCase('FAMILY')) {
                if(checkIfvalueMatchesForPicklist(product.Family, productAttributeValue, 'Family')){
                    isLocalPriceRuleApplicable = true;
                }
            }
            else if (productAttribute.equalsIgnoreCase('PRODUCT GROUP')) {
                String productGroup = product.Product_Group__c;
                if (!String.isBlank(productGroup)) {
                    if (productGroup.equalsIgnoreCase(productAttributeValue)) {
                        isLocalPriceRuleApplicable = true;
                    }
                }            
            }
            else if (productAttribute.equalsIgnoreCase('PRODUCT SKU')) {
                String sku = product.ProductCode;
                if (!String.isBlank(sku)) {
                    if (sku.equalsIgnoreCase(productAttributeValue)) {
                        isLocalPriceRuleApplicable = true;
                    }
                }            
            }
            else if (productAttribute.equalsIgnoreCase('PRODUCT INTEREST')) {
                String productInterest = product.Product_Interest__c;
                if (!String.isBlank(productInterest)) {
                    if (productInterest.equalsIgnoreCase(productAttributeValue)) {
                        isLocalPriceRuleApplicable = true;
                    }
                }            
            }
            else if (productAttribute.equalsIgnoreCase('PRODUCT DESCRIPTION')) {
                String productDescription = product.Description;
                if (!String.isBlank(productDescription)) {
                    if (productDescription.containsIgnoreCase(productAttributeValue)) {
                        isLocalPriceRuleApplicable = true;
                    }
                }
            }else if (productAttribute.equalsIgnoreCase('PRODUCT BUSINESS UNIT')) {
                String productBusinessUnit = product.Product_Business_Unit__c;
                if(String.isBlank(productBusinessUnit)){
                    productBusinessUnit = product.Business_Unit__c;
                }
                if (!String.isBlank(productBusinessUnit)) {
                    if (productBusinessUnit.equalsIgnoreCase(productAttributeValue)) {
                        isLocalPriceRuleApplicable = true;
                    }
                }
            }else if (productAttribute.equalsIgnoreCase('SOLUTION AREA')) {
                String productSolutionArea = product.Solution_Area__c;
                if(String.isBlank(productSolutionArea)){
                    productSolutionArea = product.Product_Solution_Area__c;
                }
                if (!String.isBlank(productSolutionArea)) {
                    if (productSolutionArea.equalsIgnoreCase(productAttributeValue)) {
                        isLocalPriceRuleApplicable = true;
                    }
                }
            }
            else if (productAttribute.equalsIgnoreCase('ENTIRE PRICELIST')) {
                isLocalPriceRuleApplicable = true;
            }else if (productAttribute.equalsIgnoreCase('ALL INTL UPLIFT')) {
                isLocalPriceRuleApplicable = true;
            }       
            
            if(isPriceRuleApplicable == null){
                isPriceRuleApplicable = isLocalPriceRuleApplicable;
            }if(productAttributeCondition.equalsIgnoreCase('AND')){
                isPriceRuleApplicable = (isPriceRuleApplicable && isLocalPriceRuleApplicable);
            }else{
                isPriceRuleApplicable = (isPriceRuleApplicable || isLocalPriceRuleApplicable);
            }
        }                                                
        
        return isPriceRuleApplicable;            
    }    
}