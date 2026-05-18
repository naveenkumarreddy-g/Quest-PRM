public class OpportunityTriggerLookupData {
    
    //LDW 12/19/18 Q2C Oppty code cleanup - lots of obsolete code removed
    
    public static List<Opportunity> existingOppNames=null;
    
    public class LookupData {
        
        private Boolean hasInit = false;
        public Map<Id,Id> acctRecTypeMap = new Map<Id,Id>();
        
        public Map<Id,List<Id>> userTerrMap = new Map<Id,List<Id>>();
        public Map<Id,Id> terrToGroupId = new Map<Id,Id>();
        public Map<Id,Set<Id>> acctTerrIds = new Map<Id,Set<Id>>();        
        public Set<String> opptyNames = new Set<String>();
        public Map<Id,Id>currentAccesss=new Map<id,Id>();
        public Set<Id>TerrIds=new Set<ID>();       
        public Map<Id,Id> userTerritorymap=new Map<Id,Id>();
        public List<Opportunity>childOppties=new list<Opportunity>();
        
        public void initInsert(List<Opportunity> newOpps, Boolean isBefore) {
            
            Set<Id> ownerIds = new Set<Id>();
            
            if (!hasInit) {
                
                Set<Id> accountIds = new Set<Id>(); 
                Set<Id> partnerDistIds = new Set<Id>();
                
                for (Opportunity o : newOpps) {
                    
                    ownerIds.add(o.ownerId);
                    accountIds.add(o.accountId);
                    partnerDistIds.add(o.accountId);
                    
                    if (o.Primary_Partner__c != null)
                        partnerDistIds.add(o.Primary_Partner__c);
                    
                    if (o.Distributor__c != null)
                        partnerDistIds.add(o.Distributor__c);
                    
                    opptyNames.add(o.name);
                }
                if(ownerIds.size()>0&&accountIds.size()>0){
                    AssignTerritory(ownerIds,accountIds,TerrIds);
                    GrantAccountShare(ownerIds,accountIds);
                }
                
                if(existingOppNames==null){
                    String query = 'select id, name, accountid, account.name, account.type from Opportunity where Name in ' + UtilsQueryClass.WhereSerialized(opptyNames)
                        + ' and AccountId in ' + UtilsQueryClass.WhereSerialized(accountIds);	//<-- Q2C removing master / related oppty logic
                    
                    existingOppNames = (List<Opportunity>)UtilsQueryClass.getList(query);
                }
                
                hasInit = true;
            }

            if (isBefore) {
                
                //Q2C oppty clenaup - nothing left

            }
            else {
                
                Set<Id> oppIds = new Set<Id>();
                for (Opportunity o : newOpps) {
                    oppIds.add(o.id);
                }
            }
        }   
        
        public void initUpdate(List<Opportunity> newOpps, Map<Id,Opportunity> oldOpps, Boolean isBefore) {
            
            if (!hasInit) {     
                hasInit = true;
            }
            
            if (isBefore) {
                
                Set<Id> accountIds = new Set<Id>(); 
                
                Set<Id> userIds = new Set<Id>();
                //LDW 10/17/19 cleanup - removed chgAccountIds & partnerDistIds, never used
                
                for (Opportunity o : newOpps) {
                    
                    if (o.ownerId != oldOpps.get(o.id).ownerid) {
                        userIds.add(o.ownerId);
                    }
                    
                    if (o.accountid != oldOpps.get(o.id).accountid) {
                    }
                    
                    accountIds.add(o.accountid);
                    opptyNames.add(o.name);
                    TerrIds.add(o.Territory2Id);
                }
                
                if(accountIds.size()>0&&userIds.size()>0){
                    system.debug('hi1');
                    AssignTerritory(userIds,accountIds,TerrIds);
                    GrantAccountShare(userIds,accountIds);
                } 

                
                if(existingOppNames==null){        
                    String query = 'select id, name, accountid, account.name, account.type from Opportunity where Name in ' + UtilsQueryClass.WhereSerialized(opptyNames)
                        + ' and AccountId in ' + UtilsQueryClass.WhereSerialized(accountIds);
                    
                    existingOppNames = (List<Opportunity>)UtilsQueryClass.getList(query);
                }
                
                /*  LDW ITSM624114 11/17/19 moving contact roles logic to create quote button to get rid of unnecessary queries.  Moving forecast group query
                 * 			to oppty trigger handler only when close date changes.                
                for (Opportunity o : [select id, currencyisocode, closedate, Dell_Opty_ID__c, Dell_Referral_Opty_ID__c, type, Rebill_Flag__c, stagename, Dell_Deal_Type__c, 
                                      (select id, OpportunityId, ContactId, Role from opportunitycontactroles),
                                      (select id, currencyisocode, opportunity__c, amount__c, Amount_USD_at_Oppty_Close__c from opportunity_forecast_groups__r)
                                      from opportunity where id in :oldOpps.keySet()]) 
                {
                    
                    if (UserInfo.getProfileId() != 'Quest Integration Only') {	//profileToExclude[0].id) {  <-- Q2C oppty cleanup, there's only one so just call it so I can get rid of the getProfiles call with extra queries
                        
                        for (OpportunityContactRole oppContactRole : o.opportunitycontactroles) {     
                            
                            if (!contRoles.containsKey(oppContactRole.opportunityId)) {
                                contRoles.put(oppContactRole.opportunityId, new List<OpportunityContactRole>());
                            }
                            contRoles.get(oppContactRole.opportunityId).add(oppContactRole);
                        }
                    }
                    
                    //ITQTC-4948 LDW need to update usd amount on forecast groups when close date changes
                    if (o.opportunity_forecast_Groups__r != null && o.opportunity_forecast_groups__r.size() > 0)
                        opptyForecastGroups.put(o.id, o.opportunity_Forecast_Groups__r);
                }  
				*/
            } 
        }
        
        private void AssignTerritory(Set<Id>userids,Set<Id>accountids,Set<Id>Tids){
            
            system.debug('hello1');
            Map<Id,Id> accTerritorymap=new Map<Id,Id>();
            
            for(ObjectTerritory2Association obt:[select id,Objectid,Territory2Id,Territory2.Territory2Model.state, territory2.name 
                                                 from ObjectTerritory2Association where Territory2.Territory2Model.state='Active' and objectid IN:accountids]){
                //system.debug('*** ldw lookupData.assignTerritory territory ' + obt.Territory2.name);
                
                accTerritorymap.put(obt.Territory2Id,obt.Objectid);
            }
            if(accTerritorymap.size()>0){
                
                for(UserTerritory2Association uta:[select id,userid,Territory2Id, user.full_name__c 
                                                   from UserTerritory2Association where Territory2Id IN : accTerritorymap.KeySet()]){
                   //system.debug('*** ldw lookupData.assignTerritory user ' + uta.user.full_name__c);
                    
                    userTerritorymap.put(uta.userid,uta.Territory2Id);
                }
            }
            
        }
        
        private void GrantAccountShare(Set<Id> ownerids,Set<Id> Acctids){
            
            
            for(AccountShare as1:[select id,AccountId,AccountAccessLevel,UserOrGroupId from AccountShare 
                                  where AccountAccessLevel='All' and AccountId IN : Acctids and UserOrGroupId IN : ownerids]){
                currentAccesss.put(as1.UserOrGroupId,as1.AccountId);
            }
            
        } 

        
    }
}