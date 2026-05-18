global class SSProductHelper {
    
    /**
    * Method to retrieve Product by its skus or ids
    *
    * @param  productSkus                SKUs for the Product
    * @param  productIds                 IDs for the Product
    * 
    * @return List<MktpProductModel>    List of All Products for a given Storefront                 
    */
    global static List<Product2> getTrialProductsFromSkuPrIdSubs(Set<String> productSKUs, Set<String> productIds){

        //LDW 5/13/25 trial lead api, need assignment group for lead
        List<Product2> products = Database.query('SELECT '+ SSCCObjectsHelper.getAllColumnsOnObject('Product2')+', Product_Hierarchy__r.Assignment_Sales_Team__c FROM Product2 WHERE (Eval_Product_Code__c IN :productSKUs OR Id IN :productIds) AND Is_Trial_SKU__c = true');
        return products;
        
    }
    	
    /**
    * Method to retrieve Product by its sku
    *
    * @param  productSku                SKU for the Product
    * 
    * @return List<MktpProductModel>    List of All Products for a given Storefront                 
    */
    global static SSCCProductModel getProductBySku(String productSku) {

        ccrz__E_Product__c ccProduct = Database.query('SELECT '+ SSCCObjectsHelper.getAllColumnsOnObject('ccrz__E_Product__c')+' FROM ccrz__E_Product__c WHERE ccrz__SKU__c=\''+productSku+'\' LIMIT 1');
        
        if (ccProduct != null)
            return getCoreProductInfo(ccProduct); 
        else
            return null;
    }
    
    
    /**
    * Method to transform CC Product to the Product Model
    *
    * @param  ccrz__E_Product__c        CC Product object
    * 
    * @return SSCCProductModel
    */
    global static SSCCProductModel getCoreProductInfo(ccrz__E_Product__c ccProduct) {
        SSCCProductModel productInfo = new SSCCProductModel();
        productInfo.productId = ccProduct.Id;
        productInfo.sku = ccProduct.ccrz__SKU__c;
        productInfo.name = ccProduct.Name;
        productInfo.productType = ccProduct.ccrz__ProductType__c;
        return productInfo;        
    }
}