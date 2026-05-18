/***************************************************************************************************************
Name : AccountTAHelper 
Created By : Ritika (Appirio Offshore)
Created Date : 24 th December, 2010
Description : Helper class to perform Territory Assignment functionality.
Test class Coverage: AccountTAHelper__Test
***************************************************************************************************************/

global class AccountTAHelper {
	
	public static Boolean isAccountTriggerCall = true;
	public static Map<Id, Set<Id>> accTerrIdsMap = new Map<Id, Set<Id>>();
	static String CLASSNAME = 'Account TA Helper';
	static String sourceOfError = 'Class : ' + CLASSNAME  ;
	public static String errorStr = 'Account Name matched with more than one Account Groups!' ;
	static String errorString = 'Duplicate_Match';
	public static boolean skipAddressCopy = false;
	public static Account Instance=null;
	public static boolean dellconversion=false;
	public static boolean creatingRollbackAccount = false;  //LDW territory project need dummy account for territories but want to skip all the trigger logic.
	public static boolean financialFieldsBatchJobRunning = false;
	
	public static boolean skipMainAddressChange = false;
	public static boolean skipTerritoryAssignment = false;

	public static boolean executeCopyAddressFields = true;
	
	//TO create Instance for Account and this is being called by EmailBatch Class.
	public static Account getInstance(Id id){
		if(instance==null){
			instance=new Account(id=id);
		}
		return instance;
	}
	
	/*
	public static void runTerritoryAssignment(list<account> triggernew, map<id, account> triggeroldmap) {

		//LDW 3/24/32 BKFX-6736 - run territory assignment when any of the relevant assignment fields change
		//Called on account update.  Only need to trigger territory assignment if any of the assignment
		// criteria fields change.  MDT object used to create dummy accounts for leads holds the list of fields
		// used in territory assignment rules. easier to add/remove there than in code.

		//Provide a way to skip from either apex or trigger based
		if (skipTerritoryAssignment || !Utils.isAccountTerritoryAssignmentOn()) 
			return;

		//this seems to fail if we're running while in the named account batch.  Will have the batch spawn off this job.
		if (NamedAccountAssignmentBatch.NamedAccountBatchRunning)
		{
			system.debug('AccountTAHelper.runTerritoryAssignment in Named Account batch mode, exiting');
			return;
		}

		system.debug('AccountTAHelper.runTerritoryAssignment start ' + datetime.now());

		list<Territory_Management_Transformation__mdt> acctFields = [select account_field__c from Territory_Management_Transformation__mdt where sObject__c = 'Account'];
		set<id> acctIdList = new set<id>();
		for (account newA : triggernew) {
			Account oldA = triggerOldMap.get(newA.id);
			for (Territory_Management_Transformation__mdt mdt : acctFields) {
				//system.debug('runTerritoryAssignment - field ' + mdt.account_field__c);
				//system.debug('runTerritoryAssignment - new value ' + (string)newA.get(mdt.account_field__c));
				//system.debug('runTerritoryAssignment - old value ' + (string)oldA.get(mdt.account_field__c));
				
				if (oldA.fields().contains(mdt.account_field__c) && newA.fields().contains(mdt.account_Field__c) &&
						fieldchange(oldA.get(mdt.account_field__c), newA.get(mdt.account_field__c))) {
					acctIdList.add(newA.id);
					system.debug('runTerritoryAssignment - field ' + mdt.account_field__c + ' changed for account id ' + newA.id + ' - ' + newA.name);
					break;
				}
			}
		}

		system.debug('AccountTAHelper.runTerritoryAssignment middle ' + datetime.now());

		if (acctIdList != null && acctIdList.size() > 0)
		{
			system.debug('runTerritoryAssignment calling assignment service');

			skipTerritoryAssignment = true;

			TerritoryAssignmentService ts = new TerritoryAssignmentService(acctIdList);
            if(!Test.isRunningTest()){
            	id jobId = System.enqueueJob(ts);            

				system.debug('runTerritoryAssignment job id = ' + jobId);
            }
		}

		system.debug('AccountTAHelper.runTerritoryAssignment end ' + datetime.now());
	}
	*/
	
	//LDW 10/18/19 cleanup - moving this out of copyAddressFields because A) it never should have been there; B) copyAddressFields now checks for address field changes
	public static void setAccountName(List<Account> accounts, map<id, Account> oldAccts)
	{
		for (Account acc : accounts)
		{
			if(oldaccts!=null){
				if(!acc.name.equalsIgnoreCase(oldaccts.get(acc.id).name))
					acc.Site=acc.type=='Partner'||acc.type=='Distributor'?'P_'+acc.city__c+'_'+DateTime.now().hour()+':'+DateTime.now().minute()+':'+DateTime.now().Second():acc.city__c+'_'+DateTime.now().hour()+':'+DateTime.now().minute()+':'+DateTime.now().Second();
			}
		}
	}
	
	public static void copyAddressFields(List<Account> accounts,Map<Id,Account>oldaccts){
		
		if(executeCopyAddressFields == false)
		{
			return;
		}
		
		system.debug('in copyAddressFields');
		
		//LDW 10/18/19 cleanup - need to check for relevant field changes.  The queries on country show up 4 times in the course of a CPQ quote line insert.
		//   This has nothing to do with quote line inserts.  If inserting, call the function.  If updating, only call if any of the address fields changed.
		//
		//LDW 3/3/2020 Q2C P2 - page layouts will only show billing address, not custom address fields.  Other mappings / processes may still populate custom fields
		//   which is ok, it just modifies the address sync logic below.
		
		List<account> billingAddrChanges = new list<account>();
		list<account> customAddrChanges = new list<account>();
		
		for (Account a : accounts)
		{
			if (oldAccts == null)
			{
				system.debug('*** ldw inserting accounts - needs location');

				if (a.billingstreet != null || a.billingcity != null || a.billingstate != null || a.billingcountry != null || a.BillingPostalCode != null)
					billingAddrChanges.add(a);
				else if (a.street__c != null || a.city__c != null || a.state__c != null || a.country__c != null || a.Zip_Postal_Code__c != null)
					customAddrChanges.add(a);
			}
			else
			{
				Account oldA = oldAccts.get(a.id);
				
				if (fieldChange(a.Billingstreet, oldA.billingStreet) ||
					fieldChange(a.BillingCity, oldA.BillingCity) ||
					fieldChange(a.BillingState, oldA.BillingState) ||
					fieldChange(a.BillingCountry, oldA.BillingCountry) ||
					fieldChange(a.BillingPostalCode, oldA.BillingPostalCode) ||
					// LDW BKFX-5259 cannot use custom clean status, that's a formula field.  need a flag to trigger address field sync.
					(a.address_update_flag__c != oldA.Address_Update_Flag__c && a.address_update_flag__c == true)
				   )     	
				{
					system.debug('*** ldw billing addr changes ' + a.id);
					billingAddrChanges.add(a);
				}
				else if (fieldchange(a.street__c, oldA.street__c) ||
						 fieldChange(a.city__c, oldA.city__c) ||
						 fieldChange(a.state__c, oldA.state__c) ||
						 fieldChange(a.country__c, oldA.country__c) ||
						 fieldChange(a.Zip_Postal_Code__c, oldA.Zip_Postal_Code__c))
				{
					system.debug('*** ldw custom addr changes ' + a.id);
					customAddrChanges.add(a);
				}
			}
		}
		
		system.debug('*** ldw copyAddressFields - billingaddrchanges ' + billingaddrchanges);
		system.debug('*** ldw copyAddressFields - customAddrChanges ' + customAddrChanges);
		
		if ((billingAddrChanges == null || billingAddrChanges.size() == 0) && (customAddrChanges == null || customAddrChanges.size() == 0))
		{
			system.debug('*** ldw no address changes, leaving copyAddressFields');
			return;
		}
		
		//set flag so we don't come back in here - moving to here because IM Partner first does an account insert without address
		//  then an update with address.  this flag gets set on the insert so then when the account actually has an address the
		//  flag is true and processing exits, leaving the custom address fields blank.
		executeCopyAddressFields = false;

		Set<String>pcs=new Set<String>();
		Map<String,String> stateMap = new Map<String,String>();
		Map<String,String> countryMap = new Map<String,String>();
		
		List<Account> addrChanges = new List<account>();
		addrChanges.addAll(billingAddrChanges);
		addrChanges.addAll(customAddrChanges);

		// LDW 7/5/23 BKFX-7020 missing jersey & guernsey from the country map because the code assumes that the state = Channel Islands.
		//  Just query for all countries & states, we don't have that many, rather than populating ID lists with just the IDs we think we need.
		
		//Q2C2 EDI PO accounts come in with country code not country name
		map<string, string> stateCodeToString = new map<string, string>();
		List<state__c> stateList = [Select Id, name, Val__c, country__r.name, country__r.country_code__c from state__c];

		For(state__c st : stateList){
			//Commented by Arun
			//stateMap.put(st.Val__c,st.Id);
			stateMap.put(st.Val__c+st.country__r.name, st.Id);
			stateMap.put(st.name+st.country__r.name, st.id);

			stateCodeToString.put(st.val__c+st.country__r.name, st.name);
		}
		
		//Q2C2 EDI PO accounts come in with country code not country name
		map<string, string> countryCodeToString = new map<string, string>();
		List<country__c> countryList = [Select Id, Name, Country_Code__c from country__c];

		For(country__c ct : countryList){
			countryMap.put(ct.Name,ct.Id);
			countryCodeToString.put(ct.country_code__c, ct.name);
		}
		
		system.debug('countrymap--'+countryMap); 

		system.debug('statemap----'+stateMap); 

		
		for(Account acc : billingAddrChanges)  
		{          
			system.debug('*** ldw updating custom fields with billing address fields, acct id is ' + acc.id + ', billing city is ' + acc.billingcity + ', billingstate is ' + acc.billingstate + ', billingcountry is ' + acc.billingcountry);
			
			acc.street__c=acc.Billingstreet;
			acc.City__c=acc.BillingCity;
			
			//Q2C2 EDI PO accounts come in with country code not country name
			if (acc.billingCountry != null && acc.billingCountry.length() == 2 && countryCodeToString != null && countryCodeTostring.size() > 0 && countryCodeToString.containskey(acc.billingcountry))
			{
				acc.BillingCountry = countrycodeToString.get(acc.billingCountry);
				system.debug('*** ldw converting 2-character billing country to ' + acc.billingCountry);
			}

			//Q2C2 EDI PO accounts come in with state code not state name
			if (acc.BillingState != null && acc.BillingState.length() == 2 && stateCodeToString != null && stateCodeToString.size() > 0 && stateCodeToString.containskey(acc.BillingState+acc.BillingCountry))
			{
				acc.BillingState = stateCodeToString.get(acc.BillingState+acc.BillingCountry);
				system.debug('*** ldw converting 2-character billingstate to ' + acc.billingstate);
			}
	
			system.debug('*** ldw zips before ' + acc.billingPostalCode + ', ' + acc.Zip_Postal_Code__c);
			
			//ldw 1/18/22 state & country coming from D&B may need translating.  ALso need this logic for lead routing based on D&B domestic ultimate
			//address, so making this a common function.
			anAddress addr = new anAddress(acc.billingcountry, acc.billingstate, acc.billingcity, acc.billingPostalCode);
			translateAddressFields(addr);
			acc.billingCountry = addr.country;
			acc.billingState = addr.state;
			acc.billingCity = addr.city;
			acc.billingpostalcode = addr.postalCode;

			//Zip is already truncated if necessary in the translate method
			acc.Zip_Postal_Code__c= acc.billingPostalCode;

			system.debug('*** ldw zips after2 ' + acc.billingPostalCode + ', ' + acc.Zip_Postal_Code__c);
			
			acc.Country__c= countryMap.get(acc.BillingCountry); 
			system.debug('*** ldw updating custom fields country is ' + acc.country__c);
			
			acc.state__c = stateMap.get(acc.BillingState+acc.BillingCountry);  
			system.debug('*** ldw updating custom fields state is ' + acc.state__c);
			
			acc.Address_Update_Flag__c=false;
		}
		
		for (Account acc : customAddrChanges)
		{
			system.debug('*** ldw updating billing fields with custom address fields ' + acc.id);
			
			acc.BillingStreet = acc.Street__c ;
			acc.BillingCity = acc.City__c;
			
			if(acc.State__c == null){
				acc.BillingState = '';
			}
			else if(acc.State__c!=null && CountryStateHelper.stateMap.get(acc.State__c)!=null){         // This state map is not the same as above the item is state+country.  This is from the helper, just a list of states.
				acc.BillingState = CountryStateHelper.stateMap.get(acc.State__c).VAL__c;
			}
			acc.BillingPostalCode = acc.Zip_Postal_Code__c;
			
			if(acc.Country__c == null){
				acc.BillingCountry = '';
			}
			else if(acc.Country__c!=null && CountryStateHelper.countryMap.get(acc.Country__c)!=null ){
				
				acc.BillingCountry = CountryStateHelper.countryMap.get(acc.Country__c).Name;
			}
			acc.Address_Update_Flag__c=false;
			
			system.debug('standard address--'+acc.BillingCountry+''+acc.BillingState);        
		} 
	}


	public static void translateAddressFields(anAddress addr)
	{
		//LDW q2cp2 fails when country is null, adding null check + else
		if(addr.country != null && Datadotcom_CountryName__c.getAll().KeySet().contains(addr.country.toLowerCase()))
		{
			addr.country = Datadotcom_CountryName__c.getAll().get(addr.country.toLowerCase()).SFDC_Country_name__c;
			system.debug('*** ldw translating billing country to ' + addr.country);
		}
		
		if(addr.state != null && Datadotcom_CountryName__c.getAll().KeySet().contains(addr.state.toLowerCase())){
			addr.country = Datadotcom_CountryName__c.getAll().get(addr.state.toLowerCase()).SFDC_Country_name__c;
			addr.state = null;
			system.debug('*** ldw translating billing state to country ' + addr.country + ' and clearing out billingstate');
		}
		
		//For Jersey & Guernsey, come across as cities in the UK but we want them to be countries
		if(addr.city != null && addr.country == 'United Kingdom' && Datadotcom_CountryName__c.getAll().KeySet().contains(addr.city.toLowerCase())){
			addr.country = Datadotcom_CountryName__c.getAll().get(addr.city.toLowerCase()).SFDC_Country_name__c;
			addr.state = null;
			system.debug('*** ldw translating billing city to country ' + addr.country + ' and clearing out billingstate');
		}
		
		//Q2C2-4614 LDW 12/2/20 - State logic to translate invalid state codes to valid.  
		if(addr.state != null && Datadotcom_StateName__c.getAll().KeySet().contains(addr.state.toLowerCase()))
		{
			addr.state = Datadotcom_StateName__c.getAll().get(addr.state.toLowerCase()).SFDC_State_name__c;
			system.debug('*** ldw translating billing state to ' + addr.state);
		}
		
		//truncate 9-digit zip for US
		if (addr.postalCode != null && addr.postalCode.length() > 5 &&
			(addr.country=='US' || addr.country=='United States' || addr.country=='Virgin Islands, U.S.' || addr.country=='Puerto Rico')) 
			addr.postalCode = addr.postalCode.substring(0,5);
	}
	
	public static string getPostalCodePrefix(string countryName, string postalCode)
	{
		if (countryName == null || countryName == '' || postalCode == null || postalCode == '') return '';
   
		/*  
		This comes from the workflows setting postal prefix on lead and account.

		IF( country_desc__c = 'France', LEFT( Zip_Postal_Code__c , 2) ,
		IF( country_desc__c = 'Germany', LEFT( Zip_Postal_Code__c , 2) ,
		IF( country_desc__c = 'Sweden', LEFT( Zip_Postal_Code__c , 3) ,
		IF( AND(country_desc__c = 'United Kingdom', OR( BEGINS(Zip_Postal_Code__c, 'EC'), BEGINS(Zip_Postal_Code__c, 'WC') ) ), LEFT( Zip_Postal_Code__c , 3) ,
		IF( country_desc__c = 'United Kingdom', LEFT( Zip_Postal_Code__c , 2) ,
		IF( country_desc__c = 'Brazil', LEFT( Zip_Postal_Code__c , 3) ,
		IF( country_desc__c = 'Belgium', LEFT( Zip_Postal_Code__c , 2) ,
		IF( country_desc__c = 'Italy', LEFT( Zip_Postal_Code__c , 2) ,
		'') ) ) ) ) ) ) )
		
		*/      
		
		IF(countryName == 'France') return postalCode.left(2);
		IF( countryName == 'Germany') return postalCode.left(2);
		IF( countryName == 'Sweden') return postalCode.left(3);
		IF( countryName == 'United Kingdom' && postalCode.length() >= 2 && 
		   (postalCode.startsWithIgnoreCase('EC') || postalCode.startsWithIgnoreCase('WC'))) return postalCode.left(3);
		IF( countryName == 'United Kingdom') return postalCode.left(2);
		IF( countryName == 'Brazil') return postalCode.left(3);
		IF( countryName == 'Belgium') return postalCode.left(2);
		IF( countryName == 'Italy') return postalCode.left(2);
		
		return '';
	}

	
	/*...ITSM#: DSG416352...Copy State and Country Ids from State_text__c and Country_text_c fields.......
* above text fields are mapped from RV Account to Account. This below logic populates the custom state and country lookup 
* fields based on the text values mapped from RV Account.   

LDW 3/3/2020 Q2C P2 - I think this is obsolete, according to conversation with Chandra, however for now just check that fields have actually changed

LDW 11/10/23 apparently not obsolete, IM Partner is stuck mapping to these fields even though the RV Account custom settings 
	mappings it's not referencing them.  For now map to both billing & custom state/country.  this runs after copyAddressFields method so
	everything else should get copied.
*/
	public static void copyStateandCountryIds(List<Account> accounts,Map<Id,Account>oldaccts){
		
		Map<String,String> stateMap = new Map<String,String>();
		Map<String,String> countryMap = new Map<String,String>();
		Set<string> StateSet = new Set<string>();
		Set<string> CountrySet = new Set<string>();
		
		Map<id,account> Acclist = new map<id, account>();
		
		for (Account a : accounts)
		{
			if (oldAccts == null)
			{
				Acclist.put(a.id, a);
			}
			else
			{
				Account oldA = oldAccts.get(a.id);
				
				if (fieldChange(a.state_text__c, oldA.state_text__c) ||
					fieldChange(a.country_text__c, oldA.country_text__c))                    
				{
					Acclist.put(a.id, a);
				}
			}
		}
		
		if (Acclist!= null && Acclist.values().size()>0){
			for(account acc1: Acclist.values()){
				If(acc1.state_text__c != null){
					StateSet.add(acc1.state_text__c);
				}
				If(acc1.country_text__c != null){
					CountrySet.add(acc1.country_text__c);
				}
			}
		}
		
		if(StateSet!=null && StateSet.size()>0){
			List<state__c> stateList = [Select Id, Name from state__c WHERE Name IN : StateSet];
			For(state__c st : stateList){
				stateMap.put(st.Name,st.Id);
			}
		}
		if(CountrySet != null && CountrySet.size()>0){
			List<country__c> countryList = [Select Id, Name from country__c WHERE Name IN : CountrySet];
			For(country__c ct : countryList){
				countryMap.put(ct.Name,ct.Id);
			}
		}
		
		for(account acc1:Acclist.values()){
			if(acc1.state_text__c != null && Statemap.containskey(acc1.state_text__c)){
				acc1.state__c = stateMap.get(acc1.state_text__c);
				acc1.billingState = acc1.state_text__c;
			}
			if(acc1.country_text__c != null && Countrymap.containskey(acc1.country_text__c)){
				acc1.country__c = countryMap.get(acc1.country_text__c);
				acc1.billingCountry = acc1.country_text__c;
			}
		}
		
		
	}
	
	public static boolean fieldChange(object oldStr, object newStr)
	{
		if ((oldStr == null && newStr != null) ||
			(oldStr != null && newStr == null) ||
			(oldStr != newStr))
			return true;
		else
			return false;
	}	
	public static boolean fieldChange(id oldStr, id newStr)
	{
		if ((oldStr == null && newStr != null) ||
			(oldStr != null && newStr == null) ||
			(oldStr != newStr))
			return true;
		else
			return false;
	}
	public static boolean fieldChange(string oldStr, string newStr)
	{
		if ((oldStr == null && newStr != null) ||
			(oldStr != null && newStr == null) ||
			(oldStr != newStr))
			return true;
		else
			return false;
	}    
	
	public static void updateFinancialFields(List<Account> triggernew, Map<Id, Account> triggerold, boolean isInsert)
	{
		if (isInsert) return;
		if (financialFieldsBatchJobRunning) return;
		
		//Q2C P2 - update of credit profile or po required, update the rest of the accounts below this one in the hierarchy.
		//      do this as a batch job since some of our hierarchies will time out.
		List<Id> acctList = new List<Id>();
		for (Account a : triggernew)
		{
			Account oldA = Triggerold.get(a.id);
			if (a.credit_profile__c != oldA.credit_profile__c || 
				a.po_required__c != oldA.po_required__c )
			{
				acctList.add(a.id);
			}
		}
		
		if (acctList != null && acctList.size() > 0)
		{
			accountFinancialFields_batch.updateAccountFinancialFields(acctList);
		}        
	}
	
	public static void createLocation(List<Account> triggernew, Map<Id, Account> triggerold, boolean isInsert)
	{
		system.debug('*** ldw createLocation - skipmainaddresschange = ' + skipMainAddressChange);
		if (skipMainAddressChange) 
		{
			system.debug('*** ldw createLocation - skipping, avoiding recursion');
			return;
		}
		
		//Q2C P2 - on new account create, create a default location record and associate it to the account.
		//          on account edit of name or billing address, update the primary locations if they're not read only

		//LDW 9/8/20 q2c2 warranty - picking new primary EU location should update main address
					
		List<Id> acctList = new List<Id>();
		map<id, id> acctPrimaryEULocMap = new map<id, id>();
		
		for (Account a : triggernew)
		{
            if(string.isNotEmpty(a.MDM_ID__c))
                return;
			if (isinsert)
			{
				system.debug('*** ldw createLocation - new account');
				
				acctList.add(a.id);
			}
			else
			{
				Account oldA = Triggerold.get(a.id);
				if (a.name != oldA.name || 
					a.billingstreet != oldA.billingStreet ||
					a.billingcity != oldA.billingcity ||
					a.billingstate != oldA.billingstate ||
					a.billingcountry != oldA.billingCountry ||
					a.billingpostalcode != oldA.billingPostalCode ||
					a.Address_Update_Flag__c != oldA.Address_Update_Flag__c)
				{
					system.debug('*** ldw createLocation updating account name or billing address');
					
					acctList.add(a.id);
				}
				else if (a.Primary_End_User_Location__c != oldA.Primary_End_User_Location__c)
				{
					system.debug('*** ldw createLocation primary EU change');
					acctPrimaryEULocMap.put(a.id, a.Primary_End_User_Location__c);
				}
				else
				{
					//system.debug('*** ldw createLocation else');
				}
			}
		}
		
		if (acctList != null && acctList.size() > 0)
		{
			createPrimaryLocation(acctList, isInsert);
		}     
		
		if (acctPrimaryEULocMap != null && acctPrimaryEULocMap.size() > 0)
		{
			List<account> toUpd = new list<account>();
			map<id, Location__c> locMap = new map<id, Location__c>( [select id, account__c, street__c, city__c, state_name__c, country_name__c, zip_postal_code__c 
																	 from location__c where id in :acctPrimaryEULocMap.values()]);
			for (Id a : acctPrimaryEULocMap.keySet())                                                          
			{
				if (locMap.containskey(acctPrimaryEULocMap.get(a)))
				{
					Location__c l = locMap.get(acctPrimaryEULocMap.get(a));
					
					if (l.account__c != null && l.Account__c != a)
					{
						system.debug('*** ldw createLocation - new primary EU loc account doesnt match location account');    
					}
					
					system.debug('*** ldw createLocation updating primary end user location - is not null');
					
					toUpd.add(new account(id = a, billingstreet = l.street__c, billingcity = l.city__c, billingstate = l.state_name__c,
										 billingcountry = l.country_name__c, billingpostalcode = l.zip_postal_code__c));
				}
				else
				{
					system.debug('*** ldw createLocation updating primary end user location - is null');
					
					toUpd.add(new account(id = a, billingstreet = '', billingcity = '', billingstate = '', billingcountry = '', billingpostalcode = ''));
				}
			}
			
			skipMainAddressChange = true;
			update toUpd;
			skipMainAddressChange = false;
		}
	}
	
	public static void createPrimaryLocation(List<Id> acctList, boolean isInsert)
	{
		//Q2C P2 - location logic - either here because of account insert or account name/addr update.  On insert
		//          just create a new location.  On update, if the primary EU location is read only then create a new
		//          location, else update the primary EU location record with the new details.  If a new location is created
		//          and either the BT or ST points to the read only location also, update them as well to the new location.
		//          Never update the BT or ST location record themselves due to an address change on the account.  
		//NOTE:  The Primary EU Location has to belong to this account, so all prior logic about prompting whether to update a location
		//          belonging to an account now has no meaning.
		
		map<id, Account> accounts = new map<id, Account>([select id, name, billingstreet, billingcity, billingState, state__c, billingpostalcode, country__c, BillingCountry,
											primary_bill_to_location__c, primary_ship_to_location__c, primary_end_user_location__c,
											primary_end_user_location__r.read_only__c, primary_end_user_location__r.account__c, 
											(select id from locations__r limit 1) 
									from account 
									where id in :acctList]);
		List<Location__c> dupeCheck = new List<Location__c>();
		
		for (Account a : accounts.values())
		{
			system.debug('*** ldw createPrimaryLocation for account ' + a.name + ', ' + a.state__c + ', ' + a.country__c);
			
			//Insert new location
			Location__c l = new Location__c();
			l.account__c = a.id;
			l.location_name__c = a.name;
			l.street__c = a.billingstreet;
			l.city__c = a.billingcity;
			l.country__c = a.country__c;
			l.State_Province__c = a.State__c;
			l.Zip_Postal_Code__c = a.BillingPostalCode;
			l.name = LocationHelper.getLocationName(a.billingstreet, a.BillingCity, a.billingstate, a.BillingCountry, a.BillingPostalCode);
			
			if ((a.locations__r == null || a.locations__r.size() == 0) && a.primary_end_user_location__c == null)
			{
				//New accounts would have no locations associated and primary end user is null...or I suppose an existing account that never had a first location created.
				//  This scenario is always a new location record and we want to set Primary EU (& BT / ST if blank) to this new location ID.
				
				system.debug('*** ldw createPrimaryLocation no locations & no primary EU location yet, creating new record.');
			}
			else if (a.primary_end_user_location__c != null)
			{
				if (a.primary_end_user_location__r.read_only__c)
				{
					//If the primary EU location is read only, we need to create a new one and update primary EU pointer on the account. 
					//  Also if either of the other Primary location pointers were this old address, update them as well to the new location

					system.debug('*** ldw createPrimaryLocation primary EU is read only, need a new location');
				}
				else 
				{
					//Must be editable so it's OK to update the existing location record.
					
					system.debug('*** ldw createPrimaryLocation updating existing primary EU location');
					
					l.id = a.primary_end_user_location__c;                
				}
			}

			if (l != null)
				dupeCheck.add(l);
		}
		
		List<Account> toUpd = new List<Account>();
		
		if (dupeCheck != null && dupeCheck.size() > 0)
		{
			//Check for duplicates
			Datacloud.FindDuplicatesResult[] results;
			
			try {
				results = Datacloud.FindDuplicates.findDuplicates(dupeCheck);
			} catch (Exception ex) {
				// FYI if there are no active rules for an object, then the exception is
				// System.HandledException: No active duplicate rules are defined for the [objname] object type
				system.debug('*** ldw error on find duplicates, createPrimaryLocation: ' + ex.getMessage());
			}
			
			List<Location__c> toUpsert = new List<Location__c>();
			
			// Loop through the original locations
			set<id> foundIds = new set<id>();
			for (Integer i = 0; i < dupeCheck.size(); i++) {
				Location__c foundLoc = null;
				
				system.debug('*** ldw createPrimaryLocation checking matching results for ' + dupeCheck[i]);
				
				// Find the first duplicate result with a match result, then use the first match record.
				if (results != null && results.size() > 0)
				{
					for (Datacloud.DuplicateResult dr : results[i].getDuplicateResults()) 
					{
						if (dr.matchResults.size() > 0 && dr.getMatchResults()[0].matchRecords.size() > 0) 
						{
							foundLoc = (Location__c) dr.getMatchResults()[0].getMatchRecords()[0].getRecord();
							
							system.debug('*** ldw createPrimaryLocation index ' + i + ' has a match ' + foundLoc + ', saving id ' + foundLoc.id);
							
							foundIds.add(foundLoc.id);
							
							break;
						}
					}
				}
			}
			
			//Found location above doesn't have all fields, particularly account id which I need for logic below
			Map<id, location__c> foundLocations = null;
			if (foundIds != null && foundIds.size() > 0)
			{
				foundLocations = new map<id, location__c>([select id, account__c from location__c where id in :foundIds]);
			}
			
			for (Integer i = 0; i < dupeCheck.size(); i++) {
				Location__c foundLoc = null;
				
				system.debug('*** ldw createPrimaryLocation checking matching results for ' + dupeCheck[i]);
				
				// Find the first duplicate result with a match result, then use the first match record.
				if (results != null && results.size() > 0)
				{
					for (Datacloud.DuplicateResult dr : results[i].getDuplicateResults()) 
					{
						if (dr.matchResults.size() > 0 && dr.getMatchResults()[0].matchRecords.size() > 0) 
						{
							foundLoc = (Location__c) dr.getMatchResults()[0].getMatchRecords()[0].getRecord();
							
							system.debug('*** ldw createPrimaryLocation index ' + i + ' has a match ' + foundLoc + ', saving id ' + foundLoc.id);
							
							break;
						}
					}
				}
				
				//If inserting or updating account, can't pick the duplicate location if it belongs to another account.  Can't prevent account from being created
				//so we need to make this location "unique"
				if (foundLoc != null && foundLocations != null && foundLocations.containskey(foundLoc.id) && foundLocations.get(foundLoc.id).Account__c != dupeCheck[i].Account__c)
				{   
					Location__c l = dupeCheck[i];
					l.location_name__c += ' (' + l.name + ')';
					toUpsert.add(l);
				}
				else if (foundLoc != null)
				{
					//Found a duplicate from this account, OK to use...but it won't be in upsert below to update the account so do that now
					system.debug('*** ldw createPrimaryLocation found match from this account, using found location ' + foundLoc);
					Account a = new account(id = dupeCheck[i].account__c, primary_end_user_location__c = foundLoc.id);
					
					//Update primary BT & ST to this found location if they also pointed to the old location
					if (!isInsert && accounts.containskey(a.id))
					{
						Account temp = accounts.get(a.id);
						if (temp.primary_end_user_location__c != null && temp.Primary_Bill_To_Location__c != null && temp.Primary_End_User_Location__c == temp.Primary_Bill_To_Location__c)
							a.Primary_Bill_To_Location__c = foundLoc.id;
						if (temp.primary_end_user_location__c != null && temp.Primary_Ship_To_Location__c != null && temp.Primary_End_User_Location__c == temp.Primary_Ship_To_Location__c)
							a.Primary_Bill_To_Location__c = foundLoc.id;
					}
					
					//LDW 9/8/20 if setting primary EU Loc from main address, or new account, skip the updating of main address on location change
					skipMainAddressChange = true;
					toUpd.add(a);
					skipMainAddressChange = false;
				}
				//If no duplicate, add to the list of locations to upsert.  
				else 
				{
					system.debug('*** ldw createPrimaryLocation no match, adding original location ' + dupecheck[i]);
					toUpsert.add(dupeCheck[i]);
				}
			}
			
			//Upsert the new/existing locations
			if (toUpsert != null && toUpsert.size() > 0)
			{
				system.debug('*** ldw createPrimaryLocation upserting locations');
				
				upsert toUpsert;
			}
			
			//Add IDs to the map of accounts to update
			for (Location__c l : toUpsert)
			{
				system.debug('*** ldw createPrimaryLocation setting account ' + l.account__c + ' location pointers to ' + l.id);
				Account upd = new account(id = l.Account__c);
				
				if (accounts.get(l.account__c) != null && accounts.get(l.account__c).primary_ship_to_location__c == null)
					upd.Primary_Ship_To_Location__c = l.id;
				if (accounts.get(l.account__c) != null && accounts.get(l.account__c).primary_bill_to_location__c == null)
					upd.primary_bill_to_location__c = l.id;
				//LDW 9/3/20 main address always needs to sync to primary end user location.  Validation prevents the update for people not allowed to make the change.
				if (accounts.get(l.account__c) != null) // && accounts.get(l.account__c).primary_end_user_location__c == null)
					upd.primary_end_user_location__c = l.id;
				
				//LDW 9/8/20 if updating primary eu loc from main address change, skip updating main address again
				skipMainAddressChange = true;
				toUpd.add(upd);
				skipMainAddressChange = false;
			}
		}
		
		if (toUpd != null && toUpd.size() > 0)
		{
			system.debug('*** ldw createPrimaryLocation updating account pointers');
			update toUpd;
		}
	}
	
	public class anAddress
	{
		public string city = '';
		public string state = '';
		public string country = '';
		public string postalCode = '';
		
		public anAddress(string ctry, string st, string cty, string postal)
		{
			country = ctry;
			state = st;
			city = cty;
			postalCode = postal;
		}
	}
}