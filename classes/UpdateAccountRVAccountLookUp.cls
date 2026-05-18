/***************************************************************************************************************
Name : UpdateAccountRVAccountLookUp 
Created By : CSETHI
Created Date : 20 th December, 2017
Description : Apex class called from Process Builder -UpdateRVAccountOnPartner. This will update RV Account Id in main Account.
Test class : UpdateAccountRVAccountLookUp_Test
***************************************************************************************************************/

public class UpdateAccountRVAccountLookUp {
    @InvocableMethod
    public static void UpdateLookupForRV(List<Id> accountIds)
    {
      try {
			Id actId = accountIds[0];
          	sObject Accnt= actId.getSObjectType().newSObject(actId);
	   		for (rvpe__RVAccount__c RVAcctIds: [select Id,rvpe__SFAccount__r.rvpe__RVAccount__c  from rvpe__RVAccount__c where rvpe__SFAccount__c in : accountIds])
            {
            	if(RVAcctIds.rvpe__SFAccount__r.rvpe__RVAccount__c== null){
               	Accnt.put('rvpe__RVAccount__c', RVAcctIds.Id );
			          
            	}
         	}
         Update(Accnt);
       } catch (DmlException e) {
    	System.debug('A DML exception has occurred: ' + e.getMessage());
		}
    
    }
  }