@isTest
private class CASController_Test {

    static testMethod void UserLanguageTest() {
        PageReference pageRef = Page.CASlMidpage;
       Test.setCurrentPage(pageRef);
      //  User u = TestGenerateData.createUser();
        CASController ca=new CASController();
        ca.init();
        
    }
}