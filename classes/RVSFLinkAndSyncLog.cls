/***
 * @author(s): Rick Baker, Treehouse Interactive.
 * Description:
 *
 * Provides utility methods specific to Standard Object Integration (link-and-sync) for logging debug information that
 * can be captured from within a managed package.
 */
global with sharing class RVSFLinkAndSyncLog {
    private static final String RVObjToFieldMappingDetHeader = '===== BEGIN Object-to-Field Mapping Enumeration ============================';
    private static final String RVObjToFieldMappingDetLine = 'Key: [{0}] Mapping: [{1}]';
    private static final String RVObjToFieldMappingDetFooter = '===== END Object-to-Field Mapping Enumeration ==============================';

    private static final String ObjFieldDetHeader = '===== BEGIN Object Field Sync Custom Settings =============================';
    private static final String ObjFieldDetLine = 'Active: [{0}] Mapping Name: [{1}] Object A: [{2}] Object B: [{3}]';
    private static final String ObjFieldDetFooter = '===== END Object Field Sync Custom Settings ===============================';

    global static void enumerateForwardReverseMappingsTable(String uniqueLogFilter) {
        if (RVLog.LoggingEnabled && uniqueLogFilter != null) {
            String logEntryBuffer = String.format(RVLog.MASKLine, new String[]{
                RVDefines.HARD_RETURN, RVObjToFieldMappingDetHeader
            });

            Map<String, String> mappings = RVSFFieldMapping.getForwardReverseMappingsTable();
            for (String lookupKey : mappings.keySet()) {
                final String mapping = mappings.get(lookupKey);
                if (String.isNotEmpty(mapping)) {
                    logEntryBuffer = String.format(RVLog.MASKLine, new String[]{
                        logEntryBuffer,
                        String.format(RVLog.MASKLine, new String[]{
                            RVDefines.HARD_RETURN,
                            String.format(RVObjToFieldMappingDetLine, new String[]{
                                lookupKey, mapping
                            })
                        })
                    });
                }
            }

            logEntryBuffer = String.format(RVLog.MASKLine, new String[]{
                logEntryBuffer,
                String.format(RVLog.MASKLine, new String[]{
                    RVDefines.HARD_RETURN, RVObjToFieldMappingDetFooter
                })
            });

            RVLog.debug(uniqueLogFilter, logEntryBuffer);
        }
    }

    global static void enumerateForwardOnlyMappingsTable(String uniqueLogFilter) {
        if (RVLog.LoggingEnabled && uniqueLogFilter != null) {
            String logEntryBuffer = String.format(RVLog.MASKLine, new String[]{
                RVDefines.HARD_RETURN, RVObjToFieldMappingDetHeader
            });

            Map<String, String> mappings = RVSFFieldMapping.getForwardOnlyMappingsTable();
            for (String lookupKey : mappings.keySet()) {
                final String mapping = mappings.get(lookupKey);
                if (String.isNotEmpty(mapping)) {
                    logEntryBuffer = String.format(RVLog.MASKLine, new String[]{
                        logEntryBuffer,
                        String.format(RVLog.MASKLine, new String[]{
                            RVDefines.HARD_RETURN,
                            String.format(RVObjToFieldMappingDetLine, new String[]{
                                lookupKey, mapping
                            })
                        })
                    });
                }
            }

            logEntryBuffer = String.format(RVLog.MASKLine, new String[]{
                logEntryBuffer,
                String.format(RVLog.MASKLine, new String[]{
                    RVDefines.HARD_RETURN, RVObjToFieldMappingDetFooter
                })
            });

            RVLog.debug(uniqueLogFilter, logEntryBuffer);
        }
    }

    /***
     * Diagnostic method that logs all RVStaticSettings__c settings currently in the database.
     */
    global static void enumerateFieldSyncMappingSettings(String uniqueLogFilter) {
        if (RVLog.LoggingEnabled && uniqueLogFilter != null) {
            String logEntryBuffer = String.format(RVLog.MASKLine, new String[]{
                RVDefines.HARD_RETURN, ObjFieldDetHeader
            });

            for (RVSFDCSyncFieldMapping__c setting : [
                SELECT Name, Active__c, ObjectAField__c, ObjectBField__c
                FROM RVSFDCSyncFieldMapping__c
            ]) {
                logEntryBuffer = String.format(RVLog.MASKLine, new String[]{
                    logEntryBuffer,
                    String.format(RVLog.MASKLine, new String[]{
                        RVDefines.HARD_RETURN,
                        String.format(ObjFieldDetLine, new String[]{
                            String.valueOf(setting.Active__c),
                            setting.Name,
                            setting.ObjectAField__c,
                            setting.ObjectBField__c
                        })
                    })
                });
            }

            logEntryBuffer = String.format(RVLog.MASKLine, new String[]{
                logEntryBuffer,
                String.format(RVLog.MASKLine, new String[]{
                    RVDefines.HARD_RETURN, ObjFieldDetFooter
                })
            });

            RVLog.debug(uniqueLogFilter, logEntryBuffer);
        }
    }
}