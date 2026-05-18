/***
 * @author(s): Rick Baker, Treeh ouse Interactive.
 * Description:
 *
 * This class provides unit test coverage for any subclass of the RVEmail base class.
 */
@IsTest @TestVisible
public with sharing class RVEmailTest {
    @IsTest @TestVisible
    private static void testEmailForDebugLogging() {
        RVTestEngine.initEnvironment();

        String message =
            '[499v9v9939894.01] debug message 1\n' +
                '[499v9v9939894.02] debug message 2\n' +
                '[499v9v9939894.03] debug message 3\n' +
                '[499v9v9939894.04] debug message 4\n' +
                '[499v9v9939894.05] debug message 5';

        RVEmailDebug.send('RVEmailTest', message);
    }

    @IsTest @TestVisible
    private static void testEmailForExceptionNotification() {
        RVTestEngine.initEnvironment();

        String message = 'Impartner Exception: some error occurred.';

        RVEmailDebug.send('RVEmailTest', message);
    }

    @IsTest @TestVisible
    private static void testEmptyEmailRecipient() {
        RVTestEngine.initEnvironment();
        RVCustomSettingUtil.removeRVStaticSettingValue(RVDefines.SETTING_DebugLoggingEmailRecipient);

        String message = 'Impartner Exception: some error occurred.';

        RVEmailDebug.send('RVEmailTest', message);
    }
}