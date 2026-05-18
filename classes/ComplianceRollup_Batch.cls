//*********************************************************************************** 
//
//  ComplianceRollup_Batch
//
//  Desciption:
//  Splitting this out from account rollups.  The account rollups runs into issues with large hierarchies, either heap
//  errors or CPU time out.  Compliance alerts needs to be 100% accurate so we need to de-couple it from rollups to ensure
//  that it runs without errors.
//
//  Test Class:  ComplianceRollup_Batch_Test (94% 8/9/18) 
//
//  History:
//  LDW 8/6/18 Original version
//  
// ***********************************************************************************

global with sharing class ComplianceRollup_Batch implements Database.Batchable<sObject>
{
    
    public class RollupException extends Exception {}

    public static final Integer RU_DEFAULT_BATCHSIZE = 5;
    public static final Integer RU_DEFAULT_BATCHSIZE_UP = 1;    //LDW Anand said batch size 1 is OK to help with CPU and heap
    
    public static final String RUTYPE_RELATEDOBJS = 'RelatedRollup';
    public static final String RUTYPE_UP = 'UPRollup';
    public static final String RUTYPE_PARENTFLAG = 'ParentFlag';
    public static final String RUTYPE_NOTINHIER = 'NotInHier';
    
    public static final String HIDDEN_RECORDS = 'Hidden Record';
    
    global integer m_iLimit = 0;        // Need this to limit the amount of processing for unit test purposes.
    global String  m_strType = null;    // RelatedObjs, UPRollup or NotInHier
    global integer m_iBatchSize = 0;    // Number of records to process per batch. If null, then use default values from NumberSetting (Custom Setting)
    global Boolean m_bFull = false;     // If true, chain all 3 batch types. If false, just run specified batch type
    global string m_sWhere1 = null;  
    global string m_sWhere2 = null;
    
    // Default batch sizes for each type of process are stored in custom setting (NumberSetting) fields.
    global static Map<String, String>   m_mapTypeToSettingName = new Map<String, String>{RUTYPE_RELATEDOBJS => 'RollupRelatedObjs_BatchSize',
                                                                                         RUTYPE_UP => 'RollupAccounts_BatchSize',
                                                                                         RUTYPE_NOTINHIER => 'RollupNotInHier_BatchSize'};
    
    //-----------------------------------------------------------------------
    // Other ways to call:
    // 
    //		ComplianceRollup_Batch batchARCalc = new ComplianceRollup_Batch(0, null, null, false);
    //      batchARCalc.doRelatedRollup(listAccounts);
    //
    //		ComplianceRollup_Batch batchARCalc = new ComplianceRollup_Batch(0, null, null, false);
	//		batchARCalc.doUPParentRollup(listUPAccount);
    // ----------------------------------------------------------------------
    
                                                                                             
                                                                                             
                                                                                             
    //----------------------------------------------------------------------- 
    //  runComplianceRollupBatchFull
    //
    //  This method is provided in order to initiate the batch job from any Apex code.
    //  Standard default parameters used. All processes are run in succession.
    //
    //  iLimit - determines the number of records to be processed.
    //----------------------------------------------------------------------- 

    global static ID runComplianceRollupBatchFull(integer iLimit)
    {
        return runComplianceRollupBatch(iLimit, RUTYPE_RELATEDOBJS, null, true, null, null);
    }
    
    //------------------------------------------------------------------------------------------------ 
    //  This method is provided in order to process a specific account hierarchy.  It is 
    //  called from compliance trigger when project phase changes.
    //  
    //  iLimit - determines the number of records to be processed, typically null
    //  accountIds - list of account IDs to process. will process the entire hierarchy not just these specific accounts.
    //------------------------------------------------------------------------------------------------ 

    global static ID runComplianceRollupBatchSelect(integer iLimit, List<Id> accountIds)
    {
        if (accountIds != null)
        {
            system.debug('*** ldw in runComplianceRollupBatchSelect ' + accountIds);
            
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
                string ids = '';
                for(Id i:idset) {
                    if (ids != '') ids += ',';
                    ids += '\'' + i + '\'';
                }
                
                //Clear list - save heap space
                idset.clear();
                
                sWhere = 'insitucah__ultimate_parent__c in (' + ids + ')';
                string sWhere2 = 'id in (' + ids + ')';	//Pass 2 is on the hierarchy itself
                
                system.debug('*** ldw account query string is: ' + sWhere);
                
                //null batch size pulls from the custom settings
                return runComplianceRollupBatch(iLimit, RUTYPE_RELATEDOBJS, null, true, sWhere, sWhere2);
            }
        } 
        else 
        {
          throw new RollupException('Account ID list is null');
        }
    }    

    //----------------------------------------------------------------------- 
    //  This method is provided in order to initiate the batch job with customizable parameters.
    //  It is specifically used when chaining the processes to run in succession. 
    //  
    //  iLimit - determines the number of records to process.  typically null
    //  strType - RUTYPE_RELATEDOBJS: pass 1, counts compliance records per account
    //  		  RUTYPE_UP: pass 2, calculates aggregate count & parent audit flag throughout the entire heirarchy
    //  		  RUTYPE_NOTINHIER: pass 3, cleans up rollup records for accounts not in any hierarchy
    //  iBatchSize - number of records to process.  when null, pulls from custom setting
    //  bFull - used to chain batch jobs to process all 3 types above in sequence
    //  sWhere - where clause identifying specific accounts to process, for pass #1
    //  sWhere2 - where clause identifying specific hierarchies to process, for pass #2
    //----------------------------------------------------------------------- 

    global static ID runComplianceRollupBatch(integer iLimit, String strType, integer iBatchSize, Boolean bFull, string sWhere, string sWhere2)
    {
        Id idJob = null;
        
        // If the Batch size is null, get the value from the custom setting: NumberSetting
        if (iBatchSize == null)
        {
            iBatchSize = RU_DEFAULT_BATCHSIZE;
            if (strType == RUTYPE_UP) iBatchSize = RU_DEFAULT_BATCHSIZE_UP;
            if (test.isRunningTest()) iBatchSize = 10;
            
            String strSettingName = ComplianceRollup_Batch.m_mapTypeToSettingName.get(strType);
            NumberSetting__c setting = CustomSettings.NumberSetting(strSettingName);
            if (setting != null && setting.ConfigNumber__c != null)
                iBatchSize = setting.ConfigNumber__c.intValue();
        }
        
        system.debug('*** ldw runComplianceRollupBatch. strType = ' + strType + ', iBatchSize = ' + iBatchSize);
            
        // The calculation is going to be done in batch. Create an instance of the Apex Batch class and initiate the batch processing.
        ComplianceRollup_Batch batchARCalc = null;
        if (sWhere == null || sWhere == '')
        {
            system.debug('*** ldw no where clause');
            batchARCalc = new ComplianceRollup_Batch(iLimit, strType, iBatchSize, bFull);
        }
        else
        {
            system.debug('*** ldw passing where clause: ' + sWhere);
            batchARCalc = new ComplianceRollup_Batch(iLimit, strType, iBatchSize, bFull, sWhere, sWhere2);
        }
        
        // The calculation is going to be done in batch. Create an instance of the Apex Batch class and
        // initiate the batch processing.
        idJob = database.executeBatch(batchARCalc, iBatchSize);
        system.debug('*** ldw Batch job successfully queued. ID = ' + idJob);
            
        return idJob;
    }
    

     // Constructor
    global ComplianceRollup_Batch (integer iLimit, string strType, integer iBatchSize, Boolean bFull)
    {
        m_iLimit = iLimit;  
        m_strType = strType;
        m_iBatchSize = iBatchSize;  
        m_bFull = bFull;  
    }
    global ComplianceRollup_Batch (integer iLimit, string strType, integer iBatchSize, Boolean bFull, string sWhere, string sWhere2)
    {
        m_iLimit = iLimit;  
        m_strType = strType;
        m_iBatchSize = iBatchSize;  
        m_bFull = bFull;  
        m_sWhere1 = sWhere;   	//pass 1
        m_sWhere2 = sWhere2;	//pass 2
        system.debug('*** ldw in constructor setting where ' + m_sWhere1);
        system.debug('*** ldw in constructor setting where2 ' + m_sWhere2);
    }
    
    
    global Database.QueryLocator start(Database.BatchableContext BC)
    {
        // Query String that drives the batch process - Find all Top Level accounts.
        String sQuery;

        if (m_strType == RUTYPE_RELATEDOBJS)
        {
            // Query all Accounts that are in a hierarchy, does a requery when processing so only need the ID
            sQuery = 'SELECT id, name, site, Compliance_on_Me__c ' +
                     ' FROM Account WHERE InSituCah__Ultimate_Parent__c != null and recordtype.name != :HIDDEN_RECORDS ';
            
            // Add where clause to process specific accounts; else standard "where" is to process all currently with an alert
            if (m_sWhere1 != null)
            {
                sQuery += ' and ' + m_sWhere1;
            }
            else
            {
                sQuery += ' and (compliance_any_on_me__c > 0 or compliance_on_child__c > 0 or compliance_on_parent__c > 0) ';
            }
            
            system.debug('*** ldw query locator relatedobjs: ' + sQuery);
            
        }
        else if (m_strType == RUTYPE_UP || m_strType == RUTYPE_PARENTFLAG)
        {
            // Query all ultimate parent records 
            sQuery = 'SELECT id FROM InSituCah__Ultimate_Parent__c';

            // Add where clause to process specific hierarchies
            if (m_sWhere2 != null)
            {
                sQuery += ' where ' + m_sWhere2;
            }
            else
            {
                //Use the standard where              
                sQuery += ' where id in (select insitucah__ultimate_parent__c from account where compliance_any_on_me__c > 0 or compliance_on_child__c > 0 or compliance_on_parent__c > 0) ';
            }
            
            system.debug('*** ldw query locator up: ' + sQuery);
            
        }
        else if (m_strType == RUTYPE_NOTINHIER)
        {
            // Query for any account that is not in a hierarchy and has a value in any of the Parent Total fields.          
            sQuery = 'SELECT id, Name, InSituCah__Ultimate_Parent__r.ID, Number_of_Account_Rollups__c, ' +
                   '  (select id, Aggregate_Num_Compliance_Audits__c,  Parent_Compliance_Audit__c ' +
                         'from account_rollups__r) ' +
                     ' FROM Account WHERE InSituCah__Ultimate_Parent__c = null ' +
                         ' AND Number_of_Account_Rollups__c > 0 ' +
                         ' and recordtype.name != :HIDDEN_RECORDS ' +
                         ' and (compliance_any_on_me__c > 0 or compliance_on_child__c > 0 or compliance_on_parent__c > 0) ';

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
        else if (m_strType == RUTYPE_PARENTFLAG)
            doParentFlag(listObjects);
        else if (m_strType == RUTYPE_NOTINHIER)
            doNotInHier(listObjects);
    }
    
    // ------------------------------------------------------------------------------
    // Process each account, setting number of compliance audits on its rollup record.
    // Creates rollup record if necessary.  Deletes extra rollup records created as a result
    // of account merges.  Always updates the most recently updated one.
    // 
    // Also resets aggregate count to 0 so that the next step goes faster.
    // 
    // listObjects = list of accounts consisting of an entire hierarchy, can be multiple hierarchies
    // ------------------------------------------------------------------------------
    public void doRelatedRollup(sObject[] listObjects)
    {
        system.debug('*** ldw In doRelatedRollup() - listObjects.size() = ' + listObjects.size());
        
        // Build set of Account Ids for records that will be aggregated.
        List<Account> listAccts = (List<Account>)listObjects;
        Set<ID> setAcctIds = new Set<ID>();
        for (Account acct : listAccts)
        {
            setAcctIds.add(acct.ID);
        }

		// updating account rollup records with the number of "active" compliance audit records.  
		// inserting rollup records for accounts that don't have one yet.  deleting rollup records
		// for accounts that have been merged and have more than one rollup record.
        List<Account_Rollup__c> listAcctRollupsToUpsert = new List<Account_Rollup__c>();
        List<Account_Rollup__c> listAcctRollupsToDelete = new List<Account_Rollup__c>();
		
        //Compliance_On_Me__c = Filter Criteria:  (Project Phase EQUALS Identify, Discover, Evaluate, Create, Negotiate, Notified) AND (Record TypeEQUALSCompliance Audit)
        
        for (Account acct : [SELECT ID, Name, Site, Compliance_on_Me__c, InSituCah__Ultimate_Parent__c,
                     (select id, Num_Compliance_Audits__c, Aggregate_Num_Compliance_Audits__c, Parent_Compliance_Audit__c
                      from account_rollups__r order by lastmodifieddate desc)
                     from account where id in :setAcctIds and recordtype.name != :HIDDEN_RECORDS])
        {
            system.debug('*** ldw In doRelatedRollup: working on account ' + acct.name + ' ' + acct.site + ' ' + acct.Compliance_on_Me__c);
            
            //Get the rollup related list record 
            Account_Rollup__c roll = null;
            if (acct.account_rollups__r == null || acct.account_rollups__r.size() == 0)
            {
                system.debug('*** ldw In doRelatedRollup: account has no rollup record, creating');
                roll = new Account_Rollup__c(Account__c = acct.id, num_compliance_Audits__c = 0, aggregate_num_compliance_Audits__c = 0, parent_compliance_audit__c = false);
            }
            else
            {
                roll = acct.account_rollups__r[0];
                if (acct.account_rollups__r.size() > 1)
                {
                    system.debug('*** ldw In doRelatedRollup: account has ' + acct.account_rollups__r.size() + ' rollup records, deleting extras');
                    for (integer i = 1; i < acct.account_rollups__r.size(); i++)
                    {
                        listAcctRollupsToDelete.add(acct.account_rollups__r[i]);
                    }
                }
            }

            // Get the count.  Can't clear out aggregate & parent flag because that clears out the compliance alert until
            // the next passes run.  It's fine for doing one account at a time, however if the whole batch runs - which
            // takes 12 hours - then all of the alerts are messed up for that entire time.
            roll.Num_Compliance_Audits__c = acct.Compliance_on_Me__c;
            
            listAcctRollupsToUpsert.add(roll);
        }

        // Only update account rollups whose value has changed.
        if (listAcctRollupsToUpsert != null && listAcctRollupsToUpsert.size() > 0)
        {
            system.debug('*** ldw In doRelatedRollup() - listAcctRollupsToUpsert.size() = ' + listAcctRollupsToUpsert.size());
            upsert listAcctRollupsToUpsert;
        }
        
        // Delete any extra rollup records resulting from account merges
        if (listAcctRollupsToDelete != null && listAcctRollupsToDelete.size() > 0)
        {
            system.debug('*** ldw In doRelatedRollup() - listAcctRollupsToDelete.size() = ' + listAcctRollupsToDelete.size());
            delete listAcctRollupsToDelete;
        }
    }


    // -----------------------------------------------------
    //  Processes each account, taking the number of compliance audit records from the rollup
    //  and pushes that up the tree to the parent's aggregate count.  Rewritten from what iTools
    //  originally gave us, their recursive method always going down the entire tree
    //  resulted in CPQ timeouts for larger hierarcies.
    //  
    //  This has to process one hierarchy at a time.
    //  
    //  listObjects = list of hierarchies
    // -----------------------------------------------------

    public void doUPParentRollup(InSituCah__Ultimate_Parent__c[] listObjects)
    {
        system.debug('*** ldw In doUPParentRollup: listObjects.size() = ' + listObjects.size());
        system.debug('*** ldw Heap size ' + Limits.getHeapSize() + ' out of ' + Limits.getLimitHeapSize());
        
        Map<Id, Account_rollup__c> mapRollups = new map<id, account_rollup__c>();
        
        //Get the UP IDs for the query        
        Set<Id> setUPIDs = new set<Id>();
        for (InSituCah__Ultimate_Parent__c acct : listObjects)
        {
            setUPIds.add(acct.id);
        }
        
        system.debug('*** ldw In doUPParentRollup: setUPIds.size() = ' + setUPIds.size());
        
        try
        {
            //Make a map of rollups by account id, for searching for parent.  Pass 1 should have taken care of any missing, any duplicates
            for (Account_Rollup__c r : [select id, account__c, account__r.name, account__r.site, account__r.parentid, Num_Compliance_Audits__c, Aggregate_Num_Compliance_Audits__c, Parent_Compliance_Audit__c, lastmodifieddate
                                        from account_rollup__c 
                                        WHERE account__r.InSituCah__Ultimate_Parent__c in :setUPIds and account__r.recordtype.name != :HIDDEN_RECORDS])
            {
                system.debug('*** ldw In doUPParentRollup: working on rollup ' + r.account__r.name + ' ' + r.account__r.site + ' with count ' + r.num_compliance_audits__c);

                //start with the aggregate count = the number of audits.  This 0's out a lot and makes processing below faster.
                // Tried doing this in pass #1 but when doing a full batch that leaves a the hierarchies not flagged correctly 
                // during the 12 hour run time.  Can achieve the same results here.  Assume everything is 0 and only populate 
                // up the tree if there is an actual count.
                r.Aggregate_Num_Compliance_Audits__c = r.Num_Compliance_Audits__c;
                mapRollups.put(r.account__c, r);
            }
            
            system.debug('*** ldw In doUPParentRollup: mapRollups.size() = ' + mapRollups.size() + ' ' + Limits.getHeapSize());
            
            //Clear heap
            setUPIds.clear();
            
            //for each record in the list 
            for (Account_Rollup__c roll : mapRollups.values())
            {
                system.debug('*** ldw In doUPParentRollup: working on account ' + roll.account__r.name + ' ' + roll.account__r.site);
                
                // Push the Num_Compliance_Audits__c up the tree if the value on this record is > 0.  Most are 0 so we can skip a lot of processing this way.
                if (roll.num_compliance_audits__c > 0)
                {
                    id parentId = roll.account__r.parentid;
                
                    system.debug('*** ldw In doUPParentRollup: accounts parent id is ' + parentid);

                    //If we have no parent here, we're at the top so just skip to the next
                    if (parentId == null)
                        continue;
                    else if (!mapRollups.containskey(parentid))
                    {
                        system.debug('*** ldw In doUPParentRollup: account has no rollup record, creating');
                        roll = new Account_Rollup__c(Account__c = parentId, num_compliance_Audits__c = 0, aggregate_num_compliance_Audits__c = 0, parent_compliance_audit__c = false);
                        mapRollups.put(parentid, roll);                            
                    }
                
                    while (parentId != null && mapRollups.containskey(parentId))
                    {
                        //Get the parent's rollup
                        account_rollup__c pRoll = mapRollups.get(parentId);
                        
                        system.debug('*** ldw In doUPParentRollup: parent account is ' + pRoll.account__r.name + ' ' + pRoll.account__r.site + ' count before is ' + pRoll.Aggregate_Num_Compliance_Audits__c);
                        
                        //Add child to the aggregate
                        pRoll.Aggregate_Num_Compliance_Audits__c += roll.Num_Compliance_Audits__c;

                        system.debug('*** ldw In doUPParentRollup: parents aggregate (after) is ' + pRoll.Aggregate_Num_Compliance_Audits__c);
                        
                        //Does the parent have a parent?
                        parentId = pRoll.account__r.parentid;

                        system.debug('*** ldw In doUPParentRollup: parents parent id is ' + parentid);
                        
                    } 
                }
            }
            
            if (mapRollups != null && mapRollups.size() > 0)
            {
                system.debug('*** ldw listAcctRollupsToUpdate.size() = ' + mapRollups.size());
                upsert mapRollups.values();
            }
        }        
        catch(Exception e)
        {   
            // Display error message. 
            throw new RollupException('The following error occurred while updating the records in the Account Hierarchy (doUPParentRollup): ' + e.getMessage() + '\r\n' + e.getStackTraceString());
        }
    }

    // -----------------------------------------------------
    //  Processes each account, setting the Parent Compliance flag on the rollup object.
    //  Sepearate from the above because that pushes up the tree, this pushes down.
    //  
    //  This has to process one hierarchy at a time.
    //  
    //  listObjects = list of hierarchies
    // -----------------------------------------------------

    public void doParentFlag (InSituCah__Ultimate_Parent__c[] listObjects)
    {
        system.debug('*** ldw In doParentFlag: listObjects.size() = ' + listObjects.size());
        system.debug('*** ldw Heap size ' + Limits.getHeapSize() + ' out of ' + Limits.getLimitHeapSize());
        
        Map<Id, Account_rollup__c> mapRollups = new map<id, account_rollup__c>();
      
        Map<Id, list<id>> mapTree = new map<id, list<id>>();
        
        //Get the UP IDs for the query - there should just be 1   
        Set<Id> setUPIDs = new set<Id>();
        for (InSituCah__Ultimate_Parent__c acct : listObjects)
        {
            setUPIds.add(acct.id);
        }
        system.debug('*** ldw In doParentFlag: setUPIds.size() = ' + setUPIds.size());

        listObjects.clear();
        
        try
        {
            //Make a map of rollups by account id, for searching for parent.  Pass 1 should have taken care of any missing, any duplicates
            for (Account_Rollup__c r : [select id, account__c, account__r.name, account__r.site, account__r.parentid, Num_Compliance_Audits__c, Parent_Compliance_Audit__c
                                        from account_rollup__c 
                                        WHERE account__r.InSituCah__Ultimate_Parent__c in :setUPIds and account__r.recordtype.name != :HIDDEN_RECORDS])
            {
                //start with the parent flag = false.  This 0's out a lot and makes processing below faster.
                // Tried doing this in pass #1 but when doing a full batch that leaves a the hierarchies not flagged correctly 
                // during the 12 hour run time.  Can achieve the same results here.  Assume everything is 0 and only populate 
                // up the tree if there is an actual count. 
                r.Parent_Compliance_Audit__c = false;               
                mapRollups.put(r.account__c, r);
            }
            
            setUPIds.clear();
            system.debug('*** ldw In doParentFlag: mapRollups.size() = ' + mapRollups.size() + ' ' + Limits.getHeapSize());
            
            id topAccount = null;
			set<id> hasAudit = new set<id>();
            
            //Build tree of parent ID to children IDs
            for (id a : mapRollups.keyset())
            {
                account_rollup__c r = mapRollups.get(a);

                system.debug('*** ldw In doParentFlag: working on account ' + r.account__r.name + ' ' + r.account__r.site);

                if (r.account__r.parentid == null) 
                {
                    topAccount = a;
                    system.debug('*** ldw In doParentFlag: topAccount id = ' + topAccount);
                }
                else
                {
                    if (!mapTree.containskey(r.account__r.parentid))
                        mapTree.put(r.account__r.parentid, new list<Id>());
                    mapTree.get(r.account__r.parentid).add(a);
                }
                
                if (r.Num_Compliance_Audits__c > 0)
                {
                    system.debug('*** ldw In doParentFlag: account ' + a + ' has an active compliance audit');
                    hasAudit.add(a);
                }
            }

            //if no accounts in the hierarchy have active audits, exit
            if (hasAudit == null || hasAudit.size() == 0)
            {
                system.debug('*** ldw In doParentFlag: no active compliance audits in the hierarchy, leaving');
                return;
            }
            
            system.debug('*** ldw In doParentFlag: found ' + hasAudit.size() + ' active audits in the hierarchy');
            
            if (topAccount == null)
            {
                system.debug('*** ldw In doParentFlag: top account is null');
            }
            if (topAccount != null && !mapRollups.containskey(topAccount))
            {
                system.debug('*** ldw In doParentFlag: top account is not in map');
                Account_Rollup__c roll = new Account_Rollup__c(Account__c = topAccount, num_compliance_Audits__c = 0, aggregate_num_compliance_Audits__c = 0, parent_compliance_audit__c = false);
                mapRollups.put(topAccount, roll);    
            }
            
            //If the top account has a compliance audit then just flag the whole tree and we're done
            account_rollup__c top = mapRollups.get(topAccount);
            
            if (top.Num_Compliance_Audits__c > 0)
            {
                system.debug('*** ldw In doParentFlag: top account has an active compliance audit.  flagging the whole tree');
                
                for (account_rollup__c r : mapRollups.values())
                {
                   if (r.id != top.id) r.Parent_Compliance_Audit__c = true; 
                }
            }
            else
            {
                //Process the ones with an active audit.  Set the "parent compliance flag" from them down
                set<id> mark = new set<id>();
                set<id> kids = getKids(hasAudit, mapTree);
                
                if (kids == null || kids.size() == 0)
                {
                    system.debug('*** ldw In doParentFlag: no children under the active compliance audits in the hierarchy, leaving');
                    return;
                }
                
                while (kids != null && kids.size() > 0)
                {
                    mark.addall(kids);

                    system.debug('*** ldw In doParentFlag: found ' + kids.size() + ' child accounts of the level above, now have ' + mark.size() + ' to mark');

                    kids = getKids(kids, mapTree);
                }
            
                system.debug('*** ldw In doParentFlag: marking parent flag on ' + mark.size() + ' total child accounts');
                for (id k : mark)
                {
                    if (mapRollups.containskey(k))
                        mapRollups.get(k).Parent_Compliance_Audit__c = true;
                }
                
            }
            
            system.debug('*** ldw updating rollups = ' + mapRollups.size());
            upsert mapRollups.values();
        }        
        catch(Exception e)
        {   
            // Display error message. 
            throw new RollupException('The following error occurred while updating the records in the Account Hierarchy (doParentFlag): ' + e.getMessage() + '\r\n' + e.getStackTraceString());
        }
    }    
    
    public Set<id> getKids(set<id> accts,  Map<Id, list<id>> mapTree)
    {
    	set<id> ret = new set<id>();
        
        for (id a : accts)
        {
            if (mapTree.containskey(a))
                ret.addall(mapTree.get(a));
        }
        return ret;
    }
    
    // -----------------------------------------------------
    //  This method provided to cleanup the rollup records for accounts not in hierarchies.
    // -----------------------------------------------------
    public void doNotInHier (Account[] listAccts)
    {
        // Iterate list of Accounts not in a hierarchy and set the values to null

        List<Account_Rollup__c> toUpdate = new List<Account_Rollup__c>();
          
        for (Account acct : listAccts)
        {
            //If we have a rollup, null it out otherwise just ignore.
            if (acct.account_rollups__r != null && acct.account_rollups__r.size() > 0)
            {            
                Account_Rollup__c roll = acct.account_rollups__r[0];
                
                roll.Aggregate_Num_Compliance_Audits__c = null;
                roll.Parent_Compliance_Audit__c = false;
                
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
        AsyncApexJob apexjobUP =  [SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems, CreatedBy.Email
                                    FROM AsyncApexJob WHERE Id = :idJob];

        // Because of test coverage issues in this class, need to create the 'failure' email message and only
        // send if there is truly a failure.
        // I can't seem to find a way to fail the job from a test.
        Messaging.SingleEmailMessage emailNotify = new Messaging.SingleEmailMessage();
        String[] toAddresses = new String[] {apexjobUP.CreatedBy.Email};
        emailNotify.setToAddresses(toAddresses);
        
        try {
            String[] ccAddresses = new String[] {label.ComplianceRollupErrorEmail};
            emailNotify.setCcAddresses(ccAddresses);
        } catch (Exception e) { }
        
        emailNotify.setSubject('Compliance Rollup Calculation - Completed with Errors');
        emailNotify.setPlainTextBody(
            'Your Compliance Rollup Calculation request completed, however the job reported ' + apexjobUP.NumberOfErrors + 
            ' errors. The accounts processed as part of the batch(es) in which errors occurred were not updated. If your Account ' +
            'Rollup Fields Calculation requests continue to fail, contact your system administrator.');
            
        // if the job did not complete successfully, then send an email to the job's submitter letting them know that there was a problem.
        if (apexjobUP.Status == 'Failed')
        {
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { emailNotify });
        }
        else if (m_bFull == true && m_strType == RUTYPE_RELATEDOBJS)
        {
            // Queue up the calc to roll up the values within the levels of the hierarchy.  Second pass is a batch of 1 to ensure 1 hierarchy at a time.
            system.debug('*** ldw carrying forward where clause: ' + m_sWhere2);
            ComplianceRollup_Batch.runComplianceRollupBatch(m_iLimit, RUTYPE_UP, 1, m_bFull, m_sWhere1, m_sWhere2);
        }
        else if (m_bFull == true && m_strType == RUTYPE_UP)	
        {
            // Queue up the calc to process the parent compliance audit flag throughout the hierarchy.  Third pass is a batch of 1 to ensure 1 hierarchy at a time.
            system.debug('*** ldw carrying forward where clause: ' + m_sWhere2);
            ComplianceRollup_Batch.runComplianceRollupBatch(m_iLimit, RUTYPE_PARENTFLAG, 1, m_bFull, m_sWhere1, m_sWhere2);
        } 
        else if (m_bFull == true && m_strType == RUTYPE_PARENTFLAG && (m_sWhere1 == null || m_sWhere1 == ''))	
        {
            // Queue up the calc to process accounts that are not in a hierarchy, but have a location value != 1.  Only do if we're not doing specific accounts
            ComplianceRollup_Batch.runComplianceRollupBatch(m_iLimit, RUTYPE_NOTINHIER, m_iBatchSize, m_bFull, m_sWhere1, m_sWhere2);
        }
    }
    
}