/***************************************************************************************************************
Name : ProductInterestTAHelper 
Created By : Abhishek Pareek (Appirio Offshore)
Created Date : 08th January, 2011
Description : 1.) Restricts delete if any User Product Group associated with the deleted Product Interest Record.
              2.) Deletes any associated Product Criteria records.
              3.) Restricts user from undeleting a product Interest.
***************************************************************************************************************/

global class ProductInterestTAHelper {
    
    public static void validateDelete(Map<Id, Product_Interest__c> productInterestMap){
/* TM 2.0 RESIDUAL        
        Map<Id,User_Product_Group__c> usrProdGrpMap = new Map<Id,User_Product_Group__c>();
        for(User_Product_Group__c usrProdGrp:[Select Product_Interest__c,Name From User_Product_Group__c where Product_Interest__c in : productInterestMap.keySet()]) 
        {
            usrProdGrpMap.put(usrProdGrp.Product_Interest__c,usrProdGrp);
        }
        for(Product_Interest__c prodInterest : productInterestMap.values())
        {
            if(usrProdGrpMap.containsKey(prodInterest.Id))
            {
                prodInterest.addError('Can\'t delete Product Interest - User Product Group records are associated with the deleted Product Interest.');
            }
        }*/
/* TM 2.0 RESIDUAL
        Map<Id, Product_Criteria__c> productCriteriaMap = new Map<Id, Product_Criteria__c>([Select Name, Product_Interest__c From Product_Criteria__c where Product_Interest__c in : productInterestMap.keySet()
                                                         and  Product_Interest__c not in : usrProdGrpMap.keySet() for update]);     
        
        if(productCriteriaMap.size() > 0){
            
            Database.DeleteResult[] delRes = Database.delete(productCriteriaMap.values());
            for(Database.DeleteResult sr : delRes){
                if(!sr.isSuccess()){
                    productInterestMap.get(productCriteriaMap.get(sr.getId()).Product_Interest__c).addError(sr.getErrors()[0].getMessage());
                }
            }
        } */                                                                                              
        
    }
    
    public static void restrictUndelete(List<Product_Interest__c> productInterestList){
        
        for(Product_Interest__c prodInterest : productInterestList)
        {
            prodInterest.Name.addError('Can\'t undelete Product Group.');
        }
    }
    
    /* Method updates the custom name field with standard name field */
    public static void updateNameField(List<Product_Interest__c> productInterestList){
        
        for(Product_Interest__c prodInt : productInterestList){
            if(Trigger.isInsert || ((Product_Interest__c)Trigger.oldMap.get(prodInt.Id)).Name != prodInt.Name){
                prodInt.Name__c = prodInt.Name;
            }   
        }
    }
    

}