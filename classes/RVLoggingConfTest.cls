/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class provides unit test code coverage for the RVLoggingConf class.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
@IsTest @TestVisible
private class RVLoggingConfTest {
    @IsTest @TestVisible
    private static void testBehavior() {
        
        // This sets the RV static setting customization class name for unit test logging conf testing to the "dummy"
        // customization class to which to send customization events for this test inside of the managed package (the
        // "dummy" customization class is inside of the managed package).
        insert new RVStaticSettings__c(
            Name = RVDefines.SETTING_CustomClassNameForUnitTestingLoggingConf,
            Value__c = RVDefines.CLASSNAME_RVUnitTestLoggingConfCustomizationClassNameDummy);
        
        RVLoggingConf conf = RVLoggingConf.ClassInstance;
        
        System.assertNotEquals(null, conf);
        System.assertEquals(RVUnitTestLoggingConfCustomizationDummy.TstDebugLoggingStamps, conf.LoggingFilters);
        System.assertEquals(RVUnitTestLoggingConfCustomizationDummy.TstVal_LogLevel, conf.LogLevel);
        System.assertEquals(RVUnitTestLoggingConfCustomizationDummy.TstVal_LoggingEnabled, conf.LoggingEnabled);
        System.assertEquals(RVUnitTestLoggingConfCustomizationDummy.TstVal_LoggingEmailRecipient, conf.LoggingEmailRecipient);
        System.assertEquals(RVUnitTestLoggingConfCustomizationDummy.TstVal_LoggingOutput, conf.LoggingOutput);
        System.assertEquals(true, conf.HasLogStampFilter);
    }
}