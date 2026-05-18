/*
	 * Developer Name : Gokulnath K
	 * Description: Ability to look up the appropriate sales rep based on certain minimum search/filter requirements
	 * ITSM#:  DSG427901/SALES REP LOOKUP BY ASSIGNMENTS
	 * Test Class Name: - Sales_Rep_Search_Controller_Test
	 * Referenced in :  SRC_Report.vfp, SRCSearch.vfp
	 * 
	 * //16809 LDW adding account segment to assignment rules, thus need it for lead territories
	*/
public class Sales_Rep_Search_Controller {    
    
	//picklists
	private List<SelectOption> GRList;
	private List<SelectOption> BUList;
	private List<SelectOption> AccountTypeOptionList;
    private List<SelectOption> AccountSegmentOptionList;
	public List<SelectOption> gProductOptionList{get;set;}
	public List<SelectOption> gCountriesList {get;set;}
	public List<SelectOption> gStatesList {get;set;}    
	public list<SelectOption> RoutingTypeOptionList {get;set;}
	public list<SelectOption> CompTypeOptionList {get;set;}
	public list<SelectOption> DealRegOptionList {get;set;}
	public list<SelectOption> EmployeeCountList {get; set; }
	public list<SelectOption> SalesAmountList {get;set;}
	public list<SelectOption> AssignmentObjList {get;set;}
	public list<SelectOption> SalesRoleOptionList {get;set;}
    public list<SelectOption> SalesRepOptionList {get;set;}
    public list<SelectOption> ManagerOptionList {get;set;}

	//picklists - selected values - strings are single-select, lists are multi-select
	public list<string> selectedBU{get;set;}
	public list<string> selectedPG{get;set;}
	public list<string> selectedRT {get;set;}
	public list<string> selectedAO {get;set;}
	public list<string> selectedSR {get;set;}
    public string selectedRep {get;set;}
    public string selectedMgr {get;set;}
	public string selectedCT {get;set;}
	public string selectedDR {get;set;}
	public string selectedGR{get;set;}	
	public string selectedAT{get;set;}
    public string selectedAS{get;set;}
	public string selectedCtry{get; set;}
	public String selectedState{get; set;}	
	public string selectedEmp {get;set;}
	public string selectedSales {get;set;}

	public boolean showAcctTypeCol {get;set;}

	public Integer RepCount{get;set;}
	public string RepCountString{get;set;}
	
	Public string inputPost{get;set;}

	// the collection of Reps to display
	public static List<src> Reps {get;set;}

	// Help
	public string assignByState {get; set;}
	public string assignByZip {get; set;}
    
    //Popup
    public TerritoryTreeAuraController.Territory territoryPopup {get;set;}
    
	//************ constructor ************ 

	public Sales_Rep_Search_Controller(ApexPages.StandardController acon) { 
		
	}

	public Sales_Rep_Search_Controller() {
		assignByState = System.Label.SRCSearch_assignStates;
		assignByZip = System.Label.SRCSearch_assignZips;
        
        ID terrId = apexpages.currentPage().getParameters().get('popupid');
        if (terrId != null) {
            territoryPopup = TerritoryTreeAuraController.getTerritoryDetails(terrId);
        }
	}

	//************ populate picklist boxes ************ 

