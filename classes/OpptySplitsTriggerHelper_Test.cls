@isTest(seeAllData=false)
public class OpptySplitsTriggerHelper_Test 
{
    //
    private static Opportunity o;
    private static Profile p;
    private static Account enduser;
    private static User u1;
    private static User u2;
    private static User u3;
    private static User u4;
    private static User u5;
    private static Map<String, OpportunitySplitType> opptySplitTypes;
    
    private static void createData()
    {
        id rtDefault = Schema.SObjectType.Account.RecordTypeInfosByName.get('Default Account Record Type').RecordTypeId;
        id rtPartner = Schema.SObjectType.Account.RecordTypeInfosByName.get('Partner Account Record Type').RecordTypeId;
        
        TestGenerateData.createTriggerSwitch('OpportunityHandler', true);			// if true then exit
        TestGenerateData.createTriggerSwitch('Product Sales Credit', true);			// if false then exit
        TestGenerateData.createTriggerSwitch('OpportunityHandlerLineItem', false);	// if true then exit
        TestGenerateData.createTriggerSwitch('Oppty Forecast Product', true);		// if false then exist
        TestGenerateData.createTriggerSwitch('Contact_Role_Validation', false);		// Skip contact role validation
        
        opptySplitTypes = new map<string, opportunitysplittype>();
        for (OpportunitySplitType s : [SELECT Id, DeveloperName, MasterLabel FROM OpportunitySplitType])
        {
            opptySplitTypes.put(s.MasterLabel, s);      
        }                
        
        enduser = new Account(Name = 'end user account', Type = 'Commercial', RecordTypeId = rtDefault);
        insert enduser;
        
        o = TestGenerateData.createOpportunity(endUser.Id);
        
        p = [Select id from Profile where  name = 'Quest Sales Rep' LIMIT 1];
        
        User usr = [Select id from User where Id = :UserInfo.getUserId()];
        System.RunAs(usr)
        {
            string fName = 'Lauren';
            string lName = 'Wright';
            string thealias = (fname+lname).left(8);
            string theEmail = fname+'.'+lname+'@quest.com.invalid';
            u1 = new User(firstName = fname, LastName = lname, Alias = thealias, Email = theemail, 
                               UserName = theemail, ProfileId = p.id, Siebel_UserName__c = thealias, 
                               EmailEncodingKey ='ISO-8859-1', LanguageLocaleKey = 'en_US', TimeZoneSidKey = 'America/Indiana/Indianapolis', LocaleSidKey = 'en_US');
            insert u1;
            
            fname = 'Emma';
            lName = 'Wright';
            thealias = (fname+lname).left(8);
            theEmail = fname+'.'+lname+'@quest.com.invalid';
            u2 = new User(firstName = fname, LastName = lname, Alias = thealias, Email = theemail, 
                               UserName = theemail, ProfileId = p.id, Siebel_UserName__c = thealias, 
                               EmailEncodingKey ='ISO-8859-1', LanguageLocaleKey = 'en_US', TimeZoneSidKey = 'America/Indiana/Indianapolis', LocaleSidKey = 'en_US');
            insert u2;
            
            fname = 'Allen';
            lName = 'Wright';
            thealias = (fname+lname).left(8);
            theEmail = fname+'.'+lname+'@quest.com.invalid';
            u3 = new User(firstName = fname, LastName = lname, Alias = thealias, Email = theemail, 
                               UserName = theemail, ProfileId = p.id, Siebel_UserName__c = thealias, 
                               EmailEncodingKey ='ISO-8859-1', LanguageLocaleKey = 'en_US', TimeZoneSidKey = 'America/Indiana/Indianapolis', LocaleSidKey = 'en_US');
            insert u3;
            
            fname = 'John';
            lName = 'Knutson';
            thealias = (fname+lname).left(8);
            theEmail = fname+'.'+lname+'@quest.com.invalid';
            u4 = new User(firstName = fname, LastName = lname, Alias = thealias, Email = theemail, 
                               UserName = theemail, ProfileId = p.id, Siebel_UserName__c = thealias, 
                               EmailEncodingKey ='ISO-8859-1', LanguageLocaleKey = 'en_US', TimeZoneSidKey = 'America/Indiana/Indianapolis', LocaleSidKey = 'en_US');
            insert u4;   
            
            fname = 'Vivian';
            lName = 'Knutson';
            thealias = (fname+lname).left(8);
            theEmail = fname+'.'+lname+'@quest.com.invalid';
            u5 = new User(firstName = fname, LastName = lname, Alias = thealias, Email = theemail, 
                               UserName = theemail, ProfileId = p.id, Siebel_UserName__c = thealias, 
                               EmailEncodingKey ='ISO-8859-1', LanguageLocaleKey = 'en_US', TimeZoneSidKey = 'America/Indiana/Indianapolis', LocaleSidKey = 'en_US');
            insert u5;              
        }
    }
    
