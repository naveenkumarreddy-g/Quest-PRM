@isTest (seealldata=false)
public class MyApproverRecordController_Test {

    private static testmethod void testNoApprover()
    {
        test.starttest();
        
        sbaa__approver__c app = new sbaa__approver__c();
        
        Test.setCurrentPageReference(new PageReference('Page.MyApproverRecord'));
     	MyApproverRecordController pg = new MyApproverRecordController();   
        
        test.stoptest();
        
        system.assert(pg.theUserId == userinfo.getUserId(), 'User should be me.');
        system.assert(pg.readOnly == true, 'Page should be read only since there is no approver record.');
        system.assert(pg.errorMsg.contains('You do not have an approver record'), 'Error should say there is no approver record.');
    }
    
    private static testmethod void testApprover_NoGroups()
    {
        User u = [select id, full_name__c from user where isactive = true and profile.name = 'Quest Sales Rep' limit 1];
        sbaa__approver__c app = new sbaa__approver__c(sbaa__user__c = u.id, name = u.full_name__c);
        insert app;
        
        test.starttest();

        Test.setCurrentPageReference(new PageReference('Page.MyApproverRecord'));
        MyApproverRecordController pg;
        
		system.runas(u)
        {
            pg = new MyApproverRecordController();   
        }
        
        test.stoptest();
        
        system.assert(pg.theUserId == u.id, 'User should be the sales rep.');
        system.assert(pg.readOnly == false, 'Page should not be read only since there is an approver record.');
        system.assert(pg.theRec != null && pg.theRec.id == app.id, 'Page should have found approval record for the sales rep.');
        system.assert(pg.getGroups().size() == 0, 'No group memberships');
    }
    
    private static testmethod void testApprover_GroupMembership()
    {
        List<user> uList = [select id, full_name__c from user where isactive = true and profile.name = 'Quest Sales Rep' limit 2];
		User u = uList[0];
        
		List<group> gList = new List<group>();
        gList.add(new group(name = 'AA - Group 1', developerName = 'AA_Group_1'));
        gList.add(new group(name = 'AA - Group 2', developerName = 'AA_Group_2'));
		insert gList;

		List<groupMember> mList = new List<groupMember>();
        List<sbaa__approver__c> gaList = new List<sbaa__approver__c>();
		for (group g : gList)
        {
        	mList.add(new groupMember(userorgroupid = u.id, groupid = g.id));    
            gaList.add(new sbaa__approver__c(name = g.name, group_name__c = g.name, sbaa__groupid__c = g.id));
        }
        insert mList;

        test.starttest();

        MyApproverRecordController pg;
        sbaa__approver__c app;
        
		system.runas(u)
        {
            insert galist;
            
            app = new sbaa__approver__c(sbaa__user__c = u.id, name = u.full_name__c);
            insert app;

            sbaa__approval__c app2 = new sbaa__approval__c();
            app2.sbaa__status__c = 'Requested';
            app2.sbaa__approver__c = app.id;
            app2.sbaa__ApprovalStep__c = 1;
            app2.sbaa__RecordField__c = 'CPQ_Quote__c';
            insert app2;
        
            Test.setCurrentPageReference(new PageReference('Page.MyApproverRecord'));
            pg = new MyApproverRecordController();   
            pg.getGroups();
            pg.getApprovals();
            pg.myedit();
        	pg.theRec.Delegated_User__c = uList[1].id;
            pg.theRec.sbaa__delegationStart__c = date.today();
            pg.theRec.sbaa__delegationEnd__c = date.today();
            pg.mySave();
            pg.mycancel();
            pg.myclear();
        }
        
        test.stoptest();
        
        system.assert(pg.theUserId == u.id, 'User should be the sales rep.');
        system.assert(pg.readOnly == false, 'Page should not be read only since there is an approver record.');
        system.assert(pg.theRec != null && pg.theRec.id == app.id, 'Page should have found approval record for the sales rep.');
        system.assert(pg.getGroups().size() == 2, 'Should be 2 group memberships');
    }    
    
    
    private static testmethod void testApprover_DelegateNotActive()
    {
        User u = [select id, full_name__c from user where isactive = true and profile.name = 'Quest Sales Rep' limit 1];
		User d = [select id, full_name__c from user where isactive = false and profile.name = 'Quest Sales Rep' limit 1];
        
        sbaa__approver__c app = new sbaa__approver__c(sbaa__user__c = u.id, name = u.full_name__c);
        insert app;

        test.starttest();

        Test.setCurrentPageReference(new PageReference('Page.MyApproverRecord'));
        MyApproverRecordController pg;
        
		system.runas(u)
        {
            pg = new MyApproverRecordController();   
            pg.myedit();
        	pg.theRec.Delegated_User__c = d.id;
            pg.theRec.sbaa__delegationStart__c = date.today();
            pg.theRec.sbaa__delegationEnd__c = date.today();
            pg.mySave();
        }
        
        test.stoptest();
        
        system.assert(pg.theUserId == u.id, 'User should be the sales rep.');
        system.assert(pg.readOnly == false, 'Page should not be read only since there is an approver record.');
        system.assert(pg.theRec != null && pg.theRec.id == app.id, 'Page should have found approval record for the sales rep.');
        
        system.assert(pg.errorMsg.contains('No active user record'), 'Inactive delegate should have thrown an error');
        
        sbaa__approver__c uRec = [select sbaa__delegatedapprover__c from sbaa__approver__c where id = :pg.theRec.id];
        system.assert(uRec.sbaa__delegatedApprover__c == '' || uRec.sbaa__DelegatedApprover__c == null, 'Record should not have saved1');
    }  
    
    
    private static testmethod void testApprover_DelegateNotAnApprover()
    {
        List<User> uList = [select id, full_name__c from user where isactive = true and profile.name = 'Quest Sales Rep' limit 2];
        User u = uList[0];
        User d = uList[1];
        
        sbaa__approver__c app = new sbaa__approver__c(sbaa__user__c = u.id, name = u.full_name__c);
        insert app;

        test.starttest();

        Test.setCurrentPageReference(new PageReference('Page.MyApproverRecord'));
        MyApproverRecordController pg;
        
		system.runas(u)
        {
            pg = new MyApproverRecordController();   
            pg.myedit();
        	pg.theRec.Delegated_User__c = d.id;
            pg.theRec.sbaa__delegationStart__c = date.today();
            pg.theRec.sbaa__delegationEnd__c = date.today();
            pg.mySave();
        }
        
        test.stoptest();
        
        system.assert(pg.theUserId == u.id, 'User should be the sales rep.');
        system.assert(pg.readOnly == false, 'Page should not be read only since there is an approver record.');
        system.assert(pg.theRec != null && pg.theRec.id == app.id, 'Page should have found approval record for the sales rep.');
        
        //Should get an approver record for the delegate
        sbaa__approver__c dRec = [select id from sbaa__approver__c where sbaa__user__c = :d.id limit 1];
        system.assert(dRec != null, 'Should have created approver record for delegated user');

		//And a package license
		UserPackageLicense sbaaUser = [select id from UserPackageLicense where packageLicense.namespacePrefix = 'sbaa' and userId = :d.id];
        system.assert(sbaaUser != null, 'Delegate should get a package license');
        
        //And approval record is saved
        sbaa__approver__c uRec = [select sbaa__delegatedapprover__c from sbaa__approver__c where id = :pg.theRec.id];
        system.assert(uRec.sbaa__delegatedApprover__c == dRec.id, 'Record should have saved1');
        
    } 
    
