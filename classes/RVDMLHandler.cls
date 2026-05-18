/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description: Supports the Link-to-Standard-Objects option for Reseller View.
 *
 *  This class handles updating and saving record sets to the database and logging
 *  any error conditions.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this class or related logic.
 ***/
public with sharing class RVDMLHandler {

    public static void insertRecord(sObject record) {
        try {
            if (record != null) {
                insert record;
            }
        } catch (Exception ex) {
            RVLog.exception(ex);
        }
    }

    public static void insertRecords(List<sObject> records) {
        try {
            if (!(records == null || records.isEmpty())) {
                insert records;
            }
        } catch (Exception ex) {
            RVLog.exception(ex);
        }
    }

    public static void updateRecord(sObject record) {
        try {
            if (record != null) {
                update record;
            }
        } catch (Exception ex) {
            RVLog.exception(ex);
        }
    }

    public static void updateRecords(List<sObject> records) {
        try {
            if (!(records == null || records.isEmpty())) {
                update records;
            }
        } catch (Exception ex) {
            RVLog.exception(ex);
        }
    }
}