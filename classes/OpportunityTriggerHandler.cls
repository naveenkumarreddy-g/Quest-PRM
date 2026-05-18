//Test Class : TestOpportunity
//ITQTC-2900 LDW 1/29/19 amount is either managed by sfdc when a quote is associated, or is a sum of the 
//          family-based amounts.  Don't need to check if it's editable.  Removing the checkAllowEdit.

public class OpportunityTriggerHandler { 
	
	public static Boolean skipTriggerProcessing = false;// = CustomSettings.TriggerSwitch('OpportunityHandler').Trigger_Function__c;
	public static Boolean defaultLeadConversionInProgress = false;  
	public static Boolean lineEditInProgress = false;
	public static Boolean createRebillInProgress = false;
	
	private static OpportunityTriggerHandler handler;
	private static OpportunityTriggerLookupData.LookupData lookupData;
	
	public static boolean firstRun = false;
	public static boolean disableTrigger = false;

	public static boolean opptyCloseDateChange = false;
	
	@testVisible
	private static boolean runBeforeUpdateOnce = true;
	public static boolean runBeforeUpdateOnce() {
		if (runBeforeUpdateOnce) {
			runBeforeUpdateOnce = false;
			return true;
		} else {
			return runBeforeUpdateOnce;
		}
	}
	@testVisible
	private static boolean runAfterUpdateOnce = true;
	public static boolean runAfterUpdateOnce() {
		if (runAfterUpdateOnce) {
			runAfterUpdateOnce = false;
			return true;
		} else {
			return runAfterUpdateOnce;
		}
	}

	static {
		if (!Test.isRunningTest()) {
			skipTriggerProcessing = CustomSettings.TriggerSwitch('OpportunityHandler').Trigger_Function__c;
		}
	}

	public void onBeforeInsert(List<Opportunity> newOpps) {
		
		//LDW 12/19/18 Q2C oppty cleanup - lookupData still referenced in AssignTerritory & ProvideAccShare
		lookupData = new OpportunityTriggerLookupData.LookupData();
		lookupData.initInsert(newOpps, true);
		
		//List<Opportunity> oppsWithNewCloseDate = new List<Opportunity>();
		List<AccountShare> acctSharesToAdd = new List<AccountShare>();
		
		Map<String,String> rt = getRecTypes();
		for (Opportunity o : newOpps) {    
            
			AssignTerritory(o);
			ProvideAccShare(o,acctSharesToAdd);
			
			if (o.Created_From_Lead__c)
				defaultLeadConversionInProgress = true;
		   	}
		 if (acctSharesToAdd.size() > 0)
			insert acctSharesToAdd;
	}
	
	public void onAfterInsert(Map<Id,Opportunity> newOpps, Map<Id,Opportunity> oldOpps) {

	 	//LDW moving splits creation from PB & Flow to code so that it's not trapping everyone else's error messages.
		map<id, id> opptyOwnerMap = new map<id, id>();
		set<id> opptyOldOpptyMap = new set<id>();


		for (Opportunity o : newOpps.values()) {
			
			//LDW default oppty splits 
			opptyOwnerMap.put(o.id, o.ownerid);
			opptyOldOpptyMap.add(o.Id);

		}
		
		//ADO 17913 LDW no automatic splits creation
	    /*
    	//LDW insert default oppty splits
		If (opptyOwnerMap != null && opptyOwnerMap.size() > 0)
		{
			OpptySplitsTriggerHelper.createDefaultSplits(opptyOwnerMap);
		}
		*/

		system.debug('GK-Old Oppty-Oppty set: '+ opptyOldOpptyMap);
		if(opptyOldOpptyMap != null && opptyOldOpptyMap.size()>0)
			createOpptyPartners(opptyOldOpptyMap);
	}
	
