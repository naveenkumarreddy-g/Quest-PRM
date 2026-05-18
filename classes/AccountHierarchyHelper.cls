// **************************************************************************************************************************
//  Test Class = AccountHierarchyHelper_Test
//  
//  AccountRollup_Batch.runAccountRollupBatchFull(0);
//
//  InSituCah.Insitu_BatchUPCalc.executeBatch(100, 25, 'id = \'0011400001hLH6X\' or parentid = \'0011400001hLH6X\'');
//  InSituCah.Insitu_BatchUPCalc.executeBatch(100000, 25, 'parentid != null and InSituCah__Ultimate_Parent__c = null');
//
// **************************************************************************************************************************
global class AccountHierarchyHelper {
    
    global class InvocableRequest {
        @InvocableVariable(label='Account Id' required=false)
        global Id acctId;
        @InvocableVariable(label='DUNS Number' required=false)
        global string dunsNum;
        @InvocableVariable(label='Account Name' required=false)
        global string acctName;
        @InvocableVariable(label='Service Action' description='The Service action to Invoke' required=true)
        global string action; 
    }
    
    global class InvocableResponse {
        @InvocableVariable(label='Message')
        global String message;
        @InvocableVariable(label='Success')
        global Boolean success;
        @InvocableVariable(label='Data')
        global String data;
    }
    
    @InvocableMethod(label='AccountHierarchyService')
    global static List<InvocableResponse> InvokeService(List<InvocableRequest> requests) {
        InvocableRequest req = requests[0];
        
        System.debug('AccountHierarchyHelper.InvokeService :: requests = ' + requests.size() + ' ' + req.action);
        
        if (req.action == 'FindParentId') {
            return AccountHierarchyHelper.findParentId(requests);
        //} else if (req.action == 'CreateParentId') {	 CRMEHMT-1569 LDW 3/20/24 no placeholder accounts 
        //    return AccountHierarchyHelper.createParentId(requests);
        } else if (req.action == 'SetParentId') {
            return AccountHierarchyHelper.setParentId(requests);
        } else if (req.action == 'LinkDuplicateDuns') {
            return AccountHierarchyHelper.linkDuplicateDuns(requests);
        }
        
        return AccountHierarchyHelper.invalidAction(requests);
    }
    
    global static List<InvocableResponse> findParentId(List<InvocableRequest> requests) 
    {
        //D&BParentAccountCreate&Link process builder triggers on an account linking to the D&B company record as before. The PB calls
        //  the FamTreeAutoLink flow and it passes in the record if of the newly cleaned record, and its PARENT DUNS and Parent Business Name
        //  (not the DUNS of the record itself).
        //  
        //FamTreeAutoLink flow calls this code then with the recordId (id of the child record just cleaned) and its PARENT DUNS number.
        
        System.debug('AccountHierarchyHelper.findParentId');
        
        List<InvocableResponse> responses = new List<InvocableResponse>();
        
        //See if other instances of this record's DUNS exists with a specified parent.  If yes then just use their parent.
        // 1. Get the account IDs
        set<id> recordIdSet = new set<id>();
        for (InvocableRequest req : requests)
        {
            System.debug('AccountHierarchyHelper.findParentId :: have record id ' + req.acctId + ' with parent duns ' + req.dunsnum);
            
            if (req.acctId != null) 
                recordIdSet.add(req.acctId);
        }
        
        //2. Query for the input record(s) and get the DUNS number
        map<id, Account> acctMap = new map<id, Account>();  
        set<string> dunsSet = new set<string>();
        if (recordIdSet != null && recordIdSet.size() > 0)
        {
            for (Account a : [select id, name, parentid, D_B_DUNS_Number__c, DNBConnect__matchedDuns__c, 
                                    DNBConnect__D_B_Connect_Company_Profile__r.DNBConnect__DUNSNumber__c, recordtypeid
                              from account 
                              where id in :recordIdSet])
            {
                System.debug('AccountHierarchyHelper.findParentId :: found account ' + a.name + ' with duns ' + a.DNBConnect__matchedDuns__c + '(' + a.D_B_DUNS_Number__c + ', ' + a.DNBConnect__D_B_Connect_Company_Profile__r.DNBConnect__DUNSNumber__c + ')');
    
                //I only have the record id and parent duns on the input parameters, need record id's duns
                // On D&B Connect it looks like the company link gets populated first before the DUNS fields are set.
                acctMap.put(a.id, a);
                if (!string.isBlank(a.DNBConnect__matchedDuns__c)) dunsSet.add(a.DNBConnect__matchedDuns__c);
                else if (!string.isBlank(a.DNBConnect__D_B_Connect_Company_Profile__r.DNBConnect__DUNSNumber__c)) dunsSet.add(a.DNBConnect__D_B_Connect_Company_Profile__r.DNBConnect__DUNSNumber__c);
                else if (!string.isBlank(a.D_B_DUNS_Number__c)) dunsSet.add(a.D_B_DUNS_Number__c);
            }
        }

		system.debug('dunsSet ' + dunsSet);
        
        //3. query for all acounts with that same DUNS number that are already parented (excluding these record ids)
        //
        // LDW 12/31/21 only do this if the other account with the same DUNS is "approved" meaning it has a parent other than the one
        // specified then we want to put this one there as well.  If the other account isn't approved and if its parent isn't right according
        // to its DUNS record then we don't want to use it.  This logic without the "approved" condition prevents an account from moving parents
        // when D&B updates the account with a new parent duns.
        //         
        //   LDW 1/5/22 - For sets of accounts with same duns number all linked together under one instance of the duplicate,
        //   it's just going to pick one of them to be parent and possibly end up in a circular relationship.  Query for
        //   accounts with the same DUNS excluding the account being triggered and excluding child duplicates of the one
        //   being triggered.  This also corrects the issue where the 3 are linked but the actual parent hasn't been created yet.
        //   It will ignore that these are parented to each other and try to find the real parent or create it if it's missing.
        //   
        //   LDW 12/1/23 D&B connect there are now two duns fields - custom and D&B connect's matched duns field. matched duns can be 
        //   different via trade-up feature but we get a D&B company link first then in enrichment step the matched duns is populated.
        //   for existing accounts / data migration we already have the custom duns not the matched duns.  need to check both
        //   otherwise we're ignoring accounts with duns populated but just not matched yet.
        Map<string, id> alreadyParentedMap = new map<string, id>();
        if (recordIdSet != null && recordIdSet.size() > 0 && dunsSet != null && dunsSet.size() > 0)
        {
            for (Account a : [select id, name, parentid, DNBConnect__matchedDuns__c, D_B_DUNS_Number__c, recordtypeid
                              from account 
                              where ((DNBConnect__matchedDuns__c != null and DNBConnect__matchedDuns__c in :dunsSet) OR
                                     (D_B_DUNS_Number__c != null and D_B_DUNS_Number__c in :dunsSet))
                              and (not id in :recordIdSet)
                             and parentid != null
                              and hierarchy_status__c = 'Approved'
                             and (not parentid in :recordIdSet)
                             ])
            {
                System.debug('AccountHierarchyHelper.findParentId :: found duns account ' + a.name + ' and duns ' + a.DNBConnect__matchedDuns__c + 
                                    '(' + a.D_B_DUNS_Number__c + ') and parentid ' + a.ParentId + ' and id ' + a.id);
                
                //There may be more than one account but we assume that they all have the same parent so just store one
                if (!string.isblank(a.DNBConnect__matchedDuns__c)) alreadyParentedMap.put(a.DNBConnect__matchedDuns__c, a.parentid);
                else if (!string.isblank(a.D_B_DUNS_Number__c)) alreadyParentedMap.put(a.D_B_DUNS_Number__c, a.parentid);
            }
        }
        
        //Get the parent duns numbers for ones not located above
        set <string> parentDunsSet = new set<string>();
        for (InvocableRequest req : requests)
        {
            //Get this account's duns number
            string sThisDuns = '';
            system.debug('AccountHierarchyHelper.findParentId :: acctId = ' + req.acctId);
            
            if (req.acctId != null && acctMap != null && acctMap.size() > 0 && acctMap.containskey(req.acctId))
            {
                //For D&B connect manual match, the company link gets populated before the DUNS fields do so it could be any of these 3 depending on sequence
                sThisDuns = acctMap.get(req.acctId).DNBConnect__matchedDuns__c;
                if (string.isblank(sThisDuns)) sThisDuns = acctmap.get(req.acctId).DNBConnect__D_B_Connect_Company_Profile__r.DNBConnect__DUNSNumber__c;
                if (string.isblank(sThisDuns)) sThisDuns = acctmap.get(req.acctId).D_B_DUNS_Number__c;
            }
            
            //If we found duplicate accounts above, we don't need to look...already have parent
            if (sthisDuns != null && sThisDuns != '' && (alreadyParentedMap == null || !alreadyParentedMap.containskey(sThisDuns)) && req.dunsnum != null && req.dunsnum != '') 
            {
                System.debug('AccountHierarchyHelper.findParentId :: adding parent duns number to parentDunsSet ' + req.dunsnum);
                parentDunsSet.add(req.dunsnum);            
            }
            else
            {
                System.debug('AccountHierarchyHelper.findParentId :: NOT adding parent duns to parentDunsSet, either null or in already parented map ' + req.dunsNum);
            }
        }
        
        if (parentDunsSet != null && parentDunsSet.size() > 0)
            System.debug('AccountHierarchyHelper.findParentId :: parentDunsSet ' + parentDunsSet.size());
                     
        //find all accounts marked with this parent duns number
        map<string, id> parentDunsMap_partner_nochildren = new map<string, id>();
        map<string, id> parentDunsMap_partner_withchildren = new map<string, id>();
        map<string, id> parentDunsMap_default_nochildren = new map<string, id>();
        map<string, id> parentDunsMap_default_withchildren = new map<string, id>();
        id partnerRT = Schema.Sobjecttype.Account.getRecordTypeInfosByName().get('Partner Account Record Type').getRecordTypeId();
        id defaultRT = Schema.Sobjecttype.Account.getRecordTypeInfosByName().get('Default Account Record Type').getRecordTypeId();
        if (parentDunsSet != null && parentDunsSet.size() > 0)
        {
            for (account a : [select id, name, parentid, DNBConnect__matchedDuns__c, D_B_DUNS_Number__c, recordtypeid, (select id from childaccounts limit 1)
                              from account 
                              where ((DNBConnect__matchedDuns__c != null and DNBConnect__matchedDuns__c in :parentDunsSet) OR
                                     (D_B_DUNS_Number__c != null and D_B_DUNS_Number__c in :parentDunsSet))
                               ])
            {
                //Picking parent in this order:  
                //  1) same record type, already has children; 
                //  2) different record type, already has children;
                //  3) same record type, no children; 
                //  4) different record type, no children
                
                //BKFX-5775 trial account record type doesn't match either so it falls into "parent doesn't exist" resulting in daily duplicate placeholder creation.
                //If it's not partner then assume it's default (so default covers trial and vendor as well)
                id thisRecordTypeId = a.recordTypeId == partnerRt ? partnerRT : defaultRT;
                
                //LDW 12/1/23 d&b connect has 2 duns fields one of which gets populated after enrichment
                string whichDuns = a.DNBConnect__matchedDuns__c;
                if (string.isblank(whichDuns)) whichDuns = a.D_B_DUNS_Number__c;
                
                System.debug('AccountHierarchyHelper.findParentId :: account record type is ' + a.recordtypeid + ' using ' + thisRecordTypeId);
                
                if (thisRecordTypeId == partnerRT && a.childaccounts != null && a.childaccounts.size() > 0)            
                {
                    System.debug('AccountHierarchyHelper.findParentId :: is partner rt with children ' + a.name);
                    parentdunsmap_partner_withchildren.put(whichDuns, a.id);
                }
                else if (thisRecordTypeId == defaultRT && a.childAccounts != null && a.childaccounts.size() > 0)
                {
                    System.debug('AccountHierarchyHelper.findParentId :: is default rt with children ' + a.name);
                    parentdunsmap_default_withchildren.put(whichDuns, a.id);
                }
                else if (thisRecordTypeId == partnerRT && (a.childaccounts == null || a.childaccounts.size() == 0)            )
                {
                    System.debug('AccountHierarchyHelper.findParentId :: is partner rt with no children ' + a.name);
                    parentdunsmap_partner_nochildren.put(whichDuns, a.id);
                }
                else if (thisRecordTypeId == defaultRT && (a.childAccounts == null || a.childaccounts.size() == 0))
                {
                    System.debug('AccountHierarchyHelper.findParentId :: is default rt with no children ' + a.name);
                    parentdunsmap_default_nochildren.put(whichDuns, a.id);
                }
            }
        }
        
        //Return the results        
        for (InvocableRequest req : requests)
        {
            string dunsNum = req.dunsNum;
            id recordId = req.acctId;
            string sThisDuns = '';
            if (recordId != null && acctMap != null && acctMap.size() > 0 && acctMap.containskey(recordId))
        	{
                //For D&B connect manual match, the company link gets populated before the DUNS fields do so it could be any of these 3 depending on sequence
                sThisDuns = acctMap.get(recordId).DNBConnect__matchedDuns__c;
                if (string.isblank(sThisDuns)) sThisDuns = acctmap.get(recordId).DNBConnect__D_B_Connect_Company_Profile__r.DNBConnect__DUNSNumber__c;
                if (string.isblank(sThisDuns)) sThisDuns = acctmap.get(recordId).D_B_DUNS_Number__c;
            }
            
            System.debug('AccountHierarchyHelper.findParentId :: working on result with duns ' + dunsNum);
            
            InvocableResponse response = new InvocableResponse();
            response.success = false;
            
            if (dunsNum == null || dunsNum == '')
            {
                response.message = 'Parent DUNS Number is null, cannot continue';
                System.debug('AccountHierarchyHelper.findParentId :: error: ' + response.message);
            }
            else if (recordId == null)
            {
                response.message = 'Account Number is null, cannot continue';
                System.debug('AccountHierarchyHelper.findParentId :: error: ' + response.message);
            }
            else if (acctMap != null && acctMap.containskey(recordId) && alreadyParentedMap != null && alreadyParentedMap.containskey(sThisDuns))
            {
                //return the parent of same duns number records
                response.data = alreadyParentedMap.get(sthisDuns);
                response.success = true;

                System.debug('AccountHierarchyHelper.findParentId :: ' + dunsNum + ' is already parented, returning ' + response.data);
            }
            else if (acctmap != null && acctMap.containskey(recordId))
            {
                //What is the record type?
                //id rt = acctMap.get(recordId).recordtypeid;
                
                //BKFX-5775 trial account record type doesn't match on record type so it falls into "parent doesn't exist" resulting in daily duplicate placeholder creation.
                //If it's not partner then assume it's default (so default covers trial and vendor as well)
                id rt = acctMap.get(recordId).recordtypeid == partnerRt ? partnerRT : defaultRT;
                
                System.debug('AccountHierarchyHelper.findParentId :: account record type is ' + acctMap.get(recordId).recordtypeid + ' using ' + rt);
                
                // check same record type with children
                if (rt == partnerRT && parentdunsmap_partner_withchildren.containskey(dunsnum)) //partner RT, partner map
                {
                    response.data = parentdunsmap_partner_withchildren.get(dunsNum);
                    response.success = true;                    

                    System.debug('AccountHierarchyHelper.findParentId :: ' + dunsNum + ' is partner RT, partner w/ children, returning ' + response.data);
                }
                else if (rt == defaultRT && parentdunsmap_default_withchildren.containskey(dunsnum))    //default RT, default map
                {
                    response.data = parentdunsmap_default_withchildren.get(dunsNum);
                    response.success = true;                    

                    System.debug('AccountHierarchyHelper.findParentId :: ' + dunsNum + ' is default RT, default w/ children, returning ' + response.data);
                }   
                //check different record type with children
                else if (rt == partnerRT && parentdunsmap_default_withchildren.containskey(dunsnum))    //partner RT, default map
                {
                    response.data = parentdunsmap_default_withchildren.get(dunsNum);
                    response.success = true;                    

                    System.debug('AccountHierarchyHelper.findParentId :: ' + dunsNum + ' is partner RT, default w/ children, returning ' + response.data);
                }
                else if (rt == defaultRT && parentdunsmap_partner_withchildren.containskey(dunsnum))    //default RT, partner map
                {
                    response.data = parentdunsmap_partner_withchildren.get(dunsNum);
                    response.success = true;                    

                    System.debug('AccountHierarchyHelper.findParentId :: ' + dunsNum + ' is default RT, partner w/ children, returning ' + response.data);
                }   
                // check same record type WITHOUT children
                else if (rt == partnerRT && parentdunsmap_partner_nochildren.containskey(dunsnum))  //partner RT, partner map
                {
                    response.data = parentdunsmap_partner_nochildren.get(dunsNum);
                    response.success = true;                    

                    System.debug('AccountHierarchyHelper.findParentId :: ' + dunsNum + ' is partner RT, partner w/o children, returning ' + response.data);
                }
                else if (rt == defaultRT && parentdunsmap_default_nochildren.containskey(dunsnum))  //default RT, default map
                {
                    response.data = parentdunsmap_default_nochildren.get(dunsNum);
                    response.success = true;                    

                    
                    System.debug('AccountHierarchyHelper.findParentId :: ' + dunsNum + ' is default RT, default w/o children, returning ' + response.data);
                }   
                //check different record type WITHOUT children
                else if (rt == partnerRT && parentdunsmap_default_nochildren.containskey(dunsnum))  //partner RT, default map
                {
                    response.data = parentdunsmap_default_nochildren.get(dunsNum);
                    response.success = true;                    

                    System.debug('AccountHierarchyHelper.findParentId :: ' + dunsNum + ' is partner RT, default w/o children, returning ' + response.data);
                }
                else if (rt == defaultRT && parentdunsmap_partner_nochildren.containskey(dunsnum))  //default RT, partner map
                {
                    response.data = parentdunsmap_partner_nochildren.get(dunsNum);
                    response.success = true;                    

                    System.debug('AccountHierarchyHelper.findParentId :: ' + dunsNum + ' is default RT, partner w/o children, returning ' + response.data);
                }  
                //Else not found
                else
                {
                    response.message = 'Could not find accounts with duns number ' + dunsNum;
                    System.debug('AccountHierarchyHelper.findParentId :: error: ' + response.message);
                }
                
                System.debug('AccountHierarchyHelper.findParentId :: returning: ' + response.data + ' with success flag ' + response.success);
            }
            else 
            {
                response.message = 'Account Map is null, cannot continue';
                System.debug('AccountHierarchyHelper.findParentId :: error: ' + response.message);                
            }
            
            responses.add(response);
        }
        
        System.debug('AccountHierarchyHelper.findParentId :: done');
        
        return responses;
    }
    
    /* CRMEHMT-1569 no placeholder accounts will delete this code when NDN goes live and this will never come back
    global static List<InvocableResponse> createParentId(List<InvocableRequest> requests) 
    {
        System.debug('AccountHierarchyHelper.createParentId');
        
        List<InvocableResponse> responses = new List<InvocableResponse>();
        
        // 1. Get the account IDs
        set<id> recordIdSet = new set<id>();
        for (InvocableRequest req : requests)
        {
            System.debug('AccountHierarchyHelper.createParentId :: have record id ' + req.acctId + ' with parent duns ' + req.dunsnum);
            
            if (req.acctId != null) 
                recordIdSet.add(req.acctId);
        }
        
        // 2. Get the hq/parent info from the linked company record.  we now have full address information in d&b connect.
        map<string, Account> parentDnbMap = new map<string, Account>();
        if (recordIdSet != null && recordIdSet.size() > 0)
        {
            for (Account a : [select id, DNBConnect__D_B_Connect_Company_Profile__c,
                              DNBConnect__D_B_Connect_Company_Profile__r.parent_duns__c, DNBConnect__D_B_Connect_Company_Profile__r.parent_PrimName__c, 
                              DNBConnect__D_B_Connect_Company_Profile__r.parent_primAddr_streetAddr_line1__c, DNBConnect__D_B_Connect_Company_Profile__r.parent_primAddr_Local_name__c, 
                              DNBConnect__D_B_Connect_Company_Profile__r.parent_primAddr_Region_name__c, DNBConnect__D_B_Connect_Company_Profile__r.parent_primAddr_Cntry_name__c, 
                              DNBConnect__D_B_Connect_Company_Profile__r.parent_primAddr_postalCode__c,
                              DNBConnect__D_B_Connect_Company_Profile__r.HQ_duns__c, DNBConnect__D_B_Connect_Company_Profile__r.HQ_PrimName__c, 
                              DNBConnect__D_B_Connect_Company_Profile__r.HQ_primAddr_streetAddr_line1__c, DNBConnect__D_B_Connect_Company_Profile__r.HQ_primAddr_AddrLocal_name__c, 
                              DNBConnect__D_B_Connect_Company_Profile__r.HQ_primAddr_Region_name__c, DNBConnect__D_B_Connect_Company_Profile__r.HQ_primAddr_Cntry_name__c, 
                              DNBConnect__D_B_Connect_Company_Profile__r.HQ_primAddr_postalCode__c
                             from account where id in :recordIdSet])
            {
                string whichDuns = a.DNBConnect__D_B_Connect_Company_Profile__r.parent_duns__c;
                if (string.isblank(whichDuns)) whichDuns = a.DNBConnect__D_B_Connect_Company_Profile__r.HQ_duns__c;
                
                if (!parentDnbMap.containskey(whichDuns))
                    parentDnbMap.put(whichDuns, a);
            }
        }
        
        map<string, account> toIns = new map<string, account>();
        //2. Create new accounts
        for (InvocableRequest req : requests)
        {
            System.debug('AccountHierarchyHelper.createParentId :: working on duns ' + req.dunsNum + ' with name ' + req.acctName);

            if (req.dunsNum != null && req.dunsNum != '' && req.acctName != null && req.acctName != '')
            {
                string sName = req.acctName.toUpperCase();
                System.debug('AccountHierarchyHelper.createParentId :: uppercase name ' + sName);
                
                Account childA = null;
                if (parentDnbMap != null && parentDnbMap.containskey(req.dunsNum)) childA = parentDnbMap.get(req.dunsNum);
                
                Account newA = new account(name = sName, 
                                           D_B_DUNS_Number__c = req.dunsNum,
                                           recordTypeId = Schema.Sobjecttype.Account.getRecordTypeInfosByName().get('Default Account Record Type').getRecordTypeId(),
                                           Site = 'PLACEHOLDER ACCOUNT', 
                                           Source_Name__c = 'Hierarchy Placeholder');
                //Add address
                if (childA != null) 
                {
                	addAddress(newA, childA);  
                }
                toIns.put(req.dunsNum, newA);
            }
        }

        System.debug('AccountHierarchyHelper.createParentId :: inserting accounts');
        
        //Update accounts with parent id
        List<Database.SaveResult> updateResults = Database.insert(toIns.values(), false);
        
        for(Integer i=0;i<updateResults.size();i++)
        {
            //If it failed, save to parenting error field
            if (!updateResults.get(i).isSuccess())
            {
                // DML operation failed
                Database.Error error = updateResults.get(i).getErrors().get(0);
                String failedDML = error.getMessage();
                
                System.debug('AccountHierarchyHelper.createParentId :: account insert failed with msg ' + failedDML);
                
            }
        }
        
        //Return results   
        for (InvocableRequest req : requests)
        {
            System.debug('AccountHierarchyHelper.createParentId :: working on result with duns ' + req.dunsNum);
            
            InvocableResponse response = new InvocableResponse();
            response.success = false;
            
            if (req.dunsNum == null || req.dunsNum == '')
            {
                response.message = 'Parent DUNS Number is null, cannot continue';
            }
            else if (req.acctName == null || req.acctName == '')
            {
                response.message = 'Parent Name is null, cannot continue';
            }
            else if (toIns!= null && toIns.containskey(req.dunsNum))
            {
                response.data = toIns.get(req.dunsNum).id;
                response.success = true;
                System.debug('AccountHierarchyHelper.createParentId :: returning id ' + response.data);
            }
            else
            {
                response.message = 'Unknown error on duns num ' + req.dunsNum + ', name ' + req.acctname;
            }

            responses.add(response);
        }
        
        return responses;
    }
    */
    
    global static List<InvocableResponse> setParentId(List<InvocableRequest> requests) {
        
        List<InvocableResponse> responses = new List<InvocableResponse>();
        
        System.debug('AccountHierarchyHelper.setParentId');
        
        //Get the parent duns numbers / parent account Ids
        map <string, id> parentDunsSet = new map<string, id>();
        for (InvocableRequest req : requests)
        {
            if (req.dunsNum != null && req.dunsNum != '')
                parentDunsSet.put(req.dunsNum, req.acctId);            
            
            System.debug('AccountHierarchyHelper.setParentId :: getting duns ' + req.dunsnum);
        }
        
        //find all accounts marked with this parent/hq duns number, not hierarchy status = approved
        List<Account> toUpd = [select id, parentid, D_B_HQ_DUNS__c, D_B_Parent_DUNS__c, Hierarchy_Parenting_Error__c 
                                      from account
                                      where (D_B_Parent_DUNS__c in :parentDunsSet.keyset() or D_B_HQ_DUNS__c in :parentDunsSet.keyset())
                                      and Hierarchy_Status__c != 'Approved'];

        for (Account a : toUpd)
        {
            if (a.d_b_Parent_DUNS__c != null && a.D_B_Parent_DUNS__c != '')
                a.ParentId = parentDunsSet.get(a.D_B_Parent_DUNS__c);  
            else
                a.ParentId = parentDunsSet.get(a.D_B_HQ_DUNS__c);  
            a.Hierarchy_Parenting_Error__c = '';
        }
        
        if (toUpd != null && toUpd.size() > 0)
            System.debug('AccountHierarchyHelper.setParentId :: updating ' + toUpd.size () + ' records');
        
        //Update accounts with parent id
        List<Database.SaveResult> updateResults = Database.update(toUpd, false);
        
        //Check for errors            
        List<account> redo = new list<account>();
        for(Integer i=0;i<updateResults.size();i++)
        {
            //If it failed, save to parenting error field
            if (!updateResults.get(i).isSuccess())
            {
                // DML operation failed
                Database.Error error = updateResults.get(i).getErrors().get(0);
                String failedDML = error.getMessage();
                
                System.debug('AccountHierarchyHelper.setParentId :: account update failed for ID ' + toUpd.get(i).Id + ' with msg ' + failedDML);
                
                redo.add(new account (id = toUpd.get(i).id, Hierarchy_Parenting_Error__c = failedDML.left(255)));                    
            }
        }
        
        if (redo != null && redo.size() > 0)
        {
            System.debug('AccountHierarchyHelper.setParentId :: setting error message on ' + redo.size() + ' accounts');
            database.update(redo, false);
        }

        //Return results   
        for (InvocableRequest req : requests)
        {
            id parentId = req.acctId;
            string dunsNum = req.dunsNum;
            
            System.debug('AccountHierarchyHelper.setParentId :: working on result with duns ' + dunsNum);
            
            InvocableResponse response = new InvocableResponse();
            response.success = false;
            
            if (parentId == null)
            {
                response.message = 'Parent Account Id is null, cannot continue';
            }
            else if (dunsNum == null || dunsNum == '')
            {
                response.message = 'Parent DUNS Number is null, cannot continue';
            }
            else
            {
                response.success = true;
            }

            responses.add(response);
        }
        
        return responses;
    }
    
    global static List<InvocableResponse> linkDuplicateDuns(List<InvocableRequest> requests) {

        //This is for accounts that don't have a parent but we have duplicate DUNS numbers.  Link them together picking the earliest
        //created one or the one of the set that already has a parent.
        
        List<InvocableResponse> responses = new List<InvocableResponse>();
        
        System.debug('AccountHierarchyHelper.linkDuplicateDuns');
        
        //Get the duns numbers
        map <string, id> dunsSet = new map<string, id>();
        for (InvocableRequest req : requests)
        {
            if (req.dunsNum != null && req.dunsNum != '')
                dunsSet.put(req.dunsNum, req.acctId);            
            
            System.debug('AccountHierarchyHelper.linkDuplicateDuns :: getting duns ' + req.dunsnum);
        }
        
        //find all accounts marked with this duns number, not hierarchy status = approved
        List<Account> toUpd = [select id, parentid, DNBConnect__matchedDuns__c, D_B_DUNS_Number__c, Hierarchy_Parenting_Error__c, (select id from childaccounts limit 1) 
                               from account
                               where (DNBConnect__matchedDuns__c in :dunsSet.keyset() or D_B_DUNS_Number__c in :dunsSet.keyset())
                               and Hierarchy_Status__c != 'Approved'
                               order by createddate];

        //Get the earliest created or the one that already has the parent id
        id theNewParentId = null;
        for (Account a : toUpd)
        {
            //Start with the first one sorted in order of create date
            if (theNewParentId == null) 
            {
                theNewParentId = a.id;
                System.debug('AccountHierarchyHelper.linkDuplicateDuns :: account ' + a.id + ' is the first one created');
            }
            
            //Take the first one that already has a parent
            if (a.parentId != null)
            {
                theNewParentId = a.parentId;
                System.debug('AccountHierarchyHelper.linkDuplicateDuns :: account ' + a.id + ' already has parent ' + a.parentid);
                break;
            }
            
            //Take the first one that has children
            if (a.childaccounts != null && a.childAccounts.size() > 0)
            {
                theNewParentId = a.id;
                System.debug('AccountHierarchyHelper.linkDuplicateDuns :: account ' + a.id + ' already has children ' + a.id);
                break;
            }
        }

        //Parent the duplicates
        for (Account a : toUpd)
        {
            if (theNewParentId != null && a.id != theNewParentId)
            {
                a.parentid = theNewParentId;
                System.debug('AccountHierarchyHelper.linkDuplicateDuns :: setting account ' + a.id + ' parent to ' + theNewParentId);
            }
            else if (theNewParentId == null)
            {
                a.parentid = null;
                System.debug('AccountHierarchyHelper.linkDuplicateDuns :: setting account ' + a.id + ' parent to null');
            }
            a.Hierarchy_Parenting_Error__c = null;
        }
        
        if (toUpd != null && toUpd.size() > 0)
            System.debug('AccountHierarchyHelper.linkDuplicateDuns :: updating ' + toUpd.size () + ' records');
        
        //Update accounts with parent id
        List<Database.SaveResult> updateResults = Database.update(toUpd, false);
        
        //Check for errors            
        List<account> redo = new list<account>();
        for(Integer i=0;i<updateResults.size();i++)
        {
            //If it failed, save to parenting error field
            if (!updateResults.get(i).isSuccess())
            {
                // DML operation failed
                Database.Error error = updateResults.get(i).getErrors().get(0);
                String failedDML = error.getMessage();
                
                System.debug('AccountHierarchyHelper.linkDuplicateDuns :: account update failed for ID ' + toUpd.get(i).Id + ' with msg ' + failedDML);
                
                redo.add(new account (id = toUpd.get(i).id, Hierarchy_Parenting_Error__c = failedDML.left(255)));                    
            }
        }
        
        if (redo != null && redo.size() > 0)
        {
            System.debug('AccountHierarchyHelper.linkDuplicateDuns :: setting error message on ' + redo.size() + ' accounts');
            database.update(redo, false);
        }

        //Return results   
        for (InvocableRequest req : requests)
        {
            id parentId = req.acctId;
            string dunsNum = req.dunsNum;
            
            System.debug('AccountHierarchyHelper.linkDuplicateDuns :: working on result with duns ' + dunsNum);
            
            InvocableResponse response = new InvocableResponse();
            response.success = false;
            
            if (dunsNum == null || dunsNum == '')
            {
                response.message = 'Parent DUNS Number is null, cannot continue';
            }
            else
            {
                response.success = true;
            }

            responses.add(response);
        }
        
        return responses;
    }
    
    global static List<InvocableResponse> invalidAction(List<InvocableRequest> requests)
    {
        List<InvocableResponse> responses = new List<InvocableResponse>();
        
        for (InvocableRequest req : requests)
        {
            InvocableResponse response = new InvocableResponse();
            
            response.success = false;
            response.message = 'The selected action does not exist';
            
            responses.add(response);
        }
        return responses;
    }
    
    global static void addAddress(Account newA, Account childA)
    {
        if (newA == null || childA == null) return;
        
        if (!string.isblank(childA.DNBConnect__D_B_Connect_Company_Profile__r.parent_duns__c))
        {
			newA.BillingStreet = childA.DNBConnect__D_B_Connect_Company_Profile__r.parent_primAddr_streetAddr_line1__c;
            newA.billingCity = childA.DNBConnect__D_B_Connect_Company_Profile__r.parent_primAddr_Local_name__c;
            newA.billingState = childA.DNBConnect__D_B_Connect_Company_Profile__r.parent_primAddr_Region_name__c;
            newA.billingCountry = childA.DNBConnect__D_B_Connect_Company_Profile__r.parent_primAddr_Cntry_name__c;
            newA.BillingPostalCode = childA.DNBConnect__D_B_Connect_Company_Profile__r.parent_primAddr_postalCode__c;
        }
        else if (!string.isblank(childA.DNBConnect__D_B_Connect_Company_Profile__r.HQ_duns__c))
        {
            newA.BillingStreet = childA.DNBConnect__D_B_Connect_Company_Profile__r.HQ_primAddr_streetAddr_line1__c; 
            newA.BillingCity = childA.DNBConnect__D_B_Connect_Company_Profile__r.HQ_primAddr_AddrLocal_name__c;
            newA.BillingState = childA.DNBConnect__D_B_Connect_Company_Profile__r.HQ_primAddr_Region_name__c;
            newA.BillingCountry = childA.DNBConnect__D_B_Connect_Company_Profile__r.HQ_primAddr_Cntry_name__c;
            newA.BillingPostalCode = childA.DNBConnect__D_B_Connect_Company_Profile__r.HQ_primAddr_postalCode__c;
        }
    }
}