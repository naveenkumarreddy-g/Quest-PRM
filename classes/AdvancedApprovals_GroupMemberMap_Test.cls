@isTest(seeAllData=false)
public class AdvancedApprovals_GroupMemberMap_Test {
    
    private static testmethod void test1()
    {
        Group g = new Group(name = 'AA - HI this is a test');
        insert g;
        
        test.startTest();
        AdvancedApprovals_GroupMemberMapping.doMapping();
        test.stopTest();
    }
    
    private static testmethod void test2()
    {
        sbaa__Approver__c a = new sbaa__approver__c(name = 'HI this is a test', group_name__c = 'AA - HI this is a test');
        insert a;
        
        test.startTest();
        AdvancedApprovals_GroupMemberMapping.touchApproverGroups();
        test.stopTest();
    }

}