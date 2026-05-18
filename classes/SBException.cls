global without sharing class SBException extends Exception {

    global Static final String EXCEPTION_CREATING_TENANT = 'EXCEPTION_CREATING_TENANT';
    global Static final String EXCEPTION_CALLOUT = 'EXCEPTION_CALLOUT';
    global Static final String EXCEPTION_RETRIEVING_ENDPOINTDETAILS = 'EXCEPTION_RETRIEVING_ENDPOINTDETAILS';
    global Static final String EXCEPTION_RETRIEVING_ORDER_DETAILS = 'EXCEPTION_RETRIEVING_ORDER_DETAILS';
    
    private static final String className = 'SBException';
    

    global static void Log(Exception ex, String moduleName, String processType, 
                           String recordId,  String triggeringEvent,
                          String additionalData){
        storeExceptionLog(ex, moduleName, processType, recordId,  triggeringEvent, additionalData); 
    }
    
    global static void storeExceptionLog(String errorMessage, String moduleName, String processType, 
                           String recordId,  String triggeringEvent,
                          String additionalData)
    {
		SBLog__c log = new SBLog__c();
        log.Module_Name__c = moduleName;
        log.Error_Message__c = moduleName;
        log.Process_Type__c = processType;
        log.Record_Id__c = recordId;
        log.Triggering_Event__c = triggeringEvent;
        log.Additional_Data__c = additionalData;
		insert log;        
    }
    
    global static void storeExceptionLog(Exception ex, String moduleName, String processType, 
                           String recordId,  String triggeringEvent,
                          String additionalData)
    {
        try {
            String queryLimit = '1. SOQL Queries used / SOQL Queries allowed: ' + Limits.getQueries() + '/' + Limits.getLimitQueries();
            String dmlLimit = '2. Number of records queried so far /  Number allowed: ' + Limits.getDmlRows() + '/' + Limits.getLimitDmlRows();
            String dmlStat = '3. Number of DML statements used so far / Number allowed: ' +  Limits.getDmlStatements() + '/' + Limits.getLimitDmlStatements();   
            String cpuUsage = '4. Amount of CPU time (in ms) used so far / CPU usage time (in ms) allowed: ' + Limits.getCpuTime() + '/' + Limits.getLimitCpuTime();
            
            List<String> lstSalesforceLimit = new List<String>();
            lstSalesforceLimit.add(queryLimit);
            lstSalesforceLimit.add(dmlLimit);
            lstSalesforceLimit.add(dmlStat);
            lstSalesforceLimit.add(cpuUsage);
            
            //Create exception record
            SBLog__c  sbLog = new SBLog__c();
            if(additionalData!=null)
            {
                sbLog.Additional_Data__c = additionalData;
            }
            if (ex != null) {
                sbLog.Error_Line_Number__c = String.valueOf(ex.getLineNumber());
                sbLog.Error_Message__c = ex.getMessage();
                sbLog.Error_Type__c = ex.getTypeName();
                sbLog.Stack_Trace__c = ex.getStackTraceString();                
            }
            sbLog.Module_Name__c = moduleName;
            sbLog.Process_Type__c = processType;
            sbLog.Record_Id__c = recordId;
            sbLog.Running_User__c = UserInfo.getUserId();            
            sbLog.Salesforce_Limits__c = String.format( '{0}\n{1}\n{2}\n{3}', lstSalesforceLimit);
                        
            sbLog.Triggering_Event__c = triggeringEvent;
            sbLog.Name = 'Exception - ' + System.now();
            database.insert(sbLog);
        }catch (Exception exc) {
            System.debug('######## Error creating exception record #######'+exc);
        }
    }
    
}