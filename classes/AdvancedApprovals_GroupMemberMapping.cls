public class AdvancedApprovals_GroupMemberMapping {

    public static Map<string, myGroup> sourceGroupMap = new Map<string, myGroup>();
    
    public static void touchApproverGroups()
    {
        //Touch approver groups
        List<sbaa__Approver__c> toUpd = [select id, group_name__c, sbaa__groupId__c from sbaa__Approver__c where group_name__c != null and group_name__c != ''];
        for (sbaa__Approver__c a : toUpd)
            a.sbaa__groupid__c = '.';
        
        update toUpd;
    }
    
    public static void doMapping()
    {
        // ** Load map from source system - Approval Groups to Users Mapping Logic.xlsx
        addSource('AA - AMER Deal Desk', 'Shannon Kekuna');
        addSource('AA - AMER Deal Desk', 'Joann King');
        addSource('AA - AMER Deal Desk', 'Amber Rickman');
        addSource('AA - AMER Director Sales Support', 'Troy Steen');
        addSource('AA - AMER DP MSP Management', 'Robert Adams');
        addSource('AA - AMER DP Pro Services Leader', 'Scott Hetrick');
        addSource('AA - AMER DP Sales Leader', 'Robert Adams');
        addSource('AA - AMER EMEA UEM Pro Services Leader', 'Jeff Harris');
        addSource('AA - AMER EMEA UEM Sales Leader', 'Calvin Childs');
        addSource('AA - AMER IM MSP Management', 'Jon Hale');
        addSource('AA - AMER IM Pro Services Leader', 'Mark Gowdy');
        addSource('AA - AMER InterCoCrossSell - Other', 'Danny Ward');
        addSource('AA - AMER Legal', 'Brad Haque');
        addSource('AA - AMER Legal', 'Daniel Rothenberg');
        addSource('AA - AMER Legal', 'Doug Wakeman');
        addSource('AA - AMER Legal', 'David Younker');
        addSource('AA - AMER Legal', 'Scott Johnston');
        addSource('AA - AMER Legal', 'Tiffany Joseph');
        addSource('AA - AMER OI Pro Services Director', 'Mark Ruwoldt');
        addSource('AA - AMER OI Pro Services Leader', 'Gordon White');
        addSource('AA - AMER OI Sales Leader', 'Edwin Bowman');
        addSource('AA - AMER OI Syslog Sales Leader', 'Larry Chinski');
        addSource('AA - AMER PM Pro Services Director', 'Joshua Shannon');
        addSource('AA - AMER PM Pro Services Leader', 'Allison Inouye');
        addSource('AA - AMER/EMEA OI MSP Management', 'Gordon White');
        addSource('AA - AMER/EMEA PM MSP Management', 'Peter terSteeg');
        addSource('AA - AMER/EMEA UEM MSP Management', 'Gordon White');
        addSource('AA - APJ Deal Desk', 'Marie Wycherley');
        addSource('AA - APJ DP MSP Management', 'Matt Vitale');
        addSource('AA - APJ DP Pro Services Leader', 'George Condos');
        addSource('AA - APJ DP Sales Leader', 'Boris Ivancic');
        addSource('AA - APJ Field Ops Director', 'Greg Molyneux');
        addSource('AA - APJ IM Field Ops Director', 'Greg Molyneux');
        addSource('AA - APJ IM MSP Management', 'Mark Gowdy');
        addSource('AA - APJ IM Pro Services Leader', 'George Condos');
        addSource('AA - APJ IM Sales Leader', 'Boris Ivancic');
        addSource('AA - APJ Legal', 'Mike Peevey');
        addSource('AA - APJ OI BU Controller - Syslog Safeg', 'Christopher Stock');
        addSource('AA - APJ OI Field Ops Director', 'Greg Molyneux');
        addSource('AA - APJ OI MSP Management', 'Leigh Ann Campbell');
        addSource('AA - APJ OI Pro Services Director', 'Stephen Herman');
        addSource('AA - APJ OI Pro Services Leader', 'Gordon White');
        addSource('AA - APJ OI Pro Services Manager', 'George Condos');
        addSource('AA - APJ OI Sales Leader', 'Boris Ivancic');
        addSource('AA - APJ PM Field Ops Director', 'Greg Molyneux');
        addSource('AA - APJ PM MSP Management', 'Leigh Ann Campbell');
        addSource('AA - APJ PM Pro Services Director', 'George Condos');
        addSource('AA - APJ PM Pro Services Leader', 'George Condos');
        addSource('AA - APJ PM Sales Leader', 'Boris Ivancic');
        addSource('AA - APJ Quest Pro Services Manager', 'George Condos');
        addSource('AA - APJ UEM MSP Management', 'Gordon White');
        addSource('AA - APJ UEM Pro Services Leader', 'George Condos');
        addSource('AA - APJ UEM Sales Leader', 'Boris Ivancic');
        addSource('AA - APJ/EMEA InterCoCrossSell - Other', 'Brid Doyle');
        addSource('AA - AR - Finance', 'Mari Corona');
        addSource('AA - AR - Finance', 'Claudia Lozano');
        addSource('AA - AR - Finance', 'Ben Wempe');
        addSource('AA - AR - Finance', 'Agustin Delgado');
        addSource('AA - AR - Finance', 'Sara Barton');
        addSource('AA - AR - Finance', 'Aiden Lyne');
        addSource('AA - DP Finance', 'Gary Rigsby');
        addSource('AA - DP VP & GM', 'Matt Vitale');
        addSource('AA - EMEA Deal Desk', 'Marie Wycherley');
        addSource('AA - EMEA Deal Desk', 'Martina Kuecherer');
        addSource('AA - EMEA Deal Desk', 'Marnie Caddle');
        addSource('AA - EMEA DP MSP Management', 'Brad Gardiner');
        addSource('AA - EMEA DP Pro Services Leader', 'Scott Hetrick');
        addSource('AA - EMEA DP Pro Services Manager', 'Rupert Miller');
        addSource('AA - EMEA DP Pro Services Manager', 'Andy Lawrie');
        addSource('AA - EMEA DP Pro Services Manager', 'Kevin Stanton');
        addSource('AA - EMEA DP Sales Leader', 'Brad Gardiner');
        addSource('AA - EMEA IM MSP Management', 'Manuel Nadal');
        addSource('AA - EMEA IM Pro Services Leader', 'Ales Zeman');
        addSource('AA - EMEA IM Pro Services Manager', 'Farooq Hussain');
        addSource('AA - EMEA IM Pro Services Manager', 'John Coady');
        addSource('AA - EMEA IM Pro Services Manager', 'Rupert Miller');
        addSource('AA - EMEA IM Pro Services Manager', 'Wiebke Dautert');
        addSource('AA - EMEA IM Pro Services Manager', 'William Barfoot');
        addSource('AA - EMEA IM Pro Services Manager', 'Phil Welsh');
        addSource('AA - EMEA IM Pro Services Manager', 'Ales Zeman');
        addSource('AA - EMEA IM Pro Services Manager', 'Joel Chenelat');
        addSource('AA - EMEA IM Pro Services Manager', 'Pablo Sanchez');
        addSource('AA - EMEA IM Sales Leader', 'Manuel Nadal');
        addSource('AA - EMEA Legal', 'Brad Haque');
        addSource('AA - EMEA Legal', 'Damon Young');
        addSource('AA - EMEA Legal', 'Daniel Rothenberg');
        addSource('AA - EMEA Legal', 'Zsuzsa Czebe');
        addSource('AA - EMEA Legal', 'Oliver Blechschmidt');
        addSource('AA - EMEA Legal', 'Catherine-Ann Counihan');
        addSource('AA - EMEA Legal', 'Claire Sobiak');
        addSource('AA - EMEA OI Pro Services Director', 'Gordon Patzschke');
        addSource('AA - EMEA OI Pro Services Leader', 'Gordon White');
        addSource('AA - EMEA OI Pro Services Manager', 'Alexander Klink');
        addSource('AA - EMEA OI Pro Services Manager', 'Chris Rudd');
        addSource('AA - EMEA OI Sales Leader', 'Ian Sutherland');
        addSource('AA - EMEA PM Pro Services Director', 'Ian Simpson');
        addSource('AA - EMEA PM Pro Services Leader', 'Allison Inouye');
        addSource('AA - EMEA PM Pro Services Manager', 'Farooq Hussain');
        addSource('AA - EMEA PM Pro Services Manager', 'John Coady');
        addSource('AA - EMEA PM Pro Services Manager', 'Rupert Miller');
        addSource('AA - EMEA PM Pro Services Manager', 'Wiebke Dautert');
        addSource('AA - EMEA PM Pro Services Manager', 'William Barfoot');
        addSource('AA - EMEA PM Pro Services Manager', 'Phil Welsh');
        addSource('AA - EMEA PM Pro Services Manager', 'Ales Zeman');
        addSource('AA - EMEA PM Pro Services Manager', 'Joel Chenelat');
        addSource('AA - EMEA PM Pro Services Manager', 'Pablo Sanchez');
        addSource('AA - EMEA PM Sales Leader', 'Paul Virgili');
        addSource('AA - EMEA UEM Pro Services Manager', 'Rupert Miller');
        addSource('AA - Global CEO / CFO', 'Carolyn McCarthy');
        addSource('AA - Global CEO / CFO', 'Jeff Hawn');
        addSource('AA - Global Compliance Audit Approval', 'Benjamin Morgan');
        addSource('AA - IM Finance', 'Bradley Zapalac');
        addSource('AA - IM VP & GM', 'Kathleen Owens');
        addSource('AA - LATAM IM Sales Leader', 'Marco Fontenelle');
        addSource('AA - LATAM Legal', 'Brad Haque');
        addSource('AA - LATAM Legal', 'Daniel Rothenberg');
        addSource('AA - LATAM Legal', 'Mauricio Gris');
        addSource('AA - LATAM Legal', 'Tiffany Joseph');
        addSource('AA - LATAM OI Pro Services Manager', 'Marcelo Luis');
        addSource('AA - LATAM PM Sales Leader', 'Marco Fontenelle');
        addSource('AA - LATAM Quest Pro Services Manager', 'Rogerio Soares');
        addSource('AA - NAM DP Pro Services Manager', 'Eddie Huang');
        addSource('AA - NAM DP Pro Services Manager', 'Scott Hetrick');
        addSource('AA - NAM IM Pro Services Manager', 'Lori Wittal');
        addSource('AA - NAM IM Pro Services Manager', 'Mark Gowdy');
        addSource('AA - NAM IM Sales Leader', 'Jon Hale');
        addSource('AA - NAM OI Pro Services Manager', 'Ward Buchanan');
        addSource('AA - NAM PM Pro Services Manager', 'Jason Scott');
        addSource('AA - NAM PM Pro Services Manager', 'Ara Carter');
        addSource('AA - NAM PM Pro Services Manager', 'Allison Inouye');
        addSource('AA - NAM PM Pro Services Manager', 'Joshua Shannon');
        addSource('AA - NAM PM Pro Services Manager', 'Armando Lio');
        addSource('AA - NAM PM Pro Services Manager', 'Gail Coulthard');
        addSource('AA - NAM PM Pro Services Manager', 'Rogerio Soares');
        addSource('AA - NAM PM Sales Leader', 'Steve Harvey');
        addSource('AA - NAM UEM Pro Services Manager', 'David Matar');
        addSource('AA - NAM UEM Pro Services Manager', 'Mark Gonzales');
        addSource('AA - OI Finance', 'Danny Ward');
        addSource('AA - OI Premier Support Approval', 'Gordon White');
        addSource('AA - OI VP & GM', 'David Earhart');
        addSource('AA - PM Finance', 'Danny Ward');
        addSource('AA - PM VP & GM', 'Michael Tweddle');
        addSource('AA - Quest Premier Support Approval', 'Joe Kuderer');
        addSource('AA - UEM Finance', 'Carissa Kell');
        addSource('AA - UEM VP & GM', 'Gary Broadwater');
        
        // Get the target system groups
        Map<string, myGroup> destGroupMap = new Map<string, myGroup>();
        Map<string, id> groupMemberIdMap = new Map<string, id>();
		for (Group g : [select id, name, (select id, userorgroupid from groupmembers) from group where name like 'AA - %'])
        {
            destGroupMap.put(g.name, new myGroup(g.name));
            destGroupMap.get(g.name).groupId = g.id;
            if (g.groupMembers != null)
            {
                for (GroupMember m : g.groupMembers)
                {
                	destGroupMap.get(g.name).userMapByid.put(m.userorgroupid, '');
                    
                    string sKey = g.id + '|' + m.userorgroupId;
                    groupMemberIdMap.put(sKey, m.id);
                }
            }
        }
        
        // get the target system users
        Map<id, User> userMap = new Map<id, user>();
        Map<string, id> userNameMap = new Map<string, id>();
        for (User u : [select id, full_name__c, isactive, profile.name from user])
        {
            userMap.put(u.id, u);
            userNameMap.put(u.Full_Name__c, u.id);
        }
 
        // Map target system group members
        for (myGroup g : destGroupMap.values())
        {
            for (id u : g.userMapById.keyset())
            {
                //Map user ID to full name
                g.userMapById.put(u, userMap.get(u).full_name__c);
                g.userMap.put(userMap.get(u).full_name__c, u);
            }
        }

        // Which groups are missing
        List<group> toAdd = new List<Group>();
		for (string s : sourceGroupMap.keyset())
        {
            if (!destGroupMap.containskey(s))
            {
                system.debug('*** ldw MISSING GROUP ' + s);
                toAdd.add(new group(name = s));
            }
        }

        // Add missing groups
        system.debug('*** ldw adding ' + toAdd.size() + ' groups');
        if (toAdd.size() > 0)
        {
        	insert toAdd;
            for (Group g : toAdd)
            {
                destGroupMap.put(g.name, new myGroup(g.name));
                destGroupMap.get(g.name).groupId = g.id;
            }
        }
        
        // Which groups are extra
        List<Group> toDel = new List<Group>();
        for (string s : destGroupMap.keyset())
        {
            if (!sourceGroupMap.containskey(s))
            {
                system.debug('*** ldw EXTRA GROUP ' + s);
                toDel.add(new group(id = destGroupMap.get(s).groupId, name = s));
            }
        }
        
        //Delete extra gruops
        system.debug('*** ldw deleting ' + toDel.size() + ' groups');
        if (toDel.size() > 0)
        {
            for (group g : toDel)
            {
				destGroupMap.remove(g.name);
            }
            delete toDel;
        }
        
        
        //Check
        /*for (myGroup g : destGroupMap.values())
        {
        	system.debug('*** ldw CHECK group ' + g.groupId + ', ' + g.groupName);
            for (id u : g.userMapById.keyset())
            {
                system.debug('*** ldw CHECK user id ' + u + ', ' + g.usermapbyid.get(u));
            }
            for (string u : g.usermap.keyset())
            {
                system.debug('*** ldw CHECK user name ' + u + ', ' + g.usermap.get(u));
            }
                
        }
        */
        
        // Check users
        
        // Which users are missing
        List<groupMember> toAddGM = new List<GroupMember>();
		for (myGroup s : sourceGroupMap.values())
        {
            myGroup d = destGroupMap.get(s.groupName);
            
            for (string u : s.userMap.keyset())
            {
                if (!d.usermap.containskey(u))
                {
                    system.debug('*** ldw MISSING USER ' + s.groupName + ', ' + u);
                    if (usernamemap.containskey(u))
                    {
                        if (!usermap.get(usernamemap.get(u)).isactive)
                            system.debug('*** ldw INACTIVE USER ' + d.groupName + ', ' + u);

                        User x = usermap.get(usernamemap.get(u));
                        
                        if (x.profile.name == 'Chatter Free User')
                        {
                            system.debug('*** ldw CANNOT ADD CHATTER FREE USER ' + d.groupName + ', ' + u);
                        }
                        else
                        {
                            GroupMember gm = new GroupMember(groupId = d.groupId, userorgroupId = usernamemap.get(u));
                            toAddGm.add(gm);
                        }
                    }
                    else
                    {
                        system.debug('*** ldw USER DOES NOT EXIST ' + u);
                    }
                }
            }
        }

        // Add missing group members
        system.debug('*** ldw adding ' + toAddGM.size() + ' group members');
        if (toAddGM.size() > 0)
        {
        	insert toAddGM;
        }        
        
        // Which users are extra / inactive
        List<GroupMember> toDelGM = new List<GroupMember>();
        for (myGroup d : destGroupMap.values())
        {
            myGroup s = sourceGroupMap.get(d.groupName);
            
            for (string u : d.usermap.keyset())
            {
                if (!usermap.get(d.usermap.get(u)).isactive)
                    system.debug('*** ldw INACTIVE USER ' + d.groupName + ', ' + u);
                    
                if (!s.usermap.containskey(u))
                {
                    system.debug('*** ldw EXTRA USER ' + d.groupName + ', ' + u);
                    
                    string sKey = d.groupId + '|' + d.usermap.get(u);
                    if (groupMemberIdMap.containskey(sKey))
                    {
                        toDelGM.add(new groupmember(id = groupMemberIdMap.get(sKey)));
                    }
                }
            }
        }
        
        //Delete extra users
        system.debug('*** ldw deleting ' + toDelGM.size() + ' group members');
        if (toDelGM.size() > 0)
        {
            delete toDelGM;
        }        
    }
 
    private static void addSource(string groupName, string userName)
    {
        if (sourceGroupMap.containskey(groupName))
        {
            sourceGroupMap.get(groupname).usermap.put(userName, null);
        }
        else
        {
            sourceGroupMap.put(groupName, new myGroup(groupName, userName));
        }
    }

    public class myGroup
    {
        string groupName = '';
        id groupId = null;
        map<string, id> userMap = new map<string, id>();
        map<id, string> userMapById = new map<id, string>();
        
        public myGroup(string g, string u)
        {
            groupName = g;
			userMap.put(u, null);			
        }
        
        public myGroup(string g)
        {
            groupName = g;
        }
    }    



    /**
     @see FakeTestCoverage_Test for explanation
     */
/*
    public static void fakeIt() {
        Integer i =0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
    }
*/
    
}