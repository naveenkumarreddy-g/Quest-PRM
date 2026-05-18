/***
* @author(s): Rick Baker, Treehouse Interactive.
* Description:
*
*  This class provides unit test coverage for the RVObjectStatusesCache class.
*
* Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
***/
@IsTest @TestVisible
private class RVObjectStatusesCacheTest {

    /***
     * Determines whether the Opportunity stage name represents a closed Opportunity
     */
    @IsTest @TestVisible
    private static void testIsOpportunityClosed() {
        RVTestEngine.initEnvironment();

        final String oppStageNameForClosedWon = RVObjectStatusesCache.getOppStageForClosedWon();

        System.assertEquals(true, RVObjectStatusesCache.isOpportunityClosed(oppStageNameForClosedWon));
    }

    /***
     * Determines whether the Opportunity stage name represents a closed won Opportunity
     */
    @IsTest @TestVisible
    private static void testIsOpportunityClosedWon() {
        RVTestEngine.initEnvironment();

        final String oppStageNameForClosedWon = RVObjectStatusesCache.getOppStageForClosedWon();

        System.assertEquals(true, RVObjectStatusesCache.isOpportunityClosedWon(oppStageNameForClosedWon));
    }

    /***
     * Determines whether the Opportunity stage name represents a closed lost Opportunity
     */
    @IsTest @TestVisible
    private static void testIsOpportunityClosedLost() {
        RVTestEngine.initEnvironment();

        final String oppStageNameForClosedLost = RVObjectStatusesCache.getOppStageForClosedLost();
        // If oppStageNameForClosedLost is null it means the organization does not have a stage define for this criterion.
        if (oppStageNameForClosedLost != null) {
            System.assertEquals(true, RVObjectStatusesCache.isOpportunityClosedLost(oppStageNameForClosedLost));
        }
    }

    /***
     * The LeadStatus object may contain a number of customized statuses so
     * fetch the name (MasterLabel) of any one status that is Open.
     */
    @IsTest @TestVisible
    static void testGetLeadStatusForOpenOrClosedNotConverted() {
        RVTestEngine.initEnvironment();
        System.assertNotEquals(null, RVObjectStatusesCache.getLeadStatusForOpenOrClosedNotConverted());
    }

    /***
     * The LeadStatus object may contain a number of customized statuses so
     * fetch the name (MasterLabel) of any one status that is Open and not Contacted.
     */
    @IsTest @TestVisible
    static void testGetLeadStatusForOpenNotContacted() {
        RVTestEngine.initEnvironment();
        System.assertNotEquals(null, RVObjectStatusesCache.getLeadStatusForOpenNotContacted());
    }

    /***
     * The LeadStatus object may contain a number of customized statuses so
     * fetch the name (MasterLabel) of any one status that is Rejected.
     */
    @IsTest @TestVisible
    static void testGetLeadStatusForRejected() {
        RVTestEngine.initEnvironment();
        System.assertNotEquals(null, RVObjectStatusesCache.getLeadStatusForRejected());
    }

    @IsTest @TestVisible
    static void testLeadStatuses() {
        RVTestEngine.initEnvironment();
        System.assertNotEquals(null, RVObjectStatusesCache.LeadStatuses);
        System.assertNotEquals(0, RVObjectStatusesCache.LeadStatuses.size());
    }

    @IsTest @TestVisible
    static void testOpportunityStages() {
        RVTestEngine.initEnvironment();
        System.assertNotEquals(null, RVObjectStatusesCache.OpportunityStages);
        System.assertNotEquals(0, RVObjectStatusesCache.OpportunityStages.size());
    }

    /***
     * Determines whether the Opportunity stage name represents a closed lost Opportunity
     */
    @IsTest @TestVisible
    private static void testGetOppStageForClosedLost() {
        RVTestEngine.initEnvironment();

        Test.startTest();

        final String oppStageName = RVObjectStatusesCache.getOppStageForClosedLost();

        Test.stopTest();

        // If oppStageName is null it means the organization does not have a stage define for this criterion.
        if (oppStageName != null) {
            OpportunityStage expectedOppStage = [
                SELECT MasterLabel, IsActive, IsClosed, IsWon
                FROM OpportunityStage
                WHERE MasterLabel = :oppStageName];

            System.assertNotEquals(null, oppStageName);
            System.assertNotEquals(null, expectedOppStage);
            System.assertEquals(expectedOppStage.MasterLabel, oppStageName);
            // Is Closed/Lost?
            System.assertEquals(true, expectedOppStage.IsClosed);
            System.assertEquals(false, expectedOppStage.IsWon);
        }
    }

    @IsTest @TestVisible
    private static void testGetOppStageForOpen() {
        RVTestEngine.initEnvironment();

        Test.startTest();

        final String oppStageName = RVObjectStatusesCache.getOppStageForOpen();

        Test.stopTest();

        OpportunityStage expectedOppStage = [
            SELECT MasterLabel, IsActive, IsClosed, IsWon
            FROM OpportunityStage
            WHERE MasterLabel = :oppStageName];

        System.assertNotEquals(null, oppStageName);
        System.assertNotEquals(null, expectedOppStage);
        System.assertEquals(expectedOppStage.MasterLabel, oppStageName);
        // Is Open?
        System.assertEquals(false, expectedOppStage.IsClosed);
    }

    @IsTest @TestVisible
    private static void testGetOppStageForClosedWon() {
        RVTestEngine.initEnvironment();

        Test.startTest();

        final String oppStageName = RVObjectStatusesCache.getOppStageForClosedWon();

        Test.stopTest();

        OpportunityStage expectedOppStage = [
            SELECT MasterLabel, IsActive, IsClosed, IsWon
            FROM OpportunityStage
            WHERE MasterLabel = :oppStageName];

        System.assertNotEquals(null, oppStageName);
        System.assertNotEquals(null, expectedOppStage);
        System.assertEquals(expectedOppStage.MasterLabel, oppStageName);
        // Is Closed/Won?
        System.assertEquals(true, expectedOppStage.IsClosed);
        System.assertEquals(true, expectedOppStage.IsWon);
    }

    @IsTest @TestVisible
    private static void testGetOpportunityConvertStatus() {
        RVTestEngine.initEnvironment();

        Test.startTest();

        final String oppConvertStatus = RVObjectStatusesCache.getOpportunityConvertStatus();

        Test.stopTest();

        System.assertNotEquals(null, oppConvertStatus);
    }
}