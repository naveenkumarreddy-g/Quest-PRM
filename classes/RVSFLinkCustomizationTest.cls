/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 *  This class provides unit test code coverage for an Apex customization class that implements the
 *  RVSFLinkCustomizationInf interface. This unit test will run inside of the managed package.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
@IsTest @TestVisible
private class RVSFLinkCustomizationTest {
    @IsTest @TestVisible
    static void testBehavior() {
        RVTestEngine.initEnvironment();

        // This renames the RV static setting customization class for SF-to-SFDC object linking to the "dummy"
        // customization class to which to send customization events for this test inside of the managed package (the
        // "dummy" customization class is inside of the managed package).
        RVCustomSettingUtil.setRVStaticSettingValue(
            RVSFLinkAndSyncDefines.SETTING_CustomClassNameRVSFLink,
            RVSFLinkAndSyncDefines.CLASSNAME_RVSFLinkCustomizationClassNameDummy);

        RVUserData userData = RVSFLinkCustomization.UserData;

        Boolean returnValue = false;
        String returnValueStr = null;

        //---- Test 1 ----------------------------------------------------------------------------
        // Called before the Reseller View to SFDC object link-enforcement proceedure is started.
        // Return true if anything in the rvObjects collection has changed; otherwise, return false.
        RVSFLinkCustomization.onEventBeforeObjectLinkEnforcement(null);
        System.assertEquals(RVSFLinkCustomizationDummy.TstString_1,
            ((RVSFLinkCustomizationDummy.CustomizationClass)userData.Data).Message);

        ((RVSFLinkCustomizationDummy.CustomizationClass)userData.Data).Sentinel = true;
        returnValue = RVSFLinkCustomization.onEventBeforeObjectLinkEnforcement (null);
        System.assertEquals(true, returnValue);

        ((RVSFLinkCustomizationDummy.CustomizationClass)userData.Data).Sentinel = false;
        returnValue = RVSFLinkCustomization.onEventBeforeObjectLinkEnforcement (null);
        System.assertEquals(false, returnValue);

        //---- Test 2 ----------------------------------------------------------------------------
        // Called before a standard SFDC object is created
        RVSFLinkCustomization.onEventBeforeCreateSFObject(null, null);
        System.assertEquals(RVSFLinkCustomizationDummy.TstString_2,
            ((RVSFLinkCustomizationDummy.CustomizationClass)userData.Data).Message);

        //---- Test 3 ----------------------------------------------------------------------------
        // Called after a standard SFDC object is created
        RVSFLinkCustomization.onEventAfterCreateSFObject(null, null);
        System.assertEquals(RVSFLinkCustomizationDummy.TstString_3,
            ((RVSFLinkCustomizationDummy.CustomizationClass)userData.Data).Message);

        //---- Test 4 ----------------------------------------------------------------------------
        // Called after the Reseller View to SFDC object link-enforcement proceedure is finished
        RVSFLinkCustomization.onEventAfterObjectLinkEnforcement(null, null);
        System.assertEquals(RVSFLinkCustomizationDummy.TstString_4,
            ((RVSFLinkCustomizationDummy.CustomizationClass)userData.Data).Message);
    }
}