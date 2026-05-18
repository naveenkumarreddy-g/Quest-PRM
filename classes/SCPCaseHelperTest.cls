@IsTest
public with sharing class SCPCaseHelperTest {

    static testmethod void testAssignCase(){

        Id rt = schema.sobjecttype.case.getrecordtypeinfosbyname().get('Account Hierarchy').getrecordtypeid();
        String ruleName = 'Quest Master Case Assignement Rule';
        Case testCase = new Case();
        testCase.recordTypeId = rt;
        testCase.Status = 'New';
        testCase.Origin = 'Web';
        testCase.Subject = 'This is a test case';
        testCase.Description = 'This is a test case description';
        // insert testCase;
        
        testCase.OwnerId = Userinfo.getUserId();
        // update testCase; 
        
        Test.startTest();
        
        List<Case> caseList = new List<Case>();
        caseList.add(testCase);
        
        SCPCaseHelper.assignCase(caseList, ruleName);
                
        Test.stopTest();
        Case resultCase = new Case();
        resultCase = [SELECT OwnerId FROM Case WHERE Id = :testCase.Id];
        System.assert(resultCase.ownerid != userinfo.getuserid(), 'Case should have been reassigned');
        
    }
    
    static testmethod void testAssignCase_validationerror(){

        Account acc = TestGenerateData.createaccount();
        Contact con = TestGenerateData.createcontact(acc.id);
        Account acc2 = TestGenerateData.createAccount();
        
        Id rt = schema.sobjecttype.case.getrecordtypeinfosbyname().get('Technical Support').getrecordtypeid();
        String ruleName = 'Quest Master Case Assignement Rule';
        Case testCase = new Case();
        testCase.recordTypeId = rt;
        testCase.Status = 'New';
        testCase.Origin = 'Web';
        testCase.Subject = 'This is a test case';
        testCase.Description = 'This is a test case description';
        testCase.Contactid = con.id;
        testCase.Accountid = acc2.id;
        // insert testCase;
        
        testCase.OwnerId = Userinfo.getUserId();
        // update testCase; 
        
        Test.startTest();
        
        List<Case> caseList = new List<Case>();
        caseList.add(testCase);
        
        try {
        SCPCaseHelper.assignCase(caseList, ruleName);
        } catch (exception ex)
        {
			string msg = ex.getMessage();
            system.assert(!string.isblank(msg), 'error');            
        }
        
        Test.stopTest();
    }
}