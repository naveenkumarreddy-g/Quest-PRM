/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class provides unit test code coverage for the RVBizPlanCustomization class.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
@IsTest
public with sharing class RVUnitTestLoggingConfTest {
    @IsTest
    private static void testBehavior() {

        // This sets the RV static setting customization class name for unit test logging conf testing to the "dummy"
        // customization class to which to send customization events for this test inside of the managed package (the
        // "dummy" customization class is inside of the managed package).
        insert new RVStaticSettings__c(
            Name = RVDefines.SETTING_CustomClassNameForUnitTestingLoggingConf,
            Value__c = RVDefines.CLASSNAME_RVUnitTestLoggingConfCustomizationClassNameDummy);

        RVUserData userData = RVUnitTestLoggingConfCustomization.UserData;
        RVLoggingConf loggingConf = new RVLoggingConf();

        // ---- Test 1 -----------------------------------------------------------------------------
        //  Called before any unit test activity to load the configuration for debug logging.
        RVUnitTestLoggingConfCustomization.onEventGetLoggingConf(loggingConf);
        System.assertEquals(RVUnitTestLoggingConfCustomizationDummy.TstString_1,
            ((RVUnitTestLoggingConfCustomizationDummy.CustomizationClass) userData.Data).Message);

        System.assertNotEquals(null, loggingConf);

        System.assertEquals(RVDefines.DEFAULT_LoggingEmailRecipient,
            loggingConf.LoggingEmailRecipient);

        System.assertEquals(RVUnitTestLoggingConfCustomizationDummy.TstDebugLoggingStamps,
            loggingConf.LoggingFilters);
    }
}