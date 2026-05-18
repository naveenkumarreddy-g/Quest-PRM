//*********************************************************************************** 
//
// AccountRollup_Batch / ComplianceRollup_Batch
//
// Desciption:
// This class was created by InSitu Software to perform various rollup calculations for Quest Software. The purpose of the class is to provide a schedulable
// Apex Job routine to provide 'Rollup' calculations of values on the Account object, including roll-ups from related Cases, Contacts, Assets, 
// and Opportunities. The routine will summarize the values for the Ultimate Parent Account and all the child accounts 
// within the account family and put the total value in the designated field for each parent account in the hierarchy.
// FOR EXCLUSIVE USE BY Quest Software ONLY
//
//	Test Class: AccountRollup_Batch_Test (97% on 2/7/2018)
//
// History:
// InSitu-TSH 01/10/2018 Original version.
// LDW 1/31/2018 Fixing multi-currency issue, need to use Opty_Amount__c (which is converted to USD) rather than Amount (which is any currency)
// 			 Renamed fields to show they're USD to avoid confusion
// 			 Removing "booked" fields since "Won" and "Booked" are essentially the same thing and should be combined
// 			 Splitting the "number of won/open" fields to 2 separate, one for Won and one for Open. Matches $$ fields change above.
//				 Moving rollup fields to a custom object "Account Rollup" since there are 55 fields and possibly more when DPK splits into 2 BU's.
//	LDW 7/2/18 DSG507819 - adding compliance audits
//	
// ***********************************************************************************

