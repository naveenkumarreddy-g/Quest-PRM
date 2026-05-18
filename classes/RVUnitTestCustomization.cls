/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 *  This class handles the instantiation of an RV Customization Class, if it exists in the SFDC environment
 *  and implements the RVUnitTestCustomizationInf interface.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
public with sharing class RVUnitTestCustomization extends RVCustomizationClassLoader {

    private static final String ClassName = RVCustomSettingUtil.getCustomClassNameForUnitTesting();
    private static final RVUnitTestCustomization ClassLoader = new RVUnitTestCustomization(ClassName);
    private static final RVUnitTestCustomizationInf ClassInstance = (RVUnitTestCustomizationInf)ClassLoader.getInstance();

    // This needs to be visible for some cases in which the outside world has use for it.
    public static final RVUserData UserData = ClassLoader.UserData;

    // Constructor registers the Apex custom class name.
    public RVUnitTestCustomization(String classNameToRegister) {
        super(classNameToRegister);
    }

    // Perform verification that the Apex custom class imlements the expected interface.
    override public Boolean onEventVerifyClassInterfaceImplementation (Type classType) {
        return ((RVUnitTestCustomizationInf)classType.newInstance() != null);
    }

    //
    // Event processing entry points
    //

    // Called before any unit test objects are added to the database. Ask customization engine whether it
    // needs to perform some action before starting; for example, adding custom settings to the environment, etc.
    public static void onEventBeforeTestObjectGeneration() {
        if (ClassInstance != null) {
            ClassInstance.onEventBeforeTestObjectGeneration(UserData);
        }
    }

    // Called when the unit test engine needs to know what type of fiscal year the customer's SFDC environment is
    // configured to use. Return "STANDARD" if using a standard fiscal year or "CUSTOM" if using a custom fiscal year.
    // Returning a null value will default to using the standard fiscal year.
    public static String onEventGetFiscalYearMode() {
        String fyMode = RVDefines.VALUE_FiscalYearModeStandard;
        if (ClassInstance != null) {
            fyMode = ClassInstance.onEventGetFiscalYearMode(UserData);
        }
        return fyMode;
    }

    // Called before the unit test engine inserts a Reseller View Account object.
    public static void onEventBeforeRVAccountInsert (rvpe__RVAccount__c rvAccount) {
        if (ClassInstance != null) {
            ClassInstance.onEventBeforeRVAccountInsert(userData, rvAccount);
        }
    }

    // Called after the unit test engine has inserted all Reseller View Accounts.
    // Return true to update modifications to these objects; otherwise, return false.
    public static Boolean onEventAfterRVAccountsInsert (List<rvpe__RVAccount__c> rvAccounts) {
        Boolean doUpdate = false;
        if (ClassInstance != null) {
            doUpdate = ClassInstance.onEventAfterRVAccountsInsert(userData, rvAccounts);
        }
        return doUpdate;
    }

    // Called whenever the Impartner object linking handler needs to get the API name of the Reseller View existing SFDC
    // objects Id field that the customer's portal configuration uses to link an RV Account object to an existing
    // standard SFDC Account object. The default field API name is "Existing_SFDC_Object_Id__c", which most portal
    // configurations will use. If a customer's portal configuration uses a different field name then return the API
    // for that field. Otherwise, return null to use the default field name.
    public static String onEventGetRVAccountExistingSFDCObjectIdFieldName() {
        String fieldAPIName = null;
        if (ClassInstance != null) {
            fieldAPIName = ClassInstance.onEventGetRVAccountExistingSFDCObjectIdFieldName(UserData);
        }
        fieldAPIName = (fieldAPIName == null ? RVSFLinkAndSyncDefines.DEFAULT_RVAccountExistingSFDCFieldAPIName : fieldAPIName);
        return fieldAPIName;
    }

    // Called before the unit test engine updates a Reseller View Account object.
    public static void onEventBeforeRVAccountUpdate (rvpe__RVAccount__c rvAccount) {
        if (ClassInstance != null) {
            ClassInstance.onEventBeforeRVAccountUpdate(userData, rvAccount);
        }
    }

    // Called after the unit test engine has updated all Reseller View Accounts.
    // Return true to update modifications to these objects; otherwise, return false.
    public static Boolean onEventAfterRVAccountsUpdate (List<rvpe__RVAccount__c> rvAccounts) {
        Boolean doUpdate = false;
        if (ClassInstance != null) {
            doUpdate = ClassInstance.onEventAfterRVAccountsUpdate(userData, rvAccounts);
        }
        return doUpdate;

    }

    // Called before the unit test engine inserts a Reseller View Member object.
    public static void onEventBeforeRVMemberInsert (rvpe__RVMember__c rvMember) {
        if (ClassInstance != null) {
            ClassInstance.onEventBeforeRVMemberInsert(userData, rvMember);
        }
    }

    // Called after the unit test engine has inserted all Reseller View Members.
    // Return true to update modifications to these objects; otherwise, return false.
    public static Boolean onEventAfterRVMembersInsert (List<rvpe__RVMember__c> rvMembers) {
        Boolean doUpdate = false;
        if (ClassInstance != null) {
            doUpdate = ClassInstance.onEventAfterRVMembersInsert(userData, rvMembers);
        }
        return doUpdate;
    }

    // Called whenever the Impartner object linking handler needs to get the API name of the Reseller View existing SFDC
    // objects Id field that the customer's portal configuration uses to link an RV Member object to an existing
    // standard SFDC Contact object. The default field API name is "Existing_SFDC_Object_Id__c", which most portal
    // configurations will use. If a customer's portal configuration uses a different field name then return the API
    // for that field. Otherwise, return null to use the default field name.
    public static String onEventGetRVMemberExistingSFDCObjectIdFieldName() {
        String fieldAPIName = null;
        if (ClassInstance != null) {
            fieldAPIName = ClassInstance.onEventGetRVMemberExistingSFDCObjectIdFieldName(UserData);
        }
        fieldAPIName = (fieldAPIName == null ? RVSFLinkAndSyncDefines.DEFAULT_RVMemberExistingSFDCFieldAPIName : fieldAPIName);
        return fieldAPIName;
    }

    // Called before the unit test engine updates a Reseller View Member object.
    public static void onEventBeforeRVMemberUpdate (rvpe__RVMember__c rvMember) {
        if (ClassInstance != null) {
            ClassInstance.onEventBeforeRVMemberUpdate(userData, rvMember);
        }
    }

    // Called after the unit test engine has updated all Reseller View Members.
    // Return true to update modifications to these objects; otherwise, return false.
    public static Boolean onEventAfterRVMembersUpdate (List<rvpe__RVMember__c> rvMembers) {
        Boolean doUpdate = false;
        if (ClassInstance != null) {
            doUpdate = ClassInstance.onEventAfterRVMembersUpdate(userData, rvMembers);
        }
        return doUpdate;
    }

    // Called before the unit test engine inserts a standard SFDC Account object.
    // DO NOT MODIFY ANY of these object fields or tests may fail unexpectedly:
    // -- Name
    public static void onEventBeforeAccountInsert (Account sfAccount) {
        if (ClassInstance != null) {
            ClassInstance.onEventBeforeAccountInsert(userData, sfAccount);
        }
    }

    // Called after the unit test engine has inserted all SFDC standard Accounts.
    // Return true to update modifications to these objects; otherwise, return false.
    public static Boolean onEventAfterAccountsInsert (List<Account> sfAccounts) {
        Boolean doUpdate = false;
        if (ClassInstance != null) {
            doUpdate = ClassInstance.onEventAfterAccountsInsert(userData, sfAccounts);
        }
        return doUpdate;
    }

    // Called before the unit test engine updates a standard SFDC Account object.
    // DO NOT MODIFY ANY of these object fields or tests may fail unexpectedly:
    // -- Name
    public static void onEventBeforeAccountUpdate (Account sfAccount) {
        if (ClassInstance != null) {
            ClassInstance.onEventBeforeAccountUpdate(userData, sfAccount);
        }
    }

    // Called after the unit test engine has updated all SFDC standard Accounts.
    // Return true to update modifications to these objects; otherwise, return false.
    public static Boolean onEventAfterAccountsUpdate (List<Account> sfAccounts) {
        Boolean doUpdate = false;
        if (ClassInstance != null) {
            doUpdate = ClassInstance.onEventAfterAccountsUpdate(userData, sfAccounts);
        }
        return doUpdate;
    }

    // Called before the unit test engine inserts a standard SFDC Contact object.
    public static void onEventBeforeContactInsert (Contact sfContact) {
        if (ClassInstance != null) {
            ClassInstance.onEventBeforeContactInsert(userData, sfContact);
        }
    }

    // Called after the unit test engine has inserted all SFDC standard Contacts.
    // Return true to update modifications to these objects; otherwise, return false.
    public static Boolean onEventAfterContactsInsert (List<Contact> sfContacts) {
        Boolean doUpdate = false;
        if (ClassInstance != null) {
            doUpdate = ClassInstance.onEventAfterContactsInsert(userData, sfContacts);
        }
        return doUpdate;
    }

    // Called before the unit test engine updates a standard SFDC Contact object.
    public static void onEventBeforeContactUpdate (Contact sfContact) {
        if (ClassInstance != null) {
            ClassInstance.onEventBeforeContactUpdate(userData, sfContact);
        }
    }

    // Called after the unit test engine has updated all SFDC standard Contacts.
    // Return true to update modifications to these objects; otherwise, return false.
    public static Boolean onEventAfterContactsUpdate (List<Contact> sfContacts) {
        Boolean doUpdate = false;
        if (ClassInstance != null) {
            doUpdate = ClassInstance.onEventAfterContactsUpdate(userData, sfContacts);
        }
        return doUpdate;
    }

    // Called before the unit test engine creates a standard SFDC Lead object.
    public static void onEventBeforeLeadInsert (Lead sfLead) {
        if (ClassInstance != null) {
            ClassInstance.onEventBeforeLeadInsert(userData, sfLead);
        }
    }

    // Called after the unit test engine has inserted all SFDC standard Leads.
    // Return true to update modifications to these objects; otherwise, return false.
    public static Boolean onEventAfterLeadsInsert (List<Lead> sfLeads) {
        Boolean doUpdate = false;
        if (ClassInstance != null) {
            doUpdate = ClassInstance.onEventAfterLeadsInsert(userData, sfLeads);
        }
        return doUpdate;
    }

    // Called before the unit test engine creates a standard SFDC Lead object.
    public static void onEventBeforeLeadUpdate (Lead sfLead) {
        if (ClassInstance != null) {
            ClassInstance.onEventBeforeLeadUpdate(userData, sfLead);
        }
    }

    // Called after the unit test engine has updated all SFDC standard Leads.
    // Return true to update modifications to these objects; otherwise, return false.
    public static Boolean onEventAfterLeadsUpdate (List<Lead> sfLeads) {
        Boolean doUpdate = false;
        if (ClassInstance != null) {
            doUpdate = ClassInstance.onEventAfterLeadsUpdate(userData, sfLeads);
        }
        return doUpdate;
    }

    // Called before the unit test engine inserts an Opportunity.
    public static void onEventBeforeOpportunityInsert (Opportunity anOpp) {
        if (ClassInstance != null) {
            ClassInstance.onEventBeforeOpportunityInsert(userData, anOpp);
        }
    }

    // Called after the unit test engine has inserted all Opportunities.
    // Return true to update modifications to these objects; otherwise, return false.
    public static Boolean onEventAfterOpportunitiesInsert (List<Opportunity> opportunities) {
        Boolean doUpdate = false;
        if (ClassInstance != null) {
            doUpdate = ClassInstance.onEventAfterOpportunitiesInsert(userData, opportunities);
        }
        return doUpdate;
    }

    // Called to get altername Opportunity Amount field, if one is used. If this is the case then return the API name
    // of the alternate field used to track revenue. Otherwise, return null and the Business Plan core engine will
    // default to using the Amount field.
    public static String onEventGetOpportunityRevenueFieldAPIName () {
        String fieldAPIName = null;
        if (ClassInstance != null) {
            fieldAPIName = ClassInstance.onEventGetOpportunityRevenueFieldAPIName(UserData);
        }
        return fieldAPIName;
    }

    // Called the name of the standard Date field used to filter Opportunity pipeline data. The default field is the
    // Opportunity CreatedDate field.  However, some companies may want to use a field other than the CreatedDate field
    // for this filtering. If this is the case then return the API name of the alternate Date field used to track
    // Opportunity pipeline data. Otherwise, return null and the Business Plan core engine will default/ to using the
    // standard CreatedDate field.
    public static String onEventGetOpportunityPipelineDateFieldAPIName () {
        String fieldAPIName = null;
        if (ClassInstance != null) {
            fieldAPIName = ClassInstance.onEventGetOpportunityPipelineDateFieldAPIName(UserData);
        }
        return fieldAPIName;
    }

    // Called before the unit test engine updates an Opportunity.
    public static void onEventBeforeOpportunityUpdate (Opportunity anOpp) {
        if (ClassInstance != null) {
            ClassInstance.onEventBeforeOpportunityUpdate(userData, anOpp);
        }
    }

    // Called after the unit test engine has updated all Opportunities.
    // Return true to update modifications to these objects; otherwise, return false.
    public static Boolean onEventAfterOpportunitiesUpdate (List<Opportunity> opportunities) {
        Boolean doUpdate = false;
        if (ClassInstance != null) {
            doUpdate = ClassInstance.onEventAfterOpportunitiesUpdate(userData, opportunities);
        }
        return doUpdate;
    }
}