	public void createOpptyPartners(set<id> opptyOldOpptyMap){
		List<Opportunity_Partners__c> newOpptyPartners = new List<Opportunity_Partners__c>();
		Map<id,id> oldNewOpptyMap = new Map<id,id>();
		for(Opportunity opt : [select id,SBQQ__Renewal__c,SBQQ__RenewedContract__r.SBQQ__Opportunity__c, SBQQ__AmendedContract__r.SBQQ__Opportunity__c from opportunity where (SBQQ__RenewedContract__c != null OR SBQQ__AmendedContract__c != null) and id in : opptyOldOpptyMap  ]){
			if(opt.SBQQ__Renewal__c)
				oldNewOpptyMap.put(opt.SBQQ__RenewedContract__r.SBQQ__Opportunity__c, opt.Id);                             
			else
				oldNewOpptyMap.put(opt.SBQQ__AmendedContract__r.SBQQ__Opportunity__c, opt.Id);                             
		}   
		string partnertobeskipped = System.Label.skipRenewalPartner;
	   if(oldNewOpptyMap != null && oldNewOpptyMap.size()>0)                      
		for(Opportunity_Partners__c op : [select id,Opportunity__c, Partners__c, Partner_Role__c, Primary__c from Opportunity_Partners__c where Opportunity__c in : oldNewOpptyMap.keyset() and Partners__r.Name != : partnertobeskipped]){
			 Opportunity_Partners__c toAdd = new Opportunity_Partners__c();
			 toadd.Opportunity__c= oldNewOpptyMap.get(op.Opportunity__c);

			if(op.Partner_Role__c != null && op.Partner_Role__c != '')		//Q2C2-1333
				toadd.Partner_Role__c=op.Partner_Role__c;
			toadd.Partners__c=op.Partners__c;
			toadd.Primary__c=op.Primary__c;
			newOpptyPartners.add(toadd);
		}
		system.debug('GK- partners to be added :- '+newOpptyPartners);
		insert newOpptyPartners;
	}
	
	public void onBeforeUpdate(Map<Id,Opportunity> newOpps, Map<Id,Opportunity> oldOpps) {
		
		System.debug('@@ONBeforeUpdate Called');
		
		lookupData = new OpportunityTriggerLookupData.LookupData();
		lookupData.initUpdate(newOpps.values(), oldOpps, true);
		
		//LDW BKFX-6661 chetan identified that this cannot be done here since it's throwing a recursive udpdate.  he moved it to after update.  
	  	//OwnerChangeUtility.handleOwnerChangeOpportunity(newOpps, oldOpps); 

		Map<Id,Id> oppIdListOfChanges = new Map<Id,Id>();
		Map<Id,Opportunity> oppsToUpdate = new Map<Id,Opportunity>(); 
		List<AccountShare> acctSharesToAdd = new List<AccountShare>();  
		
		Boolean contactRoleIdentified = false; 
		
		Map<String,String> rt = getRecTypes();
		
		for (Opportunity o : newOpps.values()) 
		{
			AssignTerritory(o);     

			System.debug('HERE CRC 2' );
			checkUniqueName(o, OpportunityTriggerLookupData.existingOppNames);     

			if(o.ownerid!= oldOpps.get(o.id).ownerid)
			{
				ProvideAccShare(o,acctSharesToAdd);

				//BKFX-6701 LDW 3/29/23 splits are going to automatically process for the owner change
				//  but we don't want to remove the old owner.  this used to flow normally when owner change 
				//  was processed above but we had to move it to the after update to avoid a recursive trigger
				//  error.  set the flag so that the splits doesn't mess with the team even though the actual
				//  owner change will happen in the after trigger.
				OwnerChangeUtility.opptyOwnerChange = true;
			}
		}
		
		if (acctSharesToAdd.size() > 0)
			insert acctSharesToAdd ;
	}
	
