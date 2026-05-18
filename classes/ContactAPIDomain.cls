public class ContactAPIDomain {
	public class ApiException extends Exception {}

	public static List<String> CONTACT_FIELDS = new List<String> {
		'Id',
		'Title',
		'FirstName',
		'LastName',
		'Email',
		'Status__c',
		'Fax',
		'Phone',
		'Phone_Extension__c',
		'MobilePhone',
		'Account.SFDC_Account_ID__c',
		'Preferred_Method_of_Communication__c',
		'SFDC_Contact_Id__c',
		'CASL_Opt_In__c',
		'CASL_Opt_In_Method__c',
		'Privacy_Policy_Accepted_UTC__c',
		'Terms_Of_Use_Accepted_UTC__c',
		'SCP_Preferred_Language__c',
		'SCP_Timezone__c'
	};

	public static List<String> RELATED_ACCOUNT_FIELDS = new List<String> {
		'Account.SFDC_Account_ID__c',
		'Account.Status__c',
		'Account.Name',
		'Account.Type',
		'Account.Site',
		'Account.Phone'
	};


	public class ResponseDto {
		public string Id;
		public string Title;
		public string FirstName;
		public string LastName;
		public string Email;
		public string Status;
		public string Fax;
		public string Phone;
		public string PhoneExtension;
		public string MobilePhone;
		public string PreferredMethodOfCommunication;
		public string ContactId;
		public boolean CASLOptIn;
		public string CASLOptInMethod;
		public Datetime PrivacyPolicyAcceptedUTC;
		public Datetime TermsOfUseAcceptedUTC;
		public string SCPPreferredLanguage;
		public string SCPTimezone;
		public string AccountId;

		public ResponseDto(Contact c) {
			this.Id = c.Id;
			this.Title = c.Title;
			this.FirstName = c.FirstName;
			this.LastName = c.LastName;
			this.Email = c.Email;
			this.Status = c.Status__c;
			this.Fax = c.Fax;
			this.Phone = c.Phone;
			this.PhoneExtension = c.Phone_Extension__c;
			this.MobilePhone = c.MobilePhone;
			this.PreferredMethodOfCommunication = c.Preferred_Method_of_Communication__c;
			this.ContactId = c.SFDC_Contact_Id__c;
			this.CASLOptIn = c.CASL_Opt_In__c;
			this.CASLOptInMethod = c.CASL_Opt_In_Method__c;
			this.PrivacyPolicyAcceptedUTC = c.Privacy_Policy_Accepted_UTC__c;
			this.TermsOfUseAcceptedUTC = c.Terms_Of_Use_Accepted_UTC__c;
			this.SCPPreferredLanguage = c.SCP_Preferred_Language__c;
			this.SCPTimezone = c.SCP_Timezone__c;

			if(String.IsNotBlank(c?.Account?.SFDC_Account_ID__c))
				this.AccountId = c.Account.SFDC_Account_ID__c;
		}
	}

	public class UpsertDto {
		public String contactId;
		public String email;
		public string firstname;
		public String lastname;
		public string phone;
		public String account;
		public String name;
		public String location;
		public String street1;
		public String street2;
		public String city;
		public String state;
		public String postalCode;
		public String country;
		public String webUser;
		public String SSOID;
		public String timeZone;
		public String preferredLanguage;
		public String preferredCommunication;
		public String mobilePhone;
		public String productOptOut;
		public String jobTitle;
		public String phoneExtension;
	}


	/*
	"Account" : {
			"attributes" : {
				"type" : "Account",
				"url" : "/services/data/v62.0/sobjects/Account/001a000001ASLXkAAP"
			},
			"Id" : "001a000001ASLXkAAP",
			"SFDC_Account_ID__c" : "Act-1273293"
		}
		*/

	public static ResponseDto getContact(List<String> params) {

		ResponseDto res;

		String q = 'SELECT ' + String.join(CONTACT_FIELDS, ',') + ' FROM Contact';

		if (params.size() > 0)
			q += ' WHERE ' + String.join(params, ' AND ');

		q += ' LIMIT 1';

		System.debug(LoggingLevel.DEBUG, 'ContactAPIDomain.getContact ::  q = ' + q);

		List<Contact> contacts = Database.query(q);
		if (contacts.size() > 0) {
			res = new ResponseDto(contacts[0]);
		}
		

		return res; 
	}

	public static ResponseDto getContactById(Id cId) {
		List<String> params = new List<String>();
		params.add('Id=\'' + cId + '\'');
		return ContactAPIDomain.getContact(params);
	}

	public static ResponseDto upsertContact(ContactAPIDomain.UpsertDto params) {

		ResponseDto res;

		String email = params.email;
		String contactId = params.contactId;
		String account = params.Account;
		string cond = '';

		if (String.IsNotBlank(contactId))
			cond = 'SFDC_Contact_Id__c = :contactId ';

		if (String.IsNotBlank(email))
			cond = 'Email = :email ';
		
		Savepoint sp = Database.setSavepoint(); 
		try {
			
            Contact c = new Contact();

            // ADO 16300 need to know if contact is existing or not up front, cannot change accountId on an 
            // 	existing resource contact.
			Contact existing = null;
			String qs = 'SELECT Id, SFDC_Contact_Id__c, pse__Is_Resource__c, accountId, '
					+ '(SELECT Id FROM AccountContactRelations WHERE Account.SFDC_Account_ID__c =: objReq.account AND IsActive=true) '
					+ 'FROM Contact ' 
					+ 'WHERE ' + cond + 'LIMIT 1';
			
			List<Contact> existingContacts = Database.query(qs);
			if (existingContacts.size() > 0) {
				existing = existingContacts[0];
            }
            
            system.debug('existing: ' + existing);
            
			// check account get reference or create new
			Id acctId = null;
			if (String.IsNotBlank(params?.account)) {
                //Still need to query for account on reference contacts, needed for association below.
                acctId = [SELECT Id FROM Account WHERE SFDC_Account_ID__c =: params.account]?.Id;
                
                if (existing != null && existing.pse__Is_Resource__c == true) {
                    //have to leave primary account id alone
                } else {
					c.AccountId = acctId;
                }
			} else {
				Account newAcc = ContactAPIDomain.createTrialAccount(params);
				c.AccountId = newAcc?.Id;
                acctId = c.AccountId;
			}	
            
			c.Support_Contact__c = true;
			c.Email = params?.email;
			c.FirstName = params?.firstname;
			c.lastname = params?.LastName;
			c.Phone = params?.phone;
			c.MobilePhone = params?.mobilePhone;
			c.SCP_Timezone__c = params?.timeZone;
			if (params?.productOptOut != null)
				c.SCP_Product_Opt_Out__c = (Boolean) Boolean.valueOf(params?.productOptOut);
			c.Job_Title__c = params?.jobTitle;
			c.Phone_Extension__c = params?.phoneExtension;
			c.Preferred_Method_of_Communication__c = params?.preferredCommunication;
			c.SCP_Preferred_Language__c = params?.preferredLanguage;
			c.SCP_Web_User__c = params?.webUser;
			c.SSO_ID__c = params?.SSOID;

			if (existing != null) {
				c.Id = existing.Id;
				System.debug('ContactAPIDoman.upsertContact :: update = ' + c);
				update c;

				if (existing?.AccountContactRelations.size() == 0)
					ContactAPIDomain.addRelationship(c.Id, acctId);

			} else {

				System.debug('ContactAPIDoman.upsertContact :: insert = ' + c);

				insert c;
			}

			res = ContactAPIDomain.getContactById(c.Id);
			
		} catch (Exception ex) {
            system.debug(ex.getmessage() + ' - ' + ex.getStackTraceString());
			Database.rollback(sp);
			Database.releaseSavepoint(sp);
		}

		return res;
	}

	public static Account createTrialAccount(ContactAPIDomain.UpsertDto params) {

		Account acc = new Account();
		acc.Name = params?.name;
		acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Trial_Account').getRecordTypeId();
		acc.Site = params?.location;
		acc.Street__c = params?.street1 + ' '+ params?.street2;
		acc.City__c = params?.city;
		acc.State__c = [SELECT Id FROM State__c WHERE Name =: params.state]?.Id;
		acc.Zip_Postal_Code__c = params?.postalCode;
		acc.Country__c = [SELECT Id FROM Country__c WHERE Name =: params.country]?.Id;
		acc.Phone = params?.phone;

		insert acc;

		return acc;
	}

	public static void addRelationship(Id contactId, Id accountId) {

		List<AccountContactRelation> rels = [SELECT Id, IsActive FROM AccountContactRelation where ContactId = :contactId AND AccountId =:accountId LIMIT 1];
		if (rels.isEmpty()) {
			AccountContactRelation rel = new AccountContactRelation();
			rel.ContactId = contactId;
			rel.AccountId = accountId;
			rel.IsActive = true;
			insert rel;
		} else {
			AccountContactRelation erel = rels[0];
			if (erel.IsActive==false) {
				erel.IsActive=true;
				update erel;
			}
		}
	}

	public static Contact deleteContact(String contactId, String updatedBy){
		Contact objCon = [SELECT Id FROM Contact WHERE SFDC_Contact_Id__c =: contactId];
		objCon.Updated_By__c = updatedBy;
		objCon.Support_Contact__c = false;
		update objCon;
		return objCon;
	}
    
}