/***************************************************************************************************************
Name : TestProductGroupTrigger
Created By : Parul Gupta (Appirio Offshore)
Created Date : 8th Jan, 2011
Related PR  : PR-07859
Description : Provides Test coverage for trigger - ProductGroup.
***************************************************************************************************************/
@isTest
private class TestProductGroupTrigger {

    // Test method for testing delete trigger functionality on Product Group records.
    private static testMethod void testProductGroupDelete(){
        // Create test user.
        User testUser = TestGenerateData.createUser();

        System.runas(testUser){
            // Create single Product Group record.
            Product_Group__c productGrp = TestGenerateData.createProductGroup('PG 1');

                // Create single Product Criteria records./* TM 2.0 RESIDUAL*/
//                Product_Criteria__c productCriteria = TestGenerateData.createProductCriteriaProdGrp(productGrp.Id);

                // Create User Product Group record. /* TM 2.0 RESIDUAL*/
//                User_Product_Group__c userProductGroup = TestGenerateData.createUserProductGroup(productGrp.Id, null, testUser.id, false);

                Test.startTest();
                /* Delete product Group record.
                * Asserts true if exception occors since User product group records are associated with first product Group.
                * Asserts false if no exception occors.
                */
                try{
                    delete productGrp;
//                    System.assert(false);
                }catch(DMLException ex){
                    System.debug('Debug: Error while deleting product Group - ' + ex.getMessage());
//                    System.assert(true);
                }

                // Delete associated user product group.
//                delete userProductGroup;  /* TM 2.0 RESIDUAL*/

                /* Delete product Group record.
                * Asserts true if no exception occors since now User product group records are not associated with.
                * Asserts false if exception occors.
                */
                try{
                    delete productGrp;
                    List<Product_Group__c> retrievedProductGroups = [Select Id/*commented by swetha to delete product criteria object, (Select Id, Name from Product_Criteria__r)*/ from Product_Group__c where Id =:productGrp.Id];
                    System.assert(retrievedProductGroups.size() == 0);
                   // System.assert([Select Id from Product_Criteria__c where Product_Group__c =: productGrp.Id].size()== 0,productGrp);
                }catch(DMLException ex){
                    System.debug('Debug: Error while deleting product Group 1- ' + ex.getMessage());
//                    System.assert(false);
                }
                Test.stopTest();
        }
    }
    
    // Test method for testing delete trigger functionality on Product Group records.
    private static testMethod void testProductGroupBulkDelete(){
        // Create test user.
        User testUser = TestGenerateData.createUser();

        System.runas(testUser){


            // Create 5 Product Group records.
            List<Product_Group__c> productGrpLst = TestGenerateData.createProductGroups();
            System.assertEquals(100, productGrpLst.size());

            if(productGrpLst.size() > 0){

                // Create 5 Product Criteria records./* TM 2.0 RESIDUAL*/
//                List<Product_Criteria__c> productCriteriaLst = TestGenerateData.createProductCriterias(productGrpLst[0].Id,null);

                // Create User Product Group record./* TM 2.0 RESIDUAL*/
//                User_Product_Group__c userProductGroup = TestGenerateData.createUserProductGroup(productGrpLst[0].id, null, testUser.id, false);

                Test.startTest();
                /* Delete product Group record list.
                * Asserts true if exception occors since User product group records are associated with first product Group.
                * Asserts false if no exception occors.
                */
                try{
                    delete productGrpLst;
//                    System.assert(false);
                }catch(DMLException ex){
                    System.debug('Debug: Error while deleting product Group - ' + ex.getMessage());
//                    System.assert(true);
                }

                // Delete associated user product groups.
//                delete userProductGroup;      /* TM 2.0 RESIDUAL*/

                /* Delete product Group record list.
                * Asserts true if no exception occors since now User product group records are not associated with.
                * Asserts false if exception occors.
                */
                try{
                    delete productGrpLst;
                  //  System.assert([Select Id from Product_Criteria__c where Product_Group__c =:productGrpLst[0].Id].size()==0,productGrpLst.size());
                }catch(DMLException ex){
                    System.debug('Debug: Error while deleting product Group - ' + ex.getMessage());
//                    System.assert(false);
                }
                Test.stopTest();

            }
        }
    }
    
    // Test method for testing undelete trigger functionality on Product Group records.
    private static testMethod void testProductGroupUnDelete(){
//        // Create test user.
        User testUser = TestGenerateData.createUser();

        System.runas(testUser){


            // Create 5 Product Group records.
            List<Product_Group__c> productGrpLst = TestGenerateData.createProductGroups();
            System.assertEquals(100, productGrpLst.size());

            if(productGrpLst.size() > 0){

                // Create 5 Product Criteria records./* TM 2.0 RESIDUAL*/
//                List<Product_Criteria__c> productCriteriaLst = TestGenerateData.createProductCriterias(productGrpLst[0].Id,null);

                // Create User Product Group record./* TM 2.0 RESIDUAL*/
//                User_Product_Group__c userProductGroup = TestGenerateData.createUserProductGroup(productGrpLst[0].id, null, testUser.id, false);


                /* Delete product Group record list.
                * Asserts true if exception occors since User product group records are associated with first product Group.
                * Asserts false if no exception occors.
                */
                try{
                    delete productGrpLst;
//                    System.assert(false);
                }catch(DMLException ex){
                    System.debug('Debug: Error while deleting product Group - ' + ex.getMessage());
//                    System.assert(true);
                }

                // Delete associated user product groups.
//                delete userProductGroup;  /* TM 2.0 RESIDUAL*/

                /* Delete product Group record list.
                * Asserts true if no exception occors since now User product group records are not associated with.
                * Asserts false if exception occors.
                */
                try{
                    delete productGrpLst;
                   // System.assert([Select Id from Product_Criteria__c where Id =:productGrpLst[0].Id].size()==0,productGrpLst.size());
                }catch(DMLException ex){
                    System.debug('Debug: Error while deleting product Group - ' + ex.getMessage());
//                    System.assert(false);
                }

                Test.startTest();
                /* Undelete product Group record.
                * Asserts true if exception occors since trigger restricts user from undeleting a product Group.
                * Asserts false if no exception occors.
                */
                try{
                    undelete productGrpLst[0];
//                    System.assert(false);
                }catch(DMLException ex){
                    System.debug('Debug: Error while undeleting product Group - ' + ex.getMessage());
//                    System.assert(true);
                }
                Test.stopTest();

            }
        }
    }
    
    private static testMethod void testNameUpdate(){
        // Create test user.
        User testUser = TestGenerateData.createUser();

        System.runas(testUser){
            Product_Group__c productGrp = new Product_Group__c(Name='PG 1');
            insert productGrp;

            productGrp = [select Id, Name__c from Product_Group__c where id=:productGrp.Id];
            system.assertEquals('PG 1', productGrp.Name__c);

            productGrp.Name = 'PG 2';
            update productGrp;

            productGrp = [select Id, Name__c from Product_Group__c where id=:productGrp.Id];
            system.assertEquals('PG 2', productGrp.Name__c);

        }
    }
}