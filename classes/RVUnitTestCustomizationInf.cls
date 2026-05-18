/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 *  This interface defines event methods that are called during various stages of any Impartner product unit testing.
 *  This allows for fine-grained customization of the SFDC environment to satisfy validation rules and other nuances
 *  of each customer's SFDC environment.
 *
 *  IMPORTANT NOTE: Whenever adding new unit tests to this code base NEVER directly instantiate an sObject using the
 *  "new" keyword. ALWAYS use the "create" methods provided in the RVTestEngine class, for example:
 *
 *  RVTestEngine.createRVAccount()
 *  RVTestEngine.createAccount()
 *  RVTestEngine.createContact(), etc.
 *
 *  These methods are tied into the customization infrastruction that allows us to configure unit tests to fit the
 *  particular nuances of any SFDC environment. If you directly instantiate an sObject you run the risk  of that unit
 *  test failing inside of the managed package.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
global interface RVUnitTestCustomizationInf {

    // Events from Impartner product unit testing.
    //
    // These events allow for the addition of custom fields particular to each SFDC environment. If the SFDC environment
    // uses Impartner object linking then do not attempt to link these objects here; for example, if object linking is
    // in use then whenever a Reseller View account or member is created, these objects will be linked automatically.
    //
    // WARNING! Use caution changing  any of the existing field values in any of the objects presented. Do not change
    // any fields that the unit test engine has set for the test or you may experience unpredictable test results.
    // Critical fields that should not be changed are listed for each event.
    //
    // Called before any unit test objects are added to the database. Ask customization engine whether it
    // needs to perform some action before starting; for example, adding custom settings to the environment, etc.
    void onEventBeforeTestObjectGeneration (RVUserData userData);

    // Called when the unit test engine needs to know what type of fiscal year the customer's SFDC environment is
    // configured to use. Return "STANDARD" if using a standard fiscal year or "CUSTOM" if using a custom fiscal year.
    // Returning a null value will default to using the standard fiscal year.
    String onEventGetFiscalYearMode(RVUserData userData);

    // Called before the unit test engine inserts a Reseller View Account object.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // -- rvpe__ExtAccountId__c
    // -- rvpe__SFAccount__c
    void onEventBeforeRVAccountInsert (RVUserData userData, rvpe__RVAccount__c rvAccount);

    // Called after the unit test engine has inserted all Reseller View Accounts.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // -- rvpe__ExtAccountId__c
    // -- rvpe__SFAccount__c
    // Return true to update modifications to these objects; otherwise, return false.
    Boolean onEventAfterRVAccountsInsert (RVUserData userData, List<rvpe__RVAccount__c> rvAccounts);

    // Called whenever the Impartner object linking handler needs to get the API name of the Reseller View existing SFDC
    // objects Id field that the customer's portal configuration uses to link an RV Account object to an existing
    // standard SFDC Account object. The default field API name is "Existing_SFDC_Object_Id__c", which most portal
    // configurations will use. If a customer's portal configuration uses a different field name then return the API
    // for that field. Otherwise, return null to use the default field name.
    String onEventGetRVAccountExistingSFDCObjectIdFieldName(RVUserData userData);

    // Called before the unit test engine updates a Reseller View Account object.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // -- rvpe__ExtAccountId__c
    // -- rvpe__SFAccount__c
    void onEventBeforeRVAccountUpdate (RVUserData userData, rvpe__RVAccount__c rvAccount);

    // Called after the unit test engine has updated all Reseller View Accounts.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // -- rvpe__ExtAccountId__c
    // -- rvpe__SFAccount__c
    // Return true to update modifications to these objects; otherwise, return false.
    Boolean onEventAfterRVAccountsUpdate (RVUserData userData, List<rvpe__RVAccount__c> rvAccounts);

    // Called before the unit test engine inserts a Reseller View Member object.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // -- rvpe__FirstName__c
    // -- rvpe__LastName__c
    // -- rvpe__UserName__c
    // -- rvpe__RVAccount__c
    // -- rvpe__ExtMemberId__c
    // -- rvpe__SFContact__c
    void onEventBeforeRVMemberInsert (RVUserData userData, rvpe__RVMember__c rvMember);

    // Called after the unit test engine has inserted all Reseller View Members.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // -- rvpe__FirstName__c
    // -- rvpe__LastName__c
    // -- rvpe__UserName__c
    // -- rvpe__RVAccount__c
    // -- rvpe__ExtMemberId__c
    // -- rvpe__SFContact__c
    // Return true to update modifications to these objects; otherwise, return false.
    Boolean onEventAfterRVMembersInsert (RVUserData userData, List<rvpe__RVMember__c> rvMember);

    // Called whenever the Impartner object linking handler needs to get the API name of the Reseller View existing SFDC
    // objects Id field that the customer's portal configuration uses to link an RV Member object to an existing
    // standard SFDC Contact object. The default field API name is "Existing_SFDC_Object_Id__c", which most portal
    // configurations will use. If a customer's portal configuration uses a different field name then return the API
    // for that field. Otherwise, return null to use the default field name.
    String onEventGetRVMemberExistingSFDCObjectIdFieldName(RVUserData userData);

    // Called before the unit test engine updates a Reseller View Member object.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // -- rvpe__FirstName__c
    // -- rvpe__LastName__c
    // -- rvpe__UserName__c
    // -- rvpe__RVAccount__c
    // -- rvpe__ExtMemberId__c
    // -- rvpe__SFContact__c
    void onEventBeforeRVMemberUpdate (RVUserData userData, rvpe__RVMember__c rvMember);

    // Called after the unit test engine has updated all Reseller View Members.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // -- rvpe__FirstName__c
    // -- rvpe__LastName__c
    // -- rvpe__UserName__c
    // -- rvpe__RVAccount__c
    // -- rvpe__ExtMemberId__c
    // -- rvpe__SFContact__c
    // Return true to update modifications to these objects; otherwise, return false.
    Boolean onEventAfterRVMembersUpdate (RVUserData userData, List<rvpe__RVMember__c> rvMember);

    // Called before the unit test engine inserts a standard SFDC Account object.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    void onEventBeforeAccountInsert (RVUserData userData, Account sfAccount);

    // Called after the unit test engine has inserted all SFDC standard Accounts.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // Return true to update modifications to these objects; otherwise, return false.
    Boolean onEventAfterAccountsInsert (RVUserData userData, List<Account> sfAccounts);

    // Called before the unit test engine updates a standard SFDC Account object.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    void onEventBeforeAccountUpdate (RVUserData userData, Account sfAccount);

    // Called after the unit test engine has updated all SFDC standard Accounts.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // Return true to update modifications to these objects; otherwise, return false.
    Boolean onEventAfterAccountsUpdate (RVUserData userData, List<Account> sfAccounts);

    // Called before the unit test engine inserts a standard SFDC Contact object.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- FirstName
    // -- LastName
    // -- AccountId
    void onEventBeforeContactInsert (RVUserData userData, Contact sfContact);

    // Called after the unit test engine has inserted all SFDC standard Contacts.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- FirstName
    // -- LastName
    // -- AccountId
    // Return true to update modifications to these objects; otherwise, return false.
    Boolean onEventAfterContactsInsert (RVUserData userData, List<Contact> sfContacts);

    // Called before the unit test engine updates a standard SFDC Contact object.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- FirstName
    // -- LastName
    // -- AccountId
    void onEventBeforeContactUpdate (RVUserData userData, Contact sfContact);

    // Called after the unit test engine has updated all SFDC standard Contacts.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- FirstName
    // -- LastName
    // -- AccountId
    // Return true to update modifications to these objects; otherwise, return false.
    Boolean onEventAfterContactsUpdate (RVUserData userData, List<Contact> sfContacts);

    // Called before the unit test engine inserts a standard SFDC Lead object.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- FirstName
    // -- LastName
    // -- Company
    // -- Status
    // -- IsDealRegistration__c
    // -- PartnerLeadAcceptance__c
    // -- DateAssignedToPartner__c
    // -- rvpe__RVAccount__c
    // -- rvpe__RVMember__c
    void onEventBeforeLeadInsert (RVUserData userData, Lead sfLead);

    // Called after the unit test engine has inserted all SFDC standard Leads.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- FirstName
    // -- LastName
    // -- Company
    // -- Status
    // -- IsDealRegistration__c
    // -- PartnerLeadAcceptance__c
    // -- DateAssignedToPartner__c
    // -- rvpe__RVAccount__c
    // -- rvpe__RVMember__c
    // Return true to update modifications to these objects; otherwise, return false.
    Boolean onEventAfterLeadsInsert (RVUserData userData, List<Lead> sfLeads);

    // Called before the unit test engine updates a standard SFDC Lead object.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- FirstName
    // -- LastName
    // -- Company
    // -- Status
    // -- IsDealRegistration__c
    // -- PartnerLeadAcceptance__c
    // -- DateAssignedToPartner__c
    // -- rvpe__RVAccount__c
    // -- rvpe__RVMember__c
    void onEventBeforeLeadUpdate (RVUserData userData, Lead sfLead);

    // Called after the unit test engine has updated all SFDC standard Leads.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- FirstName
    // -- LastName
    // -- Company
    // -- Status
    // -- IsDealRegistration__c
    // -- PartnerLeadAcceptance__c
    // -- DateAssignedToPartner__c
    // -- rvpe__RVAccount__c
    // -- rvpe__RVMember__c
    // Return true to update modifications to these objects; otherwise, return false.
    Boolean onEventAfterLeadsUpdate (RVUserData userData, List<Lead> sfLeads);

    // Called before the unit test engine inserts an Opportunity.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // -- Amount
    // -- StageName
    // -- CloseDate
    // -- IsDealRegistration__c
    // -- PartnerOpportunityAcceptance__c
    // -- DateAssignedToPartner__c
    // -- rvpe__RVAccount__c
    // -- rvpe__RVMember__c
    void onEventBeforeOpportunityInsert (RVUserData userData, Opportunity anOpportunity);

    // Called after the unit test engine has inserted all Opportunities.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // -- Amount
    // -- StageName
    // -- CloseDate
    // -- IsDealRegistration__c
    // -- PartnerOpportunityAcceptance__c
    // -- DateAssignedToPartner__c
    // -- rvpe__RVAccount__c
    // -- rvpe__RVMember__c
    // Return true to update modifications to these objects; otherwise, return false.
    Boolean onEventAfterOpportunitiesInsert (RVUserData userData, List<Opportunity> opportunities);

    // Called to get altername Opportunity Amount field, if one is used. If this is the case then return the API name
    // of the alternate field used to track revenue. Otherwise, return null and the Business Plan core engine will
    // default to using the Amount field.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // -- Amount
    // -- StageName
    // -- CloseDate
    // -- IsDealRegistration__c
    // -- PartnerOpportunityAcceptance__c
    // -- DateAssignedToPartner__c
    // -- rvpe__RVAccount__c
    // -- rvpe__RVMember__c
    String onEventGetOpportunityRevenueFieldAPIName (RVUserData userData);

    // Called the name of the standard Date field used to filter Opportunity pipeline data. The default field is the
    // Opportunity CreatedDate field.  However, some companies may want to use a field other than the CreatedDate field
    // for this filtering. If this is the case then return the API name of the alternate Date field used to track
    // Opportunity pipeline data. Otherwise, return null and the Business Plan core engine will default/ to using the
    // standard CreatedDate field.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // -- Amount
    // -- StageName
    // -- CloseDate
    // -- IsDealRegistration__c
    // -- PartnerOpportunityAcceptance__c
    // -- DateAssignedToPartner__c
    // -- rvpe__RVAccount__c
    // -- rvpe__RVMember__c
    String onEventGetOpportunityPipelineDateFieldAPIName (RVUserData userData);

    // Called before the unit test engine updates an Opportunity.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // -- Amount
    // -- StageName
    // -- CloseDate
    // -- IsDealRegistration__c
    // -- PartnerOpportunityAcceptance__c
    // -- DateAssignedToPartner__c
    // -- rvpe__RVAccount__c
    // -- rvpe__RVMember__c
    void onEventBeforeOpportunityUpdate (RVUserData userData, Opportunity anOpportunity);

    // Called after the unit test engine has updated all Opportunities.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // -- Amount
    // -- StageName
    // -- CloseDate
    // -- IsDealRegistration__c
    // -- PartnerOpportunityAcceptance__c
    // -- DateAssignedToPartner__c
    // -- rvpe__RVAccount__c
    // -- rvpe__RVMember__c
    // Return true to update modifications to these objects; otherwise, return false.
    Boolean onEventAfterOpportunitiesUpdate (RVUserData userData, List<Opportunity> opportunities);
}