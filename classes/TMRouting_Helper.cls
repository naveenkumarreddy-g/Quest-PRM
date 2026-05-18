public with sharing class TMRouting_Helper {

  //
  public static string ACCOUNTS = 'Account';
  public static string LEADS = 'Lead';
  public static string TASKS = 'Task';
  public static string LEADS_TERR = 'Lead_Terr_List';
  public static string TERR_SEARCH = 'SRC Search';
  public static boolean USE_TEST_TERRITORIES = false;
  
  public static Map<id, List<territory>> getTerritories(string objectType, List <SObject> records)
  {
    Map<id, List<territory>> objToTerritoryMap = new map<id, list<territory>>();

    if (records == null || records.size() == 0) return null;

    Map<id, list<territory>> acctTerrMap = new map<id, list<territory>>();
    map<id, list<territory>> leadTerrMap = new map<id, list<territory>>();
    Map<id, account> dummyAccounts = new map<id, account>();

    system.debug('TMRouting_Helper.getTerritories ' + objectType + ' record count ' + records.size());
        

    map<id, id> eloquaMatchedAccountIds = new map<id, id>();
    map<id, id> domainMatchedAccountIds = new map<id, id>();

    //Check sObjectType
    if (objectType == ACCOUNTS) {
      for(Account acct : (list<Account>)records)
      {
        acctTerrMap.put(acct.id, new list<territory>());
      }
      objectType = 'Account';
    }
    else if (objectType == TERR_SEARCH){
      //This is one dummy account from the SRC search just needing to be inserted
      //dummyAccounts.put(null, (Account)records[0]);
    
      system.debug('TMRouting_Helper.getTerritories acctList ' + records.size());

      List<Account> acctList = new list<Account>();
      acctList.add((Account)records[0]);
      dummyAccounts.put('00Q000000000000000', acctList[0]);

      //If we're doing one account the user specified the account type. If we have two we're doing fed vs. commercial.
      if (records.size() > 1) {
        acctList.add((Account)records[1]);
        dummyAccounts.put('00Q000000000000FED', acctList[1]);
      }
      system.debug('TMRouting_Helper.getTerritories dummy acount ids ' + dummyAccounts.keyset());
    }
    else if (objectType == LEADS || objectType == LEADS_TERR){
      //LDW LMR-181 7/6/23 with responses, if eloqua new the lead was already a contact in our system the response would
      //  be associated to that contact.  Otherwise a lead was created.  Now everything is a lead which breakes named lead
      //  routing because no lead would ever be a named account.  Also D&B Segmentation based assignments because leads
      //  do not ever go through the D&B matching process.  Eloqua integration will now store the contact id in a new
      //  "matched contact id" field.  I'll use that to grab that contact's account's territories.  This helps named accounts
      //  and D&B segmentation routing because even though it's a lead (which would never have either of those types of 
      //  territories) we can assign it using that existing account's information.

      //LDW BKFX-7213 domain matching for the rest of named account fix.  If we don't have an eloqua matched contact try
      // finding the matching named account by domain.  Only for named, if we return a geo rep we ignore then reassign using
      // lead's info.  Since we can't call the assignment logic twice within the governor limits, if we find an account
      // for the same country & domain with at least one named territory, we'll use that account to try to find the named rep.
      //  If found, domain assignment result field set to "Named" so that we don't try again.  Else if not found we set it to
      //  "Geo" and let the batch job pick it up again to ignore domain attempt and just assign as regular geo lead.

      // LDW BKFX-7825 adding domain matching for D&B geo assignment. If we don't have an eloqua matched contact 
      // and domain matching failed to find named account, then see if we have a domain match on a D&B linked account. This will
      // improve geo matching when account is assigned using D&B Domestic Ultimate address in addition to Sales & Employee ranges.

      map<string, list<Lead>> domainCountryLeadsNamed = new map<string, list<lead>>();
      map<string, list<Lead>> domainCountryLeadsGeo = new map<string, list<lead>>();

      for(Lead l : (list<Lead>)records)
      {
        //If eloqua knows who the contact/account match is, store that separately.  If no contact id value then process as before.
        if (!string.isblank(l.Eloqua_Matched_Contact__r.AccountId)) {
          system.debug('getTerritories: have Eloqua Matched Contact ' + l.Eloqua_Matched_Contact__c + ' for lead ' + l.id);
          eloquaMatchedAccountIds.put(l.id, l.Eloqua_Matched_Contact__r.AccountId);
          acctTerrMap.put(l.eloqua_Matched_Contact__r.AccountId, new list<territory>());
          l.Domain_Assignment_Result__c = 'Skip';
        }
        //If we're doing leads (not territories for leads tab) and record is not queued for reprocessing, assume we're trying
        // named domain matching...as long as we have a domain to match.
        else if (objectType == LEADS && l.Domain_Assignment_Result__c != 'Try Geo' &&
            !string.isblank(l.country_name__c) && !string.isblank(l.domain__c)) {
          //Need to find accounts matching country & domain so store that string and the lead's id.  Can have many leads with that string.
          string key = l.country_name__c + l.domain__c;
          system.debug('getTerritories: trying Domain Match ' + key + ' for lead ' + l.id + ' ( status before ' + l.Domain_Assignment_result__c + ')');

          if (l.Domain_Assignment_Result__c == '') {
            if (!string.isblank(key) && !domainCountryLeadsNamed.containskey(key)) domainCountryLeadsNamed.put(key, new list<lead>());
            domainCountryLeadsNamed.get(key).add(l);
            l.Domain_Assignment_Result__c = 'Named';
          } 
          else {
            if (!string.isblank(key) && !domainCountryLeadsGeo.containskey(key)) domainCountryLeadsGeo.put(key, new list<lead>());
            domainCountryLeadsGeo.get(key).add(l);
            l.Domain_Assignment_Result__c = 'Try Domain Geo';
          }

          system.debug('getTerritories: status after is ' + l.Domain_Assignment_Result__c);
        }
        //If we're just getting territories for the territory assignments tab and we already did the domain match,
        //  return those territories (so the territories match the named rep assignment). 
        else if (objectType == LEADS_TERR && l.Domain_Assignment_Match__c != null)
        {
          system.debug('getTerritories: using previous domain assignment match for lead ' + l.id);
          acctTerrMap.put(l.Domain_Assignment_Match__c, new list<territory>());
          domainMatchedAccountIds.put(l.id, l.Domain_Assignment_Match__c);
        }
        //Else - already tried domain match & no results so retriggering, or no country/domain, then do geo
        else {
          system.debug('getTerritories: trying regular assignment for lead ' + l.id + ', setting status to Geo');
          leadTerrMap.put(l.id, new List<territory>());
          l.Domain_Assignment_Result__c = 'Geo';
        }
      }

      if (domainCountryLeadsNamed != null && domainCountryLeadsNamed.keyset() != null && domainCountryLeadsNamed.keyset().size() > 0) {
        doDomainMatch('Named', domainCountryLeadsNamed, acctTerrMap, leadTerrMap, domainMatchedAccountIds);
      }

      if (domainCountryLeadsGeo != null && domainCountryLeadsGeo.keyset() != null && domainCountryLeadsGeo.keyset().size() > 0) {
        doDomainMatch('Geo', domainCountryLeadsGeo, acctTerrMap, leadTerrMap, domainMatchedAccountIds);
      }

      objectType = 'Lead';
    }
      
    // Task assignment <-- I know this needs to be combined with above, ran out of time
    else if (objectType == TASKS) {
      map<string, list<Task>> domainCountryTasksNamed = new map<string, list<Task>>();
      map<string, list<Task>> domainCountryTasksGeo = new map<string, list<Task>>();

      for(Task t : (list<Task>)records)
      {
        //If eloqua knows who the contact/account match is, store that separately.  If no contact id value then process as before.
        if (!string.isblank(t.lead__r.Eloqua_Matched_Contact__r.AccountId)) {
          system.debug('getTerritories: have Eloqua Matched Contact ' + t.lead__r.Eloqua_Matched_Contact__c + ' for task ' + t.id + ' for lead ' + t.whoId);
            
          id acctId = t.lead__r.Eloqua_Matched_Contact__r.AccountId;
          if (!eloquaMatchedAccountIds.containskey(t.whoId)) eloquaMatchedAccountIds.put(t.whoId, acctId);
          if (!acctTerrMap.containskey(acctId)) acctTerrMap.put(acctId, new list<territory>());
          t.Domain_Assignment_Result__c = 'Skip';
        }
          
        //If record is not queued for reprocessing, assume we're trying named domain matching...as long as we have a domain to match.
        else if (t.Domain_Assignment_Result__c != 'Try Geo' &&
            !string.isblank(t.lead__r.country_name__c) && !string.isblank(t.lead__r.domain__c)) {
          //Need to find accounts matching country & domain so store that string and the lead's id.  Can have many leads with that string.
          string key = t.lead__r.country_name__c + t.lead__r.domain__c;
          system.debug('getTerritories: trying Domain Match ' + key + ' for task ' + t.id + ' for lead ' + t.whoid + ' ( status before ' + t.Domain_Assignment_result__c + ')');

          if (t.Domain_Assignment_Result__c == '') {
            if (!string.isblank(key) && !domainCountryTasksNamed.containskey(key)) domainCountryTasksNamed.put(key, new list<Task>());
            domainCountryTasksNamed.get(key).add(t);
            t.Domain_Assignment_Result__c = 'Named';
          } 
          else {
            if (!string.isblank(key) && !domainCountryTasksGeo.containskey(key)) domainCountryTasksGeo.put(key, new list<task>());
            domainCountryTasksGeo.get(key).add(t);
            t.Domain_Assignment_Result__c = 'Try Domain Geo';
          }

          system.debug('getTerritories: status after is ' + t.Domain_Assignment_Result__c);
        }

        //Else - already tried domain match & no results so retriggering, or no country/domain, then do geo
        else {
          system.debug('getTerritories: trying regular assignment for task ' + t.id + ' for lead ' + t.whoid + ', setting status to Geo');
          leadTerrMap.put(t.Whoid, new List<territory>());
          t.Domain_Assignment_Result__c = 'Geo';
        }
      }

      if (domainCountryTasksNamed != null && domainCountryTasksNamed.keyset() != null && domainCountryTasksNamed.keyset().size() > 0) {
        doDomainMatch('Named', domainCountryTasksNamed, acctTerrMap, leadTerrMap, domainMatchedAccountIds);
      }

      if (domainCountryTasksGeo != null && domainCountryTasksGeo.keyset() != null && domainCountryTasksGeo.keyset().size() > 0) {
        doDomainMatch('Geo', domainCountryTasksGeo, acctTerrMap, leadTerrMap, domainMatchedAccountIds);
      }

      objectType = 'Task';
    }
    else {
      system.debug('TMRouting_Helper.getTerritories invalid sObjectType : ' + objectType);
      return null;  
    }

    system.debug('TMRouting_Helper.getTerritories : acctTerrMap = ' + acctTerrMap);
    system.debug('TMRouting_Helper.getTerritories : leadTerrMap = ' + leadTerrMap);

    //Get account territories
    if (acctTerrMap != null && acctTerrMap.size() > 0) { 
      system.debug('TMRouting_Helper.getTerritories : acctTerrMap.keyset() = ' + acctTerrMap.keyset());

      for (objectTerritory2Association ot : getAccount2TerritoryRecords(acctTerrMap.keyset())) 
      {
        system.debug('TMRouting_Helper.getTerritories : found account territory = ' + ot.territory2.name);

        acctTerrMap.get(ot.objectId).add(new territory(ot));
      }
    }

    system.debug('TMRouting_Helper.getTerritories : acctTerrMap with territories = ' + acctTerrMap);

    //Lead territories come from fake accounts - field mapping is in a custom metadata object. map is always iead Id
    if (leadTerrMap != null && leadTerrMap.size() > 0) {
        list<sObject> useThese = new list<sObject>();
        for (sObject obj : records)
        {
            id leadId = obj.id;
            if (obj.Id.getSObjectType() == Task.SObjectType) leadId = ((Task)obj).whoId;
            
            if (leadTerrMap.containskey(leadId))
                useThese.add(obj);
        }
		dummyAccounts = getDummyAccounts(objectType, useThese);	// <-- why were we passing all records here shouldn't it just be the ones that need dummy accounts?
    }

    //Dummy accounts is mapped by leadId even for tasks, so we're not creating multiple for tasks for the same lead
    if (dummyAccounts != null && dummyAccounts.size() > 0) 
    {
      system.debug('TMRouting_Helper.getTerritories : dummyAccounts = ' + dummyAccounts);
    
      // Create the accounts just to get the territories, then rollback to remove 
      Savepoint sp = Database.setSavepoint();

      //AccountTAHelper.executeCopyAddressFields = false;  this moves billing address to custom address, however the territory assignment needs custom state__c.name
      AccountTAHelper.skipMainAddressChange = true;
      AccountTAHelper.creatingRollbackAccount = true;
      insert dummyAccounts.values();
      
      system.debug('TMRouting_Helper.getTerritories : dummyAccounts inserted = ' + dummyAccounts.values());

      //Map acct id back to lead id.  dummyAccounts key is always lead never task
      Map<id, id> acctToLeadIdMap = new map<id, id>();
      for (id leadId : dummyAccounts.keyset())
        acctToLeadIdMap.put(dummyAccounts.get(leadId).id, leadId);

      system.debug('TMRouting_Helper.getTerritories : acctToLeadIdMap = ' + acctToLeadIdMap);

      for (objectTerritory2Association ot : getAccount2TerritoryRecords(new set<id>(acctToLeadIdMap.keyset())))
      {
        if (leadTerrMap != null && leadTerrMap.size() > 0)
        {
          system.debug('TMRouting_Helper.getTerritories : found territory = ' + ot.territory2.name);
          id leadId = acctToLeadIdMap.get(ot.objectId);
          if (leadTerrMap.containskey(leadId)) leadTerrMap.get(leadId).add(new territory(ot));  //leadTerrMap is always leadId 
        }
        else if (objectType == TERR_SEARCH)
        {
          system.debug('TMRouting_Helper.getTerritories : found territory ' + ot.territory2.name + ' for account ' + ot.objectId);
          if (!acctTerrMap.containskey(ot.objectId)) acctTerrMap.put(ot.objectId, new list<territory>());
          acctTerrMap.get(ot.objectId).add(new territory(ot));
        }
      }
      
      system.debug('TMRouting_Helper.getTerritories : leadTerrMap = ' + leadTerrMap);
      system.debug('TMRouting_Helper.getTerritories : acctTerrMap = ' + acctTerrMap);

      Database.rollback(sp);
    }

    //Combine back into map of object ID to list of territories
    if (objectType == TERR_SEARCH)
    {
      for (id objId : acctTerrMap.keyset())
      {
        objToTerritorymap.put(objId, acctTerrMap.get(objId));
        system.debug('TMRouting_Helper.getTerritories acctTerrMap key ' + objId + ', get ' + acctTerrMap.get(objId));
      }
    } else {
        for (SObject obj : records){
            if (objectType == ACCOUNTS){
                objToTerritoryMap.put(obj.id, acctTerrMap.get(obj.id));
            }
            else if (objectType == LEADS || objectType == LEADS_TERR || objectType == TASKS) {
				id leadId = obj.id;
				if (obj.Id.getSObjectType() == Task.SObjectType)                
                    leadId = ((Task)obj).whoId;
                
                //See if we used account override (eloqua matched contact) for territories
                id acctId = null;
                if (eloquaMatchedAccountIds.containskey(leadId))
                    acctId = eloquaMatchedAccountIds.get(leadId);
                //See if we used domain override for territories
                if (acctId == null && domainMatchedAccountIds.containskey(leadId))
                    acctId = domainMatchedAccountIds.get(leadId);
                
                if (acctId == null && leadTerrMap.containskey(leadId))
                    objToTerritoryMap.put(obj.Id, leadTerrMap.get(leadId));
                else if (acctId != null && acctTerrMap.containskey(acctId)) {
                    objToTerritoryMap.put(obj.Id, acctTerrMap.get(acctId));
                }
                if (objToTerritoryMap.get(obj.Id) == null) objToTerritoryMap.put(obj.id, new list<territory>());
            }
        }
    }
    
    system.debug('TMRouting_Helper.getTerritories : objToTerritoryMap = ' + objToTerritoryMap);

    return objToTerritoryMap;
  }

  public static void doDomainMatch(string sType, map<string, list<SObject>> domainCountryLeads, Map<id, list<territory>> acctTerrMap, 
        map<id, list<territory>> leadTerrMap, map<id, id> domainMatchedAccountIds) 
  {
    system.debug('doDomainMatch: looking for domain match accounts: ' + sType);

    //Find the accounts for the same country & domain, with at least one named territory.  Don't know yet if it's a match.
    //  Sort on recent oppty close date in descending order to get the most relevant match.   Adding Fed/Non Fed match using
    // account type on the lead and the account.  Federal/Central Government, Government Contractor are the two "is fed" values
    // the rest are "is non Fed"

    // LDW BKFX-7825 Modifying this to handle both named account lookup and geo account related to D&B Domestic Ultimate.
    // Logic is the same, the query is different.  First try to find a named account, then try to find account matched to
    // D&B Domestic Ultimate.  We assume it's not named because it should have been found in the first domain pass.

    // LDW ADO 11060 task assignment.  
    
    map<string, id> fedAcctDomainMap = new map<string, id>();
    map<string, id> nonFedAcctDomainMap = new map<string, id>();
    set<string> domainKeysSet = new set<string>(domainCountryLeads.keyset());

    string sql = '';
    if (sType == 'Named')
        sql = 'select id, countryNameDomain__c, type, country_desc__c from account ' +
        'where countryNameDomain__c != null and countryNameDomain__c in :domainKeysSet ' +
        'and id in (select objectId from ObjectTerritory2Association where associationCause = \'Territory2Manual\' and territory2.Territory2Model.state = \'Active\')  ' +
        'order by most_recent_oppty_close_dt__c desc nulls last';
    else
        sql = 'select id, countryNameDomain__c, type, country_desc__c from account ' +
        'where countryNameDomain__c != null and countryNameDomain__c in :domainKeysSet ' +
        'and D_B_Domestic_Ultimate_Account2__c != null ' +
        'order by most_recent_oppty_close_dt__c desc nulls last';
      
    system.debug('doDomainMatch: sql ' + sql);

    for (Account a : database.query(sql))
    {
      boolean isUSFed = (a.type == 'Federal/Central Government' || 
                 a.type == 'Government Contractor') && a.country_desc__c == 'United States';

      string key = a.CountryNameDomain__c;
      //Only want the most recent of each domain match - separate fed & non fed only for the US
      if (isUSFed) {
        if (!fedAcctDomainMap.containskey(key)) fedAcctDomainMap.put(key, a.id);
      } else {
        if (!nonFedAcctDomainMap.containskey(key)) nonFedAcctDomainMap.put(key, a.id);
      }
    }

    system.debug('doDomainMatch: found fed domain match accounts ' + fedAcctDomainMap);
    system.debug('doDomainMatch: found non-fed domain match accounts ' + nonFedAcctDomainMap);

    // Map those accounts back to the lead(s).  Add the account ID to the assignment set as if we found it from an eloqua match.
    for (string key : domainCountryLeads.keyset()) {
      //use the account for assignment
      for (SObject obj : domainCountryLeads.get(key)) {
          
        string accountType = '';
        string countryName = '';
        id leadId = null;
        if (obj.Id.getSObjectType() == Lead.SObjectType)
        {
            accountType = ((Lead)obj).account_type_2__c;
            countryName = ((Lead)obj).country_name__c;
            leadId = obj.id;
        } else {	//Task
        	accountType = ((Task)obj).lead__r.account_type_2__c;
            countryName = ((Task)obj).lead__r.country_name__c;
            leadId = ((Task)obj).whoId;
        }
        
        boolean isUSFed = (accountType == 'Federal/Central Government' || 
                   accountType == 'Government Contractor') && countryName == 'United States';

        //If it's a fed lead for the US, look for the fed account
        if (isUSFed && (fedAcctDomainMap.containskey(key))) {
          acctTerrMap.put(fedAcctDomainMap.get(key), new list<territory>());
          domainMatchedAccountIds.put(leadId, fedAcctDomainMap.get(key));
          system.debug('doDomainMatch: fed');
            
        //else if it's a commercial lead, look for the commercial account
        } else if (!isUSFed && (nonFedAcctDomainMap.containskey(key))) {
          acctTerrMap.put(nonFedAcctDomainMap.get(key), new list<territory>());
          domainMatchedAccountIds.put(leadId, nonFedAcctDomainMap.get(key));
          system.debug('doDomainMatch: commercial');
            
        } else {
          if (sType == 'Named')
          {
            //Queue it up for second pass, don't update domain assignment result
            //l.Domain_Assignment_Result__c = 'Try Domain Geo'; <-- don't do this here, it happens in lead assignment handler getAssignmentResult when processing results.
	        system.debug('doDomainMatch: no named match');
          }
          else
          {
            //Was second pass but no potential match, treat as regular geo account and assign right away
            leadTerrMap.put(leadId, new List<territory>());
              
            //l.Domain_Assignment_Result__c = 'Geo'; //<-- don't do this here, it happens in lead assignment handler when processing results.
            if (obj.Id.getSObjectType() == Lead.SObjectType)
            {
                ((Lead)obj).Domain_Assignment_Result__c = 'Geo';
            } else {	//Task
                ((Task)obj).Domain_Assignment_Result__c = 'Geo';
            }
            system.debug('doDomainMatch: neither, new status = Geo');          }
        }
      }
    }
  }

  public static List<objectTerritory2Association> getAccount2TerritoryRecords(set<id> objectIdSet)
  {
    string status = 'Active';
    string testNode = 'TestNode';

    //return territories associated to these account(s), only from the active territory model
    string sql = 'select objectId, territory2Id, territory2.Name, AssociationCause, ' +
              'territory2.territory2model.name, territory2.territory2model.state, ' +
              'Territory2.Territory2Type.MasterLabel ' +
              'from objectTerritory2Association ' +
              'where objectId in :objectIdSet ' +
              'and territory2.territory2model.state = :status ';

    if (USE_TEST_TERRITORIES) sql += 'and territory2.name like \'TestNode%\' ';

    system.debug('getAccount2TerritoryRecords - sql = ' + sql);
    
    return database.query(sql);
  }

  //Dummy account creation uses custom metadata field mapping so that it's dynamic when we add another field 
  //  related to assignment (existing logic)
  public static Map<id, Account> getDummyAccounts(string recordType, List<SObject> records)
  {
    if (records == null || records.size() == 0) return null;

    map<id, account> dummyAccounts = new map<id, account>();
    Map <string, Territory_Management_Transformation__mdt> fieldMap = new Map <string, Territory_Management_Transformation__mdt>();

    //If record type is lead then get & do the field mapping to account fields
    for(Territory_Management_Transformation__mdt t : [Select sObject__c, sObject_Field__c, Defaulting__c, Default_Value__c, Account_Field__c
                              From Territory_Management_Transformation__mdt 
                              where sObject__c = :recordType])
    {
      fieldMap.put(t.Account_Field__c, t);
    }
    
    system.debug('TMRouting_Helper.getDummyAccounts : fieldMap = ' + fieldMap);
    if(fieldMap.size() > 0)
    {
      for(SObject s : records)
      {
        id theId = s.id;  //If we're doing a lead, take the lead id.  If a task, lead is the WhoId.
		if (s.Id.getSObjectType() == Task.SObjectType) theId = ((Task)s).whoId;
    
        if (!dummyAccounts.containskey(theId))
        {
          Account a = new Account();
        
          for(string str : fieldMap.keySet())
          {
            system.debug('str = ' + str + 
                   ', defaulting = ' + fieldMap.get(str).defaulting__c + 
                   ', value = ' + fieldMap.get(str).default_value__c + 
                   ', acct field ' + fieldMap.get(str).account_field__c);

            //LDW 7/5/23 BKFX-7078 use default value only of source record's field is blank.  
            // If we have an "always" default value (sobject field is blank) then use it.
            // If we have a "default when null" default value (sobject field is not blank) only use when record's value is null
            // If no default just use the record's value
              if(fieldMap.get(str).defaulting__c == true && fieldMap.get(str).default_value__c != null && fieldMap.get(str).sObject_Field__c == null)
                  a.put(fieldMap.get(str).Account_field__c,  fieldMap.get(str).default_value__c);
              else if (fieldMap.get(str).defaulting__c == true && fieldMap.get(str).default_value__c != null && getFieldValue(s, fieldMap.get(str).sObject_Field__c) == null)
                  a.put(fieldMap.get(str).Account_field__c,  fieldMap.get(str).default_value__c);
              else if(fieldMap.get(str).sObject_Field__c != null)
                  a.put(fieldMap.get(str).Account_field__c, getFieldValue(s, fieldMap.get(str).sObject_Field__c));
          }   

          //LDW BKFX-6998 - need postal prefix - workflow runs after territory assignment but this code I found mimics the logic:
          a.postal_prefix__c = AccountTAHelper.getPostalCodePrefix(a.BillingCountry, a.BillingPostalCode);

          //LDW LMR-181 7/6/23 if we have segmentation info from Eloqua (zoom info, similar to D&B Domestic Ultimate fields)
          // then pass those to get a more accurate assignment
          if (recordType == LEADS) {
            Lead l = (Lead)s;
            system.debug('dummy account eloqua range ' + l.eloqua_employee_range__c);
            system.debug('dummy account eloqua sales ' + l.Eloqua_Sales_Range__c);
            a.D_B_Domestic_Ultimate_Employee_Override__c = l.Eloqua_Employee_Range__c;
            a.D_B_Domestic_Ultimate_Sales_USD_Override__c = l.Eloqua_Sales_Range__c;
          }

          dummyAccounts.put(theId, a);
        }
      }
    }

    system.debug('TMRouting_Helper.getDummyAccounts : dummyAccounts = ' + dummyAccounts);
    return dummyAccounts;
  }

    public static Object getFieldValue(SObject obj, string fieldPath) {
        String[] fieldSteps = fieldPath.split('\\.'); // Split the field path
        
        SObject currentSObject = obj;
        Object fieldValue = null;
        
        for (Integer i = 0; i < fieldSteps.size(); i++) {
            String step = fieldSteps[i];
            
            if (i < fieldSteps.size() - 1) { // If it's a relationship field
                currentSObject = currentSObject.getSObject(step);
                if (currentSObject == null) {
                    // Handle cases where the related record is null
                    break;
                }
            } else { // It's the final field
                fieldValue = currentSObject.get(step);
            }
        }
        
        return fieldValue;
    }
    
  public class assignee
  {
    public id objectId = null;
    public id parentId = null;  //for oppty line item assignment this is the oppty id, for task this is the lead id
    public string prodGroup = '';
    public string prodInterest = '';
    public string prodType = '';  //term, saas, perpetual
    public string mqlType = '';
    public list<territory> territories = new list<territory>();
    public id assignedOwnerId = null;
    public string assignmentMsg = '';
    public string assignedTerritory = '';
    public id assignedTerritoryId = null;
    public boolean assignedNamed = false;
    public boolean assignedGeo = false;

    public assignee(id theId, string pg, string pi, string mql, list<territory> terrList)
    {
      objectId = theId;
      prodGroup = pg;
      prodInterest = pi;
      mqlType = mql;
      territories = terrList == null ? new list<territory>() : terrList;
    }

    //LDW 6/19/2023 needed for backwards compatibility since i have two tickets in progress moving at different times
    public assignee(id theId, id theParentId, string pg, string pi, string mql, list<territory> terrList)
    {
      objectId = theId;
      parentId = theParentId;
      prodGroup = pg;
      prodInterest = pi;
      mqlType = mql;
      territories = terrList == null ? new list<territory>() : terrList;
    }

    public assignee(id theId, id theParentId, string pg, string pi, string pt, string mql, list<territory> terrList)
    {
      objectId = theId;
      parentId = theParentId;
      prodGroup = pg;
      prodInterest = pi;
      prodType = pt;
      mqlType = mql;
      territories = terrList == null ? new list<territory>() : terrList;
    }    
  }

  public class territory
  {
    public string territoryName {get;set;}
    public id territoryId {get;set;}
    public string assignmentType {get;set;}
    public string territoryType {get;set;}
    public id parentId {get; set;}

    public territory(string theName, id theId, string theType, string salesTeam)
    {
      territoryName = theName;
      territoryId = theId;
      assignmentType = theType;
      territoryType = salesTeam;
    }

    public territory(objectTerritory2Association ot) {
      territoryName = ot.Territory2.Name;
      territoryId = ot.Territory2Id;
      assignmentType = ot.AssociationCause;
      territoryType = ot.Territory2.Territory2Type.MasterLabel;
      parentId = ot.objectId;
    }
  }

  public class assignmentRule
  {
    public id ruleId {get;set;}
    public string ruleName {get;set;}
    public id repId {get;set;}
    public string repName {get;set;}
    public string queueOwner {get; set;}
    public string assignmentObject {get; set;}
    public string productMatchType {get;set;}
    public integer productMatchRanking  {get;set;}
        public string mqlMatchType {get;set;}
        public integer mqlMatchRanking {get;set;}
    public list<territory> territories = new list<territory>();
    public set<string> territoryNameSet = new set<string>();
    public set<id> territoryIdSet = new set<id>();

    public assignmentRule(User_Mapping_Product__c rec, string pType, integer pRanking, string mType, integer mRanking, list<territory> terrList) {
      this.ruleId = rec.Sales_Rep_Configuration__c;
      this.ruleName = rec.Sales_Rep_Configuration__r.name;
      this.repId = rec.Sales_Rep_Configuration__r.Sales_Rep_Name__c;
      this.repName = rec.user__r.name;
      this.queueOwner = rec.sales_rep_configuration__r.Queue_Owner_Leads__c;
      this.assignmentObject = rec.Sales_Rep_Configuration__r.Assignment_Object__c;
      this.productMatchType = pType;
      this.productMatchRanking = pRanking;
            this.mqlMatchType = mType;
            this.mqlMatchRanking = mRanking;
                
      this.territories = terrList;

      territoryNameSet = new set<string>();
      territoryIdSet = new set<id>();

      if (terrList != null && terrList.size() > 0)
      {
        for (territory t : terrList)
        {
          territoryNameSet.add(t.territoryName);
          territoryIdSet.add(t.territoryId);
        }
      }
    }
    public assignmentRule(assignmentRule rec, string pType, integer pRanking, string mType, integer mRanking, list<territory> terrList) {
      this.ruleId = rec.ruleId;
      this.ruleName = rec.ruleName;
      this.repId = rec.repId;
      this.repName = rec.repName;
      this.queueOwner = rec.queueOwner;
      this.assignmentObject = rec.assignmentObject;
      this.productMatchType = pType;
      this.productMatchRanking = pRanking;
            this.mqlMatchType = mType;
            this.mqlMatchRanking = mRanking;
                
      this.territories = terrList;

      territoryNameSet = new set<string>();
      territoryIdSet = new set<id>();

      if (terrList != null && terrList.size() > 0)
      {
        for (territory t : terrList)
        {
          territoryNameSet.add(t.territoryName);
          territoryIdSet.add(t.territoryId);
        }
      }
    }

    //LDW 6/19/2023 needed for backwards compatibility since i have two tickets in progress moving at different times
    public assignmentRule(id rId, string rName, id repId, string repName, string pType, integer pRanking, string mType, integer mRanking, list<territory> terrList )
    {
      this.ruleId = rId;
      this.ruleName = rName;
      this.repId = repId;
      this.repName = repName;
      this.productMatchType = pType;
      this.productMatchRanking = pRanking;
            this.mqlMatchType = mType;
            this.mqlMatchRanking = mRanking;
                
      this.territories = terrList;

      territoryNameSet = new set<string>();
      territoryIdSet = new set<id>();

      if (terrList != null && terrList.size() > 0)
      {
        for (territory t : terrList)
        {
          territoryNameSet.add(t.territoryName);
          territoryIdSet.add(t.territoryId);
        }
      }
    }
  }
}