/***
 * @author(s): Rick Baker, Treeh ouse Interactive.
 * Description:
 *
 * This class provides functionality that ensures the link integrity between
 * RV child objects their respective SF parent objects.
 *
 * 1. Creates new SF parent objects whenever an RV child object is created
 *    (ideally, Reseller View creates the RV child object in Salesforce)
 * 2. If the link between an existing RV child and SF parent object has been
 *    broken then the class will either:
 *    -- locate the existing previously-linked SF parent and link it back to
 *       the RV child object.
 *    -- create a new SF parent object and link it to the RV child if the
 *       previously-linked SF parent cannot be found.
 *
 * The SF parent object will have the exact the same name as its linked RV child
 * object at all times, since if the customer renames the SF parent the forward-
 * sync feature will immediately change the name of its linked RV child object to
 * match.  Therefore, if an RV child object's SF parent link has been broken the
 * class will attempt to locate the SF parent object by name. If the SF parent
 * object cannot be located by exact name then the SF parent most likely has been
 * deleted.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
public with sharing class RVSFLinkIntegrity {
    public static Boolean InProgress = false;

    private static final String MaskQueryMatchingIds = 'SELECT {0} FROM {1} WHERE Id IN : rvObjects';
    private static final String MaskQueryMatchingNames = 'SELECT {0} FROM {1} WHERE Name IN : rvChildObjectNames';

    private static final String MaskNameConcat = '{0} {1}';

    private static final String MASKExceptionStr =
        'Exception Type Caught: {0}\r\nMessage: {1}\r\nCause (innner exception): {2}\r\n' +
            'Line Number: {3}\r\nStack Trace: {4}';

    @TestVisible
    private static Boolean TestCatchException = false;

    /***
     * Convenience method:
     * Create new SF objects for any new or un-linked RV objects.
     ***/
    public static void enforceIntegrity(List<sObject> rvObjects) {
        RVSFLinkIntegrity.callGatekeeper(rvObjects);
    }

    /***
     * This method ensures that no threads can re-enter this functionality
     * while it is currently in progress to avoid race conditions.
     ***/
    private static void callGatekeeper(List<sObject> rvObjects) {
        RVLog.debug('RVSFLinkIntegrity.callGatekeeper.01', 'InProgress: [' + InProgress + ']');
        if (!InProgress) {
            try {
                InProgress = true;        // Disallow re-entry

                // Enforce only if custom setting to use SFDC standard objects
                // is turned on
                RVLog.debug('RVSFLinkIntegrity.callGatekeeper.01', 'RVSFLinkAndSyncCustomSettingUtil.getUseStandardObjectIntegration(): [' + RVSFLinkAndSyncCustomSettingUtil.getUseStandardObjectIntegration() + ']');
                if (RVSFLinkAndSyncCustomSettingUtil.getUseStandardObjectIntegration()) {
                    new RVSFLinkIntegrity().doEnforceIntegrity(rvObjects);
                }
            } catch (Exception ex) {
                TestCatchException = true;
                RVLog.exception(rvObjects[0], ex);
            } finally {
                InProgress = false;       // Disallow re-entry
                // Send an Email with debug statements if RVLoggingConf configured for Email logging
                RVLog.flushLogEntries(RVSFLinkAndSyncDefines.LOGGINGSubjectForStandardObjectLinking);
            }
        }
    }

    /***
     * Create new SF parent objects for each RV child object in the rvObjects parameter.
     ***/
    private void doEnforceIntegrity(List<sObject> rvObjects) {
        RVLog.debug('RVSFLinkIntegrity.doEnforceIntegrity.01', 'rvObjects: [' + rvObjects + ']');
        if (!(rvObjects == null || rvObjects.isEmpty())) {
            RVSFLinkHandler handler = null;

            // Try to instantiate a handler based on the RV Object's schema type
            if (rvObjects.getSObjectType() == rvpe__RVAccount__c.getSObjectType()) {
                handler = new RVSFLinkHandlerForRVAccount();
            } else if (rvObjects.getSObjectType() == rvpe__RVMember__c.getSObjectType()) {
                handler = new RVSFLinkHandlerForRVMember();
            }

            // Run the handler
            if (handler != null) {
                handler.enforceIntegrity(rvObjects);
            }
        }
    }

    //
    // Custom exception class
    //
    private class RVSFLinkIntegrityException extends Exception {
    }
}