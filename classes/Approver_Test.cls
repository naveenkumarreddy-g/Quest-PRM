//Test class for Approver trigger

@isTest(seeAllData=false)
public class Approver_Test {
    
    public static testMethod void test_valid_approver()
    {
        Group g = new group(name = 'My test group');
        insert g;
        
        test.starttest();
        
        sbaa__approver__c a = new sbaa__approver__c();
        a.Group_Name__c = g.name;
        a.Name = g.name;
        insert a;
        
        test.stoptest();
        
        a = [select id, name, group_name__c, sbaa__groupid__c from sbaa__approver__c where id = :a.id limit 1];
        system.assert(a.sbaa__GroupId__c == g.id, 'group id should match');
    }
    
    public static testMethod void test_invalid_approver()
    {
        Group g = new group(name = 'My test group');
        insert g;
        
        test.starttest();
        
        sbaa__approver__c a = new sbaa__approver__c();
        a.Group_Name__c = g.name + '2';
        a.Name = g.name + '2';
        insert a;
        
        test.stoptest();
        
        a = [select id, name, group_name__c, sbaa__groupid__c from sbaa__approver__c where id = :a.id limit 1];
        system.assert(a.sbaa__GroupId__c == 'Group Not Found', 'group id wasnt found');
    }    
}