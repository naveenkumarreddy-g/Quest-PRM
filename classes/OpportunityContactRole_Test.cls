@isTest(seealldata=false)
public class OpportunityContactRole_Test {

    private static testmethod void testLastDelete()
    {
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', true));				// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', true));			// if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', false));	// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', true));			// if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', true));		// Skip contact role validation
        upsert switches;
        
        Account a = TestGenerateData.createAccount();
        Opportunity o = TestGenerateData.createOpportunity(a.id);
        Contact c1 = TestGenerateData.createContact(a.id);
        contact c2 = TestGenerateData.createContact(a.id);
        
        OpportunityContactRole r = new OpportunityContactRole(opportunityId = o.id, contactId = c1.id);
        insert r;
        
        test.starttest();
        
        Opportunity opp = [select id, (select id from opportunityContactRoles) from opportunity where id = :o.id limit 1];
        
        boolean bError = false;
        
        try {
            delete opp.opportunityContactRoles;
        } catch (Exception e)
        {
            bError = true;
            system.assert(e.getmessage().contains('Cannot delete'));
            
            opp = [select id, (select id from opportunityContactRoles) from opportunity where id = :o.id limit 1];
            system.assert(opp.opportunityContactRoles != null && opp.opportunityContactRoles.size() == 1, 'Should still have 1 contact role');
        }
        
        system.assert(berror, 'Error should have been thrown');
    }
    
    private static testmethod void testNotLastDelete()
    {
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', true));				// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', true));			// if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', false));	// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', true));			// if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', true));		// Skip contact role validation
        upsert switches;
        
        Account a = TestGenerateData.createAccount();
        Opportunity o = TestGenerateData.createOpportunity(a.id);
        Contact c1 = TestGenerateData.createContact(a.id);
        contact c2 = TestGenerateData.createContact(a.id);
        
        OpportunityContactRole r = new OpportunityContactRole(opportunityId = o.id, contactId = c1.id);
        insert r;
        r = new OpportunityContactRole(opportunityId = o.id, contactId = c2.id);
        insert r;
        
        test.starttest();
        
        Opportunity opp = [select id, (select id from opportunityContactRoles where contactid = :c1.id) from opportunity where id = :o.id limit 1];
        
        boolean bError = false;
        
        delete opp.opportunityContactRoles;
        
        opp = [select id, (select id from opportunityContactRoles) from opportunity where id = :o.id limit 1];
        system.assert(opp.opportunityContactRoles != null && opp.opportunityContactRoles.size() == 1, 'Should still have 1 contact role');
        
    }
    
    private static testmethod void testLastDelete_skipValidation()
    {
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', true));				// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', true));			// if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', false));	// if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', true));			// if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', false));		// Skip contact role validation
        upsert switches;
        
        Account a = TestGenerateData.createAccount();
        Opportunity o = TestGenerateData.createOpportunity(a.id);
        Contact c1 = TestGenerateData.createContact(a.id);
        contact c2 = TestGenerateData.createContact(a.id);
        
        OpportunityContactRole r = new OpportunityContactRole(opportunityId = o.id, contactId = c1.id);
        insert r;
        
        test.starttest();
        
        Opportunity opp = [select id, (select id from opportunityContactRoles) from opportunity where id = :o.id limit 1];
        
        boolean bError = false;
        
        try {
            delete opp.opportunityContactRoles;
        } catch (Exception e)
        {
            bError = true;
            system.assert(e.getmessage().contains('Cannot delete'));
        }
        
        system.assert(!berror, 'No error should have been thrown - bypassing validation');

        opp = [select id, (select id from opportunityContactRoles) from opportunity where id = :o.id limit 1];
        system.assert(opp.opportunityContactRoles != null && opp.opportunityContactRoles.size() == 0, 'Should have been able to delete last contact role');
    }
    
    /*  adderror in a trigger apparently doesn't work the way I though.  I thought by adding the error to a record it would allow
     *  successful delete where possible and stop when it fails the validation.  It rolls back everything so no deletes happen.
    private static testmethod void testBulkDelete()
    {
        Account a = TestGenerateData.createAccount();
        Opportunity o = TestGenerateData.createOpportunity(a.id);
        Contact c1 = TestGenerateData.createContact(a.id);
        contact c2 = TestGenerateData.createContact(a.id);
        
        OpportunityContactRole r = new OpportunityContactRole(opportunityId = o.id, contactId = c1.id);
        insert r;
        r = new OpportunityContactRole(opportunityId = o.id, contactId = c2.id);
        insert r;
        
        Opportunity o2 = TestGenerateData.createOpportunity(a.id);
        r = new OpportunityContactRole(opportunityId = o2.id, contactId = c1.id);
        insert r;
        
        test.starttest();
        
		list<OpportunityContactRole> toDel = [select id from opportunityContactRole where contactid = :c1.id];
        
        boolean bError = false;
        
        try {
            delete toDel;
        } catch (Exception e)
        {
            bError = true;
            system.assert(e.getmessage().contains('Cannot delete'));
            
            for (Opportunity opp : [select id, (select id from opportunityContactRoles) from opportunity where id = :o.id or id = :o2.id])
            {
                system.debug('*** ldw ' + opp.opportunitycontactroles.size() + ' ' + (opp.id == o.id) + ' ' + (opp.id == o2.id) );
                
                system.assert(opp.opportunityContactRoles != null && opp.opportunityContactRoles.size() == 1, 'Should still have 1 contact role');
            }
        }
        
        system.assert(berror, 'Error should have been thrown');
    }    
    */
}