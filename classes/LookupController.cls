public class LookupController {
	private Integer MAX_DISPLAY_RECORDS = 50;
	public List<String> DISPLAY_LOOKUP_FIELDS = new List<String>{'Name', 'Account_Name__c', 'Email', 'Role__c',
																 'Siebel_Row_Id__c', 'Id', 'LastModifiedById'};
	public String parentId {get;set;}
	public String newAccountName {get;set;}
	public boolean IsSavedSuccessfully {get;set;}
	private String LookupSobjectName {get;set;}
	private String FieldName {get;set;}
	public String lookupValue {get;set;}
	private String lookupId {get;set;}
	public String InputTextSearch {get; set;}
	private String AccountId {get; set;}

    
	public LookupController() {
		parentId = ApexPages.currentpage().getparameters().get('parentId');
		LookupSobjectName = ApexPages.currentpage().getparameters().get('lookup');
		FieldName = ApexPages.currentpage().getparameters().get('fn');
		IsSavedSuccessfully = false;

		InputTextSearch = ApexPages.currentPage().getParameters().get('val');
		AccountId = ApexPages.currentpage().getparameters().get('AccountId');
		
	}

	public List<String> getDisplayFields() {
		return DISPLAY_LOOKUP_FIELDS;
	}

	public void setLookupId() {
		try {
			lookupId = ApexPages.currentPage().getParameters().get('lookupId');
			String parentObjectName = ((Id)parentId).getSObjectType().getDescribe().getName();
			SObject obj = Schema.getGlobalDescribe().get(parentObjectName).newSObject(parentId);
			obj.put(FieldName, lookupId);
			update obj;

			IsSavedSuccessfully = true;
			System.debug('success. parentObjectName ' + parentObjectName + '. obj to update : ' + obj);
		} catch (Exception e) {
			System.debug('LOOKUP EXCE ' + e.getMessage() + '\n' + e.getStackTraceString());
			IsSavedSuccessfully = false;
			ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING, 'Couldn\'t set lookup'));
		}
	}

    public pagereference search()
    {
        getRecords();
    	return null;    
    }
    
	public List<Map<String, Object>> getRecords() {
		List<Map<String, Object>> records = new List<Map<String, Object>>();

		String query = 'SELECT ' + String.join(DISPLAY_LOOKUP_FIELDS, ', ') + ' FROM ' + LookupSobjectName +
				' WHERE Name LIKE \'%' + InputTextSearch + '%\'';
		if (LookupSobjectName != 'Contact' && AccountId != null) {
			query += ' AND Account.Id = :AccountId';
		}
        else if (LookupSobjectName == 'Contact' && AccountId != null)
        {
            query += ' AND id in (select contactId from AccountContactRelation where accountId = :AccountId) order by name, account.name ';
        }
		query += ' LIMIT ' + MAX_DISPLAY_RECORDS;
		System.debug('query ' + query);
		List<Sobject> sobjects = Database.query(query);
		Map<String, Object> temp;
		for (SObject obj : sobjects) {
			temp = new Map<String, Object>();
			for (String field : DISPLAY_LOOKUP_FIELDS) {
				if (obj.get(field) == null) {
					temp.put(field, '');
				} else {
					temp.put(field, obj.get(field));
				}
			}
			records.add(temp);
		}
		System.debug('records ' + records);
		return records;
	}
}