    private static testmethod void test_addSplits()
    {
        createData();

        test.startTest();
        
        string firstKey = opptySplitTypes.keySet().iterator().next();
        
        //Adding splits
        List<OpportunitySplit> addSplits = new List<OpportunitySplit>();
        OpportunitySplit os = new OpportunitySplit();
        os.SplitNote = 'Test';
        os.SplitOwnerId = u2.id; 
        os.SplitPercentage = 50.0;
        os.SplitTypeId = opptySplitTypes.get(firstKey).id;
        os.OpportunityId = o.id;  
        addSplits.add(os);

        os = new OpportunitySplit();
        os.SplitNote = 'Test';
        os.SplitOwnerId = u3.id; 
        os.SplitPercentage = 50.0;
        os.SplitTypeId = opptySplitTypes.get(firstKey).id;
        os.OpportunityId = o.id;  
        addSplits.add(os);
        
        insert addsplits;
        
        test.stopTest();

		//Verify team
		for (OpportunityTeamMember t : [select id, OpportunityId, UserId, user.full_name__c, OpportunityAccessLevel, TeamMemberRole
                               			from OpportunityTeamMember where opportunityid = :o.id])
        {
            system.debug('*** ldw opptySplits_test ' + t);
            system.assert(t.userid == userinfo.getuserid() || t.userid == u2.id || t.userid == u3.id, 'User ' + t.user.full_name__c + ' isnt in my list');
            system.assert(t.opportunityaccesslevel == 'Edit' || t.opportunityaccesslevel == 'All', 'Invalid access level ' + t.opportunityaccesslevel + ' for user ' + t.user.full_name__c);
            system.assert(t.teammemberrole == 'Sales Rep' || t.teammemberrole == 'Opportunity Owner', 'Invalid team member role ' + t.teammemberrole + ' for user ' + t.user.full_name__c);
        }
        
    }
    
    private static testmethod void test_deleteSplits()
    {
        createData();

		string firstKey = opptySplitTypes.keySet().iterator().next();
        
        //Adding splits
        List<OpportunitySplit> addSplits = new List<OpportunitySplit>();
        OpportunitySplit os = new OpportunitySplit();
        os.SplitNote = 'Test';
        os.SplitOwnerId = u2.id; 
        os.SplitPercentage = 50.0;
        os.SplitTypeId = opptySplitTypes.get(firstKey).id;
        os.OpportunityId = o.id;  
        addSplits.add(os);

        os = new OpportunitySplit();
        os.SplitNote = 'Test';
        os.SplitOwnerId = u3.id; 
        os.SplitPercentage = 50.0;
        os.SplitTypeId = opptySplitTypes.get(firstKey).id;
        os.OpportunityId = o.id;  
        addSplits.add(os);
        
        List<OpportunityTeamMember> addOT = new List<OpportunityTeamMember>();
        OpportunityTeamMember ot = new OpportunityTeamMember();  
        ot.OpportunityId = o.Id;  
        ot.UserId = u4.Id; 
        ot.TeamMemberRole = 'Executive Sponsor';
        addOT.add(ot);
        ot = new OpportunityTeamMember();  
        ot.OpportunityId = o.Id;  
        ot.UserId = u5.Id; 
        ot.TeamMemberRole = 'Executive Sponsor';
        addOT.add(ot);

        insert addSplits;
        insert addOT;
        
        test.startTest();
        
        //Delete Splits
        List<OpportunitySplit> toDel = [select id from opportunitysplit 
                                        where opportunityid = :o.id and (splitownerid = :u2.id or splitownerid = :u3.id)];
        delete toDel;

        test.stopTest();

		//Verify team
		List<OpportunityTeamMember> ret = [select id, OpportunityId, UserId, user.full_name__c, OpportunityAccessLevel, TeamMemberRole
                               			from OpportunityTeamMember where opportunityid = :o.id and teammemberrole = 'Executive Sponsor'];
		system.assert(ret.size() == 2, 'Should have 2 non-split team members');
    }

}