	public List<SelectOption> getAssignmentObjects(){
		if(AssignmentObjList == null){
			AssignmentObjList = getPicklistValuesList(Sales_Rep_Configuration__c.Assignment_Object__c);
		}
		return AssignmentObjList; 
	}
	public List<SelectOption> getAccountTypes(){
		if(AccountTypeOptionList == null){
			AccountTypeOptionList = getPicklistValuesList(Account.Type);
			AccountTypeOptionList.add(0, new selectOption('', '-- None --'));
		}
		return AccountTypeOptionList; 
	}
	public List<SelectOption> getAccountSegments(){
		if(AccountSegmentOptionList == null){
			AccountSegmentOptionList = getPicklistValuesList(Account.Account_Segmentation_Override__c);
			AccountSegmentOptionList.add(0, new selectOption('', '-- None --'));
		}
		return AccountSegmentOptionList; 
	}
    public List<SelectOption> getGRs(){
		if(GRList == null){
			GRList = getPicklistValuesList(Country__c.Global_Geographic_Region__c);
			GRList.add(0, new selectOption('', '-- None --'));
		}
		return GRList; 
	}
	public List<SelectOption> getBUs(){
		if(BUList == null){
			BUList = getPicklistValuesList(Product_Group__c.Organization__c);
		}
		return BUList; 
	}
	public List<SelectOption> getRoutingTypes(){
		system.debug('getRoutingTypes');
		if(RoutingTypeOptionList == null){
			RoutingTypeOptionList = getPicklistValuesList(Sales_Rep_Configuration__c.MQL_Type__c);
		}
		system.debug('routing types ' + RoutingTypeOptionList);

		return RoutingTypeOptionList; 
	}
	public List<SelectOption> getSalesRoles(){
		if(SalesRoleOptionList == null){
			SalesRoleOptionList = getPicklistValuesList(UserTerritory2Association.roleInTerritory2);
		}
		return SalesRoleOptionList; 
	}
	public List<SelectOption> getCompTypes(){
		if(CompTypeOptionList == null){
			CompTypeOptionList = getPicklistValuesList(Sales_Rep_Configuration__c.Comp_Type__c);
			CompTypeOptionList.add(0, new selectOption('', '-- None --'));
		}
		return CompTypeOptionList; 
	}
	public List<SelectOption> getDealRegs(){
		if(DealRegOptionList == null){
			DealRegOptionList = getPicklistValuesList(Sales_Rep_Configuration__c.Deal_Registration__c);
			DealRegOptionList.add(0, new selectOption('', '-- None --'));
		}
		return DealRegOptionList; 
	}
	public List<SelectOption> getEmployeeCounts(){
		if(EmployeeCountList == null){
			EmployeeCountList = getPicklistValuesList(Account.D_B_Domestic_Ultimate_Employee_Override__c);
			EmployeeCountList.add(0, new selectOption('', '-- None --'));
		}
		return EmployeeCountList; 
	}
	public List<SelectOption> getSalesAmounts(){
		if(SalesAmountList == null){
			SalesAmountList = getPicklistValuesList(Account.D_B_Domestic_Ultimate_Sales_USD_Override__c);
			SalesAmountList.add(0, new selectOption('', '-- None --'));
		}
		return SalesAmountList; 
	}
	public List<SelectOption> getSalesReps(){
		if(SalesRepOptionList == null){
			SalesRepOptionList = pullSalesReps();
		}
		return SalesRepOptionList; 
	}
    public List<SelectOption> getManagers(){
		if(ManagerOptionList == null){
			ManagerOptionList = pullManagers();
		}
		return ManagerOptionList; 
	}
    
	public static list<SelectOption> getPicklistValuesList( Schema.sObjectField dependToken )
	{
		list<SelectOption> ret = new list<SelectOption>();
		
		Schema.DescribeFieldResult r = dependToken.getDescribe();
		List<Schema.PicklistEntry> ple = r.getPicklistValues();
		for( Schema.PicklistEntry pickListVal : ple){
			System.debug(pickListVal.getLabel() +' '+pickListVal.getValue());
			ret.add(new selectOption(pickListVal.getLabel(), pickListVal.getValue())); //add the value and label to our final list
		}
		return ret;
	}
	public void pullProducts(){        
		system.debug('pullProducts selectedBU = ' + selectedBU);

		List<Product_Group__c> prodList = new List<Product_Group__c>();

		string sql = 'Select Id, Name from Product_Group__c where isActive__c = true';
		if(!isEmptyList(selectedBU))
			sql += ' AND Organization__c in :selectedBU';

		sql += ' order by name';

		system.debug('prodQuery ' + sql);
		prodList = Database.query(sql);

		gProductOptionList = new List<SelectOption>();
		for(Product_Group__c pg : prodList)
		{
			gProductOptionList.add(new SelectOption(pg.Name, pg.Name));
		}
	}
	
