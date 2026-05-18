//TEST CLASS:  Approver_Test

trigger Approver on sbaa__Approver__c (before insert, before update) {
    //LDW Advanced Approvals - Approver object comes with just and ID field not a name and it's not a lookup
    //		to the group object. This creates a mess when moving between environments.  Created a custom name 
    //		field and the trigger will keep the group ID in sync with the name on insert and any update.

	//Get distinct list of group names    
    set<string> nameSet = new set<string>();
    for (sbaa__approver__c app : trigger.new)
    {
        if (app.Group_Name__c != null && app.Group_Name__c != '')
        {
            nameSet.add(app.Group_Name__c);
        }
    }

    system.debug('*** ldw approver trigger have ' + nameSet.size() + ' group names');
    
    //exit if nothing to process
	if (nameSet.size() == 0) return;
    
    system.debug('*** ldw approver trigger searching groups');
    
    //Get a map of group names to ID
    Map<string, id> nameMap = new map<string, id>();
    for (Group g : [select id, name from group where name in :nameSet])
    {
        nameMap.put(g.name, g.id);
    }

    system.debug('*** ldw approver trigger updating records');
    
    //Populate the group ID.  Not everything uses a group though, some are just users so only
    //put "not found" if there's a group name but no matching group record.  Approvers without
    //group name are left alone.
    for (sbaa__approver__c app : trigger.new)
    {
        string groupId = '';
        if (app.group_name__c != null && app.group_name__c != '')
        {
            if (nameMap.containsKey(app.group_name__c))
            {
                groupId = nameMap.get(app.Group_Name__c);
            } else {
                groupId = 'Group Not Found';
            }
            
            system.debug('*** ldw approver trigger updating approver ' + app.sbaa__groupId__c + ' with group Id ' + groupId);
            
            app.sbaa__groupId__c = groupId;
        }
    }
}