    private static testmethod void testApprover_DelegateHasDelegate()
    {
        List<User> uList = [select id, full_name__c from user where isactive = true and profile.name = 'Quest Sales Rep' limit 3];
        User u = uList[0];
        User d = uList[1];
        User dd = uList[2];
        
        sbaa__approver__c app = new sbaa__approver__c(sbaa__user__c = u.id, name = u.full_name__c);
        insert app;
        sbaa__approver__c ddApp = new sbaa__approver__c(sbaa__user__c = dd.id, name = dd.full_name__c);
        insert ddApp;
        sbaa__approver__c dApp = new sbaa__approver__c(sbaa__user__c = d.id, name = d.full_name__c, sbaa__delegatedapprover__c = ddapp.id, sbaa__delegationstart__c = date.today(), sbaa__delegationend__c = date.today());
		insert dApp;
        
        test.starttest();

        Test.setCurrentPageReference(new PageReference('Page.MyApproverRecord'));
        MyApproverRecordController pg;
        
		system.runas(u)
        {
            pg = new MyApproverRecordController();   
            pg.myedit();
        	pg.theRec.Delegated_User__c = d.id;
            pg.theRec.sbaa__delegationStart__c = date.today().adddays(-1);
            pg.theRec.sbaa__delegationEnd__c = date.today();
            pg.mySave();
        }
        
        test.stoptest();
        
        system.assert(pg.theUserId == u.id, 'User should be the sales rep.');
        system.assert(pg.readOnly == false, 'Page should not be read only since there is an approver record.');
        system.assert(pg.theRec != null && pg.theRec.id == app.id, 'Page should have found approval record for the sales rep.');

        //And approval record is saved
        sbaa__approver__c uRec = [select sbaa__delegatedapprover__c from sbaa__approver__c where id = :pg.theRec.id];
        system.assert(uRec.sbaa__delegatedApprover__c == dApp.id, 'Record should have saved1');
        
        //Warning about start date
        system.assert(pg.errorMsg.contains('prior to today'), 'Warning about starting delegate prior to today');
    } 
    
}