/***
* @author(s): Rick Baker, Treehouse Interactive.
* Description:
*
* This class provides unit test code coverage for the RVSFContact trigger.
*
* Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
***/
@IsTest @TestVisible
private class RVSFContactTriggerTest {
    
    @TestVisible
    static testMethod void testBehavior() {
        RVTestEngine.initEnvironment();
        
        Contact sfContact = RVTestEngine.createContact(true);
        RVTestEngine.insertContact(sfContact);
        
		/*User Story 8410: Apex Trigger: Update API Version to 62 - As the RVSFContactTrigger triggers on Update of Contact added the below lines to improve code coverage by ETG*/
        RVTestEngine.updateContact(sfContact);
                
    }
}