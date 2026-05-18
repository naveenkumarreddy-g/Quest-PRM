//Test Class:  testAccountHelper

public with sharing class AccountHelper {

    public static void processMergeAccountInfo(List<Account> oldAccounts, Map<Id,Account> oldAcctMap){

        //Map<Id,Set<Id>> accountMasterDeletedAccounts = new Map<Id,Set<Id>>();
        Map<Id,Set<String>> accountMasterDeletedAccSiebelRowIds = new Map<Id,Set<String>>();
        Set<Id> deletedAccountIds;
        Set<String> deletedAccountSiebelRowIdsIds;
        set<Id> masterAccountIds = new Set<Id>();
        
        Account firstDoNotMerge = null;
        string doNotMergeMsg = 'The following losing accounts are flagged as Do Not Merge: ';
        
        for(Account account : oldAccounts){

            System.debug('\n account.MasterRecordId=='+account.MasterRecordId);
            
            //LDW ITQTC-3086 need to stop merge if any of the loser accounts have the do not merge flag checked.  You can't add the error
            //      to multiple accounts
            if (string.isNotBlank(account.masterRecordId) && account.Do_Not_Merge__c)
            {
                if (firstDoNotMerge == null)
                {
                    firstDoNotMerge = account;
                    doNotMergeMsg += account.name;
                    if (string.isNotBlank(account.site)) doNotMergeMsg += ' - ' + account.Site;
                }
                else
                {
                    doNotMergeMsg += '; ' + account.name;
                    if (string.isNotBlank(account.site)) doNotMergeMsg += ' - ' + account.Site;
                }
                
            }
            else if(String.isNotBlank(account.MasterRecordId) && String.isNotBlank(account.Siebel_Row_Id__c)) {             
                masterAccountIds.add(account.MasterRecordId);
                //deletedAccountIds = accountMasterDeletedAccounts.get(account.Id);
                if(accountMasterDeletedAccSiebelRowIds.get(account.Id) != null)
                    deletedAccountSiebelRowIdsIds= accountMasterDeletedAccSiebelRowIds.get(account.Id);
                /*
                if(deletedAccountIds == null){
                deletedAccountIds = new Set<Id>();
                }
                */
                if(deletedAccountSiebelRowIdsIds == null){
                    deletedAccountSiebelRowIdsIds = new Set<String>();
                }
                //deletedAccountIds.add(account.Id);
                deletedAccountSiebelRowIdsIds.add(account.Siebel_Row_Id__c);
                
                //accountMasterDeletedAccounts.put(account.MasterRecordId,deletedAccountIds);
                accountMasterDeletedAccSiebelRowIds.put(account.MasterRecordId,deletedAccountSiebelRowIdsIds);
                system.debug('GK:accountMasterDeletedAccSiebelRowIds- '+accountMasterDeletedAccSiebelRowIds); system.debug('GK:deletedAccountSiebelRowIdsIds- '+deletedAccountSiebelRowIdsIds);
            }
        }
        
        if (firstDoNotMerge != null) 
        {
            firstDoNotMerge.addError(doNotMergeMsg);
            return;
        }
        
        if(!accountMasterDeletedAccSiebelRowIds.isEmpty()){
            System.debug('\n accountMasterDeletedAccSiebelRowIds=='+accountMasterDeletedAccSiebelRowIds);
            for(Account act :[select Id,Name,Siebel_Row_Id__c  from Account where Id=:accountMasterDeletedAccSiebelRowIds.keySet() AND Siebel_Row_Id__c !=null ]){
                try{
                    System.debug('\n Invoke boomi service act.Siebel_Row_Id__c=='+act.Siebel_Row_Id__c);
                    Set<String> deletedAccountSiebelRowIds = accountMasterDeletedAccSiebelRowIds.get(act.Id);
                    BoomiService.sendAccountMergeToBoomi(act.Id,act.Siebel_Row_Id__c,deletedAccountSiebelRowIds);
                }
                catch(Exception ex){
                    System.debug(ex.getMessage());
                }
            }
        }
    }
    
    public static void updateCompanytype(list<Account> lstNew)
    {
        if(lstNew.size()>0)
        {
            for(Account a: lstNew) 
            {
                if(a.Company_Type__c!=null)
                {
                    string companytype  = a.Company_Type__c;
                    if(companytype.contains('Global System Integrator'))
                        a.companytypetext__c = 'Global System Integrator';
                    else 
                        a.companytypetext__c = '';
                }else 
                    a.companytypetext__c = '';
            }
        }   
    }
    
    //Commenting the below method as Dell references on Account are marked for deprecation as part of the ticket 'User Story 7353: Account Object: Deprecate Dell references'.
    /*public static void updateAffinityModifiedUser(List<Account> accounts){
        for(Account account : accounts){
            account.DAI_Updated_By__c = Userinfo.getUserId();
        }
    }*/
    
    public static void sendAccount(List<Account> accounts,Map<Id,Account> mOldAccounts){
        Id hiddenRTId = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByName().get('Hidden Record').getRecordTypeId();
        String aliasToIgnre = Label.Boomi_Last_Modified_User_Alias;
        Set<Id> sLastModUserIds = new Set<Id>();
        Set<Id> sAcctIds = new Set<Id>();
        for(Account acct : accounts){
            sLastModUserIds.add(acct.LastModifiedById);
            sAcctIds.add(acct.Id);
        }
        
        Map<Id,User> mUsers = new Map<Id,User>([select Id,Name,Alias,Email from User where Id=:sLastModUserIds]);
        User lastModUser;
        Set<Id> sBoomiAccountId = new Set<Id>();
        Account oldAccount;
        for(Account myAcct : accounts){
            oldAccount = mOldAccounts != null ? mOldAccounts.get(myAcct.Id) : new Account();
            lastModUser = mUsers.get(myAcct.LastModifiedById);
            if(lastModUser != null &&
               !aliasToIgnre.containsIgnoreCase(lastModUser.Alias) && 
               myAcct.RecordTypeId != hiddenRTId && 
               myAcct.Sync__c  == true && 
               myAcct.Sync__c  !=  oldAccount.Sync__c 
              ){
                  sBoomiAccountId.add(myAcct.Id);
              }
        }
        if(!sBoomiAccountId.isEmpty()){
            if(!System.isBatch() && !System.isFuture()){
                sendAccountToBoomi(sBoomiAccountId);
            }
        }
    }
    @Future(callout=true)
    public static void sendAccountToBoomi(Set<Id> accountIds){
        for(Account act :[select Id,Name  from Account where Id=:accountIds]){
            try{
                BoomiService.sendAccountToBoomi(act);
            }
            catch(Exception ex){
                System.debug(ex.getMessage());
            }
        }
    }
    
    public static void setIndustryFields(map<id, account> mapOld, List<Account> lstNew, boolean isInsert)
    {
        //Get account ids of new records or those having D&B company change
        set<id> acctIdSet = new set<id>();
        for (account a : lstNew)
        {
            id acctId = a.id;
            if (isInsert) acctIdSet.add(acctId);   
            else
            {
                account oldA = mapOld.get(acctId);
                if (fieldChange(oldA.DNBConnect__D_B_Connect_Company_Profile__c, a.DNBConnect__D_B_Connect_Company_Profile__c))
                    acctIdSet.add(acctId);
            }
        }
        
        if(acctIdSet.size() > 0)
        {
            list<account> toUpd = new list<account>();
            list<account> acctList = [select id, name, Industry_DB__c, industry_vertical_main_category__c, DNBConnect__D_B_Connect_Company_Profile__c, DNBConnect__D_B_Connect_Company_Profile__r.PrimIndustCode_usSicV4__c
                           from account where id in :acctIdSet];
           
            //Get the sic codes we're trying to find
            set<string> sicSet = new set<string>();
            for(Account a : acctList) 
            {
                system.debug('*** ldw setIndustryFields working on account ' + a.name + ' ' + a.DNBConnect__D_B_Connect_Company_Profile__c + ' ' + a.DNBConnect__D_B_Connect_Company_Profile__r.PrimIndustCode_usSicV4__c);
                
                if(a.DNBConnect__D_B_Connect_Company_Profile__c != null && a.DNBConnect__D_B_Connect_Company_Profile__r.PrimIndustCode_usSicV4__c != null && a.DNBConnect__D_B_Connect_Company_Profile__r.PrimIndustCode_usSicV4__c.length() >= 4)
                {
                    string sic  = a.DNBConnect__D_B_Connect_Company_Profile__r.PrimIndustCode_usSicV4__c.left(2);
                    sicSet.add(sic);
                }
            }
            
            if (sicSet == null || sicSet.size() == 0) return;

            //Get dependent picklist values filtered to just those sic codes we care about : map <sic prefix, map<industry value, industry vertical main category value>>
            map<string, map<string, string>> industryValues = getIndustryPicklistFields (account.Industry_Vertical_Main_Category__c, sicSet);
            system.debug('*** ldw setIndustryFields : industryValues ' + industryValues);
            
            if (industryValues == null || industryValues.size() == 0 || industryValues.keyset().size() == 0) return;
            
            //Update account industry fields based on 4 digit sic code
            for (account a : acctList)
            {
                string sic  = a.DNBConnect__D_B_Connect_Company_Profile__r.PrimIndustCode_usSicV4__c.left(2);
                system.debug('*** ldw setIndustryFields : sic ' + sic);
                
                if(industryValues.containskey(sic))
                {
                    toUpd.add(new account(id = a.id, industry_vertical_main_category__c = (new List<String>(industryValues.get(sic).keySet()))[0], Industry_DB__c = industryValues.get(sic).values()[0]));
                }
                else 
                {
                    //don't clear out an industry field if it once had a value.  value could be "no info available" meaning it had been looked at but EDQ couldn't find a match
                    //toUpd.add(new account(id = a.id, industry__c = '', industry_vertical_main_category__c = ''));
                }
            }
        
            if (toUpd != null && toUpd.size() > 0)
                update toUPd;
        }   
    }
    
    public static map<string, map<string, string>> getIndustryPicklistFields( Schema.sObjectField dependToken, set<string> twoDigitSicSet )
    {
        system.debug('getIndustryPicklistFields : dependToken ' + dependToken);
        system.debug('getIndustryPicklistFields : twoDigitSicSet ' + twoDigitSicSet);
        
        map<string, map<string, string>> ret = new map<string, map<string, string>>();
        Map<object,List<String>> values = utils.getDependentPicklistValues(dependToken);

        //convert map - was controlling value (industry) with list of dependent values (industry vertical main category).  Want it flipped
        map<string, map<string, string>> iMap = new map<string, map<string, string>>();      
        for (object c : values.keyset())
        {
            for (string d : values.get(c))
            {
                if (d.length() >= 2 && twoDigitSicSet.contains(d.left(2)))
                {
                    system.debug('getIndustryPicklistFields : saving ' + d + ' : ' + c);
                    ret.put(d.left(2), new map<string, string>{ d => (string)c});
                }
            }
        }
        
        return ret;
    }
    
    public static boolean fieldChange(id oldStr, id newStr)
    {
        if ((oldStr == null && newStr != null) ||
            (oldStr != null && newStr == null) ||
            (oldStr != null && newStr != null && oldStr != newStr))
            return true;
        else
            return false;
    }    
}