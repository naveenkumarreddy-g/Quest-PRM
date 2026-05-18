@isTest(seeAllData=false) 
public class ApprovalTemplate_GetLinks_Test {

    public static testMethod void test_regularEmail() 
    {
        string email = 'linnae.wright@quest.com';
        sbaa__ApprovalSettings__c sbaa = new sbaa__ApprovalSettings__c();
        sbaa.sbaa__InboundApprovalEmail__c = email;
        insert sbaa;
            
        test.startTest();
        ApprovalTemplate_GetLinks obj = new ApprovalTemplate_GetLinks();
        system.assert(obj.replyTo == email, 'wrong email');
        test.stopTest();
    }

    public static testMethod void test_longEmail() 
    {
        string email = 'linnaekw@gmail.com';
        sbaa__ApprovalSettings__c sbaa = new sbaa__ApprovalSettings__c();
        sbaa.sbaa__InboundApprovalEmailLong__c = email;
        insert sbaa;
            
        test.startTest();
        ApprovalTemplate_GetLinks obj = new ApprovalTemplate_GetLinks();
        system.assert(obj.replyTo == email, 'wrong email');
        test.stopTest();
    }
    
    public static testMethod void test_noEmail() 
    {
        sbaa__ApprovalSettings__c sbaa = new sbaa__ApprovalSettings__c();
        insert sbaa;
            
        test.startTest();
        ApprovalTemplate_GetLinks obj = new ApprovalTemplate_GetLinks();
        system.assert(obj.replyTo == '', 'wrong email');
        test.stopTest();
    }    

    public static testMethod void test_other() 
    {
        // the public variables are passed in from the vf page to the component.  There's nothing to test so just call them.
        sbaa__ApprovalSettings__c sbaa = new sbaa__ApprovalSettings__c();
        insert sbaa;
            
        test.startTest();
        ApprovalTemplate_GetLinks obj = new ApprovalTemplate_GetLinks();
		system.debug(obj.appId);
        system.debug(obj.approvedBody);
        system.debug(obj.rejectedBody);
        system.debug(obj.subject);
        test.stopTest();
    }   
}