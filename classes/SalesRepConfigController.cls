Public without sharing class  SalesRepConfigController {
   
	Sales_Rep_Configuration__c srp{get;set;}
	public static boolean SRCResponseProductTrigger= true;  //can be removed once transferSRC triggers are gone
	
	public String UserId{get;set;}
	public DateTime refreshflag{get;set;}

	public List<ProductWrapper> pwlist{get;set;}
	public List<User_Mapping_Product__c> prodList=new List<User_Mapping_Product__c>();
	public User_Mapping_Product__c upm{get;set;}

	public ApexPages.StandardsetController setCon{get;set;}
	public ApexPages.StandardsetController prodController{get;set;}

	public Integer ProdPageNo{get;set;}
	public Integer pageSize{get;set;}
	Public Integer prodnoOfRecords{get; set;}

	public string prodeditId{get;set;}
	public boolean proddisplay{get;set;}
	public string proddel{get;set;}
	public Map<User,Set<String>> primarmap{get;set;}

	public Map<String,ApexPages.StandardsetController> paginations=new Map<String,ApexPages.StandardsetController>();

	public Set<String>setacctypes=new Set<String>();	//** DO ** REMOVE BUT IS USED IN TRANSFER SRC RESPONSE CLASS, FIX THAT FIRST

	public boolean displayflag{get;set;}
	public boolean accessflag{get;set;}

	public List<UserTerritory2Association>UserTerritories=new List<UserTerritory2Association>();
	public static List<String>Territorynames=new List<String>();
	public SRC_Conflict_Checker cw=new SRC_Conflict_Checker();
	
	public string srcname{get;set;}
	
	public Map<String,String> assignedCriteria {get; set;}  
	public String[] assignedCriteriaHeaders {get; set;}
	public boolean mqldisplay{get;set;}
	public boolean assigndisplay { get; set; }
	public boolean queuedisplay { get; set; }	//LDW BKFX-7128	need to set a queue owner so that we can get rid of the sharktank rules, they're firing in the wrong order
	public boolean terrdisplay { get; set; }
	public boolean compdisplay{get;set;}
	public boolean dealregdisplay{get;set;}
	public boolean proddisplay2{get;set;}

	public List<comptypeWrapper> comptypelist {get;set;}
	public List<dealregWrapper> dealreglist {get;set;}
	public List<mqltypeWrapper> mtypelist{get; set; }
	public List<assignWrapper> assignlist{get; set; }
	public List<queueWrapper> queuelist {get; set;}
	public list<territoryWrapper> terrlist { get; set; }
	public list<prodWrapper> prodlist2 {get;set;}

	public boolean criteriaError {get; set; }

	public List<Sales_Rep_Configuration__c> conflictSRCs{get;set;}
	
	// obsolete  - delete after triggers are removed
	public static boolean SRCResponselocationTrigger = false;
	public static boolean SRCResponseNamedAccountTrigger = false;
  

	public SalesRepConfigController(ApexPages.StandardController controller) {
		
		init();
		
		system.debug('mqldisplay = ' + mqldisplay);
		system.debug('assigndisplay = ' + assigndisplay);
		system.debug('queuedisplay = ' + queuedisplay);
		system.debug('terrdisplay = ' + terrdisplay);
		system.debug('dealregdisplay = ' + dealregdisplay);
		system.debug('compdisplay = ' + compdisplay);
		system.debug('proddisplay2 = ' + proddisplay2);

		AdditionalCriteria();   
		SetupEditPage();
		getConflictWarnings();  //Gokulnath K
	}
			
	/*
	public SalesRepConfigController(){
		init();
		
		system.debug('here 2');

		//LDW 7/5/17 Adding new criteria, making this method more generic
		
		AdditionalCriteria();   

		SetupEditPage();
	}
	*/

	public void init()
	{
		//CRMEHMT-1193 = access should be permission based not list of hardcoded profile IDs
		Boolean isEditable = FeatureManagement.checkPermission('Edit_SRC');
		displayflag = !isEditable;	//profileids.Contains(userInfo.getProfileId())? false: true;
		accessflag = isEditable;	//profileids.Contains(userInfo.getProfileId())? true:false;

		system.debug('***** displayflag = ' + displayflag);
		system.debug('***** displayflag = ' + accessflag);
		
		if(srp==null)srp=new Sales_Rep_Configuration__c();
		srp=[select id,name,Sales_Rep_Name__c,MQL_Type__c,deal_registration__c,comp_type__c,Sales_Rep__c,Conflict_Warning__c, 
			 	assignment_object__c, Territory__c, Rollup_Products_Primary__c, 
				Queue_Owner_Leads__c, Sales_Rep_Name__r.name,
			 (select territory_id__c, territory_name__c from src_territories__r order by territory_name__c),
			 (select id, product_group__c, pg_name__c from User_Mapping_Products__r)
			 from Sales_Rep_Configuration__c where id=:apexpages.currentpage().getparameters().get('id') limit 1];
		userid=srp.Sales_Rep_Name__c;
		srcname=srp.name;
		system.debug('***** Conflict Warning = ' + srp.Conflict_Warning__c);    //GK

		assignedCriteriaHeaders = new list<string>{'Comp Type', 'Deal Registration', 'Routing Type', 'Assignment Object', 'Queue Owner (Leads)', 'Territory', 'Products'};
		assignedCriteria = new map<String,String>();
		string ao = '';
		string que = '';
		string mt='';
		string ter='';
		string dr = '';
		string ct = '';
		string prd = '';
		
		if (srp.Assignment_Object__c != null) ao = srp.Assignment_Object__c;
		if (srp.Queue_Owner_Leads__c != null) que = srp.Queue_Owner_Leads__c;
		if (srp.MQL_Type__c!= null) mt= srp.MQL_Type__c;
		if (srp.Territory__c != null) ter= srp.Territory__c;
		if (srp.comp_type__c != null) ct = srp.comp_type__c;
		if (srp.deal_registration__c != null) dr = srp.deal_registration__c;
		if (srp.Rollup_Products_Primary__c != null) prd = srp.Rollup_Products_Primary__c;

		assignedCriteria.put(assignedCriteriaHeaders[0], ct);
		assignedCriteria.put(assignedCriteriaHeaders[1], dr);
		assignedCriteria.put(assignedCriteriaHeaders[2], mt);
		assignedCriteria.put(assignedCriteriaHeaders[3], ao);
		assignedCriteria.put(assignedCriteriaHeaders[4], que);
		assignedCriteria.put(assignedCriteriaHeaders[5], ter);
		assignedCriteria.put(assignedCriteriaHeaders[6], prd);
		
		system.debug('*** ct = ' + ct + ', dr = ' + dr + ', mt = ' + mt + ', ao = ' + ao + ', que = '+ que + ', ter = ' + ter + ', prd = ' + prd);
		
		//BKFX-7128 Queue Owner only applies when Assignment Object includes Lead and rep is Territory Administrator
		if (ao != null && ao.contains('Lead') && srp.Sales_Rep_Name__r.name == 'Territory Administrator') {
			//Nothing
		}
		else {
			assignedCriteria.remove(assignedCriteriaHeaders[4]);
			assignedCriteriaHeaders.remove(4);
		}
	}
		//Gokulnath K
	public void getConflictWarnings(){
		init();            //Gokulnath K 02-03-2018
		String temp='';
		  temp = srp.Conflict_Warning__c;
		system.debug('***** Temp Warning = ' + temp);   //GK
		conflictSRCs = new List<Sales_Rep_Configuration__C>();
		if(temp != null && temp != ''){
			List<String> strList = temp.split(';');            
			for(String s:strList)
				 for(Sales_Rep_Configuration__c sc: getSRCInfo(s))
					conflictSRCs.add(sc);
		}
		else
			conflictSRCs.clear();                //Gokulnath K 02-03-2018
		system.debug('***** Conflict SRCs = ' + conflictSRCs);  //GK
	}
	public List<Sales_Rep_Configuration__c> getSRCInfo(String st){  
		List<Sales_Rep_Configuration__c>  srep = new List<Sales_Rep_Configuration__c>();
		srep=[select id,Name,Sales_Rep__c from Sales_Rep_Configuration__c where Name = :st limit 1];
		return srep;
	}
	 public List<UserTerritory2Association> getTerritories(){
		//LDW 7/10/17 I'm pretty sure this isn't used anywhere, the "search in files" only finds it here and in test class
		//This function being called in SRC conflict checker.
   
		if (userTerritories != null && userTerritories.size() > 0) return userTerritories;
		
		for(UserTerritory2Association uta:[SELECT Id, User.FirstName,User.id, User.LastName,Territory2id,Territory2.Territory2Type.MasterLabel,
											Territory2.Name,Territory2.Territory2Model.Name, Territory2.Territory2Model.State,
											Territory2.ParentTerritory2Id 
											FROM UserTerritory2Association 
											where userId=:userid and Territory2.Territory2Model.State in ('Active', 'Planning')
											order by Territory2.Territory2Model.State desc, Territory2.Territory2Model.Name, Territory2.Name]){
		Territorynames.add(uta.Territory2.Name);
		UserTerritories.add(uta);
		}
		
		return UserTerritories;
		
	}
	
	public void AdditionalCriteria() {
	
		//Do Comp Type
		Set<String> allcomptype = new Set<String>();
		
		if((srp.comp_type__c)!=null)
		{
			List<String> selcomptypes = (srp.comp_type__c).split(';');
			allcomptype.addAll(selcomptypes);
		}
		if(comptypelist==null) comptypelist=new List<comptypeWrapper>();
		
		//LDW read picklist values from metadata not hardcoded        
		Schema.DescribeFieldResult fieldResult = Sales_Rep_Configuration__c.comp_type__c.getDescribe();
		List<Schema.PicklistEntry> picklist = fieldResult.getPicklistValues();
		for (Schema.PicklistEntry s:picklist){
			boolean sel = false;
			if(allcomptype.contains(s.getLabel())) sel=true;
			comptypelist.add(new comptypeWrapper(s.getLabel(),sel));
		}  
		
		//Do Deal Reg
		Set<String> alldealreg = new Set<String>();
		
		if((srp.deal_registration__c)!=null)
		{
			List<String> seldealreg = (srp.deal_registration__c).split(';');
			alldealreg.addAll(seldealreg);
		}
		if(dealreglist==null) dealreglist=new List<dealregWrapper>();
		
		//LDW read picklist values from metadata not hardcoded        
		fieldResult = Sales_Rep_Configuration__c.deal_registration__c.getDescribe();
		picklist = fieldResult.getPicklistValues();
		for (Schema.PicklistEntry s:picklist){
			boolean sel = false;
			if(alldealreg.contains(s.getLabel())) sel=true;
			dealreglist.add(new dealregwrapper(s.getLabel(),sel));
		}  
		
		//Do MQL Type
		Set<String> allmqltype = new Set<String>();
		
		if((srp.mql_type__c)!=null)
		{
			List<String> selmqltypes = (srp.mql_type__c).split(';');
			allmqltype.addAll(selmqltypes);
		}
		if(mtypelist==null) mtypelist=new List<mqltypeWrapper>();
		
		//LDW read picklist values from metadata not hardcoded        
		fieldResult = Sales_Rep_Configuration__c.mql_type__c.getDescribe();
		picklist = fieldResult.getPicklistValues();
		for (Schema.PicklistEntry s:picklist){
			boolean sel = false;
			if(allmqltype.contains(s.getLabel())) sel=true;
			mtypelist.add(new mqltypeWrapper(s.getLabel(),sel));
		}  
		
		//Do Assignment Object
		set<string> allassignobj = new Set<string>();
		if (srp.Assignment_Object__c != null)
		{
			LIst<string> selassigntypes = (srp.Assignment_Object__c).split(';');
			allassignobj.addAll(selassigntypes);
		}
		if(assignlist==null) assignlist=new List<assignWrapper>();
		
		//LDW read picklist values from metadata not hardcoded        
		fieldResult = Sales_Rep_Configuration__c.Assignment_Object__c.getDescribe();
		picklist = fieldResult.getPicklistValues();
		for (Schema.PicklistEntry s:picklist){
			boolean sel = false;
			if(allassignobj.contains(s.getLabel())) sel=true;
			assignlist.add(new assignWrapper(s.getLabel(),sel));
		}  
		
 		//BKFX-7128 Do Queue Owner
		 set<string> selqueue = new set<string>();
		 if (srp.Queue_Owner_Leads__c != null)
		 {
			selqueue.add(srp.Queue_Owner_Leads__c);
		 }
		 if(queuelist==null) queuelist = new List<queuewrapper>();
		 
		 //LDW read picklist values from metadata not hardcoded        
		 List<QueueSobject> queueRecords = [SELECT QueueId, Queue.Name, SobjectType FROM QueueSobject WHERE SobjectType = 'Lead' and queue.name like '%shark%'];
		 for (QueueSobject t : queueRecords){
			 boolean sel = false;
			 if(selqueue.contains(t.queue.name)) sel=true;
			 queueList.add(new queuewrapper(t.queue.name, t.queueId,sel));
		 }  

		//Do Territory
		set<id> selterritories = new set<id>();
		if (srp.src_territories__r != null)
		{
			for (src_territory__c t : srp.src_territories__r)
			{
				selTerritories.add(t.territory_id__c);
			}
		}
		if(terrlist==null) terrlist=new List<territoryWrapper>();
		
		//LDW read picklist values from metadata not hardcoded        
		List<UserTerritory2Association> userTerrList = getTerritories();
		for (UserTerritory2Association t : userTerrList){
			boolean sel = false;
			if(selTerritories.contains(t.territory2Id)) sel=true;
			terrlist.add(new territoryWrapper(t,sel));
		}  

		//Do Products
		set<id> selproducts = new set<id>();
		if (srp.User_Mapping_Products__r != null)
		{
			for (User_Mapping_Product__c up : srp.User_Mapping_Products__r)
			{
				selproducts.add(up.product_group__c);
			}
		}
		if(prodlist2==null) prodlist2=new List<prodwrapper>();
		
		//LDW read picklist values from metadata not hardcoded        
		List<product_group__c> prodGroups = [select id, name from product_Group__c where isactive__c = true and Organization__c  != null order by name];
		for (product_group__c pg : prodGroups){
			boolean sel = false;
			if(selproducts.contains(pg.id)) sel=true;
			prodlist2.add(new prodwrapper(pg,sel));
		}  
		
	}
	
	public List<User_Mapping_Product__c> getAssignedProducts(){
		system.debug('*** in getAssignedProducts ***');
		if(userId!=null){
			String basequery2='select id,Product_Group__c,Product_Group__r.name,Product_Group__r.id,Product_Interests__c,user__c,PI_Primary__c  from User_Mapping_Product__c where Sales_Rep_Configuration__c=\''+srp.id+'\' and user__c=\''+userId+'\' order by Product_Group__c';
			prodList=ExecuteQuery(baseQuery2);
			if(prodController==null)prodController=setCon;
			prodnoOfRecords=prodController.getResultSize();
			if(ProdPageNo!=null){
				prodController.setpageNumber(ProdPageNo);
				ProdPageNo=null;
			}
			setCon=null;
			
		}
		return prodController.getRecords();
	}
	
	public List<sobject> ExecuteQuery(String squery){
		pagesize=5;
		if(setCon==null&&squery!=null){
			setCon=new ApexPages.StandardsetController(Database.getQueryLocator(squery));
			setCon.setPageSize(pageSize);
			squery=null;
		}
		return setCon.getRecords();
	}
	
	
	public Integer pageNumber1 {
		get {
			return prodController.getPageNumber();
		}
		set;
	}
	
	//Prod Pagniation:   
	public void Prodfirst() {pageRefresh();prodController.first();}
	public void Prodlast() {pageRefresh();prodController.last();}
	public void ProdPrev() {pageRefresh();if(prodController.getHasPrevious())prodController.previous(); }
	public void ProdNext() {pageRefresh();if(prodController.getHasNext())prodController.next();}
	
	public void first(){}
	public void last(){}
	
	public void pageRefresh(){
		
		if(refreshflag<Datetime.now().addMinutes(-10)){
			setCon=null;
		}
		
	}

	public void SetupEditPage(){
		
		string una=Apexpages.currentpage().getparameters().get('una');
		system.debug('una is ' + una);        

		mqldisplay=false;
		assigndisplay=false;
		queuedisplay=false;
		terrdisplay = false;
		proddisplay = false;
		compdisplay = false;
		dealregdisplay = false;
		proddisplay2 = false;

		if (una=='comptype') 
			compdisplay = true;
		else if (una=='dealreg')
			dealregdisplay = true;
		else if(una=='mqltype') 
			 mqldisplay=true;    
		else if (una=='assigntype')
			assigndisplay=true;
		else if (una == 'queue')
			queuedisplay=true;
		else if (una == 'terr')	
			terrdisplay = true;
		else if (una == 'prod2')
			proddisplay2 = true;
		else if (una == 'prod')
		{
			prodeditId=Apexpages.currentpage().getparameters().get('prodname');
			boolean piflag=false;
			Set<String> PISet=new Set<String>();
			
			proddisplay=prodeditId=='prod'?false:true;
			
			system.debug('prodid--'+prodeditId);
			if(prodeditId!=null&&prodeditId!='prod'){ 
				
				//  String pid=[select id from Product_group__c where name=:prodeditId limit 1].id;         
				upm=[select id,Product_Interests__c,PI_Primary__c  from User_Mapping_Product__c where Sales_Rep_Configuration__c=:srp.id and user__c=:userId and Product_Group__r.name=:prodeditId limit 1];
				List<String> ProdInt=(upm.Product_Interests__c).split(';'); 
				if((upm.PI_Primary__c)!=null){
					List<String> PIList=(upm.PI_Primary__c).split(';');
					PISet.Addall(PIList);
				}
				pwlist=new List<ProductWrapper>();
				if(ProdInt.size()>0){
					for(String s:ProdInt){
						if(PISet.contains(s))piflag=true;
						pwlist.add(new ProductWrapper(s,piflag));
						piflag=false;
					}
				}    
			}
		
		}
	}
	
	public PageReference Submit(){
		criteriaError = false;
		getTerritories();

		if(proddisplay && prodeditId!='prod'){
			String ProdIn='';
			String prodprimary='';
			for(ProductWrapper pw:pwlist){
				if((pw.selected)&&!(ProdIn.contains(pw.prodint))){
					ProdIn+=pw.prodint+';';
				}
				if((pw.piselected)&&!(prodprimary.contains(pw.prodint))){
					prodprimary+=pw.prodint+';';
				}
			}  
			if (string.isblank(prodin))
			{
				criteriaError = true;
				ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'Please select a Product Interest'));
				return null;
			}
			if(upm!=null&&ProdIn!=''){
				upm.Product_Interests__c='';
				upm.PI_Primary__c='';
				upm.Product_Interests__c=ProdIn;
				upm.PI_Primary__c=prodprimary;
				update upm;
			}
		}  
		
		else if (compdisplay)
		{
			String val='';
			system.debug('comptype--' + comptypelist);
			for(comptypeWrapper aw:comptypelist){
				if(aw.selected){
					if (string.isblank(val))
						val=aw.ctype;
					else {
						criteriaError = true;
						ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'Please select just one Comp Type'));
						return null;
					}
				}
			}
			system.debug('comptype---'+val);     
			if (string.isblank(val))
			{
				criteriaError = true;
				ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'Please select a Comp Type'));
				return null;
			}
			if(srp!=null&& val!=null){
				srp.comp_type__c= '';
				srp.comp_type__c= val;
				srp.Conflict_Warning__c='';
				update srp;  
			}            
		}
		else if (dealregdisplay)
		{
			String val='';
			system.debug('dealreg--' + dealreglist);
			for(dealregWrapper aw:dealreglist){
				if(aw.selected){
					if (string.isblank(val))
						val=aw.dealreg;
					else {
						criteriaError = true;
						ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'Please select just one Deal Registration option'));
						return null;
					}
				}
			}
			system.debug('dealreg---'+val);     
			if (string.isblank(val))
			{
				criteriaError = true;
				ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'Please select a Deal Registration option'));
				return null;
			}
			if(srp!=null&& val!=null){
				srp.deal_registration__c = '';
				srp.deal_registration__c = val;
				srp.Conflict_Warning__c='';
				update srp;  
			}            
		}
		else if (mqldisplay)
		{
			String val='';
			system.debug('mqltype--' + mtypelist);
			for(mqltypeWrapper aw:mtypelist){
				if(aw.selected){
					if ((aw.mtype == 'No Lead Routing' && !string.isblank(val)) || (val.contains('No Lead Routing')))
					{
						criteriaError = true;
						ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'The "No Lead Routing" option cannot be used in combination with any other value.'));
						return null;
					}
					val+=aw.mtype+';';
				}
			}
			system.debug('mqltype---'+val);     
			//Not required, have to be able to clear it out so cannot check that val is != '' before update
			if(srp!=null){	
				srp.mql_type__c= '';
				srp.mql_type__c= val;
				srp.Conflict_Warning__c='';
				update srp;  
			}
		}
		else if (assigndisplay)
		{
			boolean containsLead = false;
			String val='';
			system.debug('assignobj--' + assignlist);
			for(assignWrapper aw:assignlist){
				if(aw.selected){
					if ((aw.aotype == 'None' && !string.isblank(val)) || (val.contains('None')))
					{
						criteriaError = true;
						ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'The "None" option cannot be used in combination with any other value.'));
						return null;
					}
					if (aw.aotype == 'Lead') containsLead = true;
					val+=aw.aotype+';';
				}
			}
			system.debug('assigntype---'+val);     
			if (string.isblank(val))
			{
				criteriaError = true;
				ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'Please select an Assignment Object'));
				return null;
			}
			if(srp!=null&& val!=null){
				system.debug('assignment obj before ' + srp.assignment_object__c);
				system.debug('assignment obj after ' + val);
				system.debug('queue owner ' + srp.queue_owner_leads__c);
				system.debug('contains lead ' + containsLead);

				if (!containsLead) srp.Queue_Owner_Leads__c = '';	//BKFX-7128 if we don't have Lead in the list, queue owner has to be blank
				srp.Assignment_Object__c= '';
				srp.Assignment_Object__c= val;
				srp.Conflict_Warning__c='';
				update srp;  
			}            
		}
		else if (queuedisplay)
		{
			String val='';
			system.debug('queue--' + queuelist);
			for(queueWrapper aw:queueList){
				if(aw.selected){
					if (string.isblank(val))
						val=aw.queuename;
					else {
						criteriaError = true;
						ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'Please select just one Queue Owner option'));
						return null;
					}
				}
			}
			system.debug('queue---'+val);     
			if (string.isblank(val))
			{
				criteriaError = true;
				ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'Please select a Queue Owner'));
				return null;
			}
			if(srp!=null&& val!=null){
				srp.Queue_Owner_Leads__c= '';
				srp.Queue_Owner_Leads__c= val;
				srp.Conflict_Warning__c='';
				update srp;  
		   
			}    
		}
		else if (terrdisplay)
		{
			list<src_territory__c> toIns = new list<src_territory__c>();
			list<src_territory__c> toDel = new list<src_territory__c>();
			map<string, id> terrId = new map<string, id>();
			boolean ok = false;
			
			system.debug('terr--' + terrlist);
			
			//Get the existing territories
			for (src_territory__c t : srp.src_territories__r)
			{
				terrId.put(t.territory_id__c, t.id);    
			}
			
			//See which are selected, if not already a territory record then need to insert
			for(territoryWrapper tw:terrlist){
				if (tw.selected) ok = true;
				if(tw.selected && !terrId.containskey(tw.terrId))
				{
					toIns.add(new src_territory__c(territory_id__c = tw.terrId, territory_name__c = tw.terr, Sales_Rep_Configuration__c = srp.id));
				}
				else if (!tw.selected && terrId.containskey(tw.terrId))
				{
					toDel.add(new src_territory__c(id = terrId.get(tw.terrId)));
				}
					
			}
			system.debug('terr ins---'+toIns);     
			system.debug('terr del---'+toDel);     
			system.debug('ok---'+ok);     
			
			if (!ok)
			{
				criteriaError = true;
				ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'Please select a Territory'));
				return null;
			}
			if(srp!=null){
				srp.Conflict_Warning__c='';
				update srp;  

				insert toIns; 
				delete toDel;
			}            
		}
		else if (proddisplay2)
		{
			list<user_mapping_product__c> toIns = new list<user_mapping_product__c>();
			list<user_mapping_product__c> toDel = new list<user_mapping_product__c>();
			map<string, id> prodId = new map<string, id>();
			boolean ok = false;
			
			system.debug('prod--' + prodlist2);
			
			//Get the existing products
			for (user_mapping_product__c up : srp.user_mapping_products__r)
			{
				prodId.put(up.product_group__c, up.id);    
			}
			
			//See which are selected, if not already a product record then need to insert
			for(prodWrapper pw:prodlist2){
				if (pw.selected) ok = true;
				if(pw.selected && !prodId.containskey(pw.prodId))
				{
					toIns.add(new User_Mapping_Product__c(product_group__c = pw.prodId, product_interests__c = 'ALL', pi_primary__c = 'ALL', Sales_Rep_Configuration__c = srp.id, user__c = srp.sales_rep_name__c));
				}
				else if (!pw.selected && prodId.containskey(pw.prodId))
				{
					toDel.add(new User_Mapping_Product__c(id = prodId.get(pw.prodId)));
				}
					
			}
			system.debug('prod ins---'+toIns);     
			system.debug('prod del---'+toDel);     
			system.debug('ok---'+ok);     
			
			if (!ok)
			{
				criteriaError = true;
				ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'Please select a Product'));
				return null;
			}
			if(srp!=null){
				srp.Conflict_Warning__c='';
				update srp;  

				insert toIns; 
				delete toDel;
			}            
		}

		return null;    
	}    
	
	public void DeletingProdMap(){
	 getTerritories();
		if(proddel!=null){
			if(upm==null)upm=new User_Mapping_Product__c(id=proddel);
			
			system.debug('prod mapppppp'+upm);
			list<User_Mapping_Product__c> ump= [select user__C,product_group__C,Product_Interests__c from User_Mapping_Product__c where id=:proddel limit 1 ];
			list<string> userlst = new list<string>();
			list<string> grplst = new list<string>();
			list<string> intlst = new list<string>();
			for(User_Mapping_Product__c um:ump){
				userlst.add(um.user__C);
				grplst.add(um.product_group__C);
				intlst.add(um.Product_Interests__c);
			}
			delete upm;
		
			upm=null; 
			ProdPageNo=prodController.getPageNumber();
			prodController=null;
		}
		getConflictWarnings();  //Gokulnath K 02-03-2018
	}
	
	public class comptypeWrapper{
		public String ctype{get;set;}
		public boolean selected{get;set;}
		public comptypeWrapper(String ct,boolean sel){
			ctype=ct;
			selected=sel;
		}
	}   
	public class dealregWrapper{
		public String dealreg{get;set;}
		public boolean selected{get;set;}
		public dealregWrapper(String dr,boolean sel){
			dealreg=dr;
			selected=sel;
		}
	}   

	 public class MqltypeWrapper{
		public String mtype{get;set;}
		public boolean selected{get;set;}
		public MqltypeWrapper(String mt,boolean sel){
			mtype=mt;
			selected=sel;
		}
	}      
	 public class AssignWrapper{
		public String aotype{get;set;}
		public boolean selected{get;set;}
		public AssignWrapper(String ao,boolean sel){
			aotype=ao;
			selected=sel;
		}
	} 
	public class QueueWrapper{
		public String queuename{get;set;}
		public Id queueId{get;set;}
		public boolean selected{get;set;}
		public QueueWrapper(String qn, Id qi, boolean sel) {
			queuename = qn;
			queueid = qi;
			selected = sel;
		}
	}
	public class ProdWrapper{
		public Id prodId{get;set;}
		public String prodName{get;set;}
		public boolean selected{get;set;}
		public ProdWrapper(product_group__c pg,boolean sel){
			prodId=pg.id;
			prodName = pg.name;
			selected=sel;
		}
	} 
	public class TerritoryWrapper{
		public String terrId {get;set;}
		public String terr {get;set;}
		public String model {get; set;}
		public String state {get; set;}
		public boolean selected {get;set;}
		public TerritoryWrapper(UserTerritory2Association t, boolean sel){
			terrId = t.territory2id;
			terr = t.Territory2.Name;
			model = t.Territory2.Territory2Model.Name;
			state = t.Territory2.Territory2Model.State;
			selected=sel;
		}
	} 
	public class ProductWrapper{
		
		public boolean selected{get;set;}
		public string prodint{get;set;}
		public boolean piselected{get;set;}
		public ProductWrapper(string pi,boolean pis){
			selected=true;
			piselected=pis;
			prodint=pi;
		}
	}    
	
}