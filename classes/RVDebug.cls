/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * This class contains common and useful static methods for the RVDebug__c object. The RVDebug__c object
 * is used to capture debug logging from within the managed package.
 *
 * WARNING. We have to use System.debug() here instead of RVLog.debug().
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
global with sharing class RVDebug {

    public static final String LogTypeContent = 'Content Log'; // A log type that contains debug log information

    /***
     * Lazy load and cache all RVDebug__c entries from database.
     */
    private static List<RVDebug__c> RVDebugEntries {
        get {
            if (RVDebugEntries == null) {
                RVDebugEntries = [
                    SELECT Name, DebugInfo__c, LogType__c
                    FROM RVDebug__c
                    WHERE LogType__c = :LogTypeContent
                ];
            }
            System.debug(LoggingLevel.DEBUG, 'RVDebug.RVDebugEntries.01 RVDebugEntries: ['+RVDebugEntries+']');
            return RVDebugEntries;
        }
    }

    /***
     * Returns a list of RVDebug entry names where the entry content contains the value of the subString parameter.
     */
    global static List<String> findSubString(String subString) {
        List<String> entryNames = new List<String>();

        if (String.isNotEmpty(subString)) {
            // Get all RVDebugEntries
            // Look through all RVDebugEntries for the value of the subString parameter
            for (RVDebug__c entry : RVDebugEntries) {
                if (entry.DebugInfo__c.containsIgnoreCase(subString)) {
                    entryNames.add(entry.Name);
                }
            }
        }

        return entryNames;
    }
}