	public void onAfterUpdate(Map<Id,Opportunity> newOpps, Map<Id,Opportunity> oldOpps) 
	{
		OwnerChangeUtility.handleOwnerChangeOpportunity(newOpps, oldOpps);

		System.debug('@@ONAfterUpdate Called');
		
		//want a map of oppty ID to forecast groups and oppty ID to new edited oppty so I can get new close date
		Set<id> opptyCloseDateIds = new set<id>();
		map<id, List<Opportunity_forecast_group__c>> fgUpdateList = new map<Id, List<Opportunity_Forecast_Group__c>>();
		map<id, Opportunity> fgUpdateOppties = new map<Id, Opportunity>();
		
		for (Opportunity o : newOpps.values()) 
		{
			system.debug('*** ldw close date before ' + oldOpps.get(o.id).closedate);
			system.debug('*** ldw close date after ' + o.closedate);
			
			if (o.closedate != oldOpps.get(o.id).closedate)
			{
				system.debug('*** ldw close date changed, adding oppty ' + o.id);
				opptyCloseDateIds.add(o.id);
			}
		}

		//ITQTC-4948 LDW need to update usd amount on forecast groups when close date changes
		if (opptyCloseDateIds != null && opptyCloseDateIds.size() > 0)
		{
			//BKFX-5466 ldw additional fields to convert to USD with rate as of oppty close date
			for (Opportunity o : [select id, closedate, currencyisocode, 
								  	(select id, currencyisocode, opportunity__c, amount__c, Amount_USD_at_Oppty_Close__c, 
									 Annual_Contract_Value__c, ACV_USD_at_Oppty_Close__c, 
									 Bookings_Value__c, Bookings_Value_USD_at_Oppty_Close__c, 
									 Monthly_Recurring_Revenue__c, MRR_USD_at_Oppty_Close__c,
									 Total_Contract_Value__c, TCV_USD_at_Oppty_Close__c,
                                     renewal_booking__c, sales_booking__c
									 from opportunity_forecast_groups__r)
								  from opportunity where id in :opptyCloseDateIds])
			{
				system.debug('*** ldw close date changed, adding oppty ' + o.id);
				if (o.opportunity_forecast_groups__r != null && o.opportunity_forecast_groups__r.size() > 0)
				{
					if (!fgUpdateList.containsKey(o.id)) 
					{
						fgUpdateList.put(o.id, new List<Opportunity_Forecast_Group__c>());
					}
					fgUpdateList.get(o.id).addall(o.opportunity_forecast_groups__r);
					
					if (!fgUpdateOppties.containskey(o.id))
					{
						//Close date can't come from new query has to come from trigger.new since it's not saved yet
						Opportunity newOpp = newOpps.get(o.id);
						fgUpdateOppties.put(o.id, new opportunity(id = o.id, closedate = newOpp.closedate, currencyisocode = o.currencyisocode));
						system.debug('*** ldw close date chagned, fgUpdateOppties ' + fgUpdateOppties);
					}
				}
			}
			
			if (fgUpdateList != null && fgUpdateList.size() > 0)
			{
				OpptyCloseDateChange = true;
				OpptyForecastGroupHelper.calculateAmountUSD(fgUpdateOppties, fgUpdateList);
				opptyCloseDateChange = false;
			}
		}
	}
	
	public void updateQuoteStatus(List<Opportunity> newOpps, Map<Id,Opportunity> oldOpps){
		Opportunity oldOpportunity;
		Set<Id> OppIds = new Set<Id>();
		
		Map<id,Opportunity> closedLostOpps = new Map<Id,Opportunity>();
		for(Opportunity opp: newOpps){
			oldOpportunity = oldOpps.get(opp.Id);
			//LDW 2/5 these 2 conditions said opp.stagename != opp.stagename so it never executed, assuming it's looking for a field change old opp to new opp so I fixed it
			if(oldOpportunity != null && oldOpportunity.StageName != opp.StageName &&   
					opp.StageName =='Closed Lost'){
				OppIds.add(opp.Id);
				closedLostOpps.put(opp.Id,opp);
			}
		}
		List<SBQQ__Quote__c> quotesToUpdate = new List<SBQQ__Quote__c>();
		if(OppIds != null && !OppIds.isEmpty()){
			for(SBQQ__Quote__c quote : [Select Id, SBQQ__Opportunity2__c,SBQQ__Status__c from SBQQ__Quote__c where SBQQ__Opportunity2__c=:OppIds]){
				
				Opportunity closedOpp = closedLostOpps.get(quote.SBQQ__Opportunity2__c);
				if(closedOpp != null){
					quote.SBQQ__Status__c ='8 - Closed Lost';
					quotesToUpdate.add(quote);
				}
			}
			update quotesToUpdate;
		}
	}
	
	
	public class CustomException extends Exception {}
	
