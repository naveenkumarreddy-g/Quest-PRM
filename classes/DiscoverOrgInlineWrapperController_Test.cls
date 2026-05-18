@isTest(seealldata = false)
public class DiscoverOrgInlineWrapperController_Test {
    
    private static testmethod void test1()
    {
        test.starttest();
        
        Account a = TestGenerateData.createAccount();
        ApexPages.StandardController sc = new ApexPages.StandardController(a);
        DiscoverOrgInlineWrapperController cont = new DiscoverOrgInlineWrapperController(sc);
        
        cont.go();
        
        test.stopTest();
    }
    
}