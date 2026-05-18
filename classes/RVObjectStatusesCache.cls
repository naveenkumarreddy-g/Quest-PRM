/***
* @author(s): Rick Baker, Treehouse Interactive.
* Description:
*
*  This class stores status values for various objects (i.e., Lead, Opportunity, etc.) read from the SFDC environment.
*  Different SFDC environments may add custom statuses and stages.  This class reads those values and caches them so
*  we can can customize Impartner software to the various nuances of each SFDC environment.
*
*  This class is defined as "global" so that the unit test Apex customization class, which will be defined outside of
*  the managed package, can access these properties to use for Lead/Opportunity insert/update operations.
*
* Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
***/
global with sharing class RVObjectStatusesCache {
    // Use lazy loading of this class to optimize governor limits
    global static Map<String, OpportunityStage> OpportunityStages {
        get {
            if (OpportunityStages == null) {
                OpportunityStages = new Map<String, OpportunityStage>();
                List<OpportunityStage> oppStages = [
                    SELECT MasterLabel, IsActive, IsClosed, IsWon
                    FROM OpportunityStage
                    WHERE IsActive = true
                ];
                if (!(oppStages == null || oppStages.IsEmpty())) {
                    for (OpportunityStage oppStage : oppStages) {
                        if (oppStage.IsActive) {    // Consider only active Opportunity Stages
                            OpportunityStages.put(oppStage.MasterLabel, oppStage);
                        }
                    }
                }
            }
            return OpportunityStages;
        }
    }

    // Use lazy loading of this class to optimize governor limits
    global static Map<String, LeadStatus> LeadStatuses {
        get {
            if (LeadStatuses == null) {
                LeadStatuses = new Map<String, LeadStatus>();
                List<LeadStatus> oppStages = [SELECT MasterLabel, IsConverted, IsDefault FROM LeadStatus];
                if (!(oppStages == null || oppStages.IsEmpty())) {
                    for (LeadStatus oppStage : oppStages) {
                        LeadStatuses.put(oppStage.MasterLabel, oppStage);
                    }
                }
            }
            return LeadStatuses;
        }
    }

    //
    // Dynamic retrieval of cached Lead statuses
    //

    /***
     * The LeadStatus object may contain a number of customized statuses so
     * fetch the name (MasterLabel) of any one status that is Open.
     */
    global static String getLeadStatusForOpenOrClosedNotConverted() {
        String statusName = null;

        for (LeadStatus leadStatus : LeadStatuses.values()) {
            // When both of these fields are false it fits the criteria
            // for both open and closed not converted
            if (!leadStatus.IsConverted && !leadStatus.IsDefault) {
                statusName = leadStatus.MasterLabel;
            }
        }

        return statusName;
    }

    /***
     * The LeadStatus object may contain a number of customized statuses so
     * fetch the name (MasterLabel) of any one status that is Closed and Converted.
     */
    global static String getLeadStatusForClosedConverted() {
        String statusName = null;
        for (LeadStatus leadStatus : LeadStatuses.values()) {
            if (leadStatus.IsConverted && !leadStatus.IsDefault) {
                statusName = leadStatus.MasterLabel;
            }
        }

        return statusName;
    }

    /***
     * The LeadStatus object may contain a number of customized statuses so
     * fetch the name (MasterLabel) of any one status that is Open and not Contacted.
     */
    global static String getLeadStatusForOpenNotContacted() {
        String statusName = null;

        for (LeadStatus leadStatus : LeadStatuses.values()) {
            if (!leadStatus.IsConverted && leadStatus.IsDefault) {
                statusName = leadStatus.MasterLabel;
            }
        }

        return statusName;
    }

    /***
     * The LeadStatus object may contain a number of customized statuses so
     * fetch the name (MasterLabel) of any one status that is Rejected.
     */
    global static String getLeadStatusForRejected() {
        String statusName = null;

        for (LeadStatus leadStatus : LeadStatuses.values()) {
            if (!leadStatus.IsConverted && !leadStatus.IsDefault) {
                statusName = leadStatus.MasterLabel;
            }
        }

        return statusName;
    }

    //
    // Dynamic retrieval of cached Opportunity stages
    //

    /***
     * Determines whether the Opportunity stage name represents an Open Opportunity
     */
    global static Boolean isOpportunityOpen(String stageName) {
        Boolean isClosed = true;   // Assume not open

        OpportunityStage oppStage = OpportunityStages.get(stageName);
        if (oppStage != null) {
            isClosed = oppStage.IsClosed;
        }

        return isClosed;
    }

    /***
     * Determines whether the Opportunity stage name represents a closed Opportunity
     */
    global static Boolean isOpportunityClosed(String stageName) {
        Boolean isClosed = false;   // Assume not closed

        OpportunityStage oppStage = OpportunityStages.get(stageName);
        if (oppStage != null) {
            isClosed = oppStage.IsClosed;
        }

        return isClosed;
    }

    /***
     * Determines whether the Opportunity stage name represents a closed won Opportunity
     */
    global static Boolean isOpportunityClosedWon(String stageName) {
        Boolean isClosedWon = false;   // Assume not won

        OpportunityStage oppStage = OpportunityStages.get(stageName);
        if (oppStage != null) {
            isClosedWon = (oppStage.IsClosed && oppStage.IsWon);
        }

        return isClosedWon;
    }

    /***
     * Determines whether the Opportunity stage name represents a closed lost Opportunity
     */
    global static Boolean isOpportunityClosedLost(String stageName) {
        Boolean isClosedLost = false;   // Assume not lost

        OpportunityStage oppStage = OpportunityStages.get(stageName);
        if (oppStage != null) {
            isClosedLost = (oppStage.IsClosed && !oppStage.IsWon);
        }

        return isClosedLost;
    }

    /***
     * The OpportunityStage object may contain a number of customized stages so
     * fetch the name (MasterLebel) of any one stage that is closed and won.
     */
    global static String getOppStageForClosedWon() {
        String stageName = null;

        for (OpportunityStage oppStage : OpportunityStages.values()) {
            if (oppStage.IsClosed && oppStage.IsWon) {
                stageName = oppStage.MasterLabel;
            }
        }

        return stageName;
    }

    /***
     * The OpportunityStage object may contain a number of customized stages so
     * fetch the name (MasterLebel) of any one stage that is closed and lost.
     */
    global static String getOppStageForClosedLost() {
        String stageName = null;

        for (OpportunityStage oppStage : OpportunityStages.values()) {
            if (oppStage.IsClosed && !oppStage.IsWon) {
                stageName = oppStage.MasterLabel;
            }
        }

        return stageName;
    }

    /***
     * The OpportunityStage object may contain a number of customized stages so
     * fetch the name (MasterLebel) of any one stage that is closed.
     */
    global static String getOppStageForClosed() {
        String stageName = null;

        for (OpportunityStage oppStage : OpportunityStages.values()) {
            // When this field is true the Lead is considered Closed
            if (!oppStage.IsClosed) {
                stageName = oppStage.MasterLabel;
            }
        }

        return stageName;
    }

    /***
     * The OpportunityStage object may contain a number of customized stages so
     * fetch the name (MasterLebel) of any one stage that is open.
     */
    global static String getOppStageForOpen() {
        String stageName = null;

        for (OpportunityStage oppStage : OpportunityStages.values()) {
            // When this field is false then Lead is considered Open
            if (!oppStage.IsClosed) {
                stageName = oppStage.MasterLabel;
            }
        }

        return stageName;
    }

    /***
     * Provides a status for converting an Opportunity for the given SFDC environment
     */
    global static String getOpportunityConvertStatus() {
        String oppConvertStatus = null;

        // If no custom status was provided then fetch the first one from the LeadStatus object
        if (String.isEmpty(oppConvertStatus)) {
            oppConvertStatus = getLeadStatusForClosedConverted();
        }

        return oppConvertStatus;
    }
}