@isTest
private class SBSettingsHelperTest {
    @isTest
    static void testSBSettingsHelper() {
        Test.startTest();
        Map<String,String> fetchSBConstantResult = SBSettingsHelper.fetchSBConstant('SB_DIRECT_RENEWAL');
        String status = fetchSBConstantResult.get('Quote_Status');
        SBSettingsHelper.fetchSBConstantValue('SB_DIRECT_RENEWAL', 'Email_Body');
        Test.stopTest();
        System.assertNotEquals(null, status);
    }
}