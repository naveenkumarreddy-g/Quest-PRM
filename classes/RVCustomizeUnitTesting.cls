/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This is an Apex customization class that receives events from the Impartner Extended Features managed package in
 * order to configure the packaged software to run successfully in this Salesforce environment.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
global without sharing class RVCustomizeUnitTesting implements RVUnitTestCustomizationInf {

    // Called before any unit test objects are added to the database. Ask customization engine whether it
    // needs to perform some action before starting; for example, adding custom settings to the environment, etc.
    global void onEventBeforeTestObjectGeneration (RVUserData userData) {
        RVCustomSettingUtil.setRVStaticSettingValue('SOI Record Type for SFDC Account', 'Partner_Account_Record_Type');
        RVCustomSettingUtil.setRVStaticSettingValue('SOI Record Type for SFDC Contact', 'NONE');
    }

    // Called when the unit test engine needs to know what type of fiscal year the customer's SFDC environment is
    // configured to use. Return "STANDARD" if using a standard fiscal year or "CUSTOM" if using a custom fiscal year.
    // Returning a null value will default to using the standard fiscal year.
    global String onEventGetFiscalYearMode(RVUserData userData) {
        return 'STANDARD';
    }

    // Called before the unit test engine inserts a Reseller View Account object.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // -- rvpe__ExtAccountId__c
    // -- rvpe__SFAccount__c
    global void onEventBeforeRVAccountInsert (RVUserData userData, rvpe__RVAccount__c rvAccount) {
    }

    // Called after the unit test engine has inserted all Reseller View Accounts.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // -- rvpe__ExtAccountId__c
    // -- rvpe__SFAccount__c
    // Return true to update modifications to these objects; otherwise, return false.
    global Boolean onEventAfterRVAccountsInsert (RVUserData userData, List<rvpe__RVAccount__c> rvAccounts) {
        return false;
    }

    // Called whenever the Impartner object linking handler needs to get the API name of the Reseller View existing SFDC
    // objects Id field that the customer's portal configuration uses to link an RV Account object to an existing
    // standard SFDC Account object. The default field API name is "Existing_SFDC_Object_Id__c", which most portal
    // configurations will use. If a customer's portal configuration uses a different field name then return the API
    // for that field. Otherwise, return null to use the default field name.
    global String onEventGetRVAccountExistingSFDCObjectIdFieldName(RVUserData userData) {
        return null;
    }

    // Called before the unit test engine updates a Reseller View Account object.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // -- rvpe__ExtAccountId__c
    // -- rvpe__SFAccount__c
    global void onEventBeforeRVAccountUpdate (RVUserData userData, rvpe__RVAccount__c rvAccount) {
    }

    // Called after the unit test engine has updated all Reseller View Accounts.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // -- rvpe__ExtAccountId__c
    // -- rvpe__SFAccount__c
    // Return true to update modifications to these objects; otherwise, return false.
    global Boolean onEventAfterRVAccountsUpdate (RVUserData userData, List<rvpe__RVAccount__c> rvAccounts) {
        return false;
    }

    // Called before the unit test engine inserts a Reseller View Member object.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // -- rvpe__FirstName__c
    // -- rvpe__LastName__c
    // -- rvpe__Username__c
    // -- rvpe__RVAccount__c
    // -- rvpe__ExtMemberId__c
    // -- rvpe__SFContact__c
    global void onEventBeforeRVMemberInsert (RVUserData userData, rvpe__RVMember__c rvMember) {
    }

    // Called after the unit test engine has inserted all Reseller View Members.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // -- rvpe__FirstName__c
    // -- rvpe__LastName__c
    // -- rvpe__Username__c
    // -- rvpe__RVAccount__c
    // -- rvpe__ExtMemberId__c
    // -- rvpe__SFContact__c
    // Return true to update modifications to these objects; otherwise, return false.
    global Boolean onEventAfterRVMembersInsert (RVUserData userData, List<rvpe__RVMember__c> rvMember) {
        return false;
    }

    // Called whenever the Impartner object linking handler needs to get the API name of the Reseller View existing SFDC
    // objects Id field that the customer's portal configuration uses to link an RV Member object to an existing
    // standard SFDC Contact object. The default field API name is "Existing_SFDC_Object_Id__c", which most portal
    // configurations will use. If a customer's portal configuration uses a different field name then return the API
    // for that field. Otherwise, return null to use the default field name.
    global String onEventGetRVMemberExistingSFDCObjectIdFieldName(RVUserData userData) {
        return null;
    }

    // Called before the unit test engine updates a Reseller View Member object.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // -- rvpe__FirstName__c
    // -- rvpe__LastName__c
    // -- rvpe__Username__c
    // -- rvpe__RVAccount__c
    // -- rvpe__ExtMemberId__c
    // -- rvpe__SFContact__c
    global void onEventBeforeRVMemberUpdate (RVUserData userData, rvpe__RVMember__c rvMember) {
    }

    // Called after the unit test engine has updated all Reseller View Members.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // -- rvpe__FirstName__c
    // -- rvpe__LastName__c
    // -- rvpe__Username__c
    // -- rvpe__RVAccount__c
    // -- rvpe__ExtMemberId__c
    // -- rvpe__SFContact__c
    // Return true to update modifications to these objects; otherwise, return false.
    global Boolean onEventAfterRVMembersUpdate (RVUserData userData, List<rvpe__RVMember__c> rvMember) {
        return false;
    }

    // Called before the unit test engine inserts a standard SFDC Account object.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    global void onEventBeforeAccountInsert (RVUserData userData, Account sfAccount) {
    }

    // Called after the unit test engine has inserted all SFDC standard Accounts.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // Return true to update modifications to these objects; otherwise, return false.
    global Boolean onEventAfterAccountsInsert (RVUserData userData, List<Account> sfAccounts) {
        return false;
    }

    // Called before the unit test engine updates a standard SFDC Account object.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    global void onEventBeforeAccountUpdate (RVUserData userData, Account sfAccount) {
    }

    // Called after the unit test engine has updated all SFDC standard Accounts.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // Return true to update modifications to these objects; otherwise, return false.
    global Boolean onEventAfterAccountsUpdate (RVUserData userData, List<Account> sfAccounts) {
        return false;
    }

    // Called before the unit test engine inserts a standard SFDC Contact object.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- FirstName
    // -- LastName
    // -- AccountId
    global void onEventBeforeContactInsert (RVUserData userData, Contact sfContact) {
    }

    // Called after the unit test engine has inserted all SFDC standard Contacts.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- FirstName
    // -- LastName
    // -- AccountId
    // Return true to update modifications to these objects; otherwise, return false.
    global Boolean onEventAfterContactsInsert (RVUserData userData, List<Contact> sfContacts) {
        return false;
    }

    // Called before the unit test engine updates a standard SFDC Contact object.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- FirstName
    // -- LastName
    // -- AccountId
    global void onEventBeforeContactUpdate (RVUserData userData, Contact sfContact) {
    }

    // Called after the unit test engine has updated all SFDC standard Contacts.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- FirstName
    // -- LastName
    // -- AccountId
    // Return true to update modifications to these objects; otherwise, return false.
    global Boolean onEventAfterContactsUpdate (RVUserData userData, List<Contact> sfContacts) {
        return false;
    }

    // Called before the unit test engine inserts a standard SFDC Lead object.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- FirstName
    // -- LastName
    // -- Company
    // -- Status
    // -- rvpe__IsDealRegistration__c
    // -- rvpe__PartnerLeadAcceptance__c
    // -- rvpe__DateAssignedToPartner__c
    // -- rvpe__RVAccount__c
    // -- rvpe__RVMember__c
    global void onEventBeforeLeadInsert (RVUserData userData, Lead sfLead) {
    }

    // Called after the unit test engine has inserted all SFDC standard Leads.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- FirstName
    // -- LastName
    // -- Company
    // -- Status
    // -- rvpe__IsDealRegistration__c
    // -- rvpe__PartnerLeadAcceptance__c
    // -- rvpe__DateAssignedToPartner__c
    // -- rvpe__RVAccount__c
    // -- rvpe__RVMember__c
    // Return true to update modifications to these objects; otherwise, return false.
    global Boolean onEventAfterLeadsInsert (RVUserData userData, List<Lead> sfLeads) {
        return false;
    }

    // Called before the unit test engine updates a standard SFDC Lead object.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- FirstName
    // -- LastName
    // -- Company
    // -- Status
    // -- rvpe__IsDealRegistration__c
    // -- rvpe__PartnerLeadAcceptance__c
    // -- rvpe__DateAssignedToPartner__c
    // -- rvpe__RVAccount__c
    // -- rvpe__RVMember__c
    global void onEventBeforeLeadUpdate (RVUserData userData, Lead sfLead) {
    }

    // Called after the unit test engine has updated all SFDC standard Leads.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- FirstName
    // -- LastName
    // -- Company
    // -- Status
    // -- rvpe__IsDealRegistration__c
    // -- rvpe__PartnerLeadAcceptance__c
    // -- rvpe__DateAssignedToPartner__c
    // -- rvpe__RVAccount__c
    // -- rvpe__RVMember__c
    // Return true to update modifications to these objects; otherwise, return false.
    global Boolean onEventAfterLeadsUpdate (RVUserData userData, List<Lead> sfLeads) {
        return false;
    }

    // Called before the unit test engine inserts an Opportunity.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // -- Amount
    // -- StageName
    // -- CloseDate
    // -- rvpe__IsDealRegistration__c
    // -- rvpe__PartnerOpportunityAcceptance__c
    // -- rvpe__DateAssignedToPartner__c
    // -- rvpe__RVAccount__c
    // -- rvpe__RVMember__c
    global void onEventBeforeOpportunityInsert (RVUserData userData, Opportunity anOpportunity) {
    }

    // Called after the unit test engine has inserted all Opportunities.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // -- Amount
    // -- StageName
    // -- CloseDate
    // -- rvpe__IsDealRegistration__c
    // -- rvpe__PartnerOpportunityAcceptance__c
    // -- rvpe__DateAssignedToPartner__c
    // -- rvpe__RVAccount__c
    // -- rvpe__RVMember__c
    // Return true to update modifications to these objects; otherwise, return false.
    global Boolean onEventAfterOpportunitiesInsert (RVUserData userData, List<Opportunity> opportunities) {
        return false;
    }

    // Called to get altername Opportunity Amount field, if one is used. If this is the case then return the API name
    // of the alternate field used to track revenue. Otherwise, return null and the Business Plan core engine will
    // default to using the Amount field.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // -- Amount
    // -- StageName
    // -- CloseDate
    // -- rvpe__IsDealRegistration__c
    // -- rvpe__PartnerOpportunityAcceptance__c
    // -- rvpe__DateAssignedToPartner__c
    // -- rvpe__RVAccount__c
    // -- rvpe__RVMember__c
    global String onEventGetOpportunityRevenueFieldAPIName (RVUserData userData) {
        return null;
    }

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
    // -- rvpe__IsDealRegistration__c
    // -- rvpe__PartnerOpportunityAcceptance__c
    // -- rvpe__DateAssignedToPartner__c
    // -- rvpe__RVAccount__c
    // -- rvpe__RVMember__c
    global String onEventGetOpportunityPipelineDateFieldAPIName (RVUserData userData) {
        return null;
    }

    // Called before the unit test engine updates an Opportunity.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // -- Amount
    // -- StageName
    // -- CloseDate
    // -- rvpe__IsDealRegistration__c
    // -- rvpe__PartnerOpportunityAcceptance__c
    // -- rvpe__DateAssignedToPartner__c
    // -- rvpe__RVAccount__c
    // -- rvpe__RVMember__c
    global void onEventBeforeOpportunityUpdate (RVUserData userData, Opportunity anOpportunity) {
    }

    // Called after the unit test engine has updated all Opportunities.
    // WARNING! The modification of any of these object fields may cause unexpected test failures:
    // -- Name
    // -- Amount
    // -- StageName
    // -- CloseDate
    // -- rvpe__IsDealRegistration__c
    // -- rvpe__PartnerOpportunityAcceptance__c
    // -- rvpe__DateAssignedToPartner__c
    // -- rvpe__RVAccount__c
    // -- rvpe__RVMember__c
    // Return true to update modifications to these objects; otherwise, return false.
    global Boolean onEventAfterOpportunitiesUpdate (RVUserData userData, List<Opportunity> opportunities) {
        return false;
    }
}