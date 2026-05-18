public class ContactBillingTriggerHandler {
	public static void handlePrimaryBillingContact(List<Contact> contacts, Map<Id, Contact> oldMap) {
		//List<Contact> primaryContacts = new List<Contact>();
		Set<Id> accounts = new Set<Id>();

		for (Contact c : contacts) {
			if (c.Primary_Billing_Contact__c && (oldMap == null || !oldMap.get(c.Id).Primary_Billing_Contact__c)) {
				//primaryContacts.add(c);
				accounts.add(c.AccountId);
			}
		}
		List<Contact> oldPrimaryContacts =
		[select Id, Primary_Billing_Contact__c from Contact where AccountId in :accounts and Primary_Billing_Contact__c = True];

		for (Contact c : oldPrimaryContacts) {
			c.Primary_Billing_Contact__c = false;
		}

        
        
		update oldPrimaryContacts;

	}
}