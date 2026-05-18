/**
* @descripton - handler class for Case SObject trigger

test class = CaseTriggerHandler_Test
*/

public inherited sharing class CaseTriggerHandler {
  public final static String ENTITLEMENTSTATUS_INCOMPLETE = 'Incomplete';
  public final static String ENTITLEMENTSTATUS_TRUE = 'True';
  public final static String ENTITLEMENTSTATUS_FALSE = 'False';

  public final static String SLASTATUS_MET = 'Met';
  public final static String SLASTATUS_PENDING = 'Pending';

  public final static String STATUS_NEW = 'New';
  public final static String STATUS_CLOSED = 'Closed';
  public final static String STATUS_PENDINGAGENTRESPONSE = 'Pending Agent Response';
  
  public final static String QUEUE_API_TSE = 'SCP_TSE_Queue';
  public final static String QUEUE_LICENSING = 'SCP_Licensing_Queue';
  public final static String QUEUE_SUPPORT_ADMIN = 'SCP_Support_Admin_Queue';

  public static void verifyAccountContactRelation(List<case> cases, map<id, case> oldCases)
  {
    // Can bypass for certain permissions, but DO NOT bypass in test context so coverage can exercise the logic.
    // Only return early if not running under tests.
    if (!Test.isRunningTest() && (
      FeatureManagement.checkPermission('Is_SCP_Manager') || 
      FeatureManagement.checkPermission('Is_External_User') || 
      FeatureManagement.checkPermission('ByPass_SCP_Validation_Rules')
      )) {
      return;
    }
    
    map<id, set<id>> contactToAccountMap = new map<id, set<id>>();
    for (case c : cases)
    {
      string rt = schema.sObjectType.Case.GetRecordTypeInfosById().get(c.recordtypeid).getDeveloperName();
      
      //Only for service case record types, and only when we have both contact and account.   
      if (SCP_Utilities.customerSupportCase(rt) && c.contactId != null && c.accountid != null)
      {
        if (oldCases == null)
        {
          //insert, just add
          contactToAccountMap.put(c.contactId, new set<id>());
        }
        else
        {
          //Update, do only if contact or account changed
          Case oldC = oldCases.get(c.id);
          if (oldC != null && (oldC.contactId != c.contactid || oldC.accountId != c.accountId))
          {
            contactToAccountMap.put(c.contactId, new set<id>());
          }
        }
      }
    }
    if (contactToAccountMap == null || contactToAccountMap.keyset().size() == 0) return;

    for (AccountContactRelation ar : [SELECT AccountId,ContactId,Id,IsDirect FROM AccountContactRelation where contactId in :contactToAccountMap.keyset()])
    {
      if (ar.accountId != null) 
      {
        contactToAccountMap.get(ar.contactId).add(ar.accountId);
      }
    }
    for (case c : cases)
    {
      string rt = schema.sObjectType.Case.GetRecordTypeInfosById().get(c.recordtypeid).getDeveloperName();
      
      //Only for service case record types, and only when we have both contact and account.   
      if (SCP_Utilities.customerSupportCase(rt) && c.contactId != null && c.accountid != null)
      {
        if (contactToAccountMap != null && contactToAccountMap.containskey(c.contactId) &&
          (contactToAccountMap.get(c.contactId) == null ||
            (contactToAccountMap.get(c.contactId) != null && !contactToAccountMap.get(c.contactId).contains(c.AccountId))))
        {
          c.addError('Account and Contact must be related, either directly or indirectly.');
        }
      }
    }
  }

  public static void checkEntitlement(List<Case> newCases, Map<Id, Case> oldCases) {

    Set<Id> caseIds = new Set<Id>();
    for(Case cse : newCases)
    {
      if(cse.SCP_RecordType_DeveloperName__c == SCP_Utilities.TECHNICAL_SUPPORT
        && cse.Status != STATUS_CLOSED) { 
        //On Insert
        if(oldCases == null) {
          caseIds.add(cse.Id);
          continue;
        }
        
        Case oldCse = oldCases.get(cse.Id);
        //If support product, end uer account, account or priority changes, check entitlement
        if(cse.AccountId != oldCse.AccountId
          || cse.SCP_End_User_Account__c != oldCse.SCP_End_User_Account__c
          || cse.SCP_Support_Product__c != oldCse.SCP_Support_Product__c
          || cse.SCP_RecordType_DeveloperName__c != oldCse.SCP_RecordType_DeveloperName__c) {
            caseIds.add(cse.Id);
            continue;
        }

        //If case is reopened, recheck entitlement
        if(oldCse.Status == STATUS_CLOSED
          && cse.Status != STATUS_CLOSED) {
            caseIds.add(cse.Id);
        }
      }
    }

    if(!caseIds.isEmpty()) {
      CaseEntitlementCheckServiceLayer.checkEntitlementFuture(caseIds);
    }
  }

  
  public static void setSupportProductBusinessUnit(List<Case> newCases, Map<Id, Case> oldCases) {
    List<Case> casesToUpdate = new List<Case>();
    Set<Id> supportProductIds = new Set<Id>();
    
    for(Case cse : newCases)
    {
      //SCP1-2393 this should run on all support case record types, does not appear to be required on all though
      if(SCP_Utilities.customerSupportCase(cse.SCP_RecordType_DeveloperName__c)) {
        //On Insert
        if(oldCases == null) {
          casesToUpdate.add(cse);
          supportProductIds.add(cse.SCP_Support_Product__c);
          continue;
        }
        
        Case oldCse = oldCases.get(cse.Id);
        if(cse.SCP_Support_Product__c != oldCse.SCP_Support_Product__c) {
          casesToUpdate.add(cse);
          supportProductIds.add(cse.SCP_Support_Product__c);
        }
      }
    }

    List<Support_Product__c> supportProducts = [
      SELECT Id, Product_Group__c
      FROM Support_Product__c
      WHERE Id IN :supportProductIds
    ];
    Map<Id, String> supportProductLineMap = new Map<Id, String>();
    for(Support_Product__c sp : supportProducts) {
      supportProductLineMap.put(sp.Id, sp.Product_Group__c);
    }

    for(Case cse : casesToUpdate) {
      cse.SCP_Support_Product_Business_Unit__c = cse.SCP_Support_Product__c == null ? '' : supportProductLineMap.get(cse.SCP_Support_Product__c);
    }
  }

  public static void updateMilestoneTargetDate(List<Case> newCases, Map<Id, Case> oldCases) {

    if (System.isFuture())
      return;

    Set<Id> caseIds = new Set<Id>();
    for(Case cse : newCases)
    {
      Case oldCse = oldCases.get(cse.Id);

      if( SCP_Utilities.SCP_CASE_MILESTONE_RECORD_TYPES.contains(cse.SCP_RecordType_DeveloperName__c)
        && cse.Status != STATUS_CLOSED
        && (
          cse.Status != oldCse.Status ||
          cse.Priority != oldCse.Priority ||
          (cse.EntitlementId != null && cse.SCP_SLA_Commit_To__c == null ) || 
          cse.SCP_SLA_Commit_To__c != oldCse.SCP_SLA_Commit_To__c
        )) { 
        
        caseIds.add(cse.Id);
        
      }
    }

    if(!caseIds.isEmpty()) {
      CaseMilestoneService.copyTargetDateFuture(caseIds);
    }
  }

  public static void autoCloseMilestone(List<Case> newCases, Map<Id, Case> oldCases) {
    Set<Id> caseIds = new Set<Id>();
    for(Case cse : newCases)
    {
      Case oldCse = oldCases.get(cse.Id);
      /*We are updating the CaseMilestone to Completed if
      1. The Case is open, and the Initial Commit Time field is populated
      2. Cases is closed, althoug the Innitial Commit Tme is not yet set
      3. The Case SLA Status is updated to expired
      */
      /*Because of a race condition we only update the SLA Status to Met if the SLA Commit Time is greater than the Initial Response Time*/
      if( SCP_Utilities.SCP_CASE_MILESTONE_RECORD_TYPES.contains(cse.SCP_RecordType_DeveloperName__c)
        && ((
          cse.Status != STATUS_CLOSED && 
          (cse.SCP_Initial_Commit_Time__c != null && oldCse.SCP_Initial_Commit_Time__c == null)
          ) 
          || (cse.Status == STATUS_CLOSED && cse.SCP_Initial_Commit_Time__c == null && oldCse.Status != STATUS_CLOSED)
          || (cse.SCP_SLA_Status__c == 'Expired' && oldCse.SCP_SLA_Status__c != 'Expired')
          )
        )
        {         
        caseIds.add(cse.Id);
        cse.SLA_Milestone_Completed__c=true;
        if (cse.SCP_SLA_Status__c == 'Pending' && cse.SCP_SLA_Commit_To__c >= cse.SCP_Initial_Commit_Time__c) {
          cse.SCP_SLA_Status__c = 'Met';
        }  
        else if(cse.SCP_SLA_Status__c == 'Pending' && cse.SCP_SLA_Commit_To__c < cse.SCP_Initial_Commit_Time__c){
          cse.SCP_SLA_Status__c = 'Expired';
        }
        }
    }

    if(!caseIds.isEmpty()) {
      CaseMilestoneService.completeMilestone(caseIds, CaseMilestoneService.COMMITTIME_MS, null);

    }
  }
}