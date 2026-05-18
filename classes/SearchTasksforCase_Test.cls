@isTest(seeAllData = true)
public class SearchTasksforCase_Test 
{
    @isTest public static void TestTaskCreation()
    {
        list<case> newcases = CreateTestCase(3);
        system.debug('Returned Cases are : '+newcases);
        list<Id> CaseIds = new list<Id>();
        for(integer i=0;i<newcases.size();i++)
        {
           Id newid = newcases[i].Id;   
            CaseIds.add(newid);
        }    
        Test.startTest();
        SearchTasksforCase.Search_Create(CaseIds);
        SearchTasksforCase.Search_Create(CaseIds);
        Test.stopTest();
      
        for(Id c1:CaseIds)
        {
            list<task> tasks = [select Id from Task where WhatId =:c1 and Subject like '%Project Audit – Confirm%'];
            system.debug('Expected Value is 5 and the actual value is: '+tasks.size());
          system.assertEquals(5, tasks.size());          
        }    
        
        
    }
    public static list<case> CreateTestCase(integer num) // dont put the @isTest prefix behind this method, otherwise it will also get called along with the test method
    {
        system.debug('***********ENTERING CASE CREATION PART IN TEST CLASS******************');
        Id recordTypeId = [select Id from RecordType where DeveloperName = 'PSO_Ops' AND sObjectType = 'Case' limit 1].Id;
        list<case> testcases = new list<case>();
        for(integer i=0; i<num; i++)
        {
            Case c = new Case(
                       RecordTypeId = recordTypeId,  
                       CurrencyIsoCode = 'USD',
                       Origin = 'Phone',
                       Status = 'New'
                     );
            testcases.add(c);
        }    
        
        insert testcases;
       // CaseId = c.Id;
        system.debug('inserted case details are :'+testcases);
        return testcases;
       
  }    
}