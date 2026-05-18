/*Created By: Ram.Induri
* Created Date: February.08.2021
* Description: Supporting SendRVMemberToNetExam for Lightning UI - test class
*/
@isTest
public class SendRVMemberToNetExamControllerTest {
    
    static testMethod void test(){
         
         rvpe__RVAccount__c testAccount = new rvpe__RVAccount__c();
         testAccount.Name = 'NE PositiveTest';
         testAccount.rvpe__ExtAccountId__c = Math.round(Math.random() * 1000000);
         
         insert testAccount;
    
        rvpe__RVMember__c testContact = new rvpe__RVMember__c();
        testContact.rvpe__FirstName__c = 'TestUser';
        testContact.rvpe__LastName__c  = 'NEtester0';
        testContact.rvpe__Email__c = 'tester@yourmail.com';
        testContact.rvpe__RVAccount__c  = testAccount.id;
        testContact.rvpe__Address1__c  = '0 Main Street';
        testContact.rvpe__City__c = 'Beverly Hills';
        testContact.rvpe__StateProvince__c = 'CA';        
        testContact.rvpe__Country__c = 'United States';
        testContact.rvpe__ExtMemberId__c = Math.round(Math.random() * 1000000);
        testContact.rvpe__Username__c = 'test.username@eample.com';    
         
         ApexPages.StandardController sc = new ApexPages.StandardController(testContact);
        
        SendRVMemberToNetExamController obj = new SendRVMemberToNetExamController(sc);
        obj.SendRVMemberToNetExam();
        
    }

}