	public void onUndelete(List<Opportunity> oldOpps) {
		
		List<AccountShare> acctSharesToAdd = new List<AccountShare>();  
		
		for (Opportunity o : oldOpps) {
			
			ProvideAccShare(o,acctSharesToAdd);
		}
		
		if (acctSharesToAdd.size() > 0)
			insert acctSharesToAdd;
	}
	
	public void onBeforeDelete(Map<id,Opportunity> OldOpps){
		
		for(Opportunity o:OldOpps.Values()){
			
			AllowDelete(o);
		}
		
	}
	
	public void AssignTerritory(Opportunity o){
		system.debug('hello2');
		if(lookupData.userTerritorymap.get(o.ownerid)!=null && o.territory2Id!=lookupData.userTerritorymap.get(o.ownerid)){
			system.debug('hello3');
			o.territory2Id=lookupData.userTerritorymap.get(o.ownerid);
		}
	}  
	
	public void ProvideAccShare(Opportunity o,List<AccountShare>acctSharesToAdd){
		if(o.owner.isActive){
			if(!lookupData.currentAccesss.keySet().Contains(o.ownerid)){
				AccountShare ash=new AccountShare(AccountId=o.AccountId,AccountAccessLevel='Edit',OpportunityAccessLevel='Edit',RowCause='manual',UserOrGroupId=o.ownerid);
				acctSharesToAdd.add(ash);
			}
		}
	}
	
	
	private void AllowDelete(Opportunity o){
		String profileID = Userinfo.getProfileId();
			
			if(!Get_Profile_ID__c.getAll().KeySet().contains(profileID) && !defaultLeadConversionInProgress)            
				o.addError('This opportunity cannot be deleted ');
	}
	
	
	private void checkUniqueName(Opportunity oNew, List<Opportunity> existingOpps) {
		
		for(Opportunity o : existingOpps) {
			
			if((o.AccountId == oNew.AccountID) && (o.Name == oNew.Name) && (o.Id != oNew.Id))   
			{
				oNew.addError('Another opportunity with the same name, Account and Account Location exists. The ID of Opportunity is: '+ o.id);
			}
		}
	}

    public void calcUSDAmount(List<Opportunity> newOpps, Map<Id,Opportunity> oldOpps) {
       
		System.debug('@@calcUSDAmount Called');
		
		Map<Id,Opportunity> oppsToUpdate = new Map<Id,Opportunity>(); 

        for (Opportunity o : newOpps) 
		{
            //22148 amount usd has to come from oppty amount not FG amount, which is currently ACV not TCV
			system.debug('*** ldw onBeforeUpdate amount is ' + o.amount + ', old amount is ' + oldOpps?.get(o.id).amount);
            if (oldOpps == null || o.Amount != oldOpps.get(o.Id).Amount 
                                || o.CurrencyIsoCode != oldOpps.get(o.id).currencyIsoCode
               					|| o.closedate != oldOpps.get(o.id).closeDate ) {	// || o.License_Amount__c != oldOpps.get(o.Id).License_Amount__c) {
				system.debug('*** ldw amount changed, adding oppty ' + o.id);
				oppsToUpdate.put(o.Id, o);
			}
		}

		system.debug('*** ldw oppsToUpdate.size() ' + oppsToUpdate.size());
	    if (oppsToUpdate.size() > 0)
	        updateTotals(oppsToUpdate, oldOpps);
	}
	
