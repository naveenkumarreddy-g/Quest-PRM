public without sharing class EntitlementCheckApiDomain {

	public class ApiValidationException extends Exception {}
	public class ApiException extends Exception {}

	/**
	 * DTO for initiating an entitlement check
	 */
	public class RequestDto  {
		public String ProductId;
		public String Purpose;
		public String AccountId;
		public String StartTimeUTC;
		public String ContactId;
		public String Priority;
		public String DLRecord;
		public String AssetId;
		public String EndUserAccntId;
		public String EntlInstanceId;

		public RequestDto() {}

		public RequestDto(Case cse) {
			if(String.IsNotBlank(cse?.Contact?.SFDC_Contact_Id__c))
				this.ContactId = cse.Contact.SFDC_Contact_Id__c;

			if(String.IsNotBlank(cse?.Account?.SFDC_Account_Id__c))
				this.AccountId = cse.Account.SFDC_Account_Id__c;
			
			if(String.IsNotBlank(cse?.SCP_Support_Product__r?.External_Id__c))
				this.ProductId = cse.SCP_Support_Product__r.External_Id__c;

			if(String.IsNotBlank(cse?.SCP_End_User_Account__r?.SFDC_Account_Id__c)) 
				this.EndUserAccntId = cse.SCP_End_User_Account__r.SFDC_Account_Id__c;

			if(String.IsNotBlank(cse?.Priority))
				this.Priority = cse.Priority;

			if(String.IsNotBlank(cse?.Asset?.Name))
				this.AssetId = cse.Asset.Name;

			this.Purpose = 'SR';
		}

		public void validate() {
			
			if (String.isBlank(AccountId) || String.isBlank(ContactId) || String.isBlank(Purpose) || String.isBlank(ProductId)) {
				Throw new ApiValidationException('AccountId/ContactId/ProductId/Purpose are all required fields.');
			}
		}
	}


	public class ResponseDto {
		public Boolean Entitled = false;
		public String EntlInstanceId;
		public String HardFailType;
		public String Status;
		public String Level;
		public String Region;
		public String EntitlementId;
		public ResponseDto() {}
	}


	public static List<String> CASE_FIELDS = new List<String> {
		'Id',
		'AccountId',
		'Account.SFDC_Account_ID__c',
		'AssetId',
		'Asset.Name',
		'ContactId',
		'Contact.SFDC_Contact_Id__c',
		'Contact.Email',
		'Priority',
		'SCP_End_User_Account__c',
		'SCP_End_User_Account__r.SFDC_Account_ID__c',
		'SCP_Entitlement_Last_Checked__c',
		'SCP_Entitlement_Status__c',
		'SCP_SLA_Commit_To__c',
		'SCP_Support_Product__c',
		'SCP_Support_Product__r.External_Id__c',
		'SCP_SLA_Status__c',
		'SCP_Root_Cause__c'
	};

}