// TEST CLASS:  EmailTemplate_Test

trigger EmailTemplate on sbaa__EmailTemplate__c (before insert, before update) {
    //LDW Advanced Approvals - Approval Email Template object comes with  ID field and a name and it's not a lookup
    //		to the std template object. This creates a mess when moving between environments.  Created a custom 
    //		trigger to keep the template ID in sync with the name on insert and any update.

	//Get distinct list of group names    
    set<string> nameSet = new set<string>();
    for (sbaa__EmailTemplate__c app : trigger.new)
    {
        if (app.Name != null && app.Name != '')
        {
            nameSet.add(app.Name);
        }
    }

    system.debug('*** ldw emailtemplate trigger have ' + nameSet.size() + ' template names');
    
    //exit if nothing to process
	if (nameSet.size() == 0) return;
    
    system.debug('*** ldw emailtemplate trigger searching groups');
    
    //Get a map of group names to ID
    Map<string, id> nameMap = new map<string, id>();
    for (EmailTemplate g : [select id, name from EmailTemplate where name in :nameSet])
    {
        nameMap.put(g.name, g.id);
    }

    system.debug('*** ldw emailtemplate trigger updating records');
    
    //Populate the template ID.  
    for (sbaa__EmailTemplate__c app : trigger.new)
    {
        string templateId = '';
        if (nameMap.containsKey(app.name))
        {
            templateId = nameMap.get(app.name);
        } else {
            templateId = 'Template Not Found';
        }
        
        system.debug('*** ldw emailtemplate trigger updating emailtemplate ' + app.sbaa__TemplateId__c + ' with template Id ' + templateId);
        
        app.sbaa__TemplateId__c = templateId;
    }
}