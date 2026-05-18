/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class provides unit test code coverage for the RVCustomizeUnitTesting class.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
@IsTest @TestVisible
private class RVCustomizeUnitTestingTest {
    
    private static RVUserData userData = new RVUserData();

    @TestVisible
    static testMethod void testBehavior() {
        List<rvpe__RVAccount__c> rvAccounts = RVTestEngine.createRVAccounts();
        
        List<rvpe__RVMember__c> rvMembers = RVTestEngine.createRVMembers();
        
        List<Account> sfAccounts = RVTestEngine.createAccounts();
        
        List<Contact> sfContacts = RVTestEngine.createContacts();
        
        List<Lead> sfLeads = new List<Lead> {
            new Lead(FirstName = 'Mickey', LastName = 'Mouse'),
            new Lead(FirstName = 'Mini', LastName = 'Mouse'),
            new Lead(FirstName = 'Don', LastName = 'Duck')
        };
        
        List<Opportunity> opportunities = new List<Opportunity> {
            new Opportunity(Name = 'Of a Lifetime'),
            new Opportunity(Name = 'Too good to be TRUE'),
            new Opportunity(Name = 'How could you pass it up?')
        };
        
        System.assertEquals(3, rvAccounts.size());
        System.assertEquals(3, rvMembers.size());
        System.assertEquals(3, sfAccounts.size());
        System.assertEquals(3, sfContacts.size());
        System.assertEquals(3, sfLeads.size());
        System.assertEquals(3, opportunities.size());
        
        RVCustomizeUnitTesting customizationClass = new RVCustomizeUnitTesting();
        
        // Events from Impartner product unit testing.
        customizationClass.onEventBeforeTestObjectGeneration (userData);
        customizationClass.onEventGetFiscalYearMode(userData);
        customizationClass.onEventBeforeRVAccountInsert (userData, rvAccounts[0]);
        customizationClass.onEventAfterRVAccountsInsert (userData, rvAccounts);
        customizationClass.onEventGetRVAccountExistingSFDCObjectIdFieldName(userData);
        customizationClass.onEventBeforeRVAccountUpdate (userData, rvAccounts[0]);
        customizationClass.onEventAfterRVAccountsUpdate (userData, rvAccounts);
        customizationClass.onEventBeforeRVMemberInsert (userData, rvMembers[0]);
        customizationClass.onEventAfterRVMembersInsert (userData, rvMembers);
        customizationClass.onEventGetRVMemberExistingSFDCObjectIdFieldName(userData);
        customizationClass.onEventBeforeRVMemberUpdate (userData, rvMembers[0]);
        customizationClass.onEventAfterRVMembersUpdate (userData, rvMembers);
        customizationClass.onEventBeforeAccountInsert (userData, sfAccounts[0]);
        customizationClass.onEventAfterAccountsInsert (userData, sfAccounts);
        customizationClass.onEventBeforeAccountUpdate (userData, sfAccounts[0]);
        customizationClass.onEventAfterAccountsUpdate (userData, sfAccounts);
        customizationClass.onEventBeforeContactInsert (userData, sfContacts[0]);
        customizationClass.onEventAfterContactsInsert (userData, sfContacts);
        customizationClass.onEventBeforeContactUpdate (userData, sfContacts[0]);
        customizationClass.onEventAfterContactsUpdate (userData, sfContacts);
        customizationClass.onEventBeforeLeadInsert (userData, sfLeads[0]);
        customizationClass.onEventAfterLeadsInsert (userData, sfLeads);
        customizationClass.onEventBeforeLeadUpdate (userData, sfLeads[0]);
        customizationClass.onEventAfterLeadsUpdate (userData, sfLeads);
        customizationClass.onEventBeforeOpportunityInsert (userData, opportunities[0]);
        customizationClass.onEventAfterOpportunitiesInsert (userData,opportunities);
        customizationClass.onEventGetOpportunityRevenueFieldAPIName (userData);
        customizationClass.onEventGetOpportunityPipelineDateFieldAPIName (userData);
        customizationClass.onEventBeforeOpportunityUpdate (userData, opportunities[0]);
        customizationClass.onEventAfterOpportunitiesUpdate (userData, opportunities);
    }
}