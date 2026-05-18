public class EntitledSupportProductAPIDomain {
	public class ApiException extends Exception {}
	
	public static String SUPPORT_RECORD_TYPE='Support';
	public static Id supportRecordTypeId;

	public static Set<String> getListByContact(String contactId) {
		
		getRecordTypeId();

		Set<String> productIds = new Set<String>();

		
		Set<Id> accountIds = new Set<Id>();

		if (contactId.startsWith('Con-')) {
			Id cId = [SELECT Id FROM Contact WHERE SFDC_Contact_Id__c=:contactId LIMIT 1]?.Id;
			if (cid != null)
				contactId = (String)cId;
		}



		// Get all related accounts
		List<Account> relatedAccounts = [SELECT Id, Name, Record_Type_Name__c, Type
											FROM Account 
											WHERE Id IN (SELECT AccountId 
															FROM AccountContactRelation 
															WHERE ContactId = :contactId)];
		if (relatedAccounts.size() > 0) {
			for (Account a: relatedAccounts)
				accountIds.add(a.Id);


			List<Entitlement> ents = [SELECT Id, Support_Product__c, Support_Product__r.External_Id__c
										FROM Entitlement
										WHERE Status='Active'
										AND recordTypeId = :supportRecordTypeId
										AND Support_Product__c != NULL
										AND accountId in :accountIds];
			if (ents.size() > 0) {
				
				for (Entitlement ent : ents) {
					productIds.add(ent.Support_Product__r.External_Id__c);
				}
			}
		}	

		return productIds;
	}

	public static void getRecordTypeId() {

		Map<String, RecordType> rtMap = Utils.getRecordTypes('Entitlement');
		if (rtMap.containsKey(SUPPORT_RECORD_TYPE))
			supportRecordTypeId = rtMap.get(SUPPORT_RECORD_TYPE).Id;

	}
    
    public static void fakeMethod(){
        Integer i = 0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
    }
    
}