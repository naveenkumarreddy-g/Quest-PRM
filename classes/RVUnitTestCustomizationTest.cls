/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class provides unit test code coverage for a class that implements the RVUnitTestCustomizationInf interface.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
@IsTest @TestVisible
private class RVUnitTestCustomizationTest {
    @IsTest @TestVisible
    private static void testBehavior() {

        // This sets the RV static setting customization class name for unit test customization testing to the "dummy"
        // customization class to which to send customization events for this test inside of the managed package (the
        // "dummy" customization class is inside of the managed package).
        insert new RVStaticSettings__c(
            Name = RVDefines.SETTING_CustomClassNameForUnitTesting,
            Value__c = RVDefines.CLASSNAME_RVUnitTestCustomizationClassNameDummy);

        final String className = RVCustomSettingUtil.getCustomClassNameForUnitTesting();

        RVUserData userData = RVUnitTestCustomization.UserData;
        RVLoggingConf loggingConf = new RVLoggingConf();

        Boolean returnBool = false;
        String returnStr = null;

        // ---- Test 1 -----------------------------------------------------------------------------
        // Called before the Business Plan core engine pulls Business Plan data from the database
        RVUnitTestCustomization.onEventBeforeTestObjectGeneration();
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_1,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);

        // ---- Test 2 -----------------------------------------------------------------------------
        // Called when the unit test engine needs to know what type of fiscal year the customer's SFDC environment is
        // configured to use. Return "STANDARD" if using a standard fiscal year or "CUSTOM" if using a custom fiscal year.
        // Returning a null value will default to using the standard fiscal year.
        returnStr = RVUnitTestCustomization.onEventGetFiscalYearMode ();
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_2,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);
        System.assertEquals(RVDefines.VALUE_FiscalYearModeCustomByName, returnStr);

        // ---- Test 3 -----------------------------------------------------------------------------
        // Called before the unit test engine inserts a Reseller View Account object.
        RVUnitTestCustomization.onEventBeforeRVAccountInsert (null);
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_3,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);

        // ---- Test 4 -----------------------------------------------------------------------------
        // Called after the unit test engine has inserted all Reseller View Accounts.
        RVUnitTestCustomization.onEventAfterRVAccountsInsert (null);
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_4,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);

        ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Sentinel = true;
        returnBool = RVUnitTestCustomization.onEventAfterRVAccountsInsert (null);
        System.assertEquals(true, returnBool);

        ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Sentinel = false;
        returnBool = RVUnitTestCustomization.onEventAfterRVAccountsInsert (null);
        System.assertEquals(false, returnBool);

        // ---- Test 5 -----------------------------------------------------------------------------
        // Called whenever the Impartner object linking handler needs to get the API name of the Reseller View existing SFDC
        // objects Id field that the customer's portal configuration uses to link an RV Account object to an existing
        // standard SFDC Account object. The default field API name is "Existing_SFDC_Object_Id__c", which most portal
        // configurations will use. If a customer's portal configuration uses a different field name then return the API
        // for that field. Otherwise, return null to use the default field name.
        returnStr = RVUnitTestCustomization.onEventGetRVAccountExistingSFDCObjectIdFieldName();
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_5,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);
        System.assertEquals(returnStr, RVUnitTestCustomizationDummy.TstString_5);

        // ---- Test 6 -----------------------------------------------------------------------------
        // Called before the unit test engine updates a Reseller View Account object.
        RVUnitTestCustomization.onEventBeforeRVAccountUpdate (null);
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_6,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);

        // ---- Test 7 -----------------------------------------------------------------------------
        // Called after the unit test engine has updated all Reseller View Accounts.
        RVUnitTestCustomization.onEventAfterRVAccountsUpdate (null);
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_7,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);

        ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Sentinel = true;
        returnBool = RVUnitTestCustomization.onEventAfterRVAccountsUpdate (null);
        System.assertEquals(true, returnBool);

        ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Sentinel = false;
        returnBool = RVUnitTestCustomization.onEventAfterRVAccountsUpdate (null);
        System.assertEquals(false, returnBool);

        // ---- Test 8 -----------------------------------------------------------------------------
        // Called before the unit test engine inserts a Reseller View Member object.
        RVUnitTestCustomization.onEventBeforeRVMemberInsert (null);
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_8,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);

        // ---- Test 9 -----------------------------------------------------------------------------
        // Called after the unit test engine has inserted all Reseller View Members.
        RVUnitTestCustomization.onEventAfterRVMembersInsert (null);
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_9,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);

        // ---- Test 10 ----------------------------------------------------------------------------
        // Called whenever the Impartner object linking handler needs to get the API name of the Reseller View existing SFDC
        // objects Id field that the customer's portal configuration uses to link an RV Member object to an existing
        // standard SFDC Contact object. The default field API name is "Existing_SFDC_Object_Id__c", which most portal
        // configurations will use. If a customer's portal configuration uses a different field name then return the API
        // for that field. Otherwise, return null to use the default field name.
        returnStr = RVUnitTestCustomization.onEventGetRVMemberExistingSFDCObjectIdFieldName();
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_10,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);
        System.assertEquals(returnStr, RVUnitTestCustomizationDummy.TstString_10);

        ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Sentinel = true;
        returnBool = RVUnitTestCustomization.onEventAfterRVMembersInsert (null);
        System.assertEquals(true, returnBool);

        ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Sentinel = false;
        returnBool = RVUnitTestCustomization.onEventAfterRVMembersInsert (null);
        System.assertEquals(false, returnBool);

        // ---- Test 11 ----------------------------------------------------------------------------
        // Called before the unit test engine updates a Reseller View Member object.
        RVUnitTestCustomization.onEventBeforeRVMemberUpdate (null);
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_11,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);

        // ---- Test 12 ----------------------------------------------------------------------------
        // Called after the unit test engine has updated all Reseller View Members.
        RVUnitTestCustomization.onEventAfterRVMembersUpdate (null);
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_12,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);

        ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Sentinel = true;
        returnBool = RVUnitTestCustomization.onEventAfterRVMembersUpdate (null);
        System.assertEquals(true, returnBool);

        ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Sentinel = false;
        returnBool = RVUnitTestCustomization.onEventAfterRVMembersUpdate (null);
        System.assertEquals(false, returnBool);

        // ---- Test 13 ----------------------------------------------------------------------------
        // Called before the unit test engine inserts a standard SFDC Account object.
        RVUnitTestCustomization.onEventBeforeAccountInsert (null);
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_13,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);

        // ---- Test 14 ----------------------------------------------------------------------------
        // Called after the unit test engine has inserted all SFDC standard Accounts.
        // Return true to update modifications to these objects; otherwise, return false.
        RVUnitTestCustomization.onEventAfterAccountsInsert (null);
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_14,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);

        ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Sentinel = true;
        returnBool = RVUnitTestCustomization.onEventAfterAccountsInsert (null);
        System.assertEquals(true, returnBool);

        ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Sentinel = false;
        returnBool = RVUnitTestCustomization.onEventAfterAccountsInsert (null);
        System.assertEquals(false, returnBool);

        // ---- Test 15 ----------------------------------------------------------------------------
        // Called before the unit test engine updates a standard SFDC Account object.
        RVUnitTestCustomization.onEventBeforeAccountUpdate (null);
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_15,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);

        // ---- Test 16 ----------------------------------------------------------------------------
        // Called after the unit test engine has updated all SFDC standard Accounts.
        RVUnitTestCustomization.onEventAfterAccountsUpdate (null);
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_16,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);

        ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Sentinel = true;
        returnBool = RVUnitTestCustomization.onEventAfterAccountsUpdate (null);
        System.assertEquals(true, returnBool);

        ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Sentinel = false;
        returnBool = RVUnitTestCustomization.onEventAfterAccountsUpdate (null);
        System.assertEquals(false, returnBool);

        // ---- Test 17 ----------------------------------------------------------------------------
        // Called before the unit test engine inserts a standard SFDC Contact object.
        RVUnitTestCustomization.onEventBeforeContactInsert (null);
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_17,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);

        // ---- Test 18 ----------------------------------------------------------------------------
        // Called after the unit test engine has inserted all SFDC standard Contacts.
        // Return true to update modifications to these objects; otherwise, return false.
        RVUnitTestCustomization.onEventAfterContactsInsert (null);
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_18,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);

        ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Sentinel = true;
        returnBool = RVUnitTestCustomization.onEventAfterContactsInsert (null);
        System.assertEquals(true, returnBool);

        ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Sentinel = false;
        returnBool = RVUnitTestCustomization.onEventAfterContactsInsert (null);
        System.assertEquals(false, returnBool);

        // ---- Test 19 ----------------------------------------------------------------------------
        // Called before the unit test engine updates a standard SFDC Contact object.
        RVUnitTestCustomization.onEventBeforeContactUpdate (null);
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_19,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);

        // ---- Test 20 ----------------------------------------------------------------------------
        // Called after the unit test engine has updated all SFDC standard Contacts.
        RVUnitTestCustomization.onEventAfterContactsUpdate (null);
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_20,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);

        ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Sentinel = true;
        returnBool = RVUnitTestCustomization.onEventAfterContactsUpdate (null);
        System.assertEquals(true, returnBool);

        ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Sentinel = false;
        returnBool = RVUnitTestCustomization.onEventAfterContactsUpdate (null);
        System.assertEquals(false, returnBool);

        // ---- Test 21 ----------------------------------------------------------------------------
        // Called before the unit test engine inserts a standard SFDC Lead object.
        RVUnitTestCustomization.onEventBeforeLeadInsert (null);
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_21,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);

        // ---- Test 22 ----------------------------------------------------------------------------
        // Called after the unit test engine has inserted all SFDC standard Leads.
        RVUnitTestCustomization.onEventAfterLeadsInsert (null);
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_22,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);

        ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Sentinel = true;
        returnBool = RVUnitTestCustomization.onEventAfterLeadsInsert (null);
        System.assertEquals(true, returnBool);

        ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Sentinel = false;
        returnBool = RVUnitTestCustomization.onEventAfterLeadsInsert (null);
        System.assertEquals(false, returnBool);

        // ---- Test 23 ----------------------------------------------------------------------------
        // Called before the unit test engine updates a standard SFDC Lead object.
        RVUnitTestCustomization.onEventBeforeLeadUpdate (null);
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_23,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);

        // ---- Test 24 ----------------------------------------------------------------------------
        // Called after the unit test engine has updated all SFDC standard Leads.
        RVUnitTestCustomization.onEventAfterLeadsUpdate (null);
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_24,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);

        ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Sentinel = true;
        returnBool = RVUnitTestCustomization.onEventAfterLeadsUpdate (null);
        System.assertEquals(true, returnBool);

        ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Sentinel = false;
        returnBool = RVUnitTestCustomization.onEventAfterLeadsUpdate (null);
        System.assertEquals(false, returnBool);

        // ---- Test 25 ----------------------------------------------------------------------------
        // Called before the unit test engine inserts an Opportunity.
        RVUnitTestCustomization.onEventBeforeOpportunityInsert (null);
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_25,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);

        // ---- Test 26 ----------------------------------------------------------------------------
        // Called after the unit test engine has inserted all Opportunities.
        // Return true to update modifications to these objects; otherwise, return false.
        RVUnitTestCustomization.onEventAfterOpportunitiesInsert (null);
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_26,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);

        ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Sentinel = true;
        returnBool = RVUnitTestCustomization.onEventAfterOpportunitiesInsert (null);
        System.assertEquals(true, returnBool);

        ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Sentinel = false;
        returnBool = RVUnitTestCustomization.onEventAfterOpportunitiesInsert (null);
        System.assertEquals(false, returnBool);

        // ---- Test 27 ----------------------------------------------------------------------------
        // Called to get altername Opportunity Amount field, if one is used. If this is the case then return the API name
        // of the alternate field used to track revenue. Otherwise, return null and the Business Plan core engine will
        // default to using the Amount field.
        returnStr = RVUnitTestCustomization.onEventGetOpportunityRevenueFieldAPIName ();
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_27,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);

        System.assertEquals(RVUnitTestCustomizationDummy.TstField_1, returnStr);

        // ---- Test 28 ----------------------------------------------------------------------------
        // Called the name of the standard Date field used to filter Opportunity pipeline data. The default field is the
        // Opportunity CreatedDate field.  However, some companies may want to use a field other than the CreatedDate field
        // for this filtering. If this is the case then return the API name of the alternate Date field used to track
        // Opportunity pipeline data. Otherwise, return null and the Business Plan core engine will default/ to using the
        // standard CreatedDate field.
        returnStr = RVUnitTestCustomization.onEventGetOpportunityPipelineDateFieldAPIName ();
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_28,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);

        System.assertEquals(RVUnitTestCustomizationDummy.TstField_2, returnStr);

        // ---- Test 29 ----------------------------------------------------------------------------
        // Called before the unit test engine updates an Opportunity.
        RVUnitTestCustomization.onEventBeforeOpportunityUpdate (null);
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_29,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);

        // ---- Test 30 ----------------------------------------------------------------------------
        // Called after the unit test engine has updated all Opportunities.
        RVUnitTestCustomization.onEventAfterOpportunitiesUpdate (null);
        System.assertEquals(RVUnitTestCustomizationDummy.TstString_30,
            ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Message);

        ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Sentinel = true;
        returnBool = RVUnitTestCustomization.onEventAfterOpportunitiesUpdate (null);
        System.assertEquals(true, returnBool);

        ((RVUnitTestCustomizationDummy.CustomizationClass)userData.Data).Sentinel = false;
        returnBool = RVUnitTestCustomization.onEventAfterOpportunitiesUpdate (null);
        System.assertEquals(false, returnBool);
    }
}