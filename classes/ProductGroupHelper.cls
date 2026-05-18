/***************************************************************************************************************
Name : ProductGroupHelper 
Created By : Parul Gupta (Appirio Offshore)
Created Date : 8th Jan, 2011
Description : Helper class to perform product group trigger functionality.
***************************************************************************************************************/

global class ProductGroupHelper {
    
    /**
    * Method Restricts delete for product group records if user group records are associated with
    * otherwise delete all associated product criteria records.
    */
    public static void validateDelete(Map<Id, Product_Group__c> productGroupMap){
     
    }
    
    /* Method Restricts undelete for product group records. */
    public static void restrictUnDelete(List<Product_Group__c> productGroupLst){
        for(Product_Group__c productGrp : productGroupLst){
            productGrp.addError('Can\'t undelete Product Group');
        }
    }
    
    /* Method updates the custom name field with standard name field */
    public static void updateNameField(List<Product_Group__c> productGroupList){
        
        for(Product_Group__c prodGrp : productGroupList){
            if(Trigger.isInsert || ((Product_Group__c)Trigger.oldMap.get(prodGrp.Id)).Name != prodGrp.Name){
                prodGrp.Name__c = prodGrp.Name;
            }   
        }
    }
    
    public static void updateAccountTeamPicklist()
    {
        if (!test.isRunningTest())
            MetadataService_PopulatePicklist.accountTeam_ProductGroups();
    }
}