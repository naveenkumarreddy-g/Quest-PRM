public class Product2TriggerHandler {
	public static boolean triggerEnabled = true;
    public static boolean runBeforeInsertOnce = true;
    public static boolean runBeforeInsertOnce() {
        if (runBeforeInsertOnce) {
            runBeforeInsertOnce = false;
            return true;
        } else {
            return runBeforeInsertOnce;
        }
    }
    public static boolean runBeforeUpdateOnce = true;
    public static boolean runBeforeUpdateOnce() {
        if (runBeforeUpdateOnce) {
            runBeforeUpdateOnce = false;
            return true;
        } else {
            return runBeforeUpdateOnce;
        }
    }
    public static boolean runAfterInsertOnce = true;
    public static boolean runAfterInsertOnce() {
        if (runAfterInsertOnce) {
            runAfterInsertOnce = false;
            return true;
        } else {
            return runAfterInsertOnce;
        }
    }
    public static boolean runAfterUpdateOnce = true;
    public static boolean runAfterUpdateOnce() {
        if (runAfterUpdateOnce) {
            runAfterUpdateOnce = false;
            return true;
        } else {
            return runAfterUpdateOnce;
        }
    }
    
    public static void updateEvalProductCodeOnCCSKU(List<Product2> newProducts, Map<Id, Product2> oldProducts){
        try{
            Map<String, ccrz__E_Product__c> ccProdsToUpdate = new Map<String, ccrz__E_Product__c>();
            for(Product2 prod: newProducts){
                if(oldProducts == null || !oldProducts.containsKey(prod.Id) || 
                   (oldProducts.containsKey(prod.Id) && oldProducts.get(prod.Id).Eval_Product_Code__c != prod.Eval_Product_Code__c)){
                       String productId = prod.Id;
                       if(String.isNotBlank(prod.Eval_Product_Code__c)){
                           List<ccrz__E_Product__c> ccrzProducts = [SELECT Id, ccrz__SKU__c FROM ccrz__E_Product__c WHERE Source_Product__c =: productId ORDER BY LastModifiedDate DESC];
                           ccrz__E_Product__c ccProd = null;
                           //If CC Prodcucts found with Source Product linked we update them
                           if(ccrzProducts.size() > 0){
                               for(ccrz__E_Product__c ccP: ccrzProducts){
                                   if(ccProd == null || (ccP.ccrz__ProductStatus__c == 'Released' && ccProd.ccrz__ProductStatus__c != 'Released')){
                                       ccProd = ccP;
                                   }
                               }
                               if(ccProd.ccrz__SKU__c != prod.Eval_Product_Code__c){
                                   ccProdsToUpdate.put(ccProd.Id, new ccrz__E_Product__c(
                                     Id = ccProd.Id,
                                     ccrz__SKU__c = prod.Eval_Product_Code__c
                                   ));
                               }
                           }
                           //If No CC Product found with Source product linked we find one with SKU and link them
                           else{
                               String evalSKU = prod.Eval_Product_Code__c;
                               ccrzProducts = [SELECT Id, Source_Product__c FROM ccrz__E_Product__c WHERE ccrz__SKU__c =: evalSKU ORDER BY LastModifiedDate DESC];
                               for(ccrz__E_Product__c ccP: ccrzProducts){
                                   if(ccProd == null || (ccP.ccrz__ProductStatus__c == 'Released' && ccProd.ccrz__ProductStatus__c != 'Released')){
                                       ccProd = ccP;
                                   }
                               }
                               if(ccProd.Source_Product__c != prod.Id){
                                   ccProdsToUpdate.put(ccProd.Id, new ccrz__E_Product__c(
                                     Id = ccProd.Id,
                                     Source_Product__c = prod.Id
                                   ));
                               }
                           }
                       }
                   }
            }
            if(ccProdsToUpdate.values().size() > 0){
                update ccProdsToUpdate.values();
            }
        }catch(Exception e){}
    }
}