global with sharing class AccountRollup_Batch implements Database.Batchable<sObject>
{
	public class RollupException extends Exception {}

	///////////////////////////////////////////////////
	// Constants
	///////////////////////////////////////////////////

	public static final Integer RU_DEFAULT_BATCHSIZE = 5;
	
	public static final String RUTYPE_RELATEDOBJS = 'RelatedRollup';
	public static final String RUTYPE_UP = 'UPRollup';
	public static final String RUTYPE_NOTINHIER = 'NotInHier';
	
	public static final String BU_IM = 'IM';
	public static final String BU_PM = 'PM';
	public static final String BU_DPK= 'DPK';
	public static final String BU_OI = 'OI';
	
	// LDW ITAD-760 exclude hidden records from rollups
	public static final String HIDDEN_RECORDS = 'Hidden Record';
	
	///////////////////////////////////////////////////
	// Member variables
	///////////////////////////////////////////////////
 
	global integer m_iLimit = 0; // Need this to limit the amount of processing for unit test purposes.
	global String m_strType = null; // RelatedObjs, UPRollup or NotInHier
	global integer m_iBatchSize = 0; // Number of records to process per batch. If null, then use default values from NumberSetting (Custom Setting)
	global Boolean m_bFull = false; // If true, chain all 3 batch types. If false, just run specified batch type
	global boolean m_bOnlyUnprocessed = false;	//If true, only does accounts that haven't yet been processed to create a rollup object (LDW)
	global string m_sWhere = null;	// LDW 7/6/18
	
	// Default batch sizes for each type of process are stored in custom setting (NumberSetting) fields.
	global static Map<String, String> m_mapTypeToSettingName = new Map<String, String>{RUTYPE_RELATEDOBJS => 'RollupRelatedObjs_BatchSize',
																						 RUTYPE_UP => 'RollupAccounts_BatchSize',
																						 RUTYPE_NOTINHIER => 'RollupNotInHier_BatchSize'};
	
	private Map<ID, AccountTotals> m_mapIDtoAcctTotals = new Map<ID, AccountTotals>();
	private Map<ID, List<Account>> m_mapParentIDToAccounts = new Map<ID, List<Account>>();
	

	// Constructor
	global AccountRollup_Batch (integer iLimit, string strType, integer iBatchSize, Boolean bFull, boolean bUnprocessed)
	{
		m_iLimit = iLimit; 
		m_strType = strType;
		m_iBatchSize = iBatchSize; 
		m_bFull = bFull; 
		m_bOnlyUnprocessed = bUnprocessed;	//LDW
	}
	global AccountRollup_Batch (integer iLimit, string strType, integer iBatchSize, Boolean bFull, boolean bUnprocessed, string sWhere)
	{
		m_iLimit = iLimit; 
		m_strType = strType;
		m_iBatchSize = iBatchSize; 
		m_bFull = bFull; 
		m_bOnlyUnprocessed = bUnprocessed;	//LDW
		m_sWhere = sWhere;					//LDW
		system.debug('*** ldw in constructor setting where ' + m_sWhere);
	}
	
	//----------------------------------------------------------------------- 
	// runAccountRollupBatchFull
	//
	// This method is provided in order to initiate the batch job from any Apex code.
	// Standard default parameters used. All processes are run in succession.
	//
	// iLimit - determines the number of records to be processed.
	//----------------------------------------------------------------------- 

	global static ID runAccountRollupBatchFull(integer iLimit)
	{
		return runAccountRollupBatch(iLimit, RUTYPE_RELATEDOBJS, null, true, false, null);
	}

	//----------------------------------------------------------------------- 
	// runAccountRollupBatchUnprocessed - LDW
	//
	// This method is provided in order to initiate the batch job from any Apex code.
	// Standard default parameters used. All processes are run in succession.
	// This one is used to only grab the unprocessed ones (account rollup object is null)
	//
	// iLimit - determines the number of records to be processed.
	//----------------------------------------------------------------------- 

	global static ID runAccountRollupBatchUnprocessed(integer iLimit)
	{
		return runAccountRollupBatch(iLimit, RUTYPE_RELATEDOBJS, null, true, true, null);
	}

	//----------------------------------------------------------------------- 
	// runAccountRollupBatchSelect - LDW
	//
	// This method is provided in order to initiate the batch job from any Apex code.
	// Standard default parameters used. All processes are run in succession.
	// This one is used to only grab the unprocessed ones (account rollup object is null)
	//
	// iLimit - determines the number of records to be processed.
	//----------------------------------------------------------------------- 

	global static ID runAccountRollupBatchSelect(integer iLimit, List<Id> accountIds)
	{
		if (accountIds != null)
		{
			system.debug('*** ldw in runAccountRollupBatchSelect ' + accountIds);
			
			Set<Id> idSet = new Set<Id>();
			for(Account a : [select id, insitucah__ultimate_parent__c from account where recordtype.name != 'Hidden Record' and id in :accountIds and insitucah__ultimate_parent__c != null])
			{
				idSet.add(a.InSituCah__Ultimate_Parent__c);
			}
			
			//Clear list - save heap space
			accountIds.clear();
			
			system.debug('*** ldw set is ' + idSet);
			
			if (idSet.size() == 0)
			{
				system.debug('*** ldw no ultimate parent IDs to process.');
				return null;
			}
			else
			{
				String sWhere = '';
				for(Id i:idset) {
					if (sWhere != '') sWhere += ',';
					sWhere += '\'' + i + '\'';
				}
				
				//Clear list - save heap space
				idset.clear();
				
				sWhere = 'insitucah__ultimate_parent__c in (' + sWhere + ')';
				system.debug('*** ldw account query string is: ' + sWhere);
				
				return runAccountRollupBatch(iLimit, RUTYPE_RELATEDOBJS, null, true, false, sWhere);
			}
		} 
		else 
		{
			throw new RollupException('Account ID list is null');
		}
	} 

	//----------------------------------------------------------------------- 
	// runAccountRollupBatch
	//
	// This method is provided in order to initiate the batch job with customizable parameters.
	// It is specifically used when chaining the processes to run in succession. 
	//----------------------------------------------------------------------- 

	global static ID runAccountRollupBatch(integer iLimit, String strType, integer iBatchSize, Boolean bFull, boolean bUnprocessed, string sWhere)
	{
		Id idJob = null;
		
		// The calculation is going to be done in batch. Create an instance of the Apex Batch class and initiate the batch processing.
		AccountRollup_Batch batchARCalc = null;
		if (sWhere == null || sWhere == '')
		{
			system.debug('*** ldw no where clause');
			batchARCalc = new AccountRollup_Batch(iLimit, strType, iBatchSize, bFull, bUnprocessed);
		}
		else
		{
			system.debug('*** ldw in runAccountRollupBatch passing where clause: ' + sWhere);
			batchARCalc = new AccountRollup_Batch(iLimit, strType, iBatchSize, bFull, bUnprocessed, sWhere);
		}
		
		// If the Batch size is null, get the value from the custom setting: NumberSetting
		if (iBatchSize == null)
		{
			iBatchSize = RU_DEFAULT_BATCHSIZE;
			String strSettingName = AccountRollup_Batch.m_mapTypeToSettingName.get(strType);
			NumberSetting__c setting = CustomSettings.NumberSetting(strSettingName);
			if (setting != null && setting.ConfigNumber__c != null)
				iBatchSize = setting.ConfigNumber__c.intValue();
		}
		
		system.debug(Logginglevel.WARN, 'InSitu Debug: In runAccountRollupBatch. strType = ' + strType + ', iBatchSize = ' + iBatchSize);
			
		// The calculation is going to be done in batch. Create an instance of the Apex Batch class and
		// initiate the batch processing.
		idJob = database.executeBatch(batchARCalc, iBatchSize);
		system.debug(Logginglevel.WARN, 'InSitu Debug: Batch job successfully queued. ID = ' + idJob);
			
		return idJob;
	}
	
	//----------------------------------------------------------------------- 
	// runAccountRelatedObjRollup
	//
	// This method is provided in order to initiate the Rollup calc of related objects 
	// for all accounts in a given hierarchy
	//----------------------------------------------------------------------- 

	global static void runAccountRelatedObjRollup(ID idAccount)
	{
		// Make sure we have an account.
		if (idAccount != null)
		{
			// Query the current account to get the UP ID.
			// LDW ITAD-760 exclude hidden records from rollups
			List<Account> listAcct = [SELECT ID, InSituCah__Ultimate_Parent__c FROM Account WHERE ID = :idAccount and recordtype.name != :HIDDEN_RECORDS];
			if (listAcct.size() > 0 && listAcct[0].InSituCah__Ultimate_Parent__c != null)
			{
				// Get the UP Account Info.
				// LDW field rewrite
				// LDW ITAD-760 exclude hidden records from rollups
				// LDW 7/2/18 adding compliance
				List<Account> listAccounts = [SELECT id, Name, InSituCah__Ultimate_Parent__r.ID, 
											 	(select id, Num_Assets__c, Num_Contacts__c, Num_Open_Cases__c, Num_Compliance_Audits__c, 	Parent_Compliance_Audit__c,
													Num_Open_Opps__c, Amt_Open_Opps_USD__c, Num_Won_Opps__c, Amt_Won_Opps_USD__c, 
													Num_Open_Opps_DPK__c, Amt_Open_Opps_USD_DPK__c, Num_Won_Opps_DPK__c, Amt_Won_Opps_USD_DPK__c, 
													Num_Open_Opps_IM__c, Amt_Open_Opps_USD_IM__c, Num_Won_Opps_IM__c, Amt_Won_Opps_USD_IM__c, 
													Num_Open_Opps_OI__c, Amt_Open_Opps_USD_OI__c, Num_Won_Opps_OI__c, Amt_Won_Opps_USD_OI__c, 
													Num_Open_Opps_Other__c, Amt_Open_Opps_USD_Other__c, Num_Won_Opps_Other__c, Amt_Won_Opps_USD_Other__c, 
													Num_Open_Opps_PM__c, Amt_Open_Opps_USD_PM__c, Num_Won_Opps_PM__c, Amt_Won_Opps_USD_PM__c
												 from account_rollups__r)
											 FROM Account 
											 WHERE InSituCah__Ultimate_Parent__c = :listAcct[0].InSituCah__Ultimate_Parent__c and recordtype.name != :HIDDEN_RECORDS];
											 
				system.debug(Logginglevel.WARN, 'InSitu Debug: Number of accounts in hierarchy. ID = ' + listAccounts.size());
				if (listAccounts.size() > 0)
				{
					AccountRollup_Batch batchARCalc = new AccountRollup_Batch(0, null, null, false, false);
					batchARCalc.doRelatedRollup(listAccounts);
					
					//Release for heap??
					listAccounts.clear();
				} 
			}
		}
	}
	
	//----------------------------------------------------------------------- 
	// runAccountRollup
	//
	// This method is provided in order to initiate the Account Rollup calc for 
	// a specific account hierarchy.
	//----------------------------------------------------------------------- 

	global static void runAccountRollup(ID idAccount)
	{
		// Make sure we have an account.
		if (idAccount != null)
		{
			// Query the current account to get the UP ID.
			List<Account> listAcct = [SELECT ID, InSituCah__Ultimate_Parent__c FROM Account WHERE ID = :idAccount and recordtype.name != :HIDDEN_RECORDS];
			if (listAcct.size() > 0 && listAcct[0].InSituCah__Ultimate_Parent__c != null)
			{
				// Get the UP Account Info.
				// LDW field rewrite
				// LDW ITAD-760 exclude hidden records from rollups
				// LDW 7/2/18 Adding compliance
				// LDW 8/6/18 heap error - the first thing doUPParentRollup does is get the UP ID then requery accounts for all
				// 			 accounts in those hierarchies. So here, all I really need is the UP ID. Save heap space.
				/*List<Account> listUPAccount = [SELECT id, Name, InSituCah__Ultimate_Parent__r.ID, 
											 (select id, 	Aggregate_Num_Accounts__c, 
													Num_Assets__c, Aggregate_Num_Assets__c, 
													Num_Contacts__c, Aggregate_Num_Contacts__c, 
													Num_Compliance_Audits__c, Aggregate_Num_Compliance_Audits__c, 	Parent_Compliance_Audit__c,
													Num_Open_Cases__c, Aggregate_Num_Open_Cases__c, 
													Num_Open_Opps__c, Aggregate_Num_Open_Opps__c, 
													Num_Open_Opps_DPK__c, Aggregate_Num_Open_Opps_DPK__c, 
													Num_Open_Opps_IM__c, Aggregate_Num_Open_Opps_IM__c, 
													Num_Open_Opps_OI__c, Aggregate_Num_Open_Opps_OI__c, 
													Num_Open_Opps_Other__c, Aggregate_Num_Open_Opps_Other__c, 
													Num_Open_Opps_PM__c, Aggregate_Num_Open_Opps_PM__c, 
													Amt_Open_Opps_USD__c, Aggregate_Open_Opps_USD__c, 
													Amt_Open_Opps_USD_DPK__c, Aggregate_Open_Opps_USD_DPK__c, 
													Amt_Open_Opps_USD_IM__c, Aggregate_Open_Opps_USD_IM__c, 
													Amt_Open_Opps_USD_OI__c, Aggregate_Open_Opps_USD_OI__c, 
													Amt_Open_Opps_USD_Other__c, Aggregate_Open_Opps_USD_Other__c, 
													Amt_Open_Opps_USD_PM__c, Aggregate_Open_Opps_USD_PM__c, 
													Num_Won_Opps__c, Aggregate_Num_Won_Opps__c, 
													Num_Won_Opps_DPK__c, Aggregate_Num_Won_Opps_DPK__c, 
													Num_Won_Opps_IM__c, Aggregate_Num_Won_Opps_IM__c, 
													Num_Won_Opps_OI__c, Aggregate_Num_Won_Opps_OI__c, 
													Num_Won_Opps_Other__c, Aggregate_Num_Won_Opps_Other__c, 
													Num_Won_Opps_PM__c, Aggregate_Num_Won_Opps_PM__c, 
													Amt_Won_Opps_USD__c, Aggregate_Won_Opps_USD__c, 
													Amt_Won_Opps_USD_DPK__c, Aggregate_Won_Opps_USD_DPK__c, 
													Amt_Won_Opps_USD_IM__c, Aggregate_Won_Opps_USD_IM__c, 
													Amt_Won_Opps_USD_OI__c, Aggregate_Won_Opps_USD_OI__c, 
													Amt_Won_Opps_USD_Other__c, Aggregate_Won_Opps_USD_Other__c, 
													Amt_Won_Opps_USD_PM__c, Aggregate_Won_Opps_USD_PM__c
												 from account_rollups__r)
											 FROM Account 
											 WHERE InSituCah__Ultimate_Parent__c = :listAcct[0].InSituCah__Ultimate_Parent__c AND ParentID = null and recordtype.name != :HIDDEN_RECORDS];
				*/
				List<Account> listUPAccount = [SELECT id, Name, InSituCah__Ultimate_Parent__r.ID
											 FROM Account 
											 WHERE InSituCah__Ultimate_Parent__c = :listAcct[0].InSituCah__Ultimate_Parent__c AND ParentID = null and recordtype.name != :HIDDEN_RECORDS];
				
				if (listUPAccount.size() > 0)
				{
					AccountRollup_Batch batchARCalc = new AccountRollup_Batch(0, null, null, false, false);
					batchARCalc.doUPParentRollup(listUPAccount);
					
					//Release for heap??
					listUPAccount.clear();
				} 
			}
		}
	}

	global Database.QueryLocator start(Database.BatchableContext BC)
	{
	 // Query String that drives the batch process - Find all Top Level accounts.
		String sQuery;

		if (m_strType == RUTYPE_RELATEDOBJS)
		{
			// Query all Accounts that are in a hierarchy
			// LDW field rewrite - this requeries for the entire account + rollups anyway so why not just get the IDs here? 
			// 	I'm getting a timeout error trying to run the full batch job.
			// LDW ITAD-760 exclude hidden records from rollups
			sQuery = 'SELECT id, Name, Site, InSituCah__Ultimate_Parent__r.ID ' +
					 ' FROM Account WHERE InSituCah__Ultimate_Parent__c != null and recordtype.name != :HIDDEN_RECORDS';
			
			//LDW are we just doing unprocessed ones?
			if (m_bOnlyUnprocessed)
			{
				sQuery += ' and Number_of_Account_Rollups__c = 0 ';
			}

			//LDW compliance needs to process more than one at a time
			if (m_sWhere != null)
			{
				sQuery += ' and ' + m_sWhere;
			}
			
			system.debug('*** ldw query locator relatedobjs: ' + sQuery);
			
		}
		else if (m_strType == RUTYPE_UP)
		{
			// Query all ultimate parent records
			// LDW removing booked
			// LDW ITAD-760 exclude hidden records from rollups
			// LDW 7/2/18 Adding compliance
			sQuery = 'SELECT id, Name, Site, InSituCah__Ultimate_Parent__r.ID, ' +
					 ' (select id, 	Aggregate_Num_Accounts__c, ' +
					 ' Num_Assets__c, Aggregate_Num_Assets__c, ' +
					 ' Num_Contacts__c, Aggregate_Num_Contacts__c, ' +
					 ' Num_Compliance_Audits__c, Aggregate_Num_Compliance_Audits__c, Parent_Compliance_Audit__c, ' +
					 ' Num_Open_Cases__c, Aggregate_Num_Open_Cases__c, ' +
					 ' Num_Open_Opps__c, Aggregate_Num_Open_Opps__c, ' +
					 ' Num_Open_Opps_DPK__c, Aggregate_Num_Open_Opps_DPK__c, ' +
					 ' Num_Open_Opps_IM__c, Aggregate_Num_Open_Opps_IM__c, ' +
					 ' Num_Open_Opps_OI__c, Aggregate_Num_Open_Opps_OI__c, ' +
					 ' Num_Open_Opps_Other__c, Aggregate_Num_Open_Opps_Other__c, ' +
					 ' Num_Open_Opps_PM__c, Aggregate_Num_Open_Opps_PM__c, ' +
					 ' Amt_Open_Opps_USD__c, Aggregate_Open_Opps_USD__c, ' +
					 ' Amt_Open_Opps_USD_DPK__c, Aggregate_Open_Opps_USD_DPK__c, ' +
					 ' Amt_Open_Opps_USD_IM__c, Aggregate_Open_Opps_USD_IM__c, ' +
					 ' Amt_Open_Opps_USD_OI__c, Aggregate_Open_Opps_USD_OI__c, ' +
					 ' Amt_Open_Opps_USD_Other__c, Aggregate_Open_Opps_USD_Other__c, ' +
					 ' Amt_Open_Opps_USD_PM__c, Aggregate_Open_Opps_USD_PM__c, ' +
					 ' Num_Won_Opps__c, Aggregate_Num_Won_Opps__c, ' +
					 ' Num_Won_Opps_DPK__c, Aggregate_Num_Won_Opps_DPK__c, ' +
					 ' Num_Won_Opps_IM__c, Aggregate_Num_Won_Opps_IM__c, ' +
					 ' Num_Won_Opps_OI__c, Aggregate_Num_Won_Opps_OI__c, ' +
					 ' Num_Won_Opps_Other__c, Aggregate_Num_Won_Opps_Other__c, ' +
					 ' Num_Won_Opps_PM__c, Aggregate_Num_Won_Opps_PM__c, ' +
					 ' Amt_Won_Opps_USD__c, Aggregate_Won_Opps_USD__c, ' +
					 ' Amt_Won_Opps_USD_DPK__c, Aggregate_Won_Opps_USD_DPK__c, ' +
					 ' Amt_Won_Opps_USD_IM__c, Aggregate_Won_Opps_USD_IM__c, ' +
					 ' Amt_Won_Opps_USD_OI__c, Aggregate_Won_Opps_USD_OI__c, ' +
					 ' Amt_Won_Opps_USD_Other__c, Aggregate_Won_Opps_USD_Other__c, ' +
					 ' Amt_Won_Opps_USD_PM__c, Aggregate_Won_Opps_USD_PM__c ' +
					 ' from account_rollups__r) ' +
					 ' FROM Account WHERE InSituCah__Ultimate_Parent__c != null AND ParentID = null and recordtype.name != :HIDDEN_RECORDS';

			//LDW compliance needs to process more than one at a time
			if (m_sWhere != null)
			{
				sQuery += ' and ' + m_sWhere;
			}
		 
			system.debug('*** ldw query locator up: ' + sQuery);
			
		}
		else if (m_strType == RUTYPE_NOTINHIER)
		{
			// Query for any account that is not in a hierarchy and has a value in any of the Parent Total fields. 
			// LDW field rewrite
			// LDW ITAD-760 exclude hidden records from rollups
			// LDW 7/2/18 Adding compliance
			sQuery = 'SELECT id, Name, InSituCah__Ultimate_Parent__r.ID, Number_of_Account_Rollups__c, ' +
					 ' (select id, Aggregate_Num_Accounts__c, ' +
						 ' Aggregate_Num_Assets__c, ' +
						 ' Aggregate_Num_Contacts__c, ' +
						 ' Aggregate_Num_Compliance_Audits__c, Parent_Compliance_Audit__c, ' +
						 ' Aggregate_Num_Open_Cases__c, ' +
						 ' Aggregate_Num_Open_Opps__c, ' +
						 ' Aggregate_Num_Open_Opps_DPK__c, ' +
						 ' Aggregate_Num_Open_Opps_IM__c, ' +
						 ' Aggregate_Num_Open_Opps_OI__c, ' +
						 ' Aggregate_Num_Open_Opps_Other__c, ' +
						 ' Aggregate_Num_Open_Opps_PM__c, ' +
						 ' Aggregate_Num_Won_Opps__c, ' +
						 ' Aggregate_Num_Won_Opps_DPK__c, ' +
						 ' Aggregate_Num_Won_Opps_IM__c, ' +
						 ' Aggregate_Num_Won_Opps_OI__c, ' +
						 ' Aggregate_Num_Won_Opps_Other__c, ' +
						 ' Aggregate_Num_Won_Opps_PM__c, ' +
						 ' Aggregate_Open_Opps_USD__c, ' +
						 ' Aggregate_Open_Opps_USD_DPK__c, ' +
						 ' Aggregate_Open_Opps_USD_IM__c, ' +
						 ' Aggregate_Open_Opps_USD_OI__c, ' +
						 ' Aggregate_Open_Opps_USD_Other__c, ' +
						 ' Aggregate_Open_Opps_USD_PM__c, ' +
						 ' Aggregate_Won_Opps_USD__c, ' +
						 ' Aggregate_Won_Opps_USD_DPK__c, ' +
						 ' Aggregate_Won_Opps_USD_IM__c, ' +
						 ' Aggregate_Won_Opps_USD_OI__c, ' +
						 ' Aggregate_Won_Opps_USD_Other__c, ' +
						 ' Aggregate_Won_Opps_USD_PM__c ' +
						 'from account_rollups__r) ' +
					 ' FROM Account WHERE InSituCah__Ultimate_Parent__c = null ' +
						 ' AND Number_of_Account_Rollups__c > 0 ' +
						 ' and recordtype.name != :HIDDEN_RECORDS ';

			system.debug('*** ldw query locator notinhier: ' + sQuery);
		}
			
		if (m_iLimit > 0)
			sQuery += ' LIMIT ' + m_iLimit;
		
		
		return Database.getQueryLocator(sQuery );
		
	}

	global void execute(Database.BatchableContext BC, sObject[] listObjects)
	{
		if (m_strType == RUTYPE_RELATEDOBJS)
			doRelatedRollup(listObjects);
		else if (m_strType == RUTYPE_UP)
			doUPParentRollup(listObjects);
		else if (m_strType == RUTYPE_NOTINHIER)
			doNotInHier(listObjects);
	}
	
	private integer createRollupObjects(List<Account> lstAccts)
	{
		List<Account_Rollup__c> toInsert = new List<Account_Rollup__c>();
		for (Account a : lstAccts)
		{
			if (a.account_rollups__r == null || a.account_rollups__r.size() == 0)
			{
				system.debug(Logginglevel.WARN, 'InSitu Debug: account ' + a.id + ' doesnt have a rollup object. Creating one.');
				toInsert.add(new Account_Rollup__c(account__c = a.id));
			}
		} 
		
		if (toInsert.size() > 0)
		{
			system.debug(Logginglevel.WARN, 'InSitu Debug: inserting ' + toInsert.size() + ' rolllup object(s).');
			
			//Create rollup records
			insert toInsert;

			//Return count 
			return toInsert.size();
		}
		else
		{
			system.debug(loggingLevel.Warn, 'Insitu Debug: no rollup objects to add');
			return 0;
		}
	}
	
	private void doRelatedRollup(sObject[] listObjects)
	{
		system.debug(Logginglevel.WARN, 'InSitu Debug: In doRelatedRollup() - listObjects.size() = ' + listObjects.size());
		
		// Build set of Account Ids for records that will be aggregated.
		List<Account> listAccts = (List<Account>)listObjects;
		Set<ID> setAcctIds = new Set<ID>();
		for (Account acct : listAccts)
		{
			setAcctIds.add(acct.ID);
		}

		//Release for heap?
		listObjects.clear();
		
		// Do the aggregates first then the rollups
		// Use separate aggregate queries to do all the totaling.
		
		// ------------------------------------------------------------------
		// Assets (COUNT)
		// ------------------------------------------------------------------

		//LDW ITAD-760 exclude hidden records from rollups
		/*AggregateResult[] groupedResults = 
			[SELECT AccountID idAcct,
					COUNT(ID) Total_Count
			 FROM Asset
			 WHERE AccountID in :setAcctIds and account.recordtype.name != :HIDDEN_RECORDS
			 GROUP BY AccountID ];*/
			 
		// Put the results in a map for lookup purposes.
		Map<ID, AggregateResult> mapId2AssetCnt = new Map<ID,AggregateResult>();
		for (AggregateResult ar : [SELECT AccountID idAcct,
										COUNT(ID) Total_Count
								 FROM Asset
								 WHERE AccountID in :setAcctIds and account.recordtype.name != :HIDDEN_RECORDS
								 GROUP BY AccountID ]) 
		{
			mapId2AssetCnt.put((ID)ar.get('idAcct'), ar);
		}

		// ------------------------------------------------------------------
		// Compliance Audit (COUNT)
		// 
		// LDW 7/2/18 Adding compliance - valid Project Phase: Nominated, Identify, Discover, Evaluate, Create, Negotiate (stored as custom setting in case they change values)
		// LDW 3/7/19 ITSM-556272 exclude compliance moratorium records
		// LDW 3/1/21 CRMEHMT-223 replacing list of active phases with a formula field
		// ------------------------------------------------------------------
		
		// Put the results in a map for lookup purposes.
		Map<ID, AggregateResult> mapId2ComplianceCnt = new Map<ID,AggregateResult>();
		for (AggregateResult ar : [SELECT Account__c idAcct,
										COUNT(ID) Total_Count
								 FROM Compliance__c
								 WHERE Project_Phase_Active__c = true
								 and Account__c in :setAcctIds and Account__r.recordtype.name != :HIDDEN_RECORDS
									and recordtype.developername = 'Compliance_Audit'	//LDW
								 GROUP BY Account__c ]) 
		{
			mapId2ComplianceCnt.put((ID)ar.get('idAcct'), ar);
		} 
		
		// ------------------------------------------------------------------
		// Contact (COUNT)
		// ------------------------------------------------------------------

		// LDW ITAD-760 exclude hidden records from rollups
		/*groupedResults = 
			[SELECT AccountID idAcct,
					COUNT(ID) Total_Count
			 FROM Contact
			 WHERE AccountID in :setAcctIds and recordtype.name != :HIDDEN_RECORDS and account.recordtype.name != :HIDDEN_RECORDS
			 GROUP BY AccountID ];*/
			 
		// Put the results in a map for lookup purposes.
		Map<ID, AggregateResult> mapId2ContactCnt = new Map<ID,AggregateResult>();
		for (AggregateResult ar : [SELECT AccountID idAcct,
										COUNT(ID) Total_Count
								 FROM Contact
								 WHERE AccountID in :setAcctIds and recordtype.name != :HIDDEN_RECORDS and account.recordtype.name != :HIDDEN_RECORDS
								 GROUP BY AccountID ]) 
		{
			mapId2ContactCnt.put((ID)ar.get('idAcct'), ar);
		}

		// ------------------------------------------------------------------
		// Open Cases (COUNT)
		// ------------------------------------------------------------------

		// LDW ITAD-760 exclude hidden records from rollups
		/*groupedResults = 
			[SELECT AccountID idAcct,
					COUNT(ID) Total_Count
			 FROM Case
			 WHERE AccountID in :setAcctIds AND
				 IsClosed = false AND
				 recordtype.name != :HIDDEN_RECORDS and account.recordtype.name != :HIDDEN_RECORDS
			 GROUP BY AccountID ];*/
			 
		// Put the results in a map for lookup purposes.
		Map<ID, AggregateResult> mapId2OpenCaseCnt = new Map<ID,AggregateResult>();
		for (AggregateResult ar : [SELECT AccountID idAcct,
											COUNT(ID) Total_Count
									 FROM Case
									 WHERE AccountID in :setAcctIds AND
										 IsClosed = false AND
										 recordtype.name != :HIDDEN_RECORDS and account.recordtype.name != :HIDDEN_RECORDS
									 GROUP BY AccountID ]) 
		{
			mapId2OpenCaseCnt.put((ID)ar.get('idAcct'), ar);
		}
		
		// ------------------------------------------------------------------
		// Opportunity - don't use aggregate query(ies). More efficient to query all Open or Won Opps and
		// manually calc. Otherwise too many queries would be needed for the various criteria
		// LDW 1/30/18 per Raj use Opty_Amount__c since it's converted to USD, can't total Amount which is multi currency
		// LDW ITAD-760 exclude hidden records from rollups
		// ------------------------------------------------------------------
		Map<ID, List<Opportunity>> mapID2ListOpps = new Map<ID, List<Opportunity>>();
		/*List<Opportunity> listOpps = [SELECT ID, AccountId, StageName, BU_Codes__c, IsWon, IsClosed, Opty_Amount__c
									 FROM Opportunity 
									 WHERE AccountID in :setAcctIds AND
											(IsClosed = false OR IsWon = true) and
											recordtype.name != :HIDDEN_RECORDS and account.recordtype.name != :HIDDEN_RECORDS];*/
		
		for (Opportunity opp : [SELECT ID, AccountId, StageName, BU_Codes__c, IsWon, IsClosed, Opty_Amount__c
									 FROM Opportunity 
									 WHERE AccountID in :setAcctIds AND
											(IsClosed = false OR IsWon = true) and
											recordtype.name != :HIDDEN_RECORDS and account.recordtype.name != :HIDDEN_RECORDS])
		{
			// If the Acct id is not in the map, then add it.
			if (!mapID2ListOpps.containsKey(opp.AccountId))
			{
				mapID2ListOpps.put(opp.AccountId, new List<Opportunity>{opp});
			}
			else
			{
				// Get the list and add the Opp to it.
				mapID2ListOpps.get(opp.AccountId).add(opp);
			}
		}

		// LDW verify we have a rollup object for each account, if not then create one
		// LDW ITAD-760 exclude hidden records from rollups
		List<Account> check = [select id, (select id from account_Rollups__r) from account where id in :setAcctIds and recordtype.name != :HIDDEN_RECORDS ];
		createRollupObjects(check);

		// Clear out the list - save heap space.
		check.clear();
		listAccts.clear();
		
		// Now iterate the list of Accounts and update the associated Rollup field values.
		// LDW field rewrite - need to requery to pick up any new rollup objects
		
		List<Account_Rollup__c> listAcctRollupsToUpdate = new List<Account_Rollup__c>();

		//Requery
		// LDW ITAD-760 exclude hidden records from rollups
		// LDW 7/2/18 Adding compliance
		for (Account acct : [SELECT ID, ParentID, Name, InSituCah__Ultimate_Parent__c,
					 (select id, Aggregate_Num_Accounts__c, 
					 Num_Assets__c, Aggregate_Num_Assets__c, 
					 Num_Contacts__c, Aggregate_Num_Contacts__c, 
					 Num_Compliance_Audits__c, Aggregate_Num_Compliance_Audits__c, Parent_Compliance_Audit__c, 
					 Num_Open_Cases__c, Aggregate_Num_Open_Cases__c, 
					 Num_Open_Opps__c, Aggregate_Num_Open_Opps__c, 
					 Num_Open_Opps_DPK__c, Aggregate_Num_Open_Opps_DPK__c, 
					 Num_Open_Opps_IM__c, Aggregate_Num_Open_Opps_IM__c, 
					 Num_Open_Opps_OI__c, Aggregate_Num_Open_Opps_OI__c, 
					 Num_Open_Opps_Other__c, Aggregate_Num_Open_Opps_Other__c, 
					 Num_Open_Opps_PM__c, Aggregate_Num_Open_Opps_PM__c, 
					 Amt_Open_Opps_USD__c, Aggregate_Open_Opps_USD__c, 
					 Amt_Open_Opps_USD_DPK__c, Aggregate_Open_Opps_USD_DPK__c, 
					 Amt_Open_Opps_USD_IM__c, Aggregate_Open_Opps_USD_IM__c, 
					 Amt_Open_Opps_USD_OI__c, Aggregate_Open_Opps_USD_OI__c, 
					 Amt_Open_Opps_USD_Other__c, Aggregate_Open_Opps_USD_Other__c, 
					 Amt_Open_Opps_USD_PM__c, Aggregate_Open_Opps_USD_PM__c, 
					 Num_Won_Opps__c, Aggregate_Num_Won_Opps__c, 
					 Num_Won_Opps_DPK__c, Aggregate_Num_Won_Opps_DPK__c, 
					 Num_Won_Opps_IM__c, Aggregate_Num_Won_Opps_IM__c, 
					 Num_Won_Opps_OI__c, Aggregate_Num_Won_Opps_OI__c, 
					 Num_Won_Opps_Other__c, Aggregate_Num_Won_Opps_Other__c, 
					 Num_Won_Opps_PM__c, Aggregate_Num_Won_Opps_PM__c, 
					 Amt_Won_Opps_USD__c, Aggregate_Won_Opps_USD__c, 
					 Amt_Won_Opps_USD_DPK__c, Aggregate_Won_Opps_USD_DPK__c, 
					 Amt_Won_Opps_USD_IM__c, Aggregate_Won_Opps_USD_IM__c, 
					 Amt_Won_Opps_USD_OI__c, Aggregate_Won_Opps_USD_OI__c, 
					 Amt_Won_Opps_USD_Other__c, Aggregate_Won_Opps_USD_Other__c, 
					 Amt_Won_Opps_USD_PM__c, Aggregate_Won_Opps_USD_PM__c
					 from account_rollups__r)
					 from account where id in :setAcctIds and recordtype.name != :HIDDEN_RECORDS])
		{
			Boolean bUpdate = false;
			
			//Get the rollup related list record (should only be 1 and it should have been created above)
			Account_Rollup__c roll = null;
			if (acct.account_rollups__r != null && acct.account_rollups__r.size() > 0)
				roll = acct.account_rollups__r[0];
			else
				roll = new Account_Rollup__c(Account__c = acct.id);
			
			AggregateResult ar = mapId2AssetCnt.get(acct.ID);
			Integer iCnt = (ar != null) ? (integer)ar.get('Total_Count') : 0;
			if (roll.Num_Assets__c != iCnt)
			{
				roll.Num_Assets__c = iCnt;
				bUpdate = true;
			}
			
			// LDW 7/2/18 Adding compliance 
			ar = mapId2ComplianceCnt.get(acct.ID);
			iCnt = (ar != null) ? (integer)ar.get('Total_Count') : 0;
			if (roll.Num_Compliance_Audits__c != iCnt)
			{
				roll.Num_Compliance_Audits__c = iCnt;
				bUpdate = true;
			} 
			
			ar = mapId2ContactCnt.get(acct.ID);
			iCnt = (ar != null) ? (integer)ar.get('Total_Count') : 0;
			if (roll.Num_Contacts__c != iCnt)
			{
				roll.Num_Contacts__c = iCnt;
				bUpdate = true;
			}
			
			ar = mapId2OpenCaseCnt.get(acct.ID);
			iCnt = (ar != null) ? (integer)ar.get('Total_Count') : 0;
			if (roll.Num_Open_Cases__c != iCnt)
			{
				roll.Num_Open_Cases__c = iCnt;
				bUpdate = true;
			}

			// Need to perform the COUNT/SUM manually.
			integer iOpen = 0, iOpen_IM = 0, iOpen_PM = 0, iOpen_DPK = 0, iOpen_OI = 0, iOpen_Other = 0;
			integer iWon = 0, iWon_IM = 0, iWon_PM = 0, iWon_DPK = 0, iWon_OI = 0, iWon_Other = 0;
			decimal dOpen = 0, dOpen_IM = 0, dOpen_PM = 0, dOpen_DPK = 0, dOpen_OI = 0, dOpen_Other = 0;
			decimal dWon = 0, dWon_IM = 0, dWon_PM = 0, dWon_DPK = 0, dWon_OI = 0, dWon_Other = 0;
			
			List<Opportunity> listO = mapID2ListOpps.get(acct.ID);
			if (listO != null)
			{
				system.debug(Logginglevel.WARN, 'InSitu Debug: number of oppties for account ' + listO.size());
				
				for (Opportunity opp : listO)
				{
					// LDW field rewrite

					// Determine Business Unit(s)
					// LDW 1/30/18 per Raj use Opty_Amount__c since it's converted to USD, can't total Amount which is multi currency
					Decimal dAmt = (opp.opty_amount__c == null) ? 0 : opp.opty_amount__c;
					
					//First do the grand total. These used to be rollup fields on the account but since it's now on related object it has to be calculated.
					if (opp.isWon == true)
					{
						iWon++;
						dWon += dAmt;
						//system.debug(Logginglevel.WARN, 'InSitu Debug: won opp count ' + iWon + ', won amount ' + dWon);
					}
					else
					{
						iOpen++;
						dOpen += dAmt;
						//system.debug(Logginglevel.WARN, 'InSitu Debug: open opp count ' + iOpen + ', open amount ' + dOpen);
					}
					
					//Then do totals by BU
					if (String.isBlank(opp.BU_Codes__c))
					{
						if (opp.IsWon == true)
						{
							iWon_Other++;
							dWon_Other += dAmt;
						}
						else
						{
							iOpen_Other++;
							dOpen_Other += dAmt;
						}
					}
					else
					{
						if (opp.BU_Codes__c.contains(BU_IM))
						{
							if (opp.IsWon == true)
							{
								iWon_IM++;
								dWon_IM += dAmt;
							}
							else
							{
								iOpen_IM++;
								dOpen_IM += dAmt;
							}
						}
						
						if (opp.BU_Codes__c.contains(BU_PM))
						{
							if (opp.IsWon == true)
							{
								iWon_PM++;
								dWon_PM += dAmt;
							}
							else
							{
								iOpen_PM++;
								dOpen_PM += dAmt;
							}
						}
	
						if (opp.BU_Codes__c.contains(BU_DPK))
						{
							if (opp.IsWon == true)
							{
								iWon_DPK++;
								dWon_DPK += dAmt;
							}
							else
							{
								iOpen_DPK++;
								dOpen_DPK += dAmt;
							}
						}
	
						if (opp.BU_Codes__c.contains(BU_OI))
						{
							if (opp.IsWon == true)
							{
								iWon_OI++;
								dWon_OI += dAmt;
							}
							else
							{
								iOpen_OI++;
								dOpen_OI += dAmt;
							}
						}
					}
				}
			}

			//system.debug(Logginglevel.WARN, 'InSitu Debug: roll has values ' + roll);
			
			//LDW field rewrite
			if (roll.Num_Open_Opps__c != iOpen ||
				roll.Num_Open_Opps_DPK__c != iOpen_DPK ||
				roll.Num_Open_Opps_IM__c != iOpen_IM ||
				roll.Num_Open_Opps_OI__c != iOpen_OI ||
				roll.Num_Open_Opps_Other__c != iOpen_Other ||
				roll.Num_Open_Opps_PM__c != iOpen_PM ||
				
				roll.Amt_Open_Opps_USD__c != dOpen ||
				roll.Amt_Open_Opps_USD_DPK__c != dOpen_DPK ||
				roll.Amt_Open_Opps_USD_IM__c != dOpen_IM ||
				roll.Amt_Open_Opps_USD_OI__c != dOpen_OI ||
				roll.Amt_Open_Opps_USD_Other__c != dOpen_Other ||
				roll.Amt_Open_Opps_USD_PM__c != dOpen_PM ||
				
				roll.Num_Won_Opps__c != iWon ||
				roll.Num_Won_Opps_DPK__c != iWon_DPK ||
				roll.Num_Won_Opps_IM__c != iWon_IM ||
				roll.Num_Won_Opps_OI__c != iWon_OI ||
				roll.Num_Won_Opps_Other__c != iWon_Other ||
				roll.Num_Won_Opps_PM__c != iWon_PM ||
				
				roll.Amt_Won_Opps_USD__c != dWon ||
				roll.Amt_Won_Opps_USD_DPK__c != dWon_DPK ||
				roll.Amt_Won_Opps_USD_IM__c != dWon_IM ||
				roll.Amt_Won_Opps_USD_OI__c != dWon_OI ||
				roll.Amt_Won_Opps_USD_Other__c != dWon_Other ||
				roll.Amt_Won_Opps_USD_PM__c != dWon_PM)
			{
				roll.Num_Open_Opps__c = iOpen;
				roll.Num_Open_Opps_DPK__c = iOpen_DPK;
				roll.Num_Open_Opps_IM__c = iOpen_IM;
				roll.Num_Open_Opps_OI__c = iOpen_OI;
				roll.Num_Open_Opps_Other__c = iOpen_Other;
				roll.Num_Open_Opps_PM__c = iOpen_PM;
				
				roll.Amt_Open_Opps_USD__c = dOpen;
				roll.Amt_Open_Opps_USD_DPK__c = dOpen_DPK;
				roll.Amt_Open_Opps_USD_IM__c = dOpen_IM;
				roll.Amt_Open_Opps_USD_OI__c = dOpen_OI;
				roll.Amt_Open_Opps_USD_Other__c = dOpen_Other;
				roll.Amt_Open_Opps_USD_PM__c = dOpen_PM;
				
				roll.Num_Won_Opps__c = iWon;
				roll.Num_Won_Opps_DPK__c = iWon_DPK;
				roll.Num_Won_Opps_IM__c = iWon_IM;
				roll.Num_Won_Opps_OI__c = iWon_OI;
				roll.Num_Won_Opps_Other__c = iWon_Other;
				roll.Num_Won_Opps_PM__c = iWon_PM;
				
				roll.Amt_Won_Opps_USD__c = dWon;
				roll.Amt_Won_Opps_USD_DPK__c = dWon_DPK;
				roll.Amt_Won_Opps_USD_IM__c = dWon_IM;
				roll.Amt_Won_Opps_USD_OI__c = dWon_OI;
				roll.Amt_Won_Opps_USD_Other__c = dWon_Other;
				roll.Amt_Won_Opps_USD_PM__c = dWon_PM;

				system.debug(Logginglevel.WARN, 'InSitu Debug: set rollup amounts ' + roll);

				bUpdate = true;
			}
			
			if (bUpdate)
				listAcctRollupsToUpdate.add(roll);
		}

		system.debug(Logginglevel.WARN, 'InSitu Debug: In doRelatedRollup() - listAcctRollupsToUpdate.size() = ' + listAcctRollupsToUpdate.size());
		
		// Only update account rollups whose value has changed.
		if (listAcctRollupsToUpdate.size() > 0)
			upsert listAcctRollupsToUpdate;
	}


	// -----------------------------------------------------
	// doUPParentRollup
	// -----------------------------------------------------
	private void doUPParentRollup(Account[] listUPAccounts)
	{
		system.debug(Logginglevel.WARN, 'In doUPParentRollup: listUPAccounts.size() = ' + listUPAccounts.size());
		system.debug(logginglevel.warn, 'Heap size ' + Limits.getHeapSize() + ' out of ' + Limits.getLimitHeapSize());
		
		/* Can't add accounts to this map because not all of them have rollup objects yet. Need to rewrite this a bit.
		 * Need to be aware that the list coming in is only the top-level in the hierarchy (parentID is null) so be careful
		 * when recreating the collection below
		 
		// Put all the UP Account ID info into a map indexed by UPID.
		Map<ID, Account> mapUPIDToUPAccount = new Map<ID, Account>();
		for (Account acct : listUPAccounts) 
		{
			mapUPIDToUPAccount.put(acct.InSituCah__Ultimate_Parent__c, acct);
		} 
		
		// Get the set of UP IDs.
		Set<ID> setUPIds = mapUPIDToUPAccount.KeySet();
		*/

		List<Account> listAccounts;

		//Get the UP IDs for the query 
		Set<Id> setUPIDs = new set<Id>();
		for (Account acct : listUPAccounts)
		{
			setUPIds.add(acct.InSituCah__Ultimate_Parent__c);
		}
		
		//Clear heap
		system.debug(logginglevel.warn, 'Heap size before ' + Limits.getHeapSize() + ' out of ' + Limits.getLimitHeapSize());
		listUPAccounts.clear();
		system.debug(logginglevel.warn, 'Heap size after ' + Limits.getHeapSize() + ' out of ' + Limits.getLimitHeapSize());
		
		
		system.debug(Logginglevel.WARN, 'In doUPParentRollup: setUPIds.size() = ' + setUPIds.size());
		
		try
		{
			// LDW field rewrite
			// LDW ITAD-760 exclude hidden records from rollups
			// LDW 7/2/18 Adding compliance
			listAccounts = [SELECT ID, ParentID, Name, Site, InSituCah__Ultimate_Parent__c,
								(select id, Aggregate_Num_Accounts__c, 
									Num_Assets__c, Aggregate_Num_Assets__c, 
									Num_Compliance_Audits__c, Aggregate_Num_Compliance_Audits__c, Parent_Compliance_Audit__c, 
									Num_Contacts__c, Aggregate_Num_Contacts__c, 
									Num_Open_Cases__c, Aggregate_Num_Open_Cases__c, 
									Num_Open_Opps__c, Aggregate_Num_Open_Opps__c, 
									Num_Open_Opps_DPK__c, Aggregate_Num_Open_Opps_DPK__c, 
									Num_Open_Opps_IM__c, Aggregate_Num_Open_Opps_IM__c, 
									Num_Open_Opps_OI__c, Aggregate_Num_Open_Opps_OI__c, 
									Num_Open_Opps_Other__c, Aggregate_Num_Open_Opps_Other__c, 
									Num_Open_Opps_PM__c, Aggregate_Num_Open_Opps_PM__c, 
									Amt_Open_Opps_USD__c, Aggregate_Open_Opps_USD__c, 
									Amt_Open_Opps_USD_DPK__c, Aggregate_Open_Opps_USD_DPK__c, 
									Amt_Open_Opps_USD_IM__c, Aggregate_Open_Opps_USD_IM__c, 
									Amt_Open_Opps_USD_OI__c, Aggregate_Open_Opps_USD_OI__c, 
									Amt_Open_Opps_USD_Other__c, Aggregate_Open_Opps_USD_Other__c, 
									Amt_Open_Opps_USD_PM__c, Aggregate_Open_Opps_USD_PM__c, 
									Num_Won_Opps__c, Aggregate_Num_Won_Opps__c, 
									Num_Won_Opps_DPK__c, Aggregate_Num_Won_Opps_DPK__c, 
									Num_Won_Opps_IM__c, Aggregate_Num_Won_Opps_IM__c, 
									Num_Won_Opps_OI__c, Aggregate_Num_Won_Opps_OI__c, 
									Num_Won_Opps_Other__c, Aggregate_Num_Won_Opps_Other__c, 
									Num_Won_Opps_PM__c, Aggregate_Num_Won_Opps_PM__c, 
									Amt_Won_Opps_USD__c, Aggregate_Won_Opps_USD__c, 
									Amt_Won_Opps_USD_DPK__c, Aggregate_Won_Opps_USD_DPK__c, 
									Amt_Won_Opps_USD_IM__c, Aggregate_Won_Opps_USD_IM__c, 
									Amt_Won_Opps_USD_OI__c, Aggregate_Won_Opps_USD_OI__c, 
									Amt_Won_Opps_USD_Other__c, Aggregate_Won_Opps_USD_Other__c, 
									Amt_Won_Opps_USD_PM__c, Aggregate_Won_Opps_USD_PM__c
								from account_rollups__r)
							FROM Account
							WHERE InSituCah__Ultimate_Parent__c in :setUPIds and recordtype.name != :HIDDEN_RECORDS
							ORDER BY InSituCah__Ultimate_Parent__c, ParentID NULLS FIRST]; 
							 
			system.debug(Logginglevel.WARN, 'In doUPParentRollup: listAccounts.size() = ' + listAccounts.size());
			
			//Make sure these accounts have a rollup related object
			List<Account_Rollup__c> toInsert = new List<Account_Rollup__c>();
			for (Account acct : listAccounts)
			{
				if (acct.account_rollups__r == null || acct.account_rollups__r.size() == 0)
				{
					system.debug(Logginglevel.WARN, 'InSitu Debug: account ' + acct.name + ' doesnt have a rollup object. Creating one.');
					toInsert.add(new Account_Rollup__c(account__c = acct.id));
				}
			}
			if (toInsert.size() > 0)
			{
				system.debug(Logginglevel.WARN, 'InSitu Debug: inserting ' + toInsert.size() + ' rolllup object(s).');
				
				//Create rollup records
				insert toInsert;
				toInsert.clear();
				
				// Requery
				// LDW ITAD-760 exclude hidden records from rollups
				// LDW 7/2/18 Adding compliance
				listAccounts = [SELECT ID, ParentID, Name, Site, InSituCah__Ultimate_Parent__c,
									(select id, Aggregate_Num_Accounts__c, 
										Num_Assets__c, Aggregate_Num_Assets__c, 
										Num_Contacts__c, Aggregate_Num_Contacts__c, 
										Num_Compliance_Audits__c, Aggregate_Num_Compliance_Audits__c, Parent_Compliance_Audit__c, 
										Num_Open_Cases__c, Aggregate_Num_Open_Cases__c, 
										Num_Open_Opps__c, Aggregate_Num_Open_Opps__c, 
										Num_Open_Opps_DPK__c, Aggregate_Num_Open_Opps_DPK__c, 
										Num_Open_Opps_IM__c, Aggregate_Num_Open_Opps_IM__c, 
										Num_Open_Opps_OI__c, Aggregate_Num_Open_Opps_OI__c, 
										Num_Open_Opps_Other__c, Aggregate_Num_Open_Opps_Other__c, 
										Num_Open_Opps_PM__c, Aggregate_Num_Open_Opps_PM__c, 
										Amt_Open_Opps_USD__c, Aggregate_Open_Opps_USD__c, 
										Amt_Open_Opps_USD_DPK__c, Aggregate_Open_Opps_USD_DPK__c, 
										Amt_Open_Opps_USD_IM__c, Aggregate_Open_Opps_USD_IM__c, 
										Amt_Open_Opps_USD_OI__c, Aggregate_Open_Opps_USD_OI__c, 
										Amt_Open_Opps_USD_Other__c, Aggregate_Open_Opps_USD_Other__c, 
										Amt_Open_Opps_USD_PM__c, Aggregate_Open_Opps_USD_PM__c, 
										Num_Won_Opps__c, Aggregate_Num_Won_Opps__c, 
										Num_Won_Opps_DPK__c, Aggregate_Num_Won_Opps_DPK__c, 
										Num_Won_Opps_IM__c, Aggregate_Num_Won_Opps_IM__c, 
										Num_Won_Opps_OI__c, Aggregate_Num_Won_Opps_OI__c, 
										Num_Won_Opps_Other__c, Aggregate_Num_Won_Opps_Other__c, 
										Num_Won_Opps_PM__c, Aggregate_Num_Won_Opps_PM__c, 
										Amt_Won_Opps_USD__c, Aggregate_Won_Opps_USD__c, 
										Amt_Won_Opps_USD_DPK__c, Aggregate_Won_Opps_USD_DPK__c, 
										Amt_Won_Opps_USD_IM__c, Aggregate_Won_Opps_USD_IM__c, 
										Amt_Won_Opps_USD_OI__c, Aggregate_Won_Opps_USD_OI__c, 
										Amt_Won_Opps_USD_Other__c, Aggregate_Won_Opps_USD_Other__c, 
										Amt_Won_Opps_USD_PM__c, Aggregate_Won_Opps_USD_PM__c
									from account_rollups__r)
								FROM Account
								WHERE InSituCah__Ultimate_Parent__c in :setUPIds and recordtype.name != :HIDDEN_RECORDS 
								ORDER BY InSituCah__Ultimate_Parent__c, ParentID NULLS FIRST]; 
				
			}
			
			//Clear heap
			system.debug(logginglevel.warn, 'Heap size before ' + Limits.getHeapSize() + ' out of ' + Limits.getLimitHeapSize());
			setUPIds.clear();
			system.debug(logginglevel.warn, 'Heap size after ' + Limits.getHeapSize() + ' out of ' + Limits.getLimitHeapSize());
			
			// Put all the UP Account ID info into a map indexed by UPID.
			Map<ID, Account> mapUPIDToUPAccount = new Map<ID, Account>();
			for (Account acct : listAccounts) 
			{
				//Only want the ones with null parent as it was when it was at the top of the class, just holds the top level record
				if (acct.parentid == null)
					mapUPIDToUPAccount.put(acct.InSituCah__Ultimate_Parent__c, acct);
			} 
		
			system.debug(Logginglevel.WARN, 'In doUPParentRollup: mapUPIDToUPAccount.size() = ' + mapUPIDToUPAccount.size());
		
			ID idCurrentUP;
			for (Account acct : listAccounts)
			{
				if (idCurrentUP == Null)
				{
					idCurrentUP = acct.InSituCah__Ultimate_Parent__c;
				}
				else if (idCurrentUP != acct.InSituCah__Ultimate_Parent__c)
				{
					// --------------------------------------------------------
					// Complete the processing for the hierarchy.
					// --------------------------------------------------------

					system.debug(Logginglevel.WARN, 'Complete the processing for the hierarchy. UPID = ' + idCurrentUP);

					// Get the Account for the current UP.
					Account acctUP = mapUPIDToUPAccount.get(idCurrentUP);
					system.debug(Logginglevel.WARN, 'Complete the processing for the hierarchy. UPAccount = ' + acctUP.Name);

					Account_Rollup__c roll = acctUp.account_rollups__r[0];
					SumAccountTotals(acctUP, roll);	
					system.debug(Logginglevel.WARN, 'Processing Completed for hierarchy. UPAccount = ' + acctUP.Name);
					
					// Clear out the map - save heap space.
					m_mapParentIDToAccounts.clear();
					
					// Start processing the next hierarchy.
					idCurrentUP = acct.InSituCah__Ultimate_Parent__c; 
				}
				
				// If the Parent id is not in the map, then add it.
				if (!m_mapParentIDToAccounts.containsKey(acct.ParentID))
				{
					// Inner map contains grandchild node. Add to grandchildren map, indexed by parent's id.
					List<Account> listChildAccts = new List<Account>();
					listChildAccts.add(acct);
					m_mapParentIDToAccounts.put(acct.ParentID, listChildAccts);
				}
				else
				{
					// Get the ID list. Add the account id to the list.
					List<Account> listChildAccts = m_mapParentIDToAccounts.get(acct.ParentID);
					listChildAccts.add(acct);
				}
			}
			
			// --------------------------------------------------------
			// Process the last hierarchy set.
			// --------------------------------------------------------

			//system.debug(Logginglevel.WARN, 'Complete the processing for the hierarchy. UPID = ' + idCurrentUP);
			
			// Get the Account for the current UP.
			Account acctUP = mapUPIDToUPAccount.get(idCurrentUP);
			try
			{
				Account_Rollup__c roll = acctUP.account_Rollups__r[0];
				SumAccountTotals(acctUP, roll);
				
				// Clear out the map - save heap space.
				m_mapParentIDToAccounts.clear();
			} 
			catch(Exception e)
			{ 
				// Display error message. 
				throw new RollupException('The following error occurred while Summing the Account Totals for the last account in the list: ' + e.getMessage());
			}
		} 
		catch(Exception e)
		{ 
			// Display error message. 
			throw new RollupException('The following error occurred while Summing the Account Totals in the Account Hierarchy: ' + e.getMessage());
		}
		
		List<Account_Rollup__c> listAcctRollupsToUpdate = new List<Account_Rollup__c>();
		try
		{
			// Iterate the list of accounts again and update amount fields as appropriate.
			for (Account acct : listAccounts)
			{
				// LDW field rewrite
				Account_Rollup__c roll = null;
				if (acct.account_rollups__r != null && acct.account_Rollups__r.size() > 0)
					roll = acct.account_rollups__r[0];
				else
					roll = new Account_Rollup__c(account__c = acct.id);
				
				// Get the totals amount from the map for the account.
				AccountTotals acctTotals = m_mapIDtoAcctTotals.get(acct.ID);
				if (acctTotals == null)
				{
					acctTotals = new AccountTotals();
				}
				
				system.debug('*** ldw for account ' + acct.name + ' ' + acct.site + ', acctTotals compliance flag is ' + acctTotals.parent_has_compliance + ' and roll compliance flag is ' + roll.Parent_Compliance_Audit__c);
				
				// See if the values in the total amount fields have changed.
				// LDW field rewrite 
				// LDW 7/2/18 Adding compliance
				if (roll.Aggregate_Num_Accounts__c != acctTotals.Aggregate_Num_Accounts || 
					roll.Aggregate_Num_Assets__c != acctTotals.Aggregate_Num_Assets || 
					roll.Aggregate_Num_Contacts__c != acctTotals.Aggregate_Num_Contacts || 
					roll.Aggregate_Num_Open_Cases__c != acctTotals.Aggregate_Num_Open_Cases || 

					roll.Aggregate_Num_Compliance_Audits__c != acctTotals.Aggregate_Num_Compliance_Audits ||
					
					roll.Aggregate_Num_Open_Opps__c != acctTotals.Aggregate_Num_Open_Opps || 
					roll.Aggregate_Num_Open_Opps_DPK__c != acctTotals.Aggregate_Num_Open_Opps_DPK || 
					roll.Aggregate_Num_Open_Opps_IM__c != acctTotals.Aggregate_Num_Open_Opps_IM || 
					roll.Aggregate_Num_Open_Opps_OI__c != acctTotals.Aggregate_Num_Open_Opps_OI || 
					roll.Aggregate_Num_Open_Opps_Other__c != acctTotals.Aggregate_Num_Open_Opps_Other || 
					roll.Aggregate_Num_Open_Opps_PM__c != acctTotals.Aggregate_Num_Open_Opps_PM || 
					
					roll.Aggregate_Num_Won_Opps__c != acctTotals.Aggregate_Num_Won_Opps || 
					roll.Aggregate_Num_Won_Opps_DPK__c != acctTotals.Aggregate_Num_Won_Opps_DPK || 
					roll.Aggregate_Num_Won_Opps_IM__c != acctTotals.Aggregate_Num_Won_Opps_IM || 
					roll.Aggregate_Num_Won_Opps_OI__c != acctTotals.Aggregate_Num_Won_Opps_OI || 
					roll.Aggregate_Num_Won_Opps_Other__c != acctTotals.Aggregate_Num_Won_Opps_Other || 
					roll.Aggregate_Num_Won_Opps_PM__c != acctTotals.Aggregate_Num_Won_Opps_PM || 
					
					roll.Aggregate_Open_Opps_USD__c != acctTotals.Aggregate_Open_Opps_USD || 
					roll.Aggregate_Open_Opps_USD_DPK__c != acctTotals.Aggregate_Open_Opps_USD_DPK || 
					roll.Aggregate_Open_Opps_USD_IM__c != acctTotals.Aggregate_Open_Opps_USD_IM || 
					roll.Aggregate_Open_Opps_USD_OI__c != acctTotals.Aggregate_Open_Opps_USD_OI || 
					roll.Aggregate_Open_Opps_USD_Other__c != acctTotals.Aggregate_Open_Opps_USD_Other || 
					roll.Aggregate_Open_Opps_USD_PM__c != acctTotals.Aggregate_Open_Opps_USD_PM || 
					
					roll.Aggregate_Won_Opps_USD__c != acctTotals.Aggregate_Won_Opps_USD || 
					roll.Aggregate_Won_Opps_USD_DPK__c != acctTotals.Aggregate_Won_Opps_USD_DPK || 
					roll.Aggregate_Won_Opps_USD_IM__c != acctTotals.Aggregate_Won_Opps_USD_IM || 
					roll.Aggregate_Won_Opps_USD_OI__c != acctTotals.Aggregate_Won_Opps_USD_OI || 
					roll.Aggregate_Won_Opps_USD_Other__c != acctTotals.Aggregate_Won_Opps_USD_Other || 
					roll.Aggregate_Won_Opps_USD_PM__c != acctTotals.Aggregate_Won_Opps_USD_PM ||
					
					roll.Parent_Compliance_Audit__c != acctTotals.Parent_Has_Compliance
					) 
				{
					roll.Aggregate_Num_Accounts__c = acctTotals.Aggregate_Num_Accounts;
					roll.Aggregate_Num_Assets__c = acctTotals.Aggregate_Num_Assets;
					roll.Aggregate_Num_Contacts__c = acctTotals.Aggregate_Num_Contacts;
					roll.Aggregate_Num_Open_Cases__c = acctTotals.Aggregate_Num_Open_Cases;

					// LDW 7/2/18 Adding compliance
					roll.Aggregate_Num_Compliance_Audits__c = acctTotals.aggregate_Num_Compliance_Audits;
					system.debug('*** ldw setting aggregate compliance = ' + roll.Aggregate_Num_Compliance_Audits__c);
					
					roll.Aggregate_Num_Open_Opps__c = acctTotals.Aggregate_Num_Open_Opps;
					roll.Aggregate_Num_Open_Opps_DPK__c = acctTotals.Aggregate_Num_Open_Opps_DPK;
					roll.Aggregate_Num_Open_Opps_IM__c = acctTotals.Aggregate_Num_Open_Opps_IM;
					roll.Aggregate_Num_Open_Opps_OI__c = acctTotals.Aggregate_Num_Open_Opps_OI;
					roll.Aggregate_Num_Open_Opps_Other__c = acctTotals.Aggregate_Num_Open_Opps_Other;
					roll.Aggregate_Num_Open_Opps_PM__c = acctTotals.Aggregate_Num_Open_Opps_PM;
					
					roll.Aggregate_Num_Won_Opps__c = acctTotals.Aggregate_Num_Won_Opps;
					roll.Aggregate_Num_Won_Opps_DPK__c = acctTotals.Aggregate_Num_Won_Opps_DPK;
					roll.Aggregate_Num_Won_Opps_IM__c = acctTotals.Aggregate_Num_Won_Opps_IM;
					roll.Aggregate_Num_Won_Opps_OI__c = acctTotals.Aggregate_Num_Won_Opps_OI;
					roll.Aggregate_Num_Won_Opps_Other__c = acctTotals.Aggregate_Num_Won_Opps_Other;
					roll.Aggregate_Num_Won_Opps_PM__c = acctTotals.Aggregate_Num_Won_Opps_PM;
					
					roll.Aggregate_Open_Opps_USD__c = acctTotals.Aggregate_Open_Opps_USD;
					roll.Aggregate_Open_Opps_USD_DPK__c = acctTotals.Aggregate_Open_Opps_USD_DPK;
					roll.Aggregate_Open_Opps_USD_IM__c = acctTotals.Aggregate_Open_Opps_USD_IM;
					roll.Aggregate_Open_Opps_USD_OI__c = acctTotals.Aggregate_Open_Opps_USD_OI;
					roll.Aggregate_Open_Opps_USD_Other__c = acctTotals.Aggregate_Open_Opps_USD_Other;
					roll.Aggregate_Open_Opps_USD_PM__c = acctTotals.Aggregate_Open_Opps_USD_PM;
					
					roll.Aggregate_Won_Opps_USD__c = acctTotals.Aggregate_Won_Opps_USD;
					roll.Aggregate_Won_Opps_USD_DPK__c = acctTotals.Aggregate_Won_Opps_USD_DPK;
					roll.Aggregate_Won_Opps_USD_IM__c = acctTotals.Aggregate_Won_Opps_USD_IM;
					roll.Aggregate_Won_Opps_USD_OI__c = acctTotals.Aggregate_Won_Opps_USD_OI;
					roll.Aggregate_Won_Opps_USD_Other__c = acctTotals.Aggregate_Won_Opps_USD_Other;
					roll.Aggregate_Won_Opps_USD_PM__c = acctTotals.Aggregate_Won_Opps_USD_PM;
					
					roll.Parent_Compliance_Audit__c = acctTotals.parent_Has_Compliance;
					system.debug('*** ldw setting parent compliance 2 = ' + roll.Parent_Compliance_Audit__c);
					
					listAcctRollupsToUpdate.add(roll); 
				} 
			}
 
			system.debug(Logginglevel.WARN, 'listAcctRollupsToUpdate.size() = ' + listAcctRollupsToUpdate.size());
			if (listAcctRollupsToUpdate.size() > 0)
				upsert listAcctRollupsToUpdate;
			
			//Heap
			listAcctRollupsToUpdate.clear();
		} 
		catch(Exception e)
		{ 
			// Display error message. 
			throw new RollupException('The following error occurred while updating the records in the Account Hierarchy: ' + e.getMessage());
		}
	}
	
	private void SumAccountTotals(Account acctUP, Account_Rollup__c roll)
	{
		//---------------------------------------------------------------------------------------------------------------
		// From the map, sum the values at each level in the hierarchy.
		//---------------------------------------------------------------------------------------------------------------
		
		// Build the Anchor Node - we better have the ultimate parent account.
		if (acctUP != null)
		{
			system.debug(Logginglevel.WARN, 'In SumAccountTotals for acctUP.Name = ' + acctUP.Name + ', rollup ' + roll.Aggregate_Num_Assets__c + ' ' + roll.Num_Assets__c);
			
			// Store the totals for the current account.
			AccountTotals acctTotal = new AccountTotals();
			
			// Traverse down the Parent/Child chain, adding totals as we go.
			AccountTotals acctTotalChild = TotalChildAccounts(acctUP, roll, 0);

			// Make sure there were some child accounts.
			if (acctTotalChild != null)
			{
				// Add in the values from the children. 
				// LDW field rewrite 
				// LDW 7/2/18 Adding compliance
				acctTotal.Aggregate_Num_Accounts += acctTotalChild.Aggregate_Num_Accounts;
				acctTotal.Aggregate_Num_Assets += acctTotalChild.Aggregate_Num_Assets;
				acctTotal.aggregate_Num_Compliance_Audits += acctTotalChild.Aggregate_Num_Compliance_Audits;
				acctTotal.Aggregate_Num_Contacts += acctTotalChild.Aggregate_Num_Contacts;
				acctTotal.Aggregate_Num_Open_Cases += acctTotalChild.Aggregate_Num_Open_Cases;
				
				acctTotal.Aggregate_Num_Open_Opps += acctTotalChild.Aggregate_Num_Open_Opps;
				acctTotal.Aggregate_Num_Open_Opps_DPK += acctTotalChild.Aggregate_Num_Open_Opps_DPK;
				acctTotal.Aggregate_Num_Open_Opps_IM += acctTotalChild.Aggregate_Num_Open_Opps_IM;
				acctTotal.Aggregate_Num_Open_Opps_OI += acctTotalChild.Aggregate_Num_Open_Opps_OI;
				acctTotal.Aggregate_Num_Open_Opps_Other += acctTotalChild.Aggregate_Num_Open_Opps_Other;
				acctTotal.Aggregate_Num_Open_Opps_PM += acctTotalChild.Aggregate_Num_Open_Opps_PM;
				
				acctTotal.Aggregate_Num_Won_Opps += acctTotalChild.Aggregate_Num_Won_Opps;
				acctTotal.Aggregate_Num_Won_Opps_DPK += acctTotalChild.Aggregate_Num_Won_Opps_DPK;
				acctTotal.Aggregate_Num_Won_Opps_IM += acctTotalChild.Aggregate_Num_Won_Opps_IM;
				acctTotal.Aggregate_Num_Won_Opps_OI += acctTotalChild.Aggregate_Num_Won_Opps_OI;
				acctTotal.Aggregate_Num_Won_Opps_Other += acctTotalChild.Aggregate_Num_Won_Opps_Other;
				acctTotal.Aggregate_Num_Won_Opps_PM += acctTotalChild.Aggregate_Num_Won_Opps_PM;
				
				acctTotal.Aggregate_Open_Opps_USD += acctTotalChild.Aggregate_Open_Opps_USD;
				acctTotal.Aggregate_Open_Opps_USD_DPK += acctTotalChild.Aggregate_Open_Opps_USD_DPK;
				acctTotal.Aggregate_Open_Opps_USD_IM += acctTotalChild.Aggregate_Open_Opps_USD_IM;
				acctTotal.Aggregate_Open_Opps_USD_OI += acctTotalChild.Aggregate_Open_Opps_USD_OI;
				acctTotal.Aggregate_Open_Opps_USD_Other += acctTotalChild.Aggregate_Open_Opps_USD_Other;
				acctTotal.Aggregate_Open_Opps_USD_PM += acctTotalChild.Aggregate_Open_Opps_USD_PM;
				
				acctTotal.Aggregate_Won_Opps_USD += acctTotalChild.Aggregate_Won_Opps_USD;
				acctTotal.Aggregate_Won_Opps_USD_DPK += acctTotalChild.Aggregate_Won_Opps_USD_DPK;
				acctTotal.Aggregate_Won_Opps_USD_IM += acctTotalChild.Aggregate_Won_Opps_USD_IM;
				acctTotal.Aggregate_Won_Opps_USD_OI += acctTotalChild.Aggregate_Won_Opps_USD_OI;
				acctTotal.Aggregate_Won_Opps_USD_Other += acctTotalChild.Aggregate_Won_Opps_USD_Other;
				acctTotal.Aggregate_Won_Opps_USD_PM += acctTotalChild.Aggregate_Won_Opps_USD_PM;
			}
			
			// Add to map for updating purposes.
			m_mapIDtoAcctTotals.put(acctUP.ID, acctTotal);

			system.debug(Logginglevel.WARN, 'SumAccountTotals for UPAccount = ' + acctTotal);
			
		}
		else
		{
			// Display error message. Current user may not have proper access rights 
			

			system.debug(Logginglevel.WARN, 'Problem in SumAccountTotals, acctUP is null!');
            return; 
		}
		
	}
	
	// -----------------------------------------------------
	// TotalChildAccounts
	// - Recursive method used to sum up the field values based on parent id.
	// -----------------------------------------------------
	private AccountTotals TotalChildAccounts(Account acctParent, Account_Rollup__c roll, Integer iParentLevel)
	{
		system.debug(Logginglevel.WARN, 'InSitu Debug: In TotalChildAccounts for acctParent.Name = ' + acctParent.Name + ', Heap size ' + Limits.getHeapSize() + ' out of ' + Limits.getLimitHeapSize());

		// Store the totals for the current account. acctParent and roll are the parent records. Below it cycles through the children.
		// LDW field rewrite 
		// LDW 7/2/18 Adding compliance
		AccountTotals acctTotal = new AccountTotals();

		acctTotal.Aggregate_Num_Accounts = 1;
		acctTotal.Aggregate_Num_Assets = (integer)roll.Num_Assets__c;
		acctTotal.Aggregate_Num_Compliance_Audits = (integer)roll.Num_Compliance_Audits__c;
		acctTotal.Aggregate_Num_Contacts = (integer)roll.Num_Contacts__c;
		acctTotal.Aggregate_Num_Open_Cases = (integer)roll.Num_Open_Cases__c;
		
		acctTotal.Aggregate_Num_Open_Opps = (integer)roll.Num_Open_Opps__c;
		acctTotal.Aggregate_Num_Open_Opps_DPK = (integer)roll.Num_Open_Opps_DPK__c;
		acctTotal.Aggregate_Num_Open_Opps_IM = (integer)roll.Num_Open_Opps_IM__c;
		acctTotal.Aggregate_Num_Open_Opps_OI = (integer)roll.Num_Open_Opps_OI__c;
		acctTotal.Aggregate_Num_Open_Opps_Other = (integer)roll.Num_Open_Opps_Other__c;
		acctTotal.Aggregate_Num_Open_Opps_PM = (integer)roll.Num_Open_Opps_PM__c;
		
		acctTotal.Aggregate_Num_Won_Opps = (integer)roll.Num_Won_Opps__c;
		acctTotal.Aggregate_Num_Won_Opps_DPK = (integer)roll.Num_Won_Opps_DPK__c;
		acctTotal.Aggregate_Num_Won_Opps_IM = (integer)roll.Num_Won_Opps_IM__c;
		acctTotal.Aggregate_Num_Won_Opps_OI = (integer)roll.Num_Won_Opps_OI__c;
		acctTotal.Aggregate_Num_Won_Opps_Other = (integer)roll.Num_Won_Opps_Other__c;
		acctTotal.Aggregate_Num_Won_Opps_PM = (integer)roll.Num_Won_Opps_PM__c;
		
		acctTotal.Aggregate_Open_Opps_USD = roll.Amt_Open_Opps_USD__c;
		acctTotal.Aggregate_Open_Opps_USD_DPK = roll.Amt_Open_Opps_USD_DPK__c;
		acctTotal.Aggregate_Open_Opps_USD_IM = roll.Amt_Open_Opps_USD_IM__c;
		acctTotal.Aggregate_Open_Opps_USD_OI = roll.Amt_Open_Opps_USD_OI__c;
		acctTotal.Aggregate_Open_Opps_USD_Other = roll.Amt_Open_Opps_USD_Other__c;
		acctTotal.Aggregate_Open_Opps_USD_PM = roll.Amt_Open_Opps_USD_PM__c;
		
		acctTotal.Aggregate_Won_Opps_USD = roll.Amt_Won_Opps_USD__c;
		acctTotal.Aggregate_Won_Opps_USD_DPK = roll.Amt_Won_Opps_USD_DPK__c;
		acctTotal.Aggregate_Won_Opps_USD_IM = roll.Amt_Won_Opps_USD_IM__c;
		acctTotal.Aggregate_Won_Opps_USD_OI = roll.Amt_Won_Opps_USD_OI__c;
		acctTotal.Aggregate_Won_Opps_USD_Other = roll.Amt_Won_Opps_USD_Other__c;
		acctTotal.Aggregate_Won_Opps_USD_PM = roll.Amt_Won_Opps_USD_PM__c;

		acctTotal.Parent_Has_Compliance = roll.Parent_Compliance_Audit__c;
		
		// Get list of children for Parent Account.
		List<Account> listChildAccounts = m_mapParentIDToAccounts.get(acctParent.ID);
		
		// If no children, then return.
		if (listChildAccounts == null)
		{
			//system.debug(Logginglevel.WARN, 'Leaf Node Account = ' + acctParent.Name);
			
			// Since this is a leaf node, add the account totals in the map to be included in the roll-up value for the parent (Parent + Rollup of Child values).
			// If you want the value to just represent the total of the child accounts, then comment out this next line of code.
			m_mapIDtoAcctTotals.put(acctParent.ID, new AccountTotals(acctTotal));
			
			// Return Account amounts for current account.
			return acctTotal;
		}

		// Iterate and traverse the list of child accounts - adding to the list of nodes as we go.
		for (Account acctChild : listChildAccounts)
		{
			//Get the rollup object for the child
			Account_Rollup__c cRoll = acctChild.account_rollups__r[0];
			
			//Compliance - if the parent "roll" object above has compliance count > 0 then the children need the flag set
			boolean bBefore = cRoll.Parent_Compliance_Audit__c;
			if (roll.Num_Compliance_Audits__c > 0 || roll.Parent_Compliance_Audit__c)
			{
				cRoll.Parent_Compliance_Audit__c = true;
			}
			else
			{
				cRoll.Parent_Compliance_Audit__c = false;
			}
			
			// Traverse down the Parent/Child chain, adding totals as we go.
			AccountTotals acctTotalChild = TotalChildAccounts(acctChild, cRoll, iParentLevel + 1);
			
			//Reset compliance field
			cRoll.Parent_Compliance_Audit__c = bBefore;
			
			// Make sure there were some child accounts.
			if (acctTotalChild != null)
			{
				// Add in the values from the children.
				// LDW field rewrite 
				// LDW 7/2/18 Adding compliance
				acctTotal.Aggregate_Num_Accounts += acctTotalChild.Aggregate_Num_Accounts;
				acctTotal.Aggregate_Num_Assets += acctTotalChild.Aggregate_Num_Assets;
				//system.debug('num assets 3 ' + acctTotal.Aggregate_Num_Assets + ', ' + acctTotalChild.Aggregate_Num_Assets);
				
				acctTotal.Aggregate_Num_Compliance_Audits += acctTotalChild.Aggregate_Num_Compliance_Audits;
				
				acctTotal.Aggregate_Num_Contacts += acctTotalChild.Aggregate_Num_Contacts;
				acctTotal.Aggregate_Num_Open_Cases += acctTotalChild.Aggregate_Num_Open_Cases;
				
				acctTotal.Aggregate_Num_Open_Opps += acctTotalChild.Aggregate_Num_Open_Opps;
				acctTotal.Aggregate_Num_Open_Opps_DPK += acctTotalChild.Aggregate_Num_Open_Opps_DPK;
				acctTotal.Aggregate_Num_Open_Opps_IM += acctTotalChild.Aggregate_Num_Open_Opps_IM;
				acctTotal.Aggregate_Num_Open_Opps_OI += acctTotalChild.Aggregate_Num_Open_Opps_OI;
				acctTotal.Aggregate_Num_Open_Opps_Other += acctTotalChild.Aggregate_Num_Open_Opps_Other;
				acctTotal.Aggregate_Num_Open_Opps_PM += acctTotalChild.Aggregate_Num_Open_Opps_PM;
				
				acctTotal.Aggregate_Num_Won_Opps += acctTotalChild.Aggregate_Num_Won_Opps;
				acctTotal.Aggregate_Num_Won_Opps_DPK += acctTotalChild.Aggregate_Num_Won_Opps_DPK;
				acctTotal.Aggregate_Num_Won_Opps_IM += acctTotalChild.Aggregate_Num_Won_Opps_IM;
				acctTotal.Aggregate_Num_Won_Opps_OI += acctTotalChild.Aggregate_Num_Won_Opps_OI;
				acctTotal.Aggregate_Num_Won_Opps_Other += acctTotalChild.Aggregate_Num_Won_Opps_Other;
				acctTotal.Aggregate_Num_Won_Opps_PM += acctTotalChild.Aggregate_Num_Won_Opps_PM;
				
				acctTotal.Aggregate_Open_Opps_USD += acctTotalChild.Aggregate_Open_Opps_USD;
				acctTotal.Aggregate_Open_Opps_USD_DPK += acctTotalChild.Aggregate_Open_Opps_USD_DPK;
				acctTotal.Aggregate_Open_Opps_USD_IM += acctTotalChild.Aggregate_Open_Opps_USD_IM;
				acctTotal.Aggregate_Open_Opps_USD_OI += acctTotalChild.Aggregate_Open_Opps_USD_OI;
				acctTotal.Aggregate_Open_Opps_USD_Other += acctTotalChild.Aggregate_Open_Opps_USD_Other;
				acctTotal.Aggregate_Open_Opps_USD_PM += acctTotalChild.Aggregate_Open_Opps_USD_PM;
				
				acctTotal.Aggregate_Won_Opps_USD += acctTotalChild.Aggregate_Won_Opps_USD;
				acctTotal.Aggregate_Won_Opps_USD_DPK += acctTotalChild.Aggregate_Won_Opps_USD_DPK;
				acctTotal.Aggregate_Won_Opps_USD_IM += acctTotalChild.Aggregate_Won_Opps_USD_IM;
				acctTotal.Aggregate_Won_Opps_USD_OI += acctTotalChild.Aggregate_Won_Opps_USD_OI;
				acctTotal.Aggregate_Won_Opps_USD_Other += acctTotalChild.Aggregate_Won_Opps_USD_Other;
				acctTotal.Aggregate_Won_Opps_USD_PM += acctTotalChild.Aggregate_Won_Opps_USD_PM;
				
			}
		}
					
		// Add to map for updating purposes.
		m_mapIDtoAcctTotals.put(acctParent.ID, new AccountTotals(acctTotal));
		system.debug(Logginglevel.WARN, 'SumAccountTotals for Account = ' + acctParent.Name + '; AcctTotals = ' + acctTotal);
		
		return acctTotal;
	}

	// -----------------------------------------------------
	// doNotInHier
	// -----------------------------------------------------
	private void doNotInHier (Account[] listAccts)
	{
		// Iterate list of Accounts not in a hierarchy and set the values to null
		// LDW field rewrite 
		
		List<Account_Rollup__c> toUpdate = new List<Account_Rollup__c>();
		 
		for (Account acct : listAccts)
		{
			//If we have a rollup, null it out otherwise just ignore.
			if (acct.account_rollups__r != null && acct.account_rollups__r.size() > 0)
			{ 
				// LDW 7/2/18 Adding compliance
				Account_Rollup__c roll = acct.account_rollups__r[0];
				
				roll.Aggregate_Num_Accounts__c = null;
				roll.Aggregate_Num_Assets__c = null;
				
				roll.Aggregate_Num_Compliance_Audits__c = null;
				roll.Parent_Compliance_Audit__c = false;
				
				roll.Aggregate_Num_Contacts__c = null;
				roll.Aggregate_Num_Open_Cases__c = null;
				
				roll.Aggregate_Num_Open_Opps__c = null;
				roll.Aggregate_Num_Open_Opps_DPK__c = null;
				roll.Aggregate_Num_Open_Opps_IM__c = null;
				roll.Aggregate_Num_Open_Opps_OI__c = null;
				roll.Aggregate_Num_Open_Opps_Other__c = null;
				roll.Aggregate_Num_Open_Opps_PM__c = null;
				
				roll.Aggregate_Num_Won_Opps__c = null;
				roll.Aggregate_Num_Won_Opps_DPK__c = null;
				roll.Aggregate_Num_Won_Opps_IM__c = null;
				roll.Aggregate_Num_Won_Opps_OI__c = null;
				roll.Aggregate_Num_Won_Opps_Other__c = null;
				roll.Aggregate_Num_Won_Opps_PM__c = null;
				
				roll.Aggregate_Open_Opps_USD__c = null;
				roll.Aggregate_Open_Opps_USD_DPK__c = null;
				roll.Aggregate_Open_Opps_USD_IM__c = null;
				roll.Aggregate_Open_Opps_USD_OI__c = null;
				roll.Aggregate_Open_Opps_USD_Other__c = null;
				roll.Aggregate_Open_Opps_USD_PM__c = null;
				
				roll.Aggregate_Won_Opps_USD__c = null;
				roll.Aggregate_Won_Opps_USD_DPK__c = null;
				roll.Aggregate_Won_Opps_USD_IM__c = null;
				roll.Aggregate_Won_Opps_USD_OI__c = null;
				roll.Aggregate_Won_Opps_USD_Other__c = null;
				roll.Aggregate_Won_Opps_USD_PM__c = null;
				
				toUpdate.add(roll);
			}
		}

		update toUpdate;
	}

	global void finish(Database.BatchableContext BC)
	{
		// Get the ID of the AsyncApexJob representing this batch job from Database.BatchableContext.
		// Query the AsyncApexJob object to retrieve the current job's information.
		ID idJob = BC.getJobId();
		AsyncApexJob apexjobUP = [SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems, CreatedBy.Email
									FROM AsyncApexJob WHERE Id = :idJob];

		// Because of test coverage issues in this class, need to create the 'failure' email message and only
		// send if there is truly a failure.
		// I can't seem to find a way to fail the job from a test.
		Messaging.SingleEmailMessage emailNotify = new Messaging.SingleEmailMessage();
		String[] toAddresses = new String[] {apexjobUP.CreatedBy.Email};
		emailNotify.setToAddresses(toAddresses);
		
		try {
			String[] ccAddresses = new String[] {label.AccountRollupErrorEmail};
			emailNotify.setCcAddresses(ccAddresses);
		} catch (Exception e) { }
		
		emailNotify.setSubject('Account Rollup Fields Calculation - Completed with Errors');
		emailNotify.setPlainTextBody(
			'Your Account Rollup Fields Calculation request completed, however the job reported ' + apexjobUP.NumberOfErrors + 
			' errors. The accounts processed as part of the batch(es) in which errors occurred were not updated. If your Account ' +
			'Rollup Fields Calculation requests continue to fail, contact your system administrator.');
			
		// if the job did not complete successfully, then send an email to the job's submitter letting them know that there was a problem.
		if (apexjobUP.Status == 'Failed')
		{
			Messaging.sendEmail(new Messaging.SingleEmailMessage[] { emailNotify });
		}
		else if (m_bFull == true && m_strType == RUTYPE_RELATEDOBJS && !Test.isRunningTest())
		{
			// Queue up the calc to roll up the values within the levels of the hierarchy.
			system.debug('*** ldw carrying forward where clause: ' + m_sWhere);
			AccountRollup_Batch.runAccountRollupBatch(m_iLimit, RUTYPE_UP, m_iBatchSize, m_bFull, m_bOnlyUnprocessed, m_sWhere);
		}
		else if (m_bFull == true && m_strType == RUTYPE_UP && !Test.isRunningTest() && (m_sWhere == null || m_sWhere == ''))
		{
			// LDW 7/6/18 Don't do if we ran with a filter for particular accounts, check the where clause variable above.

			// Queue up the calc to process accounts that are not in a hierarchy, but have a location value != 1. 
			system.debug('*** ldw carrying forward where clause: ' + m_sWhere);
			AccountRollup_Batch.runAccountRollupBatch(m_iLimit, RUTYPE_NOTINHIER, m_iBatchSize, m_bFull, m_bOnlyUnprocessed, m_sWhere);
		}
	}


	// ***********************************************************
	// AccountTotals
	//
	// Description: 
	// Inner class
	// ***********************************************************
	public with sharing class AccountTotals 
	{
		///////////////////////////////////////////////////
		// Member variables
		///////////////////////////////////////////////////
	
		// Class attributes
		// LDW field rewrite 
		// LDW 7/2/18 Adding compliance
		public Integer Aggregate_Num_Accounts {get; set {Aggregate_Num_Accounts = (value == null) ? 0 : value;}}
		public Integer Aggregate_Num_Assets {get; set {Aggregate_Num_Assets = (value == null) ? 0 : value;}}
		public Integer Aggregate_Num_Compliance_Audits {get; set {Aggregate_Num_Compliance_Audits = (value == null) ? 0 : value;}}
		public Integer Aggregate_Num_Contacts {get; set {Aggregate_Num_Contacts = (value == null) ? 0 : value;}}
		
		public Integer Aggregate_Num_Open_Cases {get; set {Aggregate_Num_Open_Cases = (value == null) ? 0 : value;}}
		public Integer Aggregate_Num_Open_Opps {get; set {Aggregate_Num_Open_Opps = (value == null) ? 0 : value;}}
		public Integer Aggregate_Num_Open_Opps_DPK {get; set {Aggregate_Num_Open_Opps_DPK = (value == null) ? 0 : value;}}
		public Integer Aggregate_Num_Open_Opps_IM {get; set {Aggregate_Num_Open_Opps_IM = (value == null) ? 0 : value;}}
		public Integer Aggregate_Num_Open_Opps_OI {get; set {Aggregate_Num_Open_Opps_OI = (value == null) ? 0 : value;}}
		public Integer Aggregate_Num_Open_Opps_Other {get; set {Aggregate_Num_Open_Opps_Other = (value == null) ? 0 : value;}}
		public Integer Aggregate_Num_Open_Opps_PM {get; set {Aggregate_Num_Open_Opps_PM = (value == null) ? 0 : value;}}
		
		public Integer Aggregate_Num_Won_Opps {get; set {Aggregate_Num_Won_Opps = (value == null) ? 0 : value;}}
		public Integer Aggregate_Num_Won_Opps_DPK {get; set {Aggregate_Num_Won_Opps_DPK = (value == null) ? 0 : value;}}
		public Integer Aggregate_Num_Won_Opps_IM {get; set {Aggregate_Num_Won_Opps_IM = (value == null) ? 0 : value;}}
		public Integer Aggregate_Num_Won_Opps_OI {get; set {Aggregate_Num_Won_Opps_OI = (value == null) ? 0 : value;}}
		public Integer Aggregate_Num_Won_Opps_Other {get; set {Aggregate_Num_Won_Opps_Other = (value == null) ? 0 : value;}}
		public Integer Aggregate_Num_Won_Opps_PM {get; set {Aggregate_Num_Won_Opps_PM = (value == null) ? 0 : value;}}
		
		public Decimal Aggregate_Open_Opps_USD {get; set {Aggregate_Open_Opps_USD = (value == null) ? 0 : value;}}
		public Decimal Aggregate_Open_Opps_USD_DPK {get; set {Aggregate_Open_Opps_USD_DPK = (value == null) ? 0 : value;}}
		public Decimal Aggregate_Open_Opps_USD_IM {get; set {Aggregate_Open_Opps_USD_IM = (value == null) ? 0 : value;}}
		public Decimal Aggregate_Open_Opps_USD_OI {get; set {Aggregate_Open_Opps_USD_OI = (value == null) ? 0 : value;}}
		public Decimal Aggregate_Open_Opps_USD_Other {get; set {Aggregate_Open_Opps_USD_Other = (value == null) ? 0 : value;}}
		public Decimal Aggregate_Open_Opps_USD_PM {get; set {Aggregate_Open_Opps_USD_PM = (value == null) ? 0 : value;}}
		
		public Decimal Aggregate_Won_Opps_USD {get; set {Aggregate_Won_Opps_USD = (value == null) ? 0 : value;}}
		public Decimal Aggregate_Won_Opps_USD_DPK {get; set {Aggregate_Won_Opps_USD_DPK = (value == null) ? 0 : value;}}
		public Decimal Aggregate_Won_Opps_USD_IM {get; set {Aggregate_Won_Opps_USD_IM = (value == null) ? 0 : value;}}
		public Decimal Aggregate_Won_Opps_USD_OI {get; set {Aggregate_Won_Opps_USD_OI = (value == null) ? 0 : value;}}
		public Decimal Aggregate_Won_Opps_USD_Other {get; set {Aggregate_Won_Opps_USD_Other = (value == null) ? 0 : value;}}
		public Decimal Aggregate_Won_Opps_USD_PM {get; set {Aggregate_Won_Opps_USD_PM = (value == null) ? 0 : value;}}

		public Boolean Parent_Has_Compliance { get; set; }
		
		///////////////////////////////////////////////////
		// Constructor 
		///////////////////////////////////////////////////
		public AccountTotals() 
		{
			// all values are zero;
			// LDW field rewrite 
			// LDW 7/2/18 Adding compliance
			Aggregate_Num_Accounts = 0;
			Aggregate_Num_Assets = 0;
			Aggregate_Num_Compliance_Audits = 0;
			Aggregate_Num_Contacts = 0;
			Aggregate_Num_Open_Cases = 0;
			
			Aggregate_Num_Open_Opps = 0;
			Aggregate_Num_Open_Opps_DPK = 0;
			Aggregate_Num_Open_Opps_IM = 0;
			Aggregate_Num_Open_Opps_OI = 0;
			Aggregate_Num_Open_Opps_Other = 0;
			Aggregate_Num_Open_Opps_PM = 0;
			
			Aggregate_Num_Won_Opps = 0;
			Aggregate_Num_Won_Opps_DPK = 0;
			Aggregate_Num_Won_Opps_IM = 0;
			Aggregate_Num_Won_Opps_OI = 0;
			Aggregate_Num_Won_Opps_Other = 0;
			Aggregate_Num_Won_Opps_PM = 0;
			
			Aggregate_Open_Opps_USD = 0;
			Aggregate_Open_Opps_USD_DPK = 0;
			Aggregate_Open_Opps_USD_IM = 0;
			Aggregate_Open_Opps_USD_OI = 0;
			Aggregate_Open_Opps_USD_Other = 0;
			Aggregate_Open_Opps_USD_PM = 0;
			
			Aggregate_Won_Opps_USD = 0;
			Aggregate_Won_Opps_USD_DPK = 0;
			Aggregate_Won_Opps_USD_IM = 0;
			Aggregate_Won_Opps_USD_OI = 0;
			Aggregate_Won_Opps_USD_Other = 0;
			Aggregate_Won_Opps_USD_PM = 0;
			
			Parent_Has_Compliance = false;
		}
		
		public AccountTotals(AccountTotals copyFrom) 
		{ 
			// Set member variables - make sure we don't have any null values.
			// LDW field rewrite 
			// LDW 7/2/18 Adding compliance
			Aggregate_Num_Accounts = copyFrom.Aggregate_Num_Accounts;
			Aggregate_Num_Assets = copyFrom.Aggregate_Num_Assets;
			//system.debug('num assets 4 ' + Aggregate_Num_Assets + ', ' + copyFrom.Aggregate_Num_Assets);
			
			Aggregate_Num_Compliance_Audits = copyFrom.Aggregate_Num_Compliance_Audits;
			
			Aggregate_Num_Contacts = copyFrom.Aggregate_Num_Contacts;
			Aggregate_Num_Open_Cases = copyFrom.Aggregate_Num_Open_Cases;
			
			Aggregate_Num_Open_Opps = copyFrom.Aggregate_Num_Open_Opps;
			Aggregate_Num_Open_Opps_DPK = copyFrom.Aggregate_Num_Open_Opps_DPK;
			Aggregate_Num_Open_Opps_IM = copyFrom.Aggregate_Num_Open_Opps_IM;
			Aggregate_Num_Open_Opps_OI = copyFrom.Aggregate_Num_Open_Opps_OI;
			Aggregate_Num_Open_Opps_Other = copyFrom.Aggregate_Num_Open_Opps_Other;
			Aggregate_Num_Open_Opps_PM = copyFrom.Aggregate_Num_Open_Opps_PM;
			
			Aggregate_Num_Won_Opps = copyFrom.Aggregate_Num_Won_Opps;
			Aggregate_Num_Won_Opps_DPK = copyFrom.Aggregate_Num_Won_Opps_DPK;
			Aggregate_Num_Won_Opps_IM = copyFrom.Aggregate_Num_Won_Opps_IM;
			Aggregate_Num_Won_Opps_OI = copyFrom.Aggregate_Num_Won_Opps_OI;
			Aggregate_Num_Won_Opps_Other = copyFrom.Aggregate_Num_Won_Opps_Other;
			Aggregate_Num_Won_Opps_PM = copyFrom.Aggregate_Num_Won_Opps_PM;
			
			Aggregate_Open_Opps_USD = copyFrom.Aggregate_Open_Opps_USD;
			Aggregate_Open_Opps_USD_DPK = copyFrom.Aggregate_Open_Opps_USD_DPK;
			Aggregate_Open_Opps_USD_IM = copyFrom.Aggregate_Open_Opps_USD_IM;
			Aggregate_Open_Opps_USD_OI = copyFrom.Aggregate_Open_Opps_USD_OI;
			Aggregate_Open_Opps_USD_Other = copyFrom.Aggregate_Open_Opps_USD_Other;
			Aggregate_Open_Opps_USD_PM = copyFrom.Aggregate_Open_Opps_USD_PM;
			
			Aggregate_Won_Opps_USD = copyFrom.Aggregate_Won_Opps_USD;
			Aggregate_Won_Opps_USD_DPK = copyFrom.Aggregate_Won_Opps_USD_DPK;
			Aggregate_Won_Opps_USD_IM = copyFrom.Aggregate_Won_Opps_USD_IM;
			Aggregate_Won_Opps_USD_OI = copyFrom.Aggregate_Won_Opps_USD_OI;
			Aggregate_Won_Opps_USD_Other = copyFrom.Aggregate_Won_Opps_USD_Other;
			Aggregate_Won_Opps_USD_PM = copyFrom.Aggregate_Won_Opps_USD_PM;
			
			Parent_Has_Compliance = copyFrom.Parent_Has_Compliance;
		} 
	}
}