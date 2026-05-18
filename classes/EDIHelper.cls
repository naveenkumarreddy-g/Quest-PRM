public class EDIHelper {
	
	public static final string PO_CLEVERBRIDGE = 'Cleverbridge';
	
	public static boolean locationTriggerFlag = false;
	
	/**
	 * Proxy to process the PO parties - accounts & contacts
	 */
	@AuraEnabled
	public static Response ProcessPOParties(Id poId) {
		
		Response res = doPOParties(poId);
		return res;
	}

	/**
	 * Proxy to process the PO opportunity - existing match or create new
	 */
	@AuraEnabled
	public static Response ProcessPOOpportunity(Id poId) {
		
		Response res = doPOOppty(poId);
		return res;
	}
	

	/**
	 * Proxy to process the PO quote - existing or create new
	 */
	@AuraEnabled
	public static Response ProcessPOQuote(Id poId) {
		
		Response res = doPOQuote(poId);
		return res;
	}

	/**
	 * Proxy to process the PO quote lines
	 */
	@AuraEnabled
	public static Response ProcessPOQuoteLines(Id poId) {
		
		Response res = doPOQuoteLines(poId);
		return res;
	}

	/**
	 * Proxy to check for PSO 
	 */
	@AuraEnabled
	public static Response ProcessPOQuotePSO(Id poId) {
		
		Response res = doPOQuotePSO(poId);
		return res;
	}
	
	/**
	 * Proxy to add quote line sales credits
	 */
	@AuraEnabled
	public static Response ProcessPOQuoteSalesCredits(Id poId) {
		
		Response res = doPOQuoteSalesCredits(poId);
		return res;
	}
	
	/**
	 * Proxy to set final PO status
	 */
	@AuraEnabled
	public static Response ProcessPOStatus(Id poId) {
		
		Response res = doPOStatus(poId);
		return res;
	}
	
	@AuraEnabled
	public static AsyncApexJob getBatchJobStatus(Id jobID){
		AsyncApexJob jobInfo = [SELECT id, Status, NumberOfErrors,JobItemsProcessed,TotalJobItems, ExtendedStatus FROM AsyncApexJob WHERE Id = :jobID];
		system.debug('*** ldw getBatchJobStatus ' + jobInfo);
		return jobInfo;
	}
	
	// ---------------------------------------------------------------------------------------
	
	public static Response doPOParties(Id poId) {
		
		Response resp = new Response();

		map<string, Account> newAccounts = new map<string, Account>();
		map<string, Contact> newContacts = new map<string, contact>();
		map<string, id> existingAccounts = new map<string, id>();
		map<string, id> existingContacts = new map<string, id>();
		
		List<Purchase_Order_Party__c> toUpd = new List<Purchase_Order_Party__c>();
		
		List<Purchase_Order_Party__c> popList = [select name, account_name__c, account_status__c, address_line_1__c, address_line_2__c,
												 city__c, contact_email__c, contact_first_name__c, contact_last_name__c,
												 contact_phone__c, contact_status__c, country__c, po_party_type__c, state__c, zip_postal_code__c,
												 matched_account__c, matched_contact__c, created_account__c, created_contact__c
												 from Purchase_Order_Party__c 
												 where purchase_order__c = :poId];
		
		for (Purchase_Order_Party__c pop : popList)
		{
			string errorMsg = '';
			errorMsg = processAccount(pop, newAccounts, existingAccounts);
			
			if (errorMsg != null && errorMsg != '')
			{
				return setError(resp, errorMsg);
			}
			
			errorMsg = processContact(pop, newContacts, existingContacts);

			if (errorMsg != null && errorMsg != '')
			{
				return setError(resp, errorMsg);
			}
		}
		
		boolean updPO = false;
		if (newAccounts != null && newAccounts.size() > 0)
		{
			system.debug('*** ldw doPOParties inserting ' + newAccounts.size() + ' new accounts');

			try { 
				insert newAccounts.values();
			}catch (Exception ex)
			{
				return setError(resp, 'Error inserting new accounts: ' + ex.getMessage() + ', ' + ex.getStackTraceString());
			}
			
			updPO = true;
		}
		
		if (newContacts != null && newContacts.size() > 0)
		{
			system.debug('*** ldw doPOParties inserting ' + newContacts.size() + ' new contacts');
			
			try {
				insert newContacts.values();
			}catch (Exception ex)
			{
				return setError(resp, 'Error inserting new contacts: ' + ex.getMessage() + ', ' + ex.getStackTraceString());
			}
			
			updPO = true;
		}
		
		if (updPO)
		{
			system.debug('*** ldw doPOParties updating created accounts & contact on po parties');
			
			
			for (Purchase_order_party__c pop : popList)
			{
				purchase_order_party__c newP = new purchase_order_party__c();
				newP.id = pop.id;
				
				string acctKey = getAccountKey(pop);
				
				if (newAccounts != null && acctKey != null && acctKey != '' && newAccounts.containsKey(acctKey))
				{
					Id theId = newAccounts.get(acctKey).id;
					system.debug('*** ldw doPOParties setting created new account to ' + theId);
					
					newP.created_account__c = theId;
					string errorMsg = resp.setAccount(pop.PO_Party_Type__c, theId);
					
					if (errorMsg != null && errorMsg != '')
					{
						return setError(resp, errormsg);
					}
				}
				
				string conKey = getContactKey(pop);
				
				if (newContacts != null && conKey != null && conKey != '' && newcontacts.containsKey(conKey))
				{
					Id theId = newContacts.get(conKey).id;
					
					system.debug('*** ldw doPOParties setting created new contact to ' + theId);
					
					newP.Created_Contact__c = theId;
					string errorMsg = resp.setContact(pop.PO_Party_Type__c, theId);
					
					system.debug('*** ldw doPOParties created account ' + newP.created_account__c + ', matched account ' + pop.Matched_Account__c);
					
					//For new contacts set their account - either the new account created above or the existing account
					if (newP.Created_Account__c != null)
						newContacts.get(conKey).accountid = newP.Created_Account__c;
					else if (pop.Matched_Account__c != null)
						newContacts.get(conKey).accountid = pop.Matched_Account__c;
						
					if (errorMsg != null && errorMsg != '')
					{
						return setError(resp, errormsg);
					}
				}
				
				toUpd.add(newP);
			}
			
			try {
				update toUpd;
			}catch (Exception ex)
			{
				return setError(resp, 'Error updating created account/contact on purchase order: ' + ex.getMessage() + ', ' + ex.getStackTraceString());
			}

			//Update new contacts with account reference 
			if (newcontacts != null && newContacts.size() > 0)
			{
				system.debug('*** ldw doPOParties updating new contacts with account pointer');
				
				try {
					update newContacts.values();
				}catch (Exception ex)
				{
					return setError(resp, 'Error associating new contacts to account on purchase order: ' + ex.getMessage() + ', ' + ex.getStackTraceString());
				}
			}
		}
		
		for (purchase_order_party__c pop : popList)
		{
			if (existingContacts != null && existingContacts.size() > 0 && existingContacts.containsKey(pop.PO_Party_Type__c))
				resp.setContact(pop.PO_Party_Type__c, existingContacts.get(pop.PO_Party_Type__c));
			
			if (existingAccounts != null && existingAccounts.size() > 0 && existingAccounts.containsKey(pop.PO_Party_Type__c))
				resp.setAccount(pop.PO_Party_Type__c, existingAccounts.get(pop.PO_Party_Type__c));
		}
		
		resp.success = true;

		system.debug('*** ldw doPOParties returning outputs ' + resp);
		
		return resp;
	}

	public static Response doPOOppty(Id poId) {
		
		Response resp = new Response();

		system.debug('*** ldw doPOOppty');
		
		Purchase_Order__c po = [select id, name, opportunity__c, Count_of_Selected_Opportunities__c, price_book__c, currencyisocode,
								partner_account__c, reseller_account__c, partner__c, po_number__c,
								(select id, po_party_type__c, matched_account__c, matched_contact__c, created_account__c, created_contact__c,
									matched_account__r.primary_end_user_location__c, matched_account__r.primary_bill_to_location__c, matched_account__r.primary_ship_to_location__c,
									created_account__r.primary_end_user_location__c, created_account__r.primary_bill_to_location__c, created_account__r.primary_ship_to_location__c
									from purchase_order_parties__r)
								from purchase_order__c where id = :poId];
		
		//Cleverbridge POs need sales credits assigned to Web Rep, easiest way to do that is set the owner to Web Rep
		user u = null;
		try {
			u = [select id from user where name = 'Web Rep' limit 1];
			system.debug('*** ldw doPOOppty found web rep ' + u);
		}catch (Exception ex)
		{
			system.debug('*** ldw doPOOppty web rep error ' + ex.getMessage());
		}
		if (u == null && po.Partner__c != null && po.Partner__c == PO_CLEVERBRIDGE) 
		{
			return setError(resp, 'Cannot find user Web Rep for Cleverbridge purchsae orders.');
		}
		
		if (po.Opportunity__c == null && po.Count_of_Selected_Opportunities__c != 1)
		{
			system.debug('*** ldw doPOOppty getting parties for oppty creation');
			
			for (Purchase_Order_Party__c pop : po.purchase_order_parties__r)
			{
				system.debug('*** ldw doPOOppty working on party ' + pop);
				id aId = pop.Matched_Account__c;
				if (pop.Created_Account__c != null) aId = pop.Created_Account__c;
				
				id cId = pop.Matched_Contact__c;
				if (pop.Created_Contact__c != null) cId = pop.created_contact__c;
				
				resp.setAccount(pop.PO_Party_Type__c, aId);
				resp.setLocation(pop.PO_Party_Type__c, pop);
				resp.setContact(pop.po_party_type__c, cId);
			}
		
			system.debug('*** ldw doPOOppty creating oppty with resp ' + resp);
			
			date closeDt = date.today();
			id opptyId = null;
			
			//Need Oppty
			Opportunity o = new opportunity();
			o.recordtypeid = Schema.Sobjecttype.Opportunity.getRecordTypeInfosByName().get('New').getRecordTypeId();
			o.accountid = resp.endUserAccountId;
			o.Account_Location__c = resp.endUserLocationId;
			o.Bill_To_Account__c = resp.billToAccountId;
			o.Bill_To_Location__c = resp.billToLocationId;
			o.Bill_to_Contact__c = resp.billToContactId;
			o.contactId = resp.endUserContactId;
			o.CurrencyIsoCode = po.CurrencyIsoCode;
			o.End_User_Contact__c = resp.endUserContactId;
			o.name = 'EDI Opportunity for ' + po.name;
			o.Pricebook2Id = po.Price_Book__c;
			o.Ship_To_Account__c = resp.shipToAccountId;
			o.Ship_To_Location__c = resp.shipToLocationId;
			o.Ship_to_Contact__c = resp.shipToContactId;
			o.StageName = '01 - Prospecting';
			o.closeDate = closedt.addmonths(1);
			o.purchase_order_id__c = poId;
			o.purchase_order__c = getPONumber(po.Partner__c, po.PO_Number__c);
			o.Distributor__c = po.Partner_Account__c; //I already know these will be the partners later so set it up as channel to avoid the oppty location maintenance pb
			o.Primary_Partner__c = po.Reseller_Account__c;
			
			system.debug('*** ldw doPOOppty partner is ' + po.Partner__c);
			if (po.Partner__c == PO_CLEVERBRIDGE)
			{
				system.debug('*** ldw doOpptyPO setting owner to web rep');
				o.ownerid = u.id;
			}
			
			insert o;

			opptyId = o.id;
			
			system.debug('*** ldw doPOOppty - updating PO with oppty ID ' + opptyId);
		
			//Update the PO
			Purchase_Order__c temp = new purchase_order__c(id = po.id, Opportunity__c = opptyId);
			update temp;
			
			system.debug('*** ldw doPOOppty - creating oppty contact role');
		
			OpportunityContactRole ocr = new OPportunityContactRole(opportunityId = o.id, contactId = resp.endUserContactId);
			insert ocr;
			
			system.debug('*** ldw doPOOppty - adding oppty partners');
		
			//LDW 7/22 we should always have a reseller, may or may not have a distributor. 
			List<Opportunity_Partners__c> partnerList = new List<Opportunity_Partners__c>();
			if (po.Reseller_Account__c != null)
			{
				system.debug('*** ldw doPOOppty - reseller is ' + po.Reseller_Account__c);
				
				Opportunity_Partners__c partner= new Opportunity_Partners__c();
				partner.Partners__c = po.Reseller_Account__c;
				partner.Partner_Role__c = 'Reseller';
				partner.Opportunity__c = o.id;
				partner.Primary__c = true;
				partnerList.add(partner);
			}
			if (po.Partner_Account__c != null)
			{
				system.debug('*** ldw doPOOppty - disti is ' + po.Partner_Account__c);
		
				Opportunity_Partners__c partner= new Opportunity_Partners__c();
				partner.Partners__c = po.Partner_Account__c;
				partner.Partner_Role__c = 'Distributor';
				partner.Opportunity__c = o.id;
				partner.Primary__c = (po.reseller_account__c == null ? true : false);
				partnerList.add(partner);
			}
			if (partnerList != null && partnerList.size() > 0)
			{
				system.debug('*** ldw doPOOppty - inserting ' + partnerList.size() + ' partners');
		
				insert partnerList;
			}
		}
		else if (po.Opportunity__c != null)
		{
			system.debug('*** ldw doPOOppty already have oppty id, updating PO on existing oppty');
			
			opportunity o = null;
			
			try {
				o = [select id, purchase_order_id__c, purchase_order__c from opportunity where id = :po.opportunity__c limit 1];
			}catch (Exception ex)
			{
				return setError(resp, 'Error finding existing opportunity tied to the purchase order: ' + ex.getMessage() + ', ' + ex.getStackTraceString());
			}
			
			o.purchase_order_id__c = poId;
			o.purchase_order__c = getPONumber(po.Partner__c, po.PO_Number__c);
			update o;
		}
		else
		{
			system.debug('*** ldw doPOOppty already have oppty id');
		}
		
		system.debug('*** ldw doPOOppty done');
		
		resp.success = true;
		return resp;
	}

	public static Response doPOQuote(Id poId) {
		
		Response resp = new Response();
		id quoteId = null;
		
		Purchase_Order__c po = [select id, name, opportunity__c, quote__c, po_number__c, partner__c
								from purchase_order__c where id = :poId];
		
		system.debug('*** ldw doPOQuote with id ' + poId);
		
		boolean ret = true;
		
		if (po.quote__c == null)
		{
			if (po.Opportunity__c == null)
			{
				return setError(resp, 'Opportunity ID is null, cannot create quote');
			}
			
			system.debug('*** ldw doPOQuote creating quote');
			
			id opptyId = po.Opportunity__c;
			createQuote.poNumber = getPONumber(po.Partner__c, po.PO_Number__c);
			createQuote.EDIquote = true;
			ret = createQuote.newQuote(opptyId);
			
			if (ret)
			{
				//Update the PO with the quote
				quoteId = createQuote.quoteId;
				po.quote__c = quoteId;
				update po;
			}
			else
			{
				return setError(resp, createQuote.errorMsg);
			}
		}
		else
		{
			system.debug('*** ldw doPOQuote alrady have quote');
		}
		
		system.debug('*** ldw doPOQuote done');

		resp.success = ret;
		resp.quoteid = quoteid;
		if (!ret) resp.message = createQuote.errorMsg;
		return resp;
	}

	private static string getPONumber(string poPartner, string poNum)
	{
		if (poPartner == PO_CLEVERBRIDGE)
		{
			return poNum + '/' + poNum; //special format for cleverbridge
		}
		else
		{
			return poNum;
		}
	}
	
	public static Response doPOQuoteLines(Id poId) {
		
		Response resp = new Response();

		//Call batch job
		id jobId = null;
		// added below logic Ram induri - CRMEHMT-333 
		Purchase_Order__c po = [select id, name, opportunity__c, quote__c, po_number__c, partner__c
								from purchase_order__c where id = :poId];
		List<SBQQ__QuoteLine__c> quoteline = [select id from SBQQ__QuoteLine__c where SBQQ__Quote__c =: po.quote__C];
		if(quoteline.size() > 0) 
		{ 
			resp.success = true;
			
		}
		else{
			try {
				jobId = EDIHelper_Batch.processPOQuoteLines(new list<id>{ poId });
			}catch (Exception e)
			{
				return setError(resp, e.getMessage() + ', ' + e.getStackTraceString());
			}
			
			if (jobId == null)
			{
				return setError(resp, 'Unable to start batch job');
			}
			else
			{
				resp.success = true;
				resp.jobId = jobId;
			}
		}
		return resp;
	}
	 
	public static Response doPOQuotePSO(Id poId) {
		
		Response resp = new Response();

		purchase_order__c po = [select id, quote__c from purchase_order__c where id = :poId];
		
		
		system.debug('*** ldw doPOQuotePSO with id ' + poId);
		
		if (po.quote__c == null)
		{
			return setError(resp, 'No quote on the purchase order, cannot continue');
		}
		else
		{
			map<id, sbqq__quote__c> quoteMap = new Map<id, sbqq__quote__c>([select id, PSO_Waived__c, ApprovalStatus__c, SBQQ__Status__c, PSO_Email__c from sbqq__quote__c where id = :po.quote__c]);
			
			CPQQuoteTriggerHandler.sendPSORequiredEmail(quoteMap.values(), quoteMap, quoteMap);
			
			resp.quoteid = po.quote__c;
			resp.success = true;
		}
		
		return resp;
	}
	
	public static Response doPOQuoteSalesCredits(Id poId) {
		
		Response resp = new Response();

		purchase_order__c po = [select id, quote__c from purchase_order__c where id = :poId];
		
		system.debug('*** ldw doPOQuoteSalesCredits with id ' + poId);
		
		if (po.quote__c == null)
		{
			resp.success = false;
			resp.message = 'No quote on the purchase order, cannot continue';
		}
		else
		{
			map<id, sbqq__quoteline__c> quoteLines = new Map<id, sbqq__quoteline__c>([select id from sbqq__quoteline__c where sbqq__quote__c = :po.quote__c]);
			
			QuoteLineTriggerHandler.createProductSalesCredits(quoteLines);
			
			resp.quoteid = po.quote__c;
			resp.success = true;
		}
		
		return resp;
	}
	
	public static Response doPOStatus(Id poId) {
		
		Response resp = new Response();

		purchase_order__c po = [select id, status__c from purchase_order__c where id = :poId];
		
		system.debug('*** ldw doPOStatus with id ' + poId);

		po.Status__c = 'Acknowledged';
		update po;
		
		resp.success = true;
		
		return resp;
	}
	// --------------------------------------------------------------------------------------------
	
	public static string processContact(purchase_order_party__c pop, map<string, contact> newContacts, map<string, id> existingContacts)
	{
		string errorMsg = '';
		
		if (pop.Contact_Status__c == 'Existing Record')
		{
			system.debug('*** ldw EDIHelper end user existing contact');
			
			if (pop.matched_contact__c != null) 
			{
				system.debug('*** ldw EDIHelper matched contact ' + pop.matched_contact__c);

				existingContacts.put(pop.PO_Party_Type__c, pop.matched_contact__c);
			}
			else
			{
				// error - but you can't be here without valid po so this shouldn't ever happen
				errorMsg = 'PO Party (Contact) ' + pop.name + ' has status Existing Record but no Matched Contact';
			}
		}
		else if (pop.contact_status__c == 'New' && pop.Created_Contact__c != null)
		{
			system.debug('*** ldw EDIHelper already created contact ' + pop.created_contact__c);
			
			existingContacts.put(pop.PO_Party_Type__c, pop.created_contact__c);
		}
		else
		{
			system.debug('*** ldw EDIHelper new ' + pop.PO_Party_Type__c + ' contact');
			
			Contact c = setContact(pop);
			string conKey = getContactKey(pop);
			newContacts.put(conKey, c);
		}
		
		return errormsg;
	}
	
	public static string processAccount(purchase_order_party__c pop, map<string, Account> newAccounts, map<string, Id> existingAccounts)
	{
		string errorMsg = '';

		system.debug('*** ldw EDIHelper party type ' + pop.PO_Party_Type__c);
		system.debug('*** ldw EDIHelper account status ' + pop.account_status__c);
		system.debug('*** ldw EDIHelper contact status ' + pop.contact_status__c);
		
		if (pop.account_status__c == 'Existing Record')
		{
			system.debug('*** ldw EDIHelper existing account');
			
			if (pop.matched_account__c != null) 
			{
				system.debug('*** ldw EDIHelper matched account ' + pop.matched_account__c);
				
				existingAccounts.put(pop.PO_Party_Type__c, pop.matched_account__c);
			}
			else
			{
				// error - but you can't be here without valid po so this shouldn't ever happen
				errorMsg = 'PO Party (Account) ' + pop.name + ' has status Existing Record but no Matched Account';
			}
		}
		else if (pop.Account_Status__c == 'New' && pop.Created_Account__c != null)
		{
			system.debug('*** ldw EDIHelper alredy created account ' + pop.created_account__c);
			
			existingAccounts.put(pop.PO_Party_Type__c, pop.created_account__c);
		}
		else
		{
			system.debug('*** ldw EDIHelper new ' + pop.PO_Party_Type__c + ' account');
			
			Account acct = setAccount(pop);
			string acctKey = getAccountKey(pop);
			newAccounts.put(acctKey, acct);
		}
		
		return errormsg;
	}
	
	private static string getAccountKey(purchase_order_party__c pop)
	{
		string acctKey = '';
		
		if (pop.Account_Name__c != null) acctKey += pop.Account_Name__c;
		if (pop.Address_Line_1__c != null) acctKey += pop.Address_Line_1__c;
		if (pop.City__c != null) acctKey += pop.City__c;
		if (pop.State__c != null) acctKey += pop.State__c;
		if (pop.Zip_Postal_Code__c != null) acctKey += pop.Zip_Postal_Code__c;
		if (pop.Country__c != null) acctKey += pop.Country__c;
		
		return acctKey;
	}
	
	private static string getContactKey(purchase_order_party__c pop)
	{
		string acctKey = '';
		
		if (pop.Contact_First_Name__c != null) acctKey += pop.Contact_First_Name__c;
		if (pop.Contact_Last_Name__c != null) acctKey += pop.Contact_Last_Name__c;
		if (pop.Contact_Email__c != null) acctKey += pop.Contact_Email__c;
		
		return acctKey;
	}
	
	private static Account setAccount(Purchase_Order_Party__c party)
	{
		Account a = new account(recordTypeid = Sobjecttype.Account.getRecordTypeInfosByName().get('Default Account Record Type').getRecordTypeId(),
								name = party.account_name__c, billingStreet = party.address_line_1__c, // address_line_2__c,
								billingCity = party.city__c, 
								phone = party.contact_phone__c, billingCountry = party.country__c,
								billingState = party.state__c, billingpostalcode = party.zip_postal_code__c);
		
		system.debug('*** ldw EDIHelper setAccount ' + a);
		
		return a;
	}
	
	private static Contact setContact(Purchase_Order_Party__c party)
	{
		Contact c = new contact(firstname = party.contact_first_name__c,
								lastname = party.contact_last_name__c,
								phone = party.Contact_Phone__c,
								email = party.contact_email__c);
		
		system.debug('*** ldw EDIHelper setContact ' + c);
		
		return c;
	}

	private static Response setError(Response resp, string msg)
	{
		resp.success = false;
		resp.message = msg;
		return resp;
	}
	
	public class Response {
		@AuraEnabled public Boolean success;
		@AuraEnabled public String message;
		@AuraEnabled public id quoteId = null;
		@AuraEnabled public id endUserAccountId = null;
		@AuraEnabled public id billToAccountId = null;
		@AuraEnabled public id shipToAccountId = null;
		@AuraEnabled public id buyingPartyAccountId = null;
		@AuraEnabled public id endUserContactId = null;
		@AuraEnabled public id billToContactId = null;
		@AuraEnabled public id shipToContactId = null;
		@AuraEnabled public id buyingPartyContactId = null;
		@auraEnabled public id endUserLocationId = null;
		@auraEnabled public id billToLocationId = null;
		@auraEnabled public id shipToLocationId = null;
		@auraEnabled public id buyingPartyLocationId = null;
		@auraEnabled public id jobId = null;
		
		public string setAccount(string type, id recId)
		{
			string errorMsg = '';
			
			if (type == 'End User')
				endUserAccountId = recId;
			else if (type == 'Ship To')
				shipToAccountId = recId;
			else if (type == 'Bill To')
				billToAccountId = recId;
			else if (type == 'Buying Party')
				buyingPartyAccountId = recId;
			else
				errorMsg = 'Invalid type in outputs setAccount ' + type;
			
			return errormsg;
		}
		
		public string setContact(string type, id recId)
		{
			string errorMsg = '';
				
			if (type == 'End User')
				endUserContactId = recId;
			else if (type == 'Ship To')
				shipToContactId = recId;
			else if (type == 'Bill To')
				billToContactId = recId;
			else if (type == 'Buying Party')
				buyingPartyContactId = recId;
			else
				errorMsg = 'Invalid type in outputs setContact ' + type;
			
			return errormsg;
		}
		
		public string setLocation(string type, purchase_order_party__c pop)
		{
			string errorMsg = '';
				
			boolean useMatch = true;
			if (pop.Created_Account__c != null) useMatch = false;
			
			if (type == 'End User')
				endUserLocationId = (useMatch ? pop.Matched_Account__r.primary_end_user_location__c : pop.Created_Account__r.primary_end_user_location__c);
			else if (type == 'Ship To')
				shipToLocationId = (useMatch ? pop.Matched_Account__r.primary_ship_to_location__c : pop.Created_Account__r.primary_ship_to_location__c);
			else if (type == 'Bill To')
				billToLocationId = (useMatch ? pop.Matched_Account__r.primary_bill_to_location__c : pop.Created_Account__r.primary_bill_to_location__c);
			else if (type == 'Buying Party')
				buyingPartyLocationId = (useMatch ? pop.Matched_Account__r.primary_end_user_location__c : pop.Created_Account__r.primary_end_user_location__c);
			else
				errorMsg = 'Invalid type in outputs setContact ' + type;
			
			return errormsg;
		}
	}

}