	public void pullCountries(){
		system.debug('pullCountries selectedGR = ' + selectedGR);

		List<Country__c> counList = new List<Country__c>();

		string sql = 'Select Id, Name from Country__c where Active__c = true ';
		if(selectedGR != null && selectedGR != '') 
			sql += 'and Global_Geographic_Region__c = :selectedGR';

		sql += ' order by name';
		system.debug('sql ' + sql);

		counList = Database.query(sql);

		gCountriesList = new List<SelectOption>();
		for(Country__c c : counList)
		{
			//Always want US & Canada at the top
			if(c.Name == 'United States'){
				if(gCountriesList.size() > 0)               //Gokulnath K - 04-04-2018 - Prod Fix
					gCountriesList.add(0, new SelectOption(c.Name, c.Name));
				else
					gCountriesList.add(new SelectOption(c.Name, c.Name));
			}else if (c.Name == 'Canada'){
				if(gCountriesList.size() > 0)               //Gokulnath K - 04-04-2018 - Prod Fix
					gCountriesList.add(0, new SelectOption(c.Name, c.Name));
				else
					gCountriesList.add(new SelectOption(c.Name, c.Name));
			}else{
				string st =c.Name;
				gCountriesList.add(new SelectOption(st, c.Name));
			}               
		}
		if (gCountriesList.size() > 0) gCountriesList.add(0, new selectOption('', '-- None --'));
		else gCountriesList.add(new selectOption('', '-- None --'));
		
	} 

	public void pullStates(){
		String sQuery;
		gStatesList = null;
		if(selectedCtry != null && selectedCtry != ''){
			sQuery = 'Select Id, Name from State__c  where Country__c in (select id from Country__c where Name = :selectedCtry)';
			
			system.debug('pullStates query ' + sQuery);
			
			List<State__c> stateList = Database.query(sQuery);   
			//        system.debug('StateList is: '+stateList);
			
			stateList.sort();            
			gStatesList = new List<SelectOption>();
			for(State__c pg : stateList)
			{
				gStatesList.add(new SelectOption(pg.Name, pg.Name));
			}
		} else {
			selectedState = '';
		}
	}

	public list<SelectOption> pullSalesReps(){
        list<SelectOption> ret = new list<SelectOption>();
        ret.add(new selectOption('', '-- None --'));
        
        for(User u : [Select Id, Name, IsActive from User 
            			where id in (select sales_rep_name__c from sales_rep_configuration__c) order by name])
        {
            string un = u.Name;
            if (u.isActive == false) un += ' (Inactive)';
            ret.add(new SelectOption(u.Id, un));
        }
        
        return ret;
	}
    
    public list<SelectOption> pullManagers(){
        list<SelectOption> ret = new list<SelectOption>();
        ret.add(new selectOption('', '-- None --'));
        
        for(AggregateResult u : [Select ManagerId Id, Manager.Name Name, Manager.IsActive isActive from User 
                        where id in (select sales_rep_name__c from sales_rep_configuration__c) and ManagerId != null
                        group by ManagerId, Manager.Name, Manager.IsActive order by Manager.name ])
        {
            string un = (string)u.get('Name');
            if ((boolean)u.get('isActive') == false) un += ' (Inactive)';
            ret.add(new SelectOption((id)u.get('Id'), un));
        }
        
        return ret;
	}
    
	//************ search & show output ************ 

