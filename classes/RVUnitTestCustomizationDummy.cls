/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 *  This class is used for the customization of unit testing of Impartner products.  Customization is achieved by
 *  capturing and processing events from Impartner product unit tests.  This allows Impartner products to run in any
 *  SFDC environment without the modification of any unit test source code.
 *
 *  IMPORTANT NOTE:
 *  This class is used in unit testing during development.  Please do not remove this class from the code repository.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
public with sharing class RVUnitTestCustomizationDummy implements RVUnitTestCustomizationInf {

    public static final String TstString_1 = 'onEventBeforeTestObjectGeneration';
    public static final String TstString_2 = 'onEventGetFiscalYearMode';
    public static final String TstString_3 = 'onEventBeforeRVAccountInsert';
    public static final String TstString_4 = 'onEventAfterRVAccountsInsert';
    public static final String TstString_5 = 'onEventGetRVAccountExistingSFDCObjectIdFieldName';
    public static final String TstString_6 = 'onEventBeforeRVAccountUpdate';
    public static final String TstString_7 = 'onEventAfterRVAccountsUpdate';
    public static final String TstString_8 = 'onEventBeforeRVMemberInsert';
    public static final String TstString_9 = 'onEventAfterRVMembersInsert';
    public static final String TstString_10 = 'onEventGetRVMemberExistingSFDCObjectIdFieldName';
    public static final String TstString_11 = 'onEventBeforeRVMemberUpdate';
    public static final String TstString_12 = 'onEventAfterRVMembersUpdate';
    public static final String TstString_13 = 'onEventBeforeAccountInsert';
    public static final String TstString_14 = 'onEventAfterAccountsInsert';
    public static final String TstString_15 = 'onEventBeforeAccountUpdate';
    public static final String TstString_16 = 'onEventAfterAccountsUpdate';
    public static final String TstString_17 = 'onEventBeforeContactInsert';
    public static final String TstString_18 = 'onEventAfterContactsInsert';
    public static final String TstString_19 = 'onEventBeforeContactUpdate';
    public static final String TstString_20 = 'onEventAfterContactsUpdate';
    public static final String TstString_21 = 'onEventBeforeLeadInsert';
    public static final String TstString_22 = 'onEventAfterLeadsInsert';
    public static final String TstString_23 = 'onEventBeforeLeadUpdate';
    public static final String TstString_24 = 'onEventAfterLeadsUpdate';
    public static final String TstString_25 = 'onEventBeforeOpportunityInsert';
    public static final String TstString_26 = 'onEventAfterOpportunitiesInsert';
    public static final String TstString_27 = 'onEventGetOpportunityRevenueFieldAPIName';
    public static final String TstString_28 = 'onEventGetOpportunityPipelineDateFieldAPIName';
    public static final String TstString_29 = 'onEventBeforeOpportunityUpdate';
    public static final String TstString_30 = 'onEventAfterOpportunitiesUpdate';

    public static final String TstDebugLoggingEmailAddress = 'joe.schmoe@somewhere.com';
    public static final String TstDebugLoggingStamps = 'BFVVO12L3OH:RVOOI8E404R:59949983893';
    public static final String TstField_1 = 'TestField1__c';
    public static final String TstField_2 = 'TestField2__c';

    // Called before any unit test objects are added to the database. Ask customization engine whether it
    // needs to perform some action before starting {} for example, adding custom settings to the environment, etc.
    public void onEventBeforeTestObjectGeneration(RVUserData userData) {
        userData.Data = (Object) new CustomizationClass();
        ((CustomizationClass) userData.Data).Message = TstString_1;
    }

    // Called when the unit test engine needs to know what type of fiscal year the customer's SFDC environment is
    // configured to use. Return "STANDARD" if using a standard fiscal year or "CUSTOM" if using a custom fiscal year.
    // Returning a null value will default to using the standard fiscal year.
    public String onEventGetFiscalYearMode(RVUserData userData) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_2;
        return RVDefines.VALUE_FiscalYearModeCustomByName;
    }

    // Called before the unit test engine inserts a Reseller View Account object.
    public void onEventBeforeRVAccountInsert(RVUserData userData, rvpe__RVAccount__c rvAccount) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_3;
    }

    // Called after the unit test engine has inserted all Reseller View Accounts.
    public Boolean onEventAfterRVAccountsInsert(RVUserData userData, List<rvpe__RVAccount__c> rvAccounts) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_4;
        return ((CustomizationClass) userData.Data).Sentinel;
    }

    // Called whenever the Impartner object linking handler needs to get the API name of the Reseller View existing SFDC
    // objects Id field that the customer's portal configuration uses to link an RV Account object to an existing
    // standard SFDC Account object. The default field API name is "Existing_SFDC_Object_Id__c", which most portal
    // configurations will use. If a customer's portal configuration uses a different field name then return the API
    // for that field. Otherwise, return null to use the default field name.
    public String onEventGetRVAccountExistingSFDCObjectIdFieldName(RVUserData userData) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_5;
        return TstString_5;
    }

    // Called before the unit test engine updates a Reseller View Account object.
    public void onEventBeforeRVAccountUpdate(RVUserData userData, rvpe__RVAccount__c rvAccount) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_6;
    }

    // Called after the unit test engine has updated all Reseller View Accounts.
    public Boolean onEventAfterRVAccountsUpdate(RVUserData userData, List<rvpe__RVAccount__c> rvAccounts) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_7;
        return ((CustomizationClass) userData.Data).Sentinel;
    }

    // Called before the unit test engine inserts a Reseller View Member object.
    public void onEventBeforeRVMemberInsert(RVUserData userData, rvpe__RVMember__c rvMember) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_8;
    }

    // Called after the unit test engine has inserted all Reseller View Members.
    public Boolean onEventAfterRVMembersInsert(RVUserData userData, List<rvpe__RVMember__c> rvMember) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_9;
        return ((CustomizationClass) userData.Data).Sentinel;
    }

    // Called whenever the Impartner object linking handler needs to get the API name of the Reseller View existing SFDC
    // objects Id field that the customer's portal configuration uses to link an RV Member object to an existing
    // standard SFDC Contact object. The default field API name is "Existing_SFDC_Object_Id__c", which most portal
    // configurations will use. If a customer's portal configuration uses a different field name then return the API
    // for that field. Otherwise, return null to use the default field name.
    public String onEventGetRVMemberExistingSFDCObjectIdFieldName(RVUserData userData) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_10;
        return TstString_10;
    }

    // Called before the unit test engine updates a Reseller View Member object.
    public void onEventBeforeRVMemberUpdate(RVUserData userData, rvpe__RVMember__c rvMember) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_11;
    }

    // Called after the unit test engine has updated all Reseller View Members.
    public Boolean onEventAfterRVMembersUpdate(RVUserData userData, List<rvpe__RVMember__c> rvMember) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_12;
        return ((CustomizationClass) userData.Data).Sentinel;
    }

    // Called before the unit test engine inserts a standard SFDC Account object.
    public void onEventBeforeAccountInsert(RVUserData userData, Account sfAccount) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_13;
    }

    // Called after the unit test engine has inserted all SFDC standard Accounts.
    public Boolean onEventAfterAccountsInsert(RVUserData userData, List<Account> sfAccounts) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_14;
        return ((CustomizationClass) userData.Data).Sentinel;
    }

    // Called before the unit test engine updates a standard SFDC Account object.
    public void onEventBeforeAccountUpdate(RVUserData userData, Account sfAccount) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_15;
    }

    // Called after the unit test engine has updated all SFDC standard Accounts.
    public Boolean onEventAfterAccountsUpdate(RVUserData userData, List<Account> sfAccounts) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_16;
        return ((CustomizationClass) userData.Data).Sentinel;
    }

    // Called before the unit test engine inserts a standard SFDC Contact object.
    public void onEventBeforeContactInsert(RVUserData userData, Contact sfContact) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_17;
    }

    // Called after the unit test engine has inserted all SFDC standard Contacts.
    public Boolean onEventAfterContactsInsert(RVUserData userData, List<Contact> sfContacts) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_18;
        return ((CustomizationClass) userData.Data).Sentinel;
    }

    // Called before the unit test engine updates a standard SFDC Contact object.
    public void onEventBeforeContactUpdate(RVUserData userData, Contact sfContact) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_19;
    }

    // Called after the unit test engine has updated all SFDC standard Contacts.
    public Boolean onEventAfterContactsUpdate(RVUserData userData, List<Contact> sfContacts) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_20;
        return ((CustomizationClass) userData.Data).Sentinel;
    }

    // Called before the unit test engine inserts a standard SFDC Lead object.
    public void onEventBeforeLeadInsert(RVUserData userData, Lead sfLead) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_21;
    }

    // Called after the unit test engine has inserted all SFDC standard Leads.
    public Boolean onEventAfterLeadsInsert(RVUserData userData, List<Lead> sfLeads) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_22;
        return ((CustomizationClass) userData.Data).Sentinel;
    }

    // Called before the unit test engine updates a standard SFDC Lead object.
    public void onEventBeforeLeadUpdate(RVUserData userData, Lead sfLead) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_23;
    }

    // Called after the unit test engine has updated all SFDC standard Leads.
    public Boolean onEventAfterLeadsUpdate(RVUserData userData, List<Lead> sfLeads) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_24;
        return ((CustomizationClass) userData.Data).Sentinel;
    }

    // Called before the unit test engine inserts an Opportunity.
    public void onEventBeforeOpportunityInsert(RVUserData userData, Opportunity anOpportunity) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_25;
    }

    // Called after the unit test engine has inserted all Opportunities.
    public Boolean onEventAfterOpportunitiesInsert(RVUserData userData, List<Opportunity> opportunities) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_26;
        return ((CustomizationClass) userData.Data).Sentinel;
    }

    // Called to get altername Opportunity Amount field, if one is used. If this is the case then return the API name
    // of the alternate field used to track revenue. Otherwise, return null and the Business Plan core engine will
    // default to using the Amount field.
    public String onEventGetOpportunityRevenueFieldAPIName(RVUserData userData) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_27;
        return TstField_1;
    }

    // Called the name of the standard Date field used to filter Opportunity pipeline data. The default field is the
    // Opportunity CreatedDate field.  However, some companies may want to use a field other than the CreatedDate field
    // for this filtering. If this is the case then return the API name of the alternate Date field used to track
    // Opportunity pipeline data. Otherwise, return null and the Business Plan core engine will default/ to using the
    // standard CreatedDate field.
    public String onEventGetOpportunityPipelineDateFieldAPIName(RVUserData userData) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_28;
        return TstField_2;
    }

    // Called before the unit test engine updates an Opportunity.
    public void onEventBeforeOpportunityUpdate(RVUserData userData, Opportunity anOpportunity) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_29;
    }

    // Called after the unit test engine has updated all Opportunities.
    public Boolean onEventAfterOpportunitiesUpdate(RVUserData userData, List<Opportunity> opportunities) {
        System.assertNotEquals(null, userData);
        System.assertNotEquals(null, userData.Data);
        ((CustomizationClass) userData.Data).Message = TstString_30;
        return ((CustomizationClass) userData.Data).Sentinel;
    }

    //
    // Sample Internal Helper Class
    //

    public class CustomizationClass {
        public String Message {
            get;
            set;
        }
        public Boolean Sentinel {
            get;
            set;
        }
    }
}