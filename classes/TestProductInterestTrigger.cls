/***************************************************************************************************************
Name : TestProductInterestTrigger 
Created By : Parul Gupta (Appirio Offshore)
Created Date : 8th Jan, 2011
Related PR  : PR-07860
Description : Provides Test coverage for trigger - ProductInterest.
***************************************************************************************************************/
@isTest
private class TestProductInterestTrigger {

    // Test method for testing delete trigger functionality on single Product Interest record.
    private static testMethod void testProductInterestDelete(){
        
        // Create test user.
        User testUser = TestGenerateData.createUser();
        
        System.runas(testUser){
            
            
            // Create single Product Interest record.
            Product_Interest__c productInterest = TestGenerateData.createProductInterest('PI 1');
                
                // Create single Product Criteria records.
//              Product_Criteria__c productCriteria = TestGenerateData.createProductCriteriaProdint(productInterest.Id); /*TM 2.0 RESIDUAL*/
                
                // Create User Product Group record.
//              User_Product_Group__c userProductGroup = TestGenerateData.createUserProductGroup(null, productInterest.Id, testUser.id, false);  /*TM 2.0 RESIDUAL*/
      
                Test.startTest();
 // Dan O. (Impartner) Doesn't compile in Prod.
                // Delete product Interest record.
                // Asserts true if exception occors since User product group records are associated with first product Interest.
                // Asserts false if no exception occors.

                try{
                    delete productInterest;
                    //System.assert(false);
                }catch(DMLException ex){
                    System.debug('Debug: Error while deleting product Interest - ' + ex.getMessage());
                    //System.assert(true);
                }
                
                try{
                undelete productInterest;
                }
                catch(exception ex){
                System.debug('Debug: Error while deleting product Interest - ' + ex.getMessage());
                }
                
                // Delete associated user product group.
/*//              delete userProductGroup;   //TM 2.0 RESIDUAL
            
                // Delete product Interest record.
                // Asserts true if no exception occors since now User product Interest records are not associated with.
                // Asserts false if exception occors.
                //
                try{
                    delete productInterest;
                    List<Product_Interest__c> retrievedProductInterests = [Select Id/*commented by swetha to delete product criteria object, (Select Id, Name from Product_Criteria__r)*/ /*DanO.(Impatner) from Product_Interest__c where Id =:productInterest.Id];
                    System.assert(retrievedProductInterests.size() == 0);
                    //System.assert([Select Id from Product_Criteria__c where Product_Interest__c =: productInterest.Id].size()== 0,productInterest);
                }catch(DMLException ex){
                    System.debug('Debug: Error while deleting product Interest- ' + ex.getMessage());
                    System.assert(false);
                }
                //Dan O.  (Impartner) */
                Test.stopTest();
        }
    }
    
    
    // Test method for testing delete trigger functionality on Product Interest bulk records.
    private static testMethod void testProductInterestBulkDelete(){
/* // Dan O. (Impartner) Doesn't compile in Prod.

        // Create test user.
        User testUser = TestGenerateData.createUser();
        
        System.runas(testUser){
            
            // Create 5 Product Interest records.
            List<Product_Interest__c> productIntLst = TestGenerateData.createProductInterests();
            System.assertEquals(100, productIntLst.size());
            
            if(productIntLst.size() > 0){
                
                // Create 5 Product Criteria records.
//              List<Product_Criteria__c> productCriteriaLst = TestGenerateData.createProductCriterias(null, productIntLst[0].Id);   //TM 2.0 RESIDUAL
                
                // Create User Product Group record.
//                User_Product_Group__c userProductGroup = TestGenerateData.createUserProductGroup(null, productIntLst[0].id, testUser.id, false);  //TM 2.0 RESIDUAL
      
                Test.startTest();
                // Delete product Interest record list.
                // Asserts true if exception occors since User product group records are associated with first product Interest.
                // Asserts false if no exception occors.
                try{
                    delete productIntLst;
                    System.assert(false);
                    //System.assertEaquals(productIntLst.size(),5);
                }catch(DMLException ex){
                    System.debug('Debug: Error while deleting product Interest - ' + ex.getMessage());
                    System.assert(true);
                }
                
                // Delete associated user product groups.
//              delete userProductGroup;  //TM 2.0 RESIDUAL
            
                // Delete product Interest record list.
                // Asserts true if no exception occors since now User product group records are not associated with.
                // Asserts false if exception occors.
                //
                try{
                    delete productIntLst;
                    //System.assert([Select Id from Product_Criteria__c where Product_Interest__c =:productIntLst[0].Id].size()==0,productIntLst.size());
                    //System.assertEaquals([Select Id from Product_Criteria__c where Id =:productIntLst[0].Id].size(),0);
                }catch(DMLException ex){
                    System.debug('Debug: Error while deleting product Interest - ' + ex.getMessage());
                    System.assert(false);
                }
                
                Test.stopTest();

            }
        }

 Dan O.  (Impartner) */
    }
    
    // Test method for testing undelete trigger functionality on Product Interest records.
    private static testMethod void testProductInterestUndelete(){
/* // Dan O. (Impartner) Doesn't compile in Prod.

        // Create test user.
        User testUser = TestGenerateData.createUser();
        
        System.runas(testUser){
            
            // Create 5 Product Interest records.
            List<Product_Interest__c> productIntLst = TestGenerateData.createProductInterests();
            System.assertEquals(100, productIntLst.size());
            
            if(productIntLst.size() > 0){
                
                // Create 5 Product Criteria records.
//                List<Product_Criteria__c> productCriteriaLst = TestGenerateData.createProductCriterias(null, productIntLst[0].Id);   //TM 2.0 RESIDUAL
                            
                // Delete product Interest record list.
                // Asserts true if no exception occors since now User product group records are not associated with.
                // Asserts false if exception occors.
                try{
                    delete productIntLst;
                    //System.assert([Select Id from Product_Criteria__c where Id =:productIntLst[0].Id].size()==0,productIntLst.size());
                    //System.assertEaquals([Select Id from Product_Criteria__c where Id =:productIntLst[0].Id].size(),0);
                }catch(DMLException ex){
                    System.debug('Debug: Error while deleting product Interest - ' + ex.getMessage());
                    System.assert(false);
                }
                Test.startTest();
                // Undelete product Interest record.
                // Asserts true if exception occors since trigger restricts user from undeleting a product Interest.
                // Asserts false if no exception occors.
                try{
                    undelete productIntLst[0];
                    System.assert(false);
                }catch(DMLException ex){
                    System.debug('Debug: Error while undeleting product Interest - ' + ex.getMessage());
                    System.assert(true);
                }
                Test.stopTest();
            
            }
        }
     Dan O.  (Impartner) */

    }
    
    private static testMethod void testNameUpdate(){
        // Create test user.
        User testUser = TestGenerateData.createUser();
        
        System.runas(testUser){
            Product_Interest__c productInt = new Product_Interest__c(Name = 'PI 1');
            insert productInt;
            
            productInt = [select Id, Name__c from Product_Interest__c where id=:productInt.Id];
            system.assertEquals('PI 1', productInt.Name__c);
            
            productInt.Name = 'PI 2';
            update productInt;
            
            productInt = [select Id, Name__c from Product_Interest__c where id=:productInt.Id];
            system.assertEquals('PI 2', productInt.Name__c);
            
        }   
    }
    
}