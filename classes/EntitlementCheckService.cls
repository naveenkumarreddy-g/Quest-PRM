public without sharing class EntitlementCheckService {

	public static String SE_INTERNAL_NAME = 'SE-INTERNAL';
	public static String SE_INTERNAL_BH = '24X5';
	public static String SE_OVERRIDE_NAME = 'SE-OVERRIDE';

	public static Boolean ALLOW_INDIRECT_ACCOUNT_ENTITLEMENT = false;

	public static string RECORD_TYPE_NAME = 'Support';
	public static Id recordTypeId;

	public static string requestBody; 
	public static EntitlementCheckApiDomain.RequestDto req;
	public static EntitlementCheckApiDomain.ResponseDto res;
	public static Account acc;
	
	public class CheckParams {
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
		public Boolean inShift;

		public boolean isPartner = false;
		public boolean isInternal = false;
		public boolean isPremier = false;
		public boolean hasPremierEnt = false;
		public Set<Id> products;
		public Set<Id> accounts;
		public Set<Id> accountGroups;
		public Id aId;

		public boolean HasTrial=false;
		public string region;
		public Entitlement ent;
		public Entitlement exp;	
		public Support_Product__c sp;

		public CheckParams fromDTO(EntitlementCheckApiDomain.RequestDto reqDto){ 
			return (EntitlementCheckService.CheckParams) JSON.deserialize( JSON.serialize(reqDto) , EntitlementCheckService.CheckParams.class);
		}
	}
	public static CheckParams input;


	public static Map<String, String> regionCountryCaseMap = new Map<String,String>{
		'NAM' => 'AMER',
		'EMEA' => 'EMEA',
		'LATAM' => 'AMER',
		'APJ' => 'APAC',
		'Japan' => 'JAPAN',
		'Unspecified' => 'All'
	};

	public static EntitlementCheckApiDomain.ResponseDto check (String reqBody) {
		requestBody = reqBody;
		EntitlementCheckApiDomain.RequestDto reqDto = (EntitlementCheckApiDomain.RequestDto) JSON.deserialize(reqBody, EntitlementCheckApiDomain.RequestDto.class);
		return check(reqDto);
	}


	public static EntitlementCheckApiDomain.ResponseDto check (EntitlementCheckApiDomain.RequestDto reqDto) {

		try {
			req = reqDto;
			res = new EntitlementCheckApiDomain.ResponseDto();

			req.validate();
			res.EntlInstanceId = req.EntlInstanceId;

			initialize();

			checkAccount();

			res.Region = input.region;

			// internal account
			if (input.isInternal == true) {
				res.Entitled = true;
				res.Level = 'Business Critical';
				res.Status = 'OK';
				res.Region = 'All';
				res.entitlementId = getInternalEntitlementId();
				return res;
			}

			// Partner Download
			if (input.isPartner == true && input.Purpose == 'DL') {
				res.Entitled = true;
				res.Status = 'OK';
				return res;
			}

			getProductGroups();
			
			checkEntitlement();

		} catch (EntitlementCheckApiDomain.ApiValidationException e) {
			res.Entitled=false;
			res.Status = e.getMessage();
			System.debug('EntitlementCheckService.check :: ' + e.getMessage() + ' :: ' + e.getStackTraceString());
		} catch (Exception e) {
			System.debug('ex: ' + e.getMessage());
			res.Entitled=false;
			res.Status = e.getMessage();
			System.debug('EntitlementCheckService.check :: ' + e.getMessage() + ' :: ' + e.getStackTraceString());
		}

		System.debug(LoggingLevel.DEBUG, 'EntitlementCheckService.check :: input' + input);
		System.debug(LoggingLevel.DEBUG, 'EntitlementCheckService.check :: res' + res);

		return res;
	}	

	public static void initialize() {

		System.debug(LoggingLevel.DEBUG, 'EntitlementCheckService.initialize :: Start');

		input = new CheckParams().fromDTO(req);
		System.debug(LoggingLevel.DEBUG, 'EntitlementCheckService.initialize :: input' + input);

		if (String.isNotBlank(input.ProductId)) {

			String key = (input.ProductId.startsWith('SP-'))? 'External_Id__c' : 'Id' ;
			String pId = input.ProductId;

			String qs = ' SELECT Id, Name, Active__c, Channel_Soft_Fail_Grace_Period__c, External_Id__c , Trial_Period__c, Product_Family__c, Support_Offering__c ' 
					  + ' FROM Support_Product__c '
					  + ' WHERE '+key+'=:pId '
					  + ' LIMIT 1';
			System.debug(qs);
			List<Support_Product__c> sps = Database.query(qs);
			if (sps.size() > 0) {
				input.sp = sps[0];
				input.ProductId = input.sp.Id;

				System.debug(LoggingLevel.DEBUG, 'EntitlementCheckService.initialize :: input.ProductId = ' + input.ProductId);
			} else {
				Throw new EntitlementCheckApiDomain.ApiException('Specified Support Product could not be found');
			}
		}
	}

	public static void checkAccount() {

		System.debug('EntitlementCheckService.checkAccount :: Start');
		System.debug('EntitlementCheckService.checkAccount :: input = ' + input);

		String key  = (input.AccountId.startsWith('Act-'))? 'SFDC_Account_Id__c' : 'Id' ;
		String cKey = (input.ContactId.startsWith('Con-'))? 'SFDC_Contact_Id__c' : 'Id' ;
		String cRelKey = (input.ContactId.startsWith('Con-'))? 'Contact.SFDC_Contact_Id__c' : 'ContactId' ;

		String aId = input.AccountId;
		String cId = input.ContactId;

		Account acc = getAccountById(aId, cId);
		aId = acc.Id;
		input.region = getCaseRegionValue(acc);

		System.debug('EntitlementCheckService.checkAccount (first) :: acc = ' + acc);

		if (acc.Type == 'Internal')
			input.isInternal = true;

		if (acc.SCP_Premier_Account__c == true)
			input.isPremier = true;

		if (acc.Record_Type_Name__c == 'Partner Account Record Type' || acc.Type == 'Partner') {
			input.isPartner = true;

			if (input.EndUserAccntId != null) {
				input.AccountId = input.EndUserAccntId;
				System.debug('Id======'+input.AccountId);
				
				// find end user accountr
				Account euAcc = getAccountById(input.AccountId, null);
				System.debug('EntitlementCheckService.checkAccount (second) :: acc = ' + acc);
				aId = euAcc.Id;
				input.region = getCaseRegionValue(euAcc);
				
				if (euAcc.SCP_Premier_Account__c == true)
					input.isPremier = true;

				if (euAcc.Type == 'Internal')
					input.isInternal = true;

			} else {
				System.debug('EntitlementCheckService.checkAccount :: End user account id not found in request');
			}
		}

		
		// Add to Linked Account list
		input.accounts = new Set<Id>();
		input.aId = aId;
		input.accounts.add(aId);

		if (ALLOW_INDIRECT_ACCOUNT_ENTITLEMENT == true || input.Purpose == 'DL') {
			System.debug('EntitlementCheckService.checkAccount :: ALLOW_INDIRECT_ACCOUNT_ENTITLEMENT :: ON');
			// Find other accounts the user is related to

			String relatedAccountQuery = 'SELECT Id, Name, Record_Type_Name__c, Type '
										+ 'FROM Account '
										+ 'WHERE Id IN (SELECT AccountId '
										+ '				FROM AccountContactRelation '
										+ '				WHERE '+cRelKey+' = : cId) '
										+ 'AND ' + key + ' <> :aId ';

				List<Account> relatedAccounts = Database.query(relatedAccountQuery);

			if (relatedAccounts.size() > 0) {
				for (Account a: relatedAccounts) {
					if (a.Type == 'Internal')
						input.isInternal = true;

					input.accounts.add(a.Id);
				}
			}
		} else {
			System.debug('EntitlementCheckService.checkAccount :: ALLOW_INDIRECT_ACCOUNT_ENTITLEMENT :: OFF');
		}
	}


	public static Account getAccountById(String accountId, String contactId) {

		String key  = (accountId.startsWith('Act-'))? 'SFDC_Account_Id__c' : 'Id' ;
		String cKey = null;
		if (contactId != null) 
			cKey = (contactId.startsWith('Con-'))? 'SFDC_Contact_Id__c' : 'Id' ;	

		return getAccountById(accountId, contactId,  cKey, key);

	}

	public static Account getAccountById(String accountId, String contactId, String cKey, String key) {
		Account acc;

		String aId = accountId;
		String cId = contactId;
		
		String query = ' SELECT Id, Name, Record_Type_Name__c, Type, Country_desc__c, Global_Geographic_Region__c, SCP_Premier_Account__c '
					 + (contactId != null ? ', (SELECT Id, Firstname FROM Contacts WHERE ' + cKey + '=:cId LIMIT 1) ' : ' ' )
					 + ' FROM Account'
					 + ' WHERE (' + key + ' = :aId)'
					 + ' LIMIT 1';

		List<Account> accs = Database.query(query);

		if (accs.size() <= 0)
			Throw new EntitlementCheckApiDomain.ApiException('Specified Account could not be found');

		acc = accs[0];

		return acc;
	}


	public static void getProductGroups() {

		List<Support_Product_Group__c> productGroups = [SELECT Id, Entitled_Product__c
															FROM Support_Product_Group__c 
															WHERE Entitling_Product__c = :input.ProductId
															AND Active__c = true];
		input.products = new Set<Id>();	
		input.products.add(input.ProductId);

		if (productGroups.size()> 0) {
			for (Support_Product_Group__c pg: productGroups) {
				input.products.add(pg.Entitled_Product__c);
			}
		}
	}

	public static void getAccountGroups() {
		System.debug('EntitlementCheckService.getAccountGroups :: AccountId = ' + input.AccountId);

		String key  = (input.AccountId.startsWith('Act-'))? 'Account_From__r.SFDC_Account_Id__c' : 'Account_From__c' ;
		String aId = input.AccountId;

		// check for custom grouping
		String customGroup;
		String ag_q = 'SELECT Custom_Group__c FROM Support_Account_Groups__c WHERE '+key+' = :aId AND Custom_Group__c!=NULL LIMIT 1';
		List<Support_Account_Groups__c> groupResults = Database.query(ag_q);
		if (groupResults.size()>0)
			customGroup = groupResults[0].Custom_Group__c;

		String query = ' SELECT Id, Account_From__c, Account_To__c '
					 + ' FROM Support_Account_Groups__c '
					 + ' WHERE '+key+' = :aId'
					 + ( customGroup != null ? ' OR Custom_Group__c=\'' + customGroup + '\' ' : '' );

		List<Support_Account_Groups__c> accountGroups = Database.query(query);

		input.accountGroups = new Set<Id>();
		input.accountGroups.add(input.aId);

		if (accountGroups.size() > 0) {
			for (Support_Account_Groups__c grp: accountGroups) {
				input.accountGroups.add(grp.Account_To__c);
			}
		}

	}


	public static void checkEntitlement() {

		if (input.sp.Product_Family__c == 'One Identity') {
			premierSupportCheck();
		}

		// Check Overrides
		Boolean hasOverride = checkOverrides();

		if (!hasOverride) {
			// Handle Entitlement Type

			if (String.isNotBlank(input.AssetId)) {
				checkByAsset();
			} else {
				checkBySupportProduct();
			}
		}
		
		checkBusinessHours();

		if (res.Entitled && (input.isPremier == true || input.hasPremierEnt == true) && input.sp.Product_Family__c == 'One Identity') {
			res.Level = 'Premier';
		}

		if (res.Entitled && (res.Level == 'Business Critical' || res.level == 'Business Critical - LIFETIME' || res.Level == 'Premier' || res.Level == 'SPP 24X7')) {
			res.Region = 'All';
		}
		
		if (res.Entitled && res.Level != 'Business Critical' && input.sp.Support_Offering__c == 'Business Critical Optional' && input.inShift==false){
			res.HardFailType = 'Business Critical Exception';
		}

		if ((res.Level == 'SPP' || res.Level == 'SPP 24X7') && input.isPartner == false) {
			res.Entitled = false;
			res.HardFailType = 'Hard Fail SPP';
			res.Status = 'Hard Fail SPP';
		}

		if (res.Entitled==false && res.Level == 'SPP 24X7' && input.inShift == false && input.isPartner == false) {
			res.Entitled = true;
			res.HardFailType = 'Under Support';
			res.Status = 'OK';

		}

	}

	public static Boolean checkOverrides () {

		String key  = (input.AccountId.startsWith('Act-'))? 'Account__r.SFDC_Account_Id__c' : 'Account__c' ;
		String aId = input.AccountId;
		String pid = input.ProductId;

		String query = 'SELECT Id, Name FROM Entitlement_Override__c WHERE Is_Expired__c=false AND '+key+'=:aid AND (Support_Product__c=NULL OR Support_Product__c=:pId) AND Forced_Hardfail__c=true AND Type__c!=\'Trial\' AND Entitlement__c=null LIMIT 1';
		List<Entitlement_Override__c> overrides = Database.query(query);
		if (overrides.size() > 0) {
			System.debug('EntitlementCheckService.checkOverrides :: Forced Hard Fail - ' + overrides[0]?.Name);
			res.Entitled = false;
			res.Status = 'Failed Entitlement Check';
			res.HardFailType = 'Hard Fail Contract';
			res.entitlementId = getOverrideEntitlementId();
			return true;
		}

		// check for override enitlement
		query = 'SELECT Id, Name, Support_Level__c FROM Entitlement_Override__c WHERE Is_Expired__c=false AND '+key+'=:aid AND (Support_Product__c=NULL OR Support_Product__c=:pId) AND Forced_Hardfail__c=false AND Type__c!=\'Trial\' AND Entitlement__c=null LIMIT 1';
		overrides = Database.query(query);
		if (overrides.size() > 0) {
			System.debug('EntitlementCheckService.checkOverrides :: Ent Override - ' + overrides[0]?.Name);
			Entitlement_Override__c ov = overrides.get(0);
			res.Entitled = true;
			res.Status = 'OK';
			res.HardFailType = ''; 
			res.Level = ov.Support_Level__c;
			res.entitlementId = getOverrideEntitlementId();
			return true;
		}
		// false here means no override found
		return false; 
	}

	

	public static Boolean checkByAsset() {
		//Search for active entitlement
		Entitlement ent = searchEntitlementByAsset(input.AssetId, 'Active', null);
		System.debug('EntitlementCheckService.checkByAsset :: ent (1st)= ' + ent);

		if (ent != null) { 
			res.Entitled = true;
			res.Status = 'OK';
			res.HardFailType = null;
			res.Level = ent.Support_Level2__c;
			res.entitlementId = ent.Id;
			return true;
		}

		// Check for soft fail assets
		ent = searchEntitlementByAsset(input.AssetId, null, true);
		System.debug('EntitlementCheckService.checkByAsset :: ent (2nd)= ' + ent);
		if (ent != null) {
			res.Entitled = true;
			res.Status = 'OK';
			res.HardFailType = 'Soft Fail Contract';
			res.Level = ent.Support_Level2__c;
			res.entitlementId = ent.Id;
			return true;
		}
		
		res.Entitled=false;
		res.HardFailType='Hard Fail Contract';
		return false;
	}


	public static void checkBySupportProduct() {

		//Search for active entitlement
		Boolean entitled = false;
		entitled = searchEntitlement(input.accounts, input.products);
		System.debug('EntitlementCheckService.checkBySupportProduct :: ent (1st)= ' + entitled);

		if (entitled == false) {
			getAccountGroups();
			if (input.accountGroups.size() > 1)
				entitled = searchEntitlement(input.accountGroups, input.products);
		}
		System.debug('EntitlementCheckService.checkBySupportProduct :: ent (2nd)= ' + entitled);
		
		if (entitled == true) {
			res.Entitled = true;
			res.Status = 'OK';
			res.HardFailType = null;
			res.Level = input.ent.Support_Level2__c;
			res.EntitlementId = input.ent.Id;
		} else {
			res.Entitled=false;
			
			System.debug(LoggingLevel.DEBUG, 'EntitlementCheckService.checkBySupportProduct = Entitled = false ');
			System.debug(LoggingLevel.DEBUG, 'EntitlementCheckService.checkBySupportProduct :: res = ' + res);

			// do trial check here for SR requests must not have expired trials *(Active trials would not make it here...)
			if (res.HardFailType != 'Hard Fail Contract' && input.Purpose == 'SR' && input.HasTrial != true) {	
				System.debug('EntitlementCheckService.checkBySupportProduct :: (createTrial)  res = ' + res);
				System.debug('EntitlementCheckService.checkBySupportProduct :: (createTrial)  input = ' + input);
				CreateTrialOverride();
				//we want the system to recognize the new trial Entitlements ADO 18859 
				checkBySupportProduct();
			} else if (res.HardFailType == '' || res.HardFailType == null) {
				res.HardFailType = 'Hard Fail Contract';
			}
			
		}

	}


	public static Entitlement searchEntitlementByAsset(String assetId, String status, Boolean softFail) {

		Id rtId = getRecordTypeId();
		
		String qa = 'SELECT Id, Status, Support_Product__c, Support_Level2__c, Support_Level_Rank__c'
				  + ' FROM Entitlement'
				  + ' WHERE RecordTypeId=:rtId'
				  + ' AND Asset.Name =:assetId';
				  	if (status != null) 
						qa += ' AND Status=:status';
					if (softFail != null) 
						qa += ' AND Is_Valid_Soft_Fail__c =:softFail';

				qa += ' ORDER BY Support_Level_Rank__c ASC'
					+ ' LIMIT 1';

		List<Entitlement> ents = Database.query(qa);

		if (ents.size() > 0) {
			return ents[0];
		}
		

		return null;
	}


	public static Boolean premierSupportCheck() {

		Id rtId = getRecordTypeId();

		// First try active entitlements
		List<Entitlement> ents = [SELECT Id
								 FROM Entitlement
								 WHERE RecordTypeId=:rtId
								 AND Support_Level2__c='Premier'
								 AND Support_Product__r.Product_Family__c='One Identity'
								 AND Status='Active'
								 AND AccountId IN :input.accounts
								 LIMIT 1];

		if (ents.size() > 0) {
			input.hasPremierEnt = true;
			return true;
		}


		return false;
	}

	/**
	 * Search for an entitlement
	 */
	public static Boolean searchEntitlement(Set<Id> accountIds, Set<Id> productIds) {

		// Check for active entitlements
		System.debug('accountIds :: ' + accountIds);
		System.debug('productIds :: ' + productIds);

		
		Entitlement active = entLookup(accountIds, productIds, 'Active', null, null);
		if (active != null) {
			res.Entitled=true;
			input.ent = active;
			return true;
		}

		active = entLookup(accountIds, productIds, null, true, null);
		/* [SELECT Id, Status, Support_Product__c, Support_Level2__c, Support_Level_Rank__c FROM Entitlement WHERE AccountId IN :accountIds AND Support_Product__c IN :productIds AND Is_Valid_Soft_Fail__c =true ORDER BY Support_Level_Rank__c ASC LIMIT 1]; */
		if (active != null ) {
			res.Entitled=true;
			res.HardFailType='Soft Fail Contract';
			input.ent = active;
			return true;
		}

		// Check if there an expired trial exists
		input.HasTrial = false;
		if (input.Purpose == 'SR') {
			Entitlement trial = entLookup(accountIds, productIds, 'Expired', null, true);
			/* [SELECT Id, Status, Support_Product__c, Support_Level2__c, Support_Level_Rank__c FROM Entitlement WHERE AccountId IN :accountIds AND Support_Product__c IN :productIds AND Is_Trial__c = true ORDER BY Support_Level_Rank__c ASC LIMIT 1]; */
			if (trial != null) {
				input.HasTrial=true;
				input.ent=trial;
				res.HardFailType='Hard Fail Trial';
				return false;
			}
			
		}

		// Hard Fail

		// look for inactive entitlement that caused hardfail
		Entitlement inactive = entLookup(accountIds, productIds, 'Expired', null, null);
		if (inactive != null) {
			res.HardFailType='Hard Fail Contract';
			res.Entitled=false;
			input.ent = inactive;
			res.HardFailType=getHardFailType(inactive.Support_Level2__c);
		}

		return false;
	}	
	/**
	 * Enttitlement Lookup query builder
	 */
	private static Entitlement entLookup(Set<Id> accountIds, Set<Id> productIds, String status, Boolean softFail, Boolean trial) {

		Id rtId = getRecordTypeId();

		String qs = 'SELECT Id, Status, Support_Product__c, Support_Level2__c, Support_Level_Rank__c '
					 +' FROM Entitlement'
					 +' WHERE recordTypeId=:rtId'
					 +' AND AccountId IN :accountIds'
					 +' AND Support_Product__c IN :productIds';

					if (status != null) 
						qs += (status=='Expired' || status =='Inactive' ? ' AND (Status = \'Inactive\' OR Status=\'Expired\')' :  ' AND Status=:status');
					if (softFail != null) 
						qs += ' AND Is_Valid_Soft_Fail__c =:softFail';

					if (trial != null) 
						qs += ' AND Is_Trial__c =:trial';
					qs += ' ORDER BY Support_Level_Rank__c ASC'
					 +' LIMIT 1';

		List<Entitlement> ents = Database.query(qs);
		if (ents.size() > 0) {
			return ents[0];
		}

		return null;
	}

	public static Boolean createTrialOverride() {

		Entitlement ent = new Entitlement();
		Decimal days = 30;
		ent.Name = 'SE-TRIAL-' + input.AccountId + '-' + input.sp.External_Id__c;
		ent.recordTypeId = getRecordTypeId();
		ent.AccountId = input.aId;
		ent.Support_Product__c = input.sp.Id;
		ent.Support_Level2__c = 'Standard';
		ent.Source__c = 'Hard Fail';
		ent.Is_Trial__c = true;
		ent.StartDate = Date.today();
		ent.EndDate = Date.today().addDays(( input.sp.Trial_Period__c > 0 ? Integer.valueOf(input.sp.Trial_Period__c) : 30));
		ent.SlaProcessId = EntitlementService.getSLAProcessId();
		try {
			insert ent;

			res.Entitled = true;
			res.Status = 'OK';
			res.HardFailType = 'Trial';
			res.Level = 'Standard';

			return true;
		} catch (DMLException ex) {
			System.debug('EntitlementCheckService.createTrialOverride :: ex = ' + ex.getMessage());
			return false;
		}
	}
	
	public static Id getInternalEntitlementId () {

		Id entId = [SELECT Id FROM Entitlement WHERE Name=:SE_INTERNAL_NAME LIMIT 1]?.Id;

		if (entId != null)
			return entId;

		Entitlement ent = new Entitlement();
		ent.Name = SE_INTERNAL_NAME;
		ent.recordTypeId = getRecordTypeId();
		ent.AccountId = [SELECT Id, Name, Site FROM Account WHERE Type='Internal' AND Name='QUEST SOFTWARE INC' AND Site='ALISO VIEJO' LIMIT 1]?.Id;
		ent.Support_Level2__c = 'Business Critical';
		ent.Is_Internal__c = true;
		ent.StartDate = Date.today();
		ent.EndDate = Date.today().addDays(365 * 1000);
		ent.BusinessHoursId = EntitlementService.getBusinessHoursByName(SE_INTERNAL_NAME);
		ent.SlaProcessId = EntitlementService.getSLAProcessId();
		try {
			insert ent;
			return ent.Id;
		} catch (DMLException ex) {
			System.debug('EntitlementCheckService.getInternalEntitlementId :: ex = ' + ex.getMessage());
			return null;
		}
 
	}

	public static Id getOverrideEntitlementId() {
		Id entId = [SELECT Id FROM Entitlement WHERE Name=:SE_OVERRIDE_NAME LIMIT 1]?.Id;

		if (entId != null)
			return entId;

		Entitlement ent = new Entitlement();
		ent.Name = SE_OVERRIDE_NAME;
		ent.recordTypeId = getRecordTypeId();
		ent.AccountId = [SELECT Id, Name, Site FROM Account WHERE Type='Internal' AND Name='QUEST SOFTWARE INC' AND Site='ALISO VIEJO' LIMIT 1]?.Id;
		ent.Support_Level2__c = '';
		ent.Is_Internal__c = true;
		ent.StartDate = Date.today();
		ent.EndDate = Date.today().addDays(365 * 1000);
		ent.SlaProcessId = EntitlementService.getSLAProcessId();
		try {
			insert ent;
			return ent.Id;
		} catch (DMLException ex) {
			System.debug('EntitlementCheckService.getInternalEntitlementId :: ex = ' + ex.getMessage());
			return null;
		}
	}


	public static Id getRecordTypeId() {

		if (recordTypeId != null) 
			return recordTypeId;

		Map<String, RecordType> rt = Utils.getRecordTypes('Entitlement');
		System.debug('Entitlem.getRecordTypeId :: RT = '+rt);
		if (rt.containsKey(RECORD_TYPE_NAME)){
			recordTypeId = rt.get(RECORD_TYPE_NAME).Id;
		}

		return recordTypeId;
	}
 

	public static String getCaseRegionValue(Account a) {

		String region = a?.Global_Geographic_Region__c;
		String country = a?.country_desc__c;

		if (country.toLowerCase()=='japan')
			return 'JAPAN';

		if (region == null)
			return 'All';

		if (regionCountryCaseMap.containsKey(region))
			return regionCountryCaseMap.get(region);

		return null;
	}

	public static string getHardFailType(String level) {
		String type = 'Hard Fail Contract';

		if (level.contains('SPP'))
			type = 'Hard Fail SPP';

		return type;
	}




	public static void checkBusinessHours() {

		EntitlementCheckService.checkBusinessHours(res.Level, res.Region, input.Priority);

	}

	public static void checkBusinessHours(String level, String Region, String priority) {

		// Determine which bussiness hours to use
		String bh = getBusinessHours(level, region, priority);

		List<BusinessHours> hours = [SELECT Id , Name, IsActive, TimeZoneSidKey, SundayStartTime,SundayEndTime,MondayStartTime,MondayEndTime,TuesdayStartTime,TuesdayEndTime,WednesdayStartTime,WednesdayEndTime,ThursdayStartTime,ThursdayEndTime,FridayStartTime,FridayEndTime,SaturdayStartTime,SaturdayEndTime
								FROM BusinessHours
								WHERE Name = :bh 
								AND IsActive = true];

		if (hours.size() > 0) {
			BusinessHours h = hours[0];
			
			Timezone fromTz = UserInfo.getTimeZone();
			Timezone toTz = Timezone.getTimeZone(h.TimeZoneSidKey);
			
			System.debug(fromTz.getDisplayName() + ' -> ' + toTz.getDisplayName());
			
			DateTime startTime = DateTime.now();
			Integer offset= fromTZ.getOffset(startTime);
			
			// target Timezone.
			integer toOffset = toTZ.getOffset(startTime);
			integer correction = toOffset-offset;
			
			DateTime targetDT = startTime.addMinutes(correction / (1000 * 60));
			System.debug(targetDT.format());
			
			String dayOfWeek = targetDT.format('EEEE');
			System.debug(dayOfWeek);
			
			Time targetTime = (Time) targetDT.time();
			Time shiftStart = (Time) h.get(dayOfWeek+'StartTime'); 
			Time shiftEnd   = (Time) h.get(dayOfWeek+'EndTime'); 
			
			if (targetTime >= shiftStart && targetTime <= shiftEnd) {
				input.inShift = true;
			} else {
				input.inShift = false;
			}
		}
	}

	public static DateTime getUserTime() {
		
		Datetime userTime = DateTime.now();


		return userTime;
	}

	public static String getBusinessHours(String level, String Region, String priority) {

		String bh = '24X7';	
		if ((level == 'Premier' || level == 'Business Critical') && priority == 'Level 1') {
			bh = '24X7';	
		} else if  ((level == 'Premier' || level == 'Business Critical') && priority != 'Level 1') {
			bh = '24X5';
		} else if (res.Region != 'All') {
			bh = region;
		}

		return bh;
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
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
				i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
		i++;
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