/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class provides unit test code coverage for the RVSFAccount trigger.
 *
 * Account: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
@IsTest @TestVisible
private class RVSFAccountTriggerTest {
    @TestVisible
    static testMethod void testBehavior() {
        RVTestEngine.initEnvironment();

        Account sfAccount = RVTestEngine.createAccount(true);
        RVTestEngine.insertAccount(sfAccount);
        
		/*User Story 8410: Apex Trigger: Update API Version to 62 - As the RVSFAccountTrigger triggers on Update of Account added the below lines to improve code coverage by ETG*/
        RVTestEngine.updateAccount(sfAccount);
        
    }
    
}