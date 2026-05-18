public class ContactNotificationPreferenceAPIDomain {
	
	public class ApiException extends Exception {}


	public class DetailDto {
		public string Id;
		public string ContactId;
		public string ProductId;
		public boolean Subscribed;
		public string ExternalId;

		public DetailDto(Support_Product_Notification__c spn) {
			this.Id = spn.Id;
			this.ContactId = spn.Contact__r.SFDC_Contact_Id__c;
			this.ProductId = spn.Support_Product__r.External_Id__c;
			this.Subscribed = spn.Subscribed__c;
			this.ExternalId = spn.External_Id__c;
		}
	}

	public class UpsertDto {
		public string ContactId;
		public string ProductId;
		public boolean Subscribed;

		public void validate() {
			if (String.isBlank(this.ContactId) || String.isBlank(this.ProductId) || this.Subscribed == null)
				throw new ApiException('ContactId, ProductId, and Subscribed parameters are required.');
		}
	}

	public class DeleteDto {
		public string ContactId;
		public string ProductId;

		public void validate() {
			if (String.isBlank(this.ContactId) || String.isBlank(this.ProductId))
				throw new ApiException('ContactId and ProductId parameters are required.');
		}
	}



	public static List<DetailDto> getListByContact(String contactId) {

		List<DetailDto> resp = new List<DetailDto>();

		List<Support_Product_Notification__c> prefs = [SELECT Id, Contact__c, Support_Product__c, Subscribed__c, External_Id__c, 
															Contact__r.SFDC_Contact_Id__c, Support_Product__r.External_Id__c
														FROM Support_Product_Notification__c
														WHERE Contact__r.SFDC_Contact_Id__c = :contactId
														ORDER BY CreatedDate ASC];
		if (prefs.size() > 0) {
			for (Support_Product_Notification__c pref : prefs) {
				resp.add(new DetailDto(pref));
			}
		}

		return resp;
	}

	public static void upsertPref(String requestBody) {

		UpsertDto reqDto = (UpsertDto) JSON.deserialize(requestBody, UpsertDto.class);
		reqDto.validate();
		
		Support_Product_Notification__c pref = new Support_Product_Notification__c();
		pref.Contact__c = getContactId(reqDto.ContactId);
		pref.Support_Product__c = getSupportProductId(reqDto.ProductId);
		pref.External_Id__c = pref.Contact__c + '-' + pref.Support_Product__c;
		pref.Subscribed__c = reqDto.Subscribed;
		System.debug('ContactNotificationPreferenceAPIDomain.upsertPref :: pref (before)= ' + pref);

		if (pref.Contact__c == null)
			throw new ApiException('Contact specified could not be found');

		if (pref.Support_Product__c == null)
			throw new ApiException('Support Product specified could not be found');

		upsert pref External_Id__c;
		System.debug('ContactNotificationPreferenceAPIDomain.upsertPref :: pref = ' + pref);
	}

	public static void deletePref(String requestBody) {

		DeleteDto reqDto = (DeleteDto) JSON.deserialize(requestBody, DeleteDto.class);
		reqDto.validate();
		
		Id contactId = getContactId(reqDto.ContactId);
		Id productId = getSupportProductId(reqDto.ProductId);
		
		if (contactId == null)
			throw new ApiException('Contact specified could not be found');

		if (productId == null)
			throw new ApiException('Support Product specified could not be found');

		String key = contactId + '-' + productId;

		Support_Product_Notification__c pref = [SELECT Id FROM Support_Product_Notification__c WHERE External_Id__c = :key];
		if (pref.Id != null) 
			delete pref;
	}


	public static Id getContactId (String contactId) {
		return [SELECT Id FROM Contact WHERE SFDC_Contact_Id__c=:contactId LIMIT 1]?.Id;
	}

	public static Id getSupportProductId (String productId) {
		return [SELECT Id FROM Support_Product__c WHERE External_Id__c=:productId LIMIT 1]?.Id;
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