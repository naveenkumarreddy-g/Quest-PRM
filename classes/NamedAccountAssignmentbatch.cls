global class NamedAccountAssignmentbatch implements Database.Batchable<sObject>,Database.AllowsCallouts{
	//LDW 1/11/2023 repurposing this to populate named account field on account when accounts added/removed from 
	//   territory's "manually assigned accounts"

	// https://developer.salesforce.com/docs/atlas.en-us.object_reference.meta/object_reference/sforce_api_objects_objectterritory2association.htm
	// If you delete associations, you can query them for up to 12 hours. Keep in mind that deleted associations bypass the recycle bin.

    //This is using 'ALL ROWS' in the query which will grab accounts added to territories (added as named accounts) PLUS those
    //  removed from territories (no longer named accounts).
    
	public static string querySelect = 'select objectId, territory2.name, territory2.Territory2Type.MasterLabel ';
	public static string queryFrom = 'from ObjectTerritory2Association ';
	public static string queryCause = 'Territory2Manual';
	public static string queryState = 'Active';
	public static string queryWhere = 'where AssociationCause =:queryCause and territory2.territory2Model.state = :queryState ';

    public static final String RUTYPE_ALLPART1 = 'All Accounts - In Territories';
    public static final String RUTYPE_ALLPART2 = 'All Accounts - No Longer Named';

	global string sql = '';
	global integer batchSize = 25;
	global set<id> accountIds;
	global set<id> territoryIds;
	global DateTime queryDate = DateTime.now();
    global string runType = '';

	public static string queryStringAllRows()
	{
		return querySelect + queryFrom + queryWhere + ' ALL ROWS';
	}
	public static string queryString()
	{
		return querySelect + queryFrom + queryWhere;
	}

	public static void createBatch_byPreviousMinutes(integer batchSize, integer minutes) {

        system.debug('createBatch_byPreviousMinutes - batchSize ' + batchSize + ', minutes ' + minutes);
        
		if (minutes == 0) 
		{
			system.debug('createBatch_byPreviousMinutes - minutes paramter cannot be 0');
			return;
		}
		
		Datetime theDate = Datetime.now().addMinutes(-minutes);
		queryWhere += ' and SystemModstamp >= :queryDate';

        String query = queryStringAllRows();
        system.debug(query);

        NamedAccountAssignmentbatch batchable = new NamedAccountAssignmentbatch(query, theDate, batchSize);
        
	    Id batchInstanceId = database.executebatch(batchable, batchSize);
        system.debug('Batch Instance ID : '+ batchInstanceId);
    }

	public static void createBatch_byPreviousHours(integer batchSize, integer hours) {

        system.debug('createBatch_byPreviousHours - batchSize ' + batchSize + ', hours ' + hours);
        
		if (hours == 0) 
		{
			system.debug('createBatch_byPreviousHours - hours paramter cannot be 0');
			return;
		}
		
		Datetime theDate = Datetime.now().addHours(-hours);
		queryWhere += ' and SystemModstamp >= :queryDate';

        String query = queryStringAllRows();
        system.debug(query);

        NamedAccountAssignmentbatch batchable = new NamedAccountAssignmentbatch(query, theDate, batchSize);
        
	    Id batchInstanceId = database.executebatch(batchable, batchSize);
        system.debug('Batch Instance ID : '+ batchInstanceId);
    }

	public static void createBatch_byAccountId(integer batchSize, Set<id> accountIds) {

        system.debug('createBatch_byAccountId - batchSize ' + batchSize + ', id count ' + accountIds.size());
        
		if (accountIds == null || accountIds.size() == 0) 
		{
			system.debug('createBatch_byAccountId - account id set is empty');
			return;
		}

		String query = 'select id, name from account where id in :accountIds';
		system.debug(query);

        NamedAccountAssignmentbatch batchable = new NamedAccountAssignmentbatch(query, accountIds, null, batchSize);
        
	    Id batchInstanceId = database.executebatch(batchable, batchSize);
        system.debug('Batch Instance ID : '+ batchInstanceId);
    }

    Webservice static void createBatch_forTerritory(integer batchSize, id territoryId)
    {
		system.debug('createBatch_forterritory has id ' + territoryId + ' and batch size ' + batchSize);
        createBatch_byTerritoryId(batchSize, new set<id>{territoryId});
    }
    
	public static void createBatch_byTerritoryId(integer batchSize, Set<id> territoryIds) {

        system.debug('createBatch_byTerritoryId - batchSize ' + batchSize + ', id count ' + territoryIds.size());
        
		if (territoryIds == null || territoryIds.size() == 0) 
		{
			system.debug('createBatch_byTerritoryId - territory id set is empty');
			return;
		}

		queryWhere = 'where Territory2Id in :territoryIds';

		String query = queryString();
		system.debug(query);

        NamedAccountAssignmentbatch batchable = new NamedAccountAssignmentbatch(query, null, territoryIds, batchSize);
        
	    Id batchInstanceId = database.executebatch(batchable, batchSize);
        system.debug('Batch Instance ID : '+ batchInstanceId);
    }

    Webservice static void createBatch_forAllAccounts(integer batchSize)
    {
		system.debug('createBatch_forAllAccounts has batch size ' + batchSize);
        createBatch_allAccounts(batchSize);
    }
    
    public static void createBatch_allAccounts(integer batchSize) {
		set<id> idSet = new set<id>();
        
        system.debug('createBatch_allAccounts - batchSize ' + batchSize);
        
        string sql = 'select id from account where id in (select objectId from ObjectTerritory2Association where AssociationCause = \'Territory2Manual\' and territory2.territory2Model.state = \'Active\') ';
        
        NamedAccountAssignmentbatch batchable = new NamedAccountAssignmentbatch(RUTYPE_ALLPART1, sql, batchSize);
        
	    Id batchInstanceId = database.executebatch(batchable, batchSize);
        system.debug('Batch Instance ID : '+ batchInstanceId);
    }
    
	public NamedAccountAssignmentbatch(string sql, set<id> acctIdSet, set<id> terrIdSet, integer batchSize)
	{
		this.sql = sql;
		this.accountIds = acctIdSet;
		this.territoryIds = terrIdSet;
		this.batchSize = batchSize;
	}

	public NamedAccountAssignmentbatch(string sql, dateTime queryDate, integer batchSize)
	{
		this.sql = sql;
		this.accountIds = null;
		this.territoryIds = null;
		this.queryDate = queryDate;
		this.batchSize = batchSize;
	}

    public NamedAccountAssignmentbatch(string runType, string sql, integer batchSize)
	{
		this.sql = sql;
		this.accountIds = null;
		this.territoryIds = null;
		this.queryDate = null;
		this.batchSize = batchSize;
        this.runType = runType;
	}
    
	// Start Method
	global Database.QueryLocator start(Database.BatchableContext BC){
		system.debug('start, sql = ' + sql);
		system.debug('start, queryCause = ' + queryCause);
		system.debug('start, queryState = ' + queryState);
		system.debug('start, accountIds = ' + accountIds);
		system.debug('start, territoryIds = ' + territoryIds);
		system.debug('start, queryDate = ' + queryDate);
        system.debug('start, runType = ' + runType);

		return Database.getQueryLocator(sql);
	}

	// Execute Logic
	global void execute(Database.BatchableContext BC, List<sObject>scope){
		system.debug('execute');

		//Get the account Ids
		set<id> accountIdSet = new set<id>();
		for (sObject q : scope)
        {
			//What object did we query for - account to territory associations or accounts themselves?
			if (Schema.ObjectTerritory2Association.getSObjectType() == q.id.getSObjectType())
			{
				ObjectTerritory2Association a = (ObjectTerritory2Association)q;
				if (Schema.Account.getSObjectType() == a.ObjectId.getSobjectType()) 
					accountIdSet.add(a.objectId);
			}
			else if (Schema.Account.getSObjectType() == q.id.getSObjectType())
			{
				accountIdSet.add(q.id);
			}
		}

		system.debug('found ' + accountIdSet.size() + ' account');

		//return if we have nothing
		if (accountIdSet == null || accountIdSet.size() == 0) return;

        List<errorlog__c> errors = processAccounts(accountIdSet);
        
        if (errors != null && errors.size() > 0)
        {
            system.debug('*** ldw named account - errors ' + errors);
            
            insert errors;
            
            Messaging.SingleEmailMessage emailNotify = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] { label.Named_Account_Email };
                emailNotify.setToAddresses(toAddresses);
            emailNotify.setSubject('NamedAccountAssignmentBatch - Completed with Errors');
            string body = 'NamedAccountAssignmentBatch failed for accounts:\r\n\r\n';
            for (errorlog__c s : errors)
            {
                body += s.Source_Record_Id__c + '\r\n';
            }
            emailNotify.setPlainTextBody(body);     
            
            if(!Test.isRunningTest())
            {
                Messaging.sendEmail(new Messaging.SingleEmailMessage[] { emailNotify });        
            }
        }                                
        
	}
    
    global List<errorlog__c> processAccounts(set<id> accountIdSet)
    {
		//Get the accounts
		map<id, account> acctMap = new map<id, account>([select id, name, named_account_teams__c, Named_Account_Reps__c from account where id in :accountIdSet]);

		//Get the territories (avoiding a sub-query because it has record count limitations)
		map<id, List<ObjectTerritory2Association>> acctTerrMap = new Map<id, List<ObjectTerritory2Association>>();
		queryWhere += ' and ObjectId in :accountIdSet ';
		string query = queryString() + ' order by objectid, territory2.territory2type.masterlabel ';

		system.debug('execute : sql = ' + query);

		set<id> territoryIdSet = new set<id>();

		//Store the territory associations in a map for quick lookup
		for (ObjectTerritory2Association obj : database.query(query))
		{
			if (!acctTerrMap.containskey(obj.ObjectId)) acctTerrMap.put(obj.ObjectId, new list<ObjectTerritory2Association>());
			acctTerrMap.get(obj.ObjectId).add(obj);
			territoryIdSet.add(obj.territory2Id);
		}

		//Get the users for those territories
		Map<id, set<string>> terrUsersMap = new map<id, set<string>>();
		for (UserTerritory2Association ut : [select id, Territory2Id, Territory2.name, RoleInTerritory2, UserId, user.name
											from UserTerritory2Association where territory2Id in :territoryIdSet and user.isactive = true])
		{
			if (!terrUsersMap.containskey(ut.Territory2Id)) terrUsersMap.put(ut.Territory2Id, new set<string>());
			terrUsersMap.get(ut.Territory2Id).add(ut.user.name);
		}

		//Update accounts
		for (id acctId : acctMap.keyset())
		{
			Account acct = acctMap.get(acctId);

			system.debug('working on account ' + acct.name);

			//Do the concatenation of territory types (sales team names) and rep names
			set<string> valList = new set<string>();
			set<string> nameList = new set<string>();

			if (acctTerrMap.containskey(acctId))
			{
				for (ObjectTerritory2Association a : acctTerrMap.get(acctId))
				{
					//Add the territory type (sales team) to the list
					valList.add(a.territory2.Territory2Type.MasterLabel);

					//Add the territory's reps to the list
					if (terrUsersMap.containskey(a.territory2Id))
					{
						nameList.addall(terrUsersMap.get(a.territory2Id));
					}
				}
			}
			string val = valList.size() == 0 ? '' : string.join(new list<string>(valList), ';');
			string names = nameList.size() == 0 ? '' : string.join(new List<string>(nameList), ';');

			system.debug('setting named account field to ' + val);
			system.debug('setting named account reps field to ' + names);

			if (val.length() > 255) val = val.left(255);
			if (names.length() > 2000) names = names.left(2000);
			
			acctMap.get(acctId).Named_Account_Teams__c = val;
			acctMap.get(acctId).Named_Account_Reps__c = names;
		}		

        List<errorlog__c> errors = new list<errorlog__c>();
        
        //Update individually to store any errors
        Database.SaveResult [] updateResult = Database.update(acctMap.values(), false);
        
        for (integer i=0; i< updateResult.size(); i++)
        {
            if (!updateResult[i].isSuccess())
            {
                for (Database.Error e : updateResult[i].getErrors())
                { 
                    system.debug('*** ldw expired renewal batch error ' + e.getMessage());
                    string sMsg = acctMap.values()[i].name + ' (' + acctMap.values()[i].id + '): ' + e.getMessage();
                    
                    errorLog__c log = new errorLog__c(Description__c = sMsg, Source__c = 'NamedAccountAssignmentBatch',
									Severity__c = 'High', Source_Record_Id__c = acctmap.values()[i].id);
                    errors.add(log);                  
                }
            }
        } 

        if (test.isRunningTest()) errors.add(new errorlog__c(description__c = 'this is a test'));
        
        return errors;
    }
    
	global void finish(Database.BatchableContext BC){
        system.debug('in finish, run type = ' + runType);

        if (runType == RUTYPE_ALLPART1)
        {
            // Queue up the job to run again for accounts no longer named
            system.debug('*** ldw doing all accounts part 2');
        
            string sql = 'select id from account where id not in (select objectId from ObjectTerritory2Association where AssociationCause = \'Territory2Manual\' and territory2.territory2Model.state = \'Active\') and Named_Account_Teams__c != null';
            
            NamedAccountAssignmentbatch batchable = new NamedAccountAssignmentbatch(RUTYPE_ALLPART2, sql, batchSize);
            
            Id batchInstanceId = database.executebatch(batchable, batchSize);
            system.debug('Batch Instance ID : '+ batchInstanceId);
        }
        
		// Logic to be Executed at finish
		// Get the ID of the AsyncApexJob representing this batch job
		// from Database.BatchableContext.
		// Query the AsyncApexJob object to retrieve the current job's information.
		String batchemail = label.Named_Account_Email;
		AsyncApexJob a = [SELECT Id, Status, NumberOfErrors, JobItemsProcessed,
						  TotalJobItems, CreatedBy.Email
						  FROM AsyncApexJob WHERE Id =
						  :BC.getJobId()];
		// Send an email to the Apex job's submitter notifying of job completion.
		Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
		String[] toAddresses = new String[] {batchemail};
			mail.setToAddresses(toAddresses);
        
        string subject = 'Named Account Realignment ';
        if (runType != null && runType != '') subject += '(' + runType + ') ';
        
		mail.setSubject(subject + a.Status);
		mail.setPlainTextBody
			('The batch Apex job processed ' + a.TotalJobItems +
			 ' batches with '+ a.NumberOfErrors + ' failures.');
		Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
	}
}