	public void runQuery() {
		try {
			//  Validate Query Entries
			String message = validate();
			if(message != ''){
				ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, message));
				return;
			}
			reps = SearchUser();
			
		} catch (Exception e) {
			ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, e.getMessage()));
		}
	}

	private String validate(){
		String message = '';
		
		//Can do generic SRC search regardless of account criteria, or can do account based with or without SRC criteria
		// If doing account based, need Acount Type & Country at a bare minimum.  If doing SRC search, don't need any account criteria.

		boolean acctSearch = true;
		boolean srcSearch = true;
		boolean terrSearch = true;
        boolean repSearch = true;
		showAcctTypeCol = false;

		if (string.isblank(selectedAT) && string.isblank(selectedAS) && string.isblank(selectedEmp) && string.isblank(selectedSales) && 
			string.isblank(selectedGR) && string.isblank(selectedCtry) && string.isblank(inputPost)) acctSearch = false;
		if (isEmptyList(selectedBU) && isEmptyList(selectedPG) && isEmptyList(selectedAO) && 
			isEmptyList(selectedRT) && string.isblank(selectedCT) && string.isblank(selectedDR)) srcSearch = false;
		if (isEmptyList(selectedSR)) terrSearch = false;
        if (string.isblank(selectedRep) && string.isblank(selectedMgr)) repSearch = false;

		if (acctSearch) 
		{
			if(string.isblank(selectedCtry)) message =+ 'Country is a required field when searching by account criteria.<br/>';
			if(string.isblank(selectedAT) && selectedCtry != 'United States') message += 'Account Type is optional only for the United States, when searching by account criteria.<br/>';
			showAcctTypeCol = (string.isblank(selectedAT));
		}
		if (!acctSearch && !srcSearch & !repSearch) 
			message += 'If omitting Account Criteria, at least one Rep Criteria or SRC Criteria is required.<br/>';
		//if (!acctSearch && terrSearch)
		//	message += 'Sales Role is only applicable when searching by account criteria.<br/>';

        if (repSearch)
        {
            if (!string.isblank(selectedRep) && !string.isblank(selectedMgr)) message += 'Select either the Sales Rep or the Manager, not both.<br/>';
        }
            
		if (message != '') {
			Reps = new List<src>();
		}
		
		system.debug('validate returning msg ' + message);

		return message;
	}

	public boolean isEmptyList(list<string> theList)
	{
		if (theList == null || theList.size() == 0) return true;
		return false;
	}
	public boolean isEmptyList(set<id> theList)
	{
		if (theList == null || theList.size() == 0) return true;
		return false;
	}

	public List<src> SearchUser(){
		system.debug('searchUser');

		//If searching based on account criteria, create dummy account for territories.  Otherwise just
		//  do SRC search using SRC criteria.

		List<src> srcuserlist = new list<src>();

		if (!string.isblank(selectedAT) || !string.isblank(selectedAS) || !string.isblank(selectedEmp) || !string.isblank(selectedSales) || 
			!string.isblank(selectedGR) || !string.isblank(selectedCtry) || !string.isblank(selectedState) ||
			!string.isblank(inputPost) ) 
		{
			list<account> dummyAccts = getDummyAccounts();
			Map<id, list<TMRouting_Helper.territory>> terrMap = TMRouting_Helper.getTerritories(TMRouting_Helper.TERR_SEARCH, dummyAccts);

			if (terrMap != null && terrMap.size() > 0) {
				//Do the first account, either selected account type or commercial
				system.debug('here');
				id acctId = new list<id> (terrMap.keyset()).get(0);
				system.debug('have first account id ' + acctId);

				srcUserList = queryForSRC(terrMap.get(acctId), (string.isBlank(selectedAT) ? 'Commercial' : ''));

				if (terrMap.size() == 2) {
					//Do the fed account
					acctId = new list<id> (terrMap.keyset()).get(1);
					system.debug('have second account id ' + acctId);
	
					srcUserList.addall(queryForSRC(terrMap.get(acctId), 'Fed Gov'));
				}
			}
		}
		else 
		{
			//Searching based on SRC criteria only, no territories	
			string sql = getSRCQueryString(null);
			srcuserlist = fillSRCList(database.query(sql), '');
		}

		RepCount = SRCuserList.size();
		RepCountString = 'Record Count is : ';
		
		return SRCuserList;
	}
	public list<src> queryForSRC(List<TMRouting_Helper.territory> territories, string accountType) {
		set<id> terrIdSet = new set<id>();
		for (TMRouting_Helper.territory t : territories)
		{
			system.debug('src search found territory ' + t.territoryid + ' ' + t.territoryname);
			terrIdSet.add(t.territoryId);
		}
		//Query for matching SRC records
		string sql = getSRCQueryString(terrIdSet);
		return fillSRCList(database.query(sql), accountType);
	}	

	public string getSRCQueryString(set<id> terrIdSet) {
		system.debug('building query');

		string sql = 'select id, Name,Rep_Manager__c,Rollup_Products_Primary__c,Comp_Type__c,Deal_Registration__c, ' +
					'Rollup_Products_NonPrimary__c,Rollup_Business_Units__c, Sales_Rep_Name__r.id, ' +
					'Sales_Rep_Name__r.Name,Sales_Rep_Name__r.Title,' +
					'mql_type__c, Assignment_object__c, (select id, territory_id__c, territory_name__c from src_territories__r) ' +
					'from Sales_Rep_Configuration__c ';
		
		string sWhere = '';
		if (!isEmptyList(terrIdSet))
			sWhere = ' id in (select sales_rep_configuration__c from src_territory__c where territory_id__c in :terrIdSet)';
        
        //#6628 10/11/24 LDW can't query twice from product, only do BU if product isn't selected.  Otherwise product is specific enough.
		if(!isEmptyList(selectedBU) && isEmptyList(selectedPG))
		{
			if (!string.isblank(sWhere)) sWhere += ' and ';
			swhere += ' id in (select sales_rep_configuration__c from user_mapping_product__c where product_group__r.Organization__c in :selectedBU)';
		}        
		if(!isEmptyList(selectedPG))
		{
			if (!string.isblank(sWhere)) sWhere += ' and ';
			swhere += ' id in (select sales_rep_configuration__c from user_mapping_product__c where product_group__r.name in :selectedPG)';
		}
		if(!isEmptyList(selectedAO))
		{
			if (!string.isblank(sWhere)) sWhere += ' and ';
			String value = '(\'' + String.join(selectedAO, '\',\'') + '\')';
			system.debug('assignment obj value ' + value);
			swhere += ' Assignment_Object__c includes ' + value ;
			system.debug('where ' + sWhere);
		}
		if(!isEmptyList(selectedRT))
		{
			if (!string.isblank(sWhere)) sWhere += ' and ';
			String value = '(\'' + String.join(selectedRT, '\',\'') + '\')';
			system.debug('mql type value ' + value);
			swhere += ' MQL_Type__c includes ' + value ;
			system.debug('where ' + sWhere);
		}
		if(!string.isblank(selectedDR))
		{
			if (!string.isblank(sWhere)) sWhere += ' and ';
			swhere += ' Deal_Registration__c = :selectedDR ';
		}
		if(!string.isblank(selectedCT))
		{
			if (!string.isblank(sWhere)) sWhere += ' and ';
			swhere += ' Comp_Type__c = :selectedCT ';
		}
		if (!string.isblank(selectedRep))
        {
			if (!string.isblank(sWhere)) sWhere += ' and ';
            sWhere += ' Sales_Rep_Name__c = :selectedRep ';
        }
        if (!string.isblank(selectedMgr))
        {
			if (!string.isblank(sWhere)) sWhere += ' and ';
            sWhere += ' Sales_Rep_Name__r.ManagerId = :selectedMgr ';
        }
        
		if (!string.isblank(sWhere)) sql += ' where ' + sWhere;

		sql += ' order by Sales_Rep_Name__r.Name';

		system.debug('querying sql ' + sql);

		return sql;
	}

	public List<src> fillSRCList(list<sales_rep_configuration__c> records, string accountType)
	{
		list<src> ret = new list<src>();
		set<id> useridset = new set<id>();
		set<id> terrIdSet = new set<id>();

		if (records == null || records.size() == 0) return ret;

		//need SRC reps and territories in order to get role in territory
		for (Sales_Rep_Configuration__c s : records) {
			//system.debug('found src ' + s.name);
			userIdSet.add(s.sales_rep_name__c);
			for (src_territory__c t : s.src_territories__r)
				terrIdSet.add(t.territory_id__c);
		}
		
		map<string, string> userTerrRoleMap = new map<string, string>();
		for (userterritory2association ut : [select id, userid, territory2id, roleinterritory2 from userterritory2association where userid in :useridset and territory2id in :terridset]) {
			userTerrRoleMap.put(ut.userid + '-' + ut.territory2id, ut.roleinterritory2);
		}

		set<string> roles = new set<string>();
        if (selectedSR!= null && selectedSR.size() > 0) roles.addall(selectedSR);
		system.debug('selected roles ' + roles);

		//populate role, also filter if necessary
		for (sales_rep_configuration__c s : records) {
			src newRec = new src(s);
			newRec.AccountType = accountType;
			system.debug('working on src ' + newRec.srcName);

			boolean roleMatch = false;
			for (territory t : newRec.territories)	{
				if (userTerrRoleMap.containskey(newRec.repid + '-' + t.id)) t.role = userTerrRoleMap.get(newRec.repid + '-' + t.id);

				system.debug('working territory ' + t.name + ' with role ' + t.role);

				if (roles != null && roles.size() > 0 && roles.contains(t.role)) roleMatch = true;
			}
			//if we're filtering on roles and it's a match, add;  if not filting on roles just add
			if (roles == null || roles.size() == 0) ret.add(newRec);
			else if (roleMatch) ret.add(newRec);
		}

		return ret;
	}

    public list<account> getDummyAccounts() {
        list<account> ret = new list<account>();
        
        system.debug('getDummyAccounts ' + TMRouting_Helper.TERR_SEARCH);
        
        //Set up name value pairs for UI search fields, territory mapping transformation mdt will map as if it's an object with fields
        List<map<string, object>> records = new list<map<string, object>>();
        map<string, object> rec = new map<string, object>();
        
        //commercial
        rec.put('accountName', 'TestAccount');
        rec.put('accountType', string.isBlank(selectedAT) ? 'Commercial' : selectedAT);
        rec.put('accountSegment', selectedAS);
        rec.put('empCount', selectedEmp);
        rec.put('salesVol', selectedSales);
        rec.put('billingCountry', selectedCtry);
        rec.put('billingState', selectedState);
        rec.put('billingPostalCode', inputPost);
        rec.put('sourceName', 'Hierarchy Placeholder');
        
        system.debug('account is ' + rec);
        records.add(rec);
        
        if (string.isblank(selectedAT))
        {
            rec = new map<string, object>();
            
            //federal
            rec.put('acctName', 'TestAccount');
            rec.put('accountType', 'Federal/Central Government');
            rec.put('accountSegment', selectedAS);
            rec.put('empCount', selectedEmp);
            rec.put('salesVol', selectedSales);
            rec.put('billingcountry', selectedCtry);
            rec.put('billingstate', selectedState);
            rec.put('billingPostalCode', inputPost);
            rec.put('sourceName', 'Hierarchy Placeholder');
            
            system.debug('fed account is ' + rec);
            records.add(rec);
        }
        
        //Call common method to get dummy accounts, using mdt mapping
        map<id, account> dummyRecs = getDummyAccounts(TMRouting_Helper.TERR_SEARCH, records);
        
        //return list of accounts        
        system.debug('dummy accounts returning ' + dummyRecs.size() + ' accounts');
        return dummyRecs.values();
    }
    
    public static map<id, account> getDummyAccounts(string recordType, List<map<string, object>> records) {
        map<id, account> dummyAccounts = new map<id, account>();
        Map <string, Territory_Management_Transformation__mdt> mdtFieldMap = new Map <string, Territory_Management_Transformation__mdt>();
        
        //If record type is lead then get & do the field mapping to account fields
        for(Territory_Management_Transformation__mdt t : [Select developerName, sObject__c, sObject_Field__c, Defaulting__c, Default_Value__c, Account_Field__c
                                                          From Territory_Management_Transformation__mdt 
                                                          where sObject__c = :recordType])
        {
            mdtFieldMap.put(t.DeveloperName, t);
        }
        
        system.debug('TMRouting_Helper.getDummyAccounts : mdtFieldMap = ' + mdtFieldMap);
        if(mdtFieldMap.size() > 0)
        {
            for(map<string, object> rec : records)
            {
                id theId = null;	//If we're doing a lead, take the lead id.  
                if (rec.containsKey('Id')) theId = (id)rec.get('Id');
                system.debug('TMRouting_Helper.getDummyAccounts : record id ' + theId);
                
                if (!dummyAccounts.containskey(theId))
                {
                    Account a = new Account();
                    
                    for(string key : mdtFieldMap.keySet())
                    {
                        Territory_Management_Transformation__mdt mdt = mdtFIeldMap.get(key);
                        
                        system.debug('key = ' + key + 
                                     ', defaulting = ' + mdt.defaulting__c + 
                                     ', value = ' + mdt.default_value__c + 
                                     ', acct field ' + mdt.account_field__c +
                                     ', obj ' + mdt.sObject__c +
                                     ', obj field ' + mdt.sObject_Field__c);
                        
                        //LDW 7/5/23 BKFX-7078 use default value only of source record's field is blank.  
                        // If we have an "always" default value (sobject field is blank) then use it.
                        // If we have a "default when null" default value (sobject field is not blank) only use when record's value is null
                        // If no default just use the record's value
                        if(mdt.defaulting__c == true && mdt.default_value__c != null && mdt.sObject_Field__c == null)
                            a.put(mdt.Account_field__c,  mdt.default_value__c);
                        else if (mdt.defaulting__c == true && mdt.default_value__c != null && 
                                 (!rec.containskey(mdt.sObject_Field__c) || rec.get(mdt.sObject_Field__c) == null))
                            a.put(mdt.Account_field__c,  mdt.default_value__c);
                        else if (mdt.sObject_Field__c != null && rec.containskey(mdt.sObject_Field__c))
                            a.put(mdt.Account_field__c,  rec.get(mdt.sObject_Field__c));
                        else
                            a.put(mdt.Account_Field__c, '');
                    }   
                    
                    //LDW BKFX-6998 - need postal prefix - workflow runs after territory assignment but this code I found mimics the logic:
                    a.postal_prefix__c = AccountTAHelper.getPostalCodePrefix(a.BillingCountry, a.BillingPostalCode);
                    
                    /*  do this as part of transformation fields so we can change the mapping if needed
                    * 
                    //LDW LMR-181 7/6/23 if we have segmentation info from Eloqua (zoom info, similar to D&B Domestic Ultimate fields)
                    // then pass those to get a more accurate assignment
                    if (recordType == LEADS) {
                        Lead l = (Lead)s;
                        system.debug('dummy account eloqua range ' + l.eloqua_employee_range__c);
                        system.debug('dummy account eloqua sales ' + l.Eloqua_Sales_Range__c);
                        a.D_B_Domestic_Ultimate_Employee_Override__c = l.Eloqua_Employee_Range__c;
                        a.D_B_Domestic_Ultimate_Sales_USD_Override__c = l.Eloqua_Sales_Range__c;
                    }
                    */
                    
                    dummyAccounts.put(theId, a);
                }
            }
        }
        
        system.debug('TMRouting_Helper.getDummyAccounts : dummyAccounts = ' + dummyAccounts);
        return dummyAccounts;
    }
    
	public void Clear() {
		
		try {            
			selectedBU = new list<string>();
			selectedGR = '';
			selectedAT = '';
            selectedAS = '';
			selectedPG = new list<string>();
			selectedCtry = '';
			selectedState = '';
			selectedRT = new list<string>();
			selectedAO = new list<string>();
			selectedSR = new list<string>();
			selectedCT = '';
			selectedDR = '';
			selectedEmp = '';
			selectedSales = '';
            selectedRep = '';
            selectedMgr = '';

			reps = null;
			gStatesList = null;
			RepCount=null;
			RepCountString = '';
			inputPost='';
			pullCountries();
			pullProducts(); 
		} catch(Exception e){
			ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, e.getMessage()));
		}
	}
    
    // ************************************************************************
	public class SRC {
		public id SrcId {get;set;}
		public string srcName {get;set;}
		public id RepId {get;set;}
		public string RepName {get;set;}
		public string RepTitle {get;set;}
		public string RepManager {get;set;}
		public string AssignmentObj {get;set;}
		public string RoutingType {get;set;}
		public string CompType {get;set;}
		public string DealReg {get;set;}
		public List<Territory> territories {get;set;}
		public string Product {get;set;}
		public string BusinessUnit {get;set;}
		public string AccountType {get;set;}
		public SRC (sales_rep_configuration__c rec){
			srcId = rec.id;
			srcName = rec.name;
			repId = rec.sales_rep_name__c;
			repName = rec.sales_rep_name__r.name;
			repTitle = rec.sales_rep_name__r.title;
			repManager = rec.Rep_Manager__c;
			assignmentObj = rec.Assignment_Object__c;
			routingType = rec.MQL_Type__c;
			compType = rec.Comp_Type__c;
			dealReg = rec.Deal_Registration__c;
			product = rec.Rollup_Products_Primary__c;
			businessUnit = rec.Rollup_Business_Units__c;
			territories = new list<Territory>();

			if (rec.src_territories__r != null)	{
				for (src_territory__c s : rec.src_territories__r)
					territories.add(new territory(s.territory_name__c, s.territory_id__c, ''));
			}
		}
	}

	public class Territory {
		public string name {get;set;}
		public string id {get;set;}
		public string role {get;set;}
		public Territory (string n, string i, string r) {
			name = n;
			id = i;
			role = r;
		}
	}
}