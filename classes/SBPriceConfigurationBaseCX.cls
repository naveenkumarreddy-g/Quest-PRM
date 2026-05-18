/**
 * @File Name          : SBPriceConfigurationBaseCX.cls
 * @Description        : 
 * @Author             : Docmation LLC
 * @Group              : 
 * @Created By   	   : Sathiya
 * @Created On   	   : 08/20/2020
 * @Modification Log   : 
 * Ver       Date            Author      		    Modification
* 1.0    08/20/2020   		Sathiya     			Initial Version
**/
public class SBPriceConfigurationBaseCX {
    PUBLIC STATIC FINAL STRING SB_OBJECTNAME_PRODUCT = 'Product2';
    PUBLIC STATIC FINAL STRING SB_FIELDNAME_PRODFAMILY = 'Product_Family__c';
    PUBLIC STATIC FINAL STRING SB_FIELDNAME_FAMILY = 'Family';
    PUBLIC STATIC FINAL STRING SB_FIELDNAME_PRODINTEREST = 'Product_Interest__c';
	@AuraEnabled
    public static Map<String, Object> validatePriceRule(String requestData){
        Map<String, Object> responseModel = new Map<String, Object>();
        return validatePriceRuleValueByAttribute(requestData, responseModel);
    }
    
    public static Boolean isValidPriceRule(String objectName, String fieldName, String value){
        List<String> values = SBPriceBookConfigurationCX.getPickListValue(objectName, fieldName);
        system.debug('values: ' + values);
        Boolean isValidLocal = compareDuplicateValue(values, value);
        if(!isValidLocal){
            String productFamily = value;
            List<Map<String, String>> productFamilies =  SBPriceBookConfigurationCX.getPickListValueAndLabels(objectName, fieldName);
            String apiLabel = '';
            for(Map<String, String> productFamilyMap: productFamilies){
                if(productFamilyMap.get('label').equalsIgnoreCase(productFamily)){
                    isValidLocal = true;
                }
            }
        }
        return isValidLocal;
    }
    
    public static Map<String, Object> validatePriceRuleValueByAttribute(String requestData, Map<String, Object> responseModel){
        try {
            Map<String, Object> requestModel = (Map<String, Object>) JSON.deserializeUntyped(requestData);
        	system.debug('requestData: ' + requestData);
        	system.debug('requestModel: ' + requestModel);
            List<String> values = new List<String>();
            switch on (String)requestModel.get('productAttribute'){
                when 'Product Family' {
                    responseModel.put('isValidate', isValidPriceRule(SB_OBJECTNAME_PRODUCT, SB_FIELDNAME_PRODFAMILY, (String)requestModel.get('value')));
                }
                when 'Family' {
                    responseModel.put('isValidate', isValidPriceRule(SB_OBJECTNAME_PRODUCT, SB_FIELDNAME_FAMILY, (String)requestModel.get('value')));
                }
                when 'Product Group' {
                    responseModel.put('isValidate', SBPriceConfigurationBaseCX.getProducts((String)requestModel.get('productAttribute'), (String)requestModel.get('value')));
                }
                when 'Product Sku' {
                    responseModel.put('isValidate', SBPriceConfigurationBaseCX.getProducts((String)requestModel.get('productAttribute'), (String)requestModel.get('value')));
                }
                when 'Product Interest' {
                    values = SBPriceBookConfigurationCX.getPickListValue(SB_OBJECTNAME_PRODUCT, SB_FIELDNAME_PRODINTEREST);
                    system.debug('values: ' + values);
                    responseModel.put('isValidate', compareDuplicateValue(values, (String)requestModel.get('value')));
                }
                when 'Product Description' {
                    responseModel.put('isValidate', true); 
                }
                when 'Entire Pricelist' {
                    responseModel.put('isValidate', true); 
                }
                when 'Solution Area' {
                    responseModel.put('isValidate', true); 
                }
                when 'Product Business Unit' {
                    responseModel.put('isValidate', true); 
                }
                when 'All Intl Uplift' {
                    responseModel.put('isValidate', true); 
                }
                when else {
                    //Defualt value
                }
            }
            responseModel.put('attribute', (String)requestModel.get('productAttribute'));
            responseModel.put('success', true);
        } catch(Exception e){
            responseModel.put('isValidate', false);
            responseModel.put('success', false);
            responseModel.put('message', e.getMessage());
        }
        return responseModel;
    }
    //Compare list of values with the sourceValue
    private static Boolean compareDuplicateValue(List<String> values, String validatedValue){
        Boolean isValidate = false;
        for(string value : values){
            if(validatedValue == value){
                isValidate = true;
            }
        }
        return isValidate;
    }
    // Get List of Active Products 
    private static Boolean getProducts(String productAttribute, String value){
        Boolean isValidated = false;
        switch on productAttribute{
            when 'Product Group'{
                List<Product2> products = [SELECT Id, Product_Group__c, ProductCode FROM Product2 
                                           WHERE IsActive = TRUE AND Product_Group__c =: value LIMIT 10000];
                isValidated = (products.size() > 0)?true:false;
            }
            when 'Product Sku'{
                List<Product2> products = [SELECT Id, Product_Group__c, ProductCode FROM Product2 
                                           WHERE IsActive = TRUE AND ProductCode =: value LIMIT 10000];
                isValidated = (products.size() > 0)?true:false;
            }
            when else{
                //Defualt value
            }
        }
        return isValidated;
    }
    
    // Get List of Active PriceBooks 
    @testVisible
    private static Boolean getPriceBooks(String pricebookName){
        Boolean isValidated = false;
        List<Pricebook2> pbs = [SELECT Id FROM Pricebook2 WHERE IsActive = TRUE AND Name =: pricebookName LIMIT 10000];
        isValidated = (pbs.size() > 0)?true:false;
        return isValidated;
    }
}