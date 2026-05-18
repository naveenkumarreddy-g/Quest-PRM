/**
 * Description: Service layer class for Service cloud project Entitlement Api logic
 *              Will be called by the other handler classes and will call into 
 *              SCP_EntitlementApiDomain class
 *  
 */
public without sharing class SCP_EntitlementApiServiceLayer {
    
    /**
    * @description Checks if the provided Case has a valid entitlement or not
    * @params None
    * @return Case representing updated case post entitlement check 
    **/
    
    @AuraEnabled(cacheable=false)
    public static Case checkEntitlement(Id caseId, Boolean doUpdate) {

        SCP_EntitlementApiDomain entitlementDomain = new SCP_EntitlementApiDomain();
        entitlementDomain.caseId = caseId;
        
        Case cse = entitlementDomain.makeEntitlementCheckCall();

        if(doUpdate) {
            try {
                update cse;
            }
            catch (Exception ex) {
                IntegrationLogService.createIntegrationLogRecordAsync(
                    caseId, 
                    null, 
                    'Entitlement Check Error - ' + ex.getMessage(),
                    '',
                    '',
                    'Quest API: Entitlement Check',
                    'QuestRestApi/api/Entitlement/ToStartCase', 
                    true,
                	ex.getStackTraceString());
                
                throw new SCP_EntitlementApiDomain.ApiException(ex.getMessage());
            }
        }

        return cse;
    }

    @future (callout=true)
    public static void checkEntitlementFuture(Set<Id> caseIds) {
        List<Case> casesToUpdate = new List<Case>();
        List<Integration_Log__c> iLogs = new List<Integration_Log__c>();

        for(Id cseId : caseIds) {
            Case cse = new Case();

            try {
                cse.Id = cseId;
                cse = SCP_EntitlementApiServiceLayer.checkEntitlement(cseId, false);

            } catch(Exception ex) {
                //Set case entitment check to incomplete
                cse.SCP_Entitlement_Status__c = CaseTriggerHandler.ENTITLEMENTSTATUS_INCOMPLETE;
                cse.SCP_Entitlement_Last_Checked__c = DateTime.now();

                //Create an integration log error
                Integration_Log__c ilog = IntegrationLogService.createIntegrationLogRecord(
                    cseId, 
                    null, 
                    'Entitlement Check Error - ' + ex.getMessage(),
                    '',
                    '',
                    'Quest API: Entitlement Check', 
                    'QuestRestApi/api/Entitlement/ToStartCase', 
                    false,
                	ex.getStackTraceString());
                
                iLogs.add(iLog);
            }

            casesToUpdate.add(cse);
        }

        //BKFX-5768 - only have try/catch above doesn't help when something after the update causes an error and rollback.
        // Since this is future, this faiulre is currently silent.  Adding this to try and troubleshoot why entitlement
        // status is left "incomplete" on new cases.
        Database.SaveResult [] updateResult = Database.update(casesToUpdate, false);
        
        for (integer i=0; i< updateResult.size(); i++)
        {
            if (!updateResult[i].isSuccess())
            {
                for (Database.Error e : updateResult[i].getErrors())
                { 
                    //Create an integration log error
                    Integration_Log__c ilog = IntegrationLogService.createIntegrationLogRecord(
                        casesToUpdate[i].Id, 
                        null, 
                        'Entitlement Check - Update - Error - ' + e.getMessage(),
                        '',
                        '',
                        'Quest API: Entitlement Check', 
                        'QuestRestApi/api/Entitlement/ToStartCase', 
                        false,
                        'SCP_EntitlementApiServiceLayer - checkEntitlementFuture - update Cases with entitlement check results');
                    
                    iLogs.add(iLog);                    
                }
            }
        }

        if(!iLogs.isEmpty()) {
            insert iLogs;
        }
    }
}