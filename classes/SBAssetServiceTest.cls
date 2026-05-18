@isTest
public class SBAssetServiceTest {
    
    public static String TEST_ACC_NAME = 'TEST ACC NAME';

    @testSetup
    public static void setup(){
        Contact con = SBSSTestUtils.createDummyContact(SBSSTestUtils.TEST_EMAIL);
        Account acc = SBSSTestUtils.createAccount(TEST_ACC_NAME, con.Id);
        Account acc2 = SBSSTestUtils.createAccount(TEST_ACC_NAME+'2', con.Id);
        acc.parentId = acc2.Id;
        update acc;
        Account acc3= SBSSTestUtils.createAccount(TEST_ACC_NAME+'3', con.Id);
        acc2.parentId = acc3.Id;
        update acc2;
        Account acc4= SBSSTestUtils.createAccount(TEST_ACC_NAME+'4', con.Id);
        acc3.parentId = acc4.Id;
        update acc3;
        
        Test.startTest();
        Account acc5= SBSSTestUtils.createAccount(TEST_ACC_NAME+'5', con.Id);
        acc4.parentId = acc5.Id;
        update acc4;
        Account acc6= SBSSTestUtils.createAccount(TEST_ACC_NAME+'6', con.Id);
        acc5.parentId = acc6.Id;
        update acc5;
        
        acc2.InSituCah__Ultimate_Parent__c = null;
        update acc2;
        Test.stopTest();
    }
    
    @isTest
    public static void getAllAccountsFromHierarchyTest(){
        Test.startTest();
        Account acc = [SELECT Id FROM Account WHERE Name =: TEST_ACC_NAME+'2'];
        SBAssetService.getAllAccountsFromHierarchy(acc.Id, true);
        Account acc2 = [SELECT Id FROM Account WHERE Name =: TEST_ACC_NAME+'3'];
        SBAssetService.getAllAccountsFromHierarchy(acc2.Id, true);
        SBAssetService.getAllAccountsFromHierarchy(acc2.Id, false);
        Test.stopTest();
    }
    
}