trigger OpportunityContactRole on OpportunityContactRole (before delete) {

    if (trigger.isbefore && trigger.isdelete)
    {
        if (!Utils.isContactRoleValidationOn()) return;
        
        //LDW SOQL query cleanup - check that user isn't deleting last oppty contact role
        set<id> opptyId = new set<id>();
        set<id> roleId = new set<id>();
        for (OpportunityContactRole r : trigger.old)
        {
            opptyId.add(r.opportunityId);
            roleId.add(r.id);
        }
    
        if (opptyId != null && opptyId.size() > 0)
        {
            Set<id> cannotDelete = new set<id>();
            for (Opportunity o : [select id, (select id from OpportunityContactRoles where not id in :roleId) 
                                  from opportunity where recordtype.name != 'Hidden Record' and id in :opptyId])
            {
                if (o.OpportunityContactRoles == null || o.OpportunityContactRoles.size() == 0)
                {
                    cannotDelete.add(o.id);
                }
            }
            
            if (cannotDelete != null && cannotDelete.size() > 0)
            {
                for (OpportunityContactRole r : trigger.old)
                {
                    if (cannotDelete.contains(r.opportunityId))
                        r.addError('Cannot delete the last opportunity role.  Either change the contact or create a new record then delete this one.');
                }
            }
        }
    }
}