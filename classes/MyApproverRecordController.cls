public class MyApproverRecordController {

    public sbaa__approver__c theRec { get; set; }
    
    public id theUserId { get; set; }
    public string errorMsg { get; set; }
    public List<MyGroup> groups;
    public List<myApproval> approvals;
    
    public boolean isShow {get; set; }
    public boolean isEdit { get; set; }
    public boolean readOnly { get; set; }
    
    public class MyGroup 
    {
        public id groupId { get; set; }
        public string groupName { get; set; }
        public boolean multipleMembers { get; set; }
        public string canDelegate { get { if (multipleMembers == true) return ''; else return 'Yes'; } set;}
        public string delegateApprover { get; set; }
        public date delegateStart { get; set; }
        public date delegateEnd { get; set; }
        public id approverId { get; set; }
    }
    
    public class MyApproval
    {
        public id approvalId { get; set; }
        public sbaa__approval__c theRec { get; set; }
        public boolean isGroup { get; set; }
        public boolean isMulti { get; set; }
        public string multiUserGroup { get { if (isMulti == true) return 'Multiple'; 
                                            else if (isGroup == true) return 'Just You';
                                            else return ''; } 
                                       set; }
    }
    
    public MyApproverRecordController()
    {
        isShow = true;
        isEdit = false;
		readOnly = false;
        
		getRec();
    }
    
    public void getRec()
    {
        theUserId = userinfo.getuserid();
        
        List<sbaa__approver__c> aList = [select id, name, sbaa__user__c, user_is_active__c, user_manager__c, user_manager_is_active__c,
                               sbaa__delegationstart__c, sbaa__delegationend__c, sbaa__delegatedapprover__c, sbaa__delegateduserid__c,
                               createdDate, createdByid, lastmodifieddate, lastmodifiedbyid, Delegated_User__c
                               from sbaa__approver__c where sbaa__user__c = : theUserId ];
        
        if (aList == null || aList.size() == 0)
        {
        	readOnly = true;
            errorMsg = 'You do not have an approver record.';
            return;
        }
        
        theRec = aList[0];
        theRec.Delegated_User__c = theRec.sbaa__DelegatedUserId__c;
    }
    
    public list<myApproval> getApprovals()
    {
        set<id> myGroupIds = new set<id>();
        set<id> allGroupIds = new set<id>();
        if (groups != null)
        {
            for (MyGroup g : groups)
            {
				//system.debug('*** ldw getApprovals adding group ' + g.groupName + ', can delegate = ' + g.canDelegate);                
                allGroupIds.add(g.approverId);
                if (g.canDelegate.toLowerCase() == 'yes') myGroupIds.add(g.approverId);
            }
        }
        
        approvals = new List<MyApproval>();
        for (sbaa__approval__c a : [select id, name, sbaa__Status__c, cpq_quote__c, cpq_quote__r.name, sbaa__approver__r.name, sbaa__assignedto__r.name, 
                     sbaa__delegatedapprover__r.name, createddate, sbaa__rule__r.name, sbaa__approvalchain__r.name, sbaa__approver__c
                    from sbaa__approval__c 
                     where (sbaa__approver__r.sbaa__user__c = :userinfo.getuserid() or sbaa__approver__c in :allGroupIds)
                     and sbaa__Status__c not in ('Rejected', 'Revoked', 'Recalled', 'Approved')
                     order by createddate desc
                    ])
        {
            MyApproval app = new MyApproval();
            app.approvalId = a.id;
            app.theRec = a;
            if (allGroupIds.contains(a.sbaa__approver__c))
                app.isGroup = true;
            else
                app.isGroup = false;
            if (!app.isGroup || myGroupIds.contains(a.sbaa__approver__c))
                app.isMulti = false;
            else
                app.isMulti = true;

            system.debug('*** ldw getApprovals approval is ' + a.name + ', ' + a.sbaa__approver__r.name + ', ' + app.isGroup + ', ' + app.isMulti);
            
            approvals.add(app);
        }
             
        
        return approvals;
    }
    
    public List<MyGroup> getGroups()
    {
        system.debug('*** ldw getGroups');
        
        groups = new List<myGroup>();
        set<id> groupId = new Set<id>();
        
        for (groupMember gm : [select groupid, group.name from groupmember where userorgroupid = : theUserId and group.name like 'AA_%'])
        {
            system.debug('*** ldw getGroups found group ' + gm.group.name);
            groupId.add(gm.groupid);
        }
        
        map<id, sbaa__approver__c> approverMap = new map<id, sbaa__approver__c>();
        for (sbaa__approver__c a : [select id, sbaa__delegatedapprover__r.name, sbaa__DelegationStart__c, sbaa__DelegationEnd__c, sbaa__groupid__c 
                                    from sbaa__approver__c where sbaa__groupid__c in :groupId])
        {
            approverMap.put(a.sbaa__groupid__c, a);
        }
        
        for (group g : [select id, name, (select id from groupmembers limit 2) from group where id in :groupid order by name])
        {
            system.debug('*** ldw getGroups looking at ' + g.name);
            
            myGroup mg = new myGroup();
            mg.groupId = g.id;
            mg.groupName = g.name;
            if (g.groupMembers != null && g.groupMembers.size() > 1)
                mg.multiplemembers = true;
            else
                mg.multiplemembers = false;
            
            if (approverMap.containskey(g.id))
            {
                mg.delegateApprover = approverMap.get(g.id).sbaa__delegatedapprover__r.name;
                mg.delegateStart = approverMap.get(g.id).sbaa__delegationStart__c;
                mg.delegateEnd = approverMap.get(g.id).sbaa__delegationEnd__c;
                mg.approverId = approverMap.get(g.id).id;
            }
            groups.add(mg);
        }
        
        if (groups != null)
            system.debug('*** ldw getGroups have ' + groups.size() + groups);
        
        return groups;
    }
    
    public void myedit()
    {
        errorMsg = '';
    	isShow = false;   
        isEdit = true;
    }
    
    public void myCancel()
    {
        errorMsg = '';
        isShow = true;
        isEdit = false;
    }
    
    public void myClear()
    {
        theRec.Delegated_User__c = null;
        theRec.sbaa__DelegationStart__c = null;
        theRec.sbaa__DelegationEnd__c = null;
        mySave();
    }
    
    public void mySave()
    {
        system.debug('*** ldw save');
        
        errorMsg = '';
        
        //Validate
        if (theRec != null && theRec.Delegated_User__c != null)
        {
            system.debug('*** ldw delegated User = ' + theRec.Delegated_User__c);
            
            //Make sure the delegate has an approval record
            List<sbaa__approver__c> dList = [select id, sbaa__delegatedapprover__c, sbaa__delegatedApprover__r.sbaa__user__r.full_name__c,
                                             sbaa__delegationstart__c, sbaa__delegationend__c, Delegated_User__c
                                   from sbaa__approver__c where sbaa__user__c = :theRec.Delegated_User__c limit 1];
            List<User> uList = [select id, full_name__c from user where id = :theRec.Delegated_User__c and isactive = true];
                
            if (uList == null || uList.size() == 0)
            {
                errorMsg = 'No active user record exists for the Delegated User.  Record not saved.';
                
                return;
            }
            else if (dList == null || dList.size() == 0) 
            {
                system.debug('*** ldw need to create approver record for user ' + theRec.Delegated_User__c);
                
                User u = uList[0];
                sbaa__approver__c d = new sbaa__approver__c(name = u.full_name__c, sbaa__user__c = u.id);
                insert d;
                theRec.sbaa__delegatedApprover__c = d.id;
            }
            else
            {
                system.debug('*** ldw found approver record for user ' + theRec.Delegated_User__c);

                theRec.sbaa__DelegatedApprover__c = dList[0].id;
                
                //Warn if delegate also has a delegate
                sbaa__approver__c del = dList[0];
                if ((del.sbaa__DelegatedApprover__c != null) && 
                    del.sbaa__DelegationStart__c != null && del.sbaa__DelegationEnd__c != null &&
                    !(theRec.sbaa__DelegationEnd__c < del.sbaa__DelegationStart__c || theRec.sbaa__DelegationStart__c > del.sbaa__DelegationEnd__c)
                   )
                {
                    Date s = del.sbaa__DelegationStart__c;
                    date e = del.sbaa__DelegationEnd__c;
                    string f = del.sbaa__delegatedApprover__r.sbaa__user__r.full_name__c;
                    addErrorMsg('Warning:  Delegated User also has an active Delegate - ' + f + 
                                ' starting on ' + s.format() + ' and ending on ' + e.format() + 
                                '.<br/>Changes will save but approvals will NOT be forwarded to Delegate\'s Delegate.');
                }
            }
            
            //Make sure delegated user has an advanced approvals license
            List<PackageLicense> sbaaPkg = [select allowedlicenses, usedlicenses from PackageLicense where namespacePrefix = 'sbaa'];
            boolean isDev = [SELECT IsSandbox FROM Organization LIMIT 1].IsSandbox;
            
            if (sbaaPkg == null || sbaaPkg.size() == 0)
            {
                errorMsg = 'Error:  Cannot find Advanced Approvals installed package, cannot verify user licenses.  Record not saved.';
                return;
            }
            List<UserPackageLicense> sbaaUser = [select id from UserPackageLicense where packageLicense.namespacePrefix = 'sbaa' and userId = :uList[0].id];
            if (sbaaUser == null || sbaaUser.size() == 0)
            {
                if (sbaaPkg[0].usedLicenses < sbaaPkg[0].allowedLicenses || isDev)
                {
                    addUserLicense(uList[0].id, sbaaPkg[0].id);
                    addErrorMsg('Delegated User was given a license for the Advanced Approvals package.');
                }
                else
                {
                    errorMsg = 'Error:  No more available Advanced Approvals licenses for Delegated User.  Record not saved.';
                    return;
                }
            }
                
            //Warn on start dates in the past
            if (theRec.sbaa__DelegationStart__c < Date.today())
            {
                addErrorMsg('Warning:  Delegation Start is prior to today but only future approval requests will be delegated.');
            }
            
            addErrorMsg('Record saved successfully.');
        }
        else
        {
            system.debug('*** ldw no dummy owner, clearing delegated approver.');
        }        
            
        try{
            system.debug('*** ldw saving user\'s approver record');
            
            if (theRec.Delegated_User__c == null)
                theRec.sbaa__DelegatedApprover__c = null;
	
            update theRec;

            system.debug('*** ldw updating user\'s groups');
            
            if (groups != null)
            {
                //Deletegate any groups
                List<sbaa__approver__c> toUpd = new List<sbaa__approver__c>();
                for (MyGroup g : groups)
                {
                    if (!g.multiplemembers)
                    {
                        toUpd.add(new sbaa__approver__c(id = g.approverId, 
                                                        sbaa__delegatedApprover__c = theRec.sbaa__DelegatedApprover__c, 
                                                        sbaa__delegationStart__c = theRec.sbaa__DelegationStart__c,
                                                        sbaa__delegationEnd__c = theRec.sbaa__DelegationEnd__c));
                    }
                }
                
                if (toUpd != null && toUpd.size() > 0)
                {
                    update toUpd;
                }
            }
        }
        catch(DmlException ex){
            ApexPages.addMessages(ex);
            errorMsg = ex.getMessage();
            return;
        }
 
        isShow = true;
        isEdit = false;

        getRec();
    }

    private void addErrorMsg(string msg)
    {
        errorMsg += msg + '<br />';
    }
    
    @future
    public static void addUserLicense(id uId, id pId)
    {
        insert new UserPackageLicense(userId = uid, PackageLicenseId = pid);        
    }
}