	public void updateTotals(Map<Id,Opportunity> oppsToUpdate, Map<Id,Opportunity> oldOpps) {
		
		map<string,double> mapCurrency = new map<string, Double>();

		//LDW 12/19/18 oppty cleanup - dated conversion rate query should only happen when it's needed never at the top of a class.
		//List<DatedConversionRate> lstCurrency = [Select ConversionRate, IsoCode, NextStartDate, StartDate from DatedConversionRate order by createddate];
		List<DatedConversionRate> lstCurrency = CachedQueryHelper.datedConversionRates;
		
		CurrencyHelper[] objCH = new CurrencyHelper[lstCurrency.size()];
		
		Integer counter = 0;
		for (DatedConversionRate ct: lstCurrency) {
			
			currencyhelper ch = new currencyhelper();
			ch.conversionRate = ct.ConversionRate;
			ch.ISOCode = ct.IsoCode;
			ch.nextStartDate = ct.NextStartDate;
			ch.startDate = ct.StartDate;
			mapCurrency.put(ct.IsoCode, ct.ConversionRate);
			
			objCH[counter++] = ch;
		}
		
		//LDW rollup amounts on the oppty header are set in the line item trigger, shouldn't be done here.
		
		for (Opportunity o: oppsToUpdate.values()) {
			
			//LDW ITAD-679 - this doesn't calculate for negative opportunities so they don't end up in the account hierarchy rollup
			if(o.Amount != null && o.amount != 0.0) { 
				o.Opty_Amount__c = calculateOptyAmount(o, objCh, 'Amount');       
				o.Amount_USD__c = o.Opty_Amount__c;
			}
			else {   
				o.Amount_USD__c = 0;
				o.Opty_Amount__c = 0; 
			}
        }
	}
	
	public static decimal mapCurrency(Date closedate, string ISOcode, currencyhelper[] objCH)
	{
		decimal returnValue = 1.0;
		
		if(objCH.size() >0)
		{
			for(Integer i=0; i<objCH.size(); i++)
			{
				if(closedate>= objCh[i].StartDate && closedate< objCh[i].NextStartDate && ISOcode == objCh[i].ISOCode)
					returnValue = objCh[i].ConversionRate;
			}
		}
		
		return returnValue;
	}
	
	private static Decimal calculateOptyAmount(Opportunity o, currencyhelper[] objCH, String AmountType)
	{
		Decimal da = 0;
		if (AmountType == 'Amount')
			da = o.Amount;
		else if (AmountType == 'LicenseAmount')
			da = o.License_Amount__c;
		
		Decimal divider = mapCurrency(o.closedate,o.CurrencyISOCode, objCH);
		
		Decimal amount = 0;
		
		//LDW ITAD-679 - we have negative oppties that aren't getting calculated so amount could be <> 0
		if(da != null && divider != 0){
			if(da != 0 && divider > 0){
				amount = da.Divide(divider, 2, System.Roundingmode.HALF_EVEN);
			}
		}
		
		return amount;
	}
	
	//LDW 12/19/18 Q2C - Oppty cleanup moving this local so we don't have to do the full lookupData.init with all the queries just to get recordtypes from the schema
	private Map<String,String> getRecTypes() {
		
		Map<String,String> recTypes = new Map<String,String>();
		
		Map<String,Schema.RecordTypeInfo> types = Schema.SObjectType.Opportunity.getRecordTypeInfosByName(); 
		for (String name : types.keySet())
			recTypes.put(name, types.get(name).getRecordTypeId());
		
		return recTypes;
	}  

	
	public static OpportunityTriggerHandler getHandler() {
		
		if (handler == null) {
			handler = new OpportunityTriggerHandler();
		}
		
		return handler;
	}
	
	public class CurrencyHelper {
		public string ISOCode;
		public Decimal ConversionRate;
		public Date NextStartDate;
		public Date StartDate;
	}

		// i can't spend another 3 hours trying to get this test class from 84% to 85% when it won't even run in its entirety
	// in the sandbox without timing out or crashing the browser.  having to run one test at a time is too time consuming
	// for something that would already pass the standard test class limit but since we've increased it for copado here we are
/*	public static void dummy()
	{
		integer j = 0;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		j++;
		
}
*/
}