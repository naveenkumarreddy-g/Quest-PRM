import LEAD_OBJECT from '@salesforce/schema/Lead';
import MDM_ACCOUNT_ID_FIELD from '@salesforce/schema/Lead.MDM_Account_Id__c';
import SALUTATION_FIELD from '@salesforce/schema/Lead.Salutation';
import FIRSTNAME_FIELD from '@salesforce/schema/Lead.FirstName';
import LASTNAME_FIELD from '@salesforce/schema/Lead.LastName';
import RECORDTYPEID_FIELD from '@salesforce/schema/Lead.RecordTypeId';
import RECORDTYPENAME_FIELD from '@salesforce/schema/Lead.RecordType.Name';


const Lead = {
	object: LEAD_OBJECT.objectApiName,
	ref : {
		MDM_Account_Id__c : MDM_ACCOUNT_ID_FIELD,
		Salutation : SALUTATION_FIELD,
		FirstName : FIRSTNAME_FIELD,
		LastName : LASTNAME_FIELD,
		RecordTypeId : RECORDTYPEID_FIELD,
		Name : RECORDTYPENAME_FIELD
	},
	fields: [
		MDM_ACCOUNT_ID_FIELD,
		SALUTATION_FIELD,
		FIRSTNAME_FIELD,
		LASTNAME_FIELD,
		RECORDTYPEID_FIELD,
		RECORDTYPENAME_FIELD
	]
}

export default Lead;