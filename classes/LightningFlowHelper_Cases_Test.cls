@istest(seealldata=false)
public class LightningFlowHelper_Cases_Test {
        
    static testmethod void testAssignment()
    {
        id rt = schema.sobjecttype.case.getrecordtypeinfosbyname().get('Account Hierarchy').getrecordtypeid();
        Case c = new case();
        c.recordtypeid = rt;
        c.Status = 'New';
        c.Origin = 'Web';
        c.Subject = 'This is a test case';
        c.Description = 'This is a test case description';
        insert c;
        
        c.OwnerId = Userinfo.getuserid();
        update c;
        
        test.startTest();
        
        List<id> caseIds = new List<id>();
        caseIds.add(c.id);
        
        LightningFlowHelper_Cases.assignCase(caseIds);
                
        test.stopTest();
        
        c = [select ownerid from case where id = :c.id];
        system.assert(c.ownerid != userinfo.getuserid(), 'Case should have been reassigned');
        
    }
    
}