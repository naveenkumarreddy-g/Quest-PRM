public class SalesRep_Transfer {
	
	public Sales_Rep_Configuration__c theSRC {get; set;}
	public ID theSRCid {get; set;}
	private ID oldUserId;

	//Page variables
	public Boolean error {get; set;}
	public String newURL {get; set;}
	public boolean ShowSrc{get;set;}
	public List<SearchSRCWrapper> listSearchSRC{get;set;}
	public Id SalesConfigSelectedId;
	public string selectedSalesConfig {get; set;}

	
	public SalesRep_Transfer(ApexPages.StandardController controller) 
	{
		if (!Test.isRunningTest()) { 
			Controller.addFields(new List<String>{'Name'});
		} 
		theSRCid = apexpages.currentpage().getparameters().get('id');
		theSRC = (Sales_Rep_Configuration__c)controller.getRecord();
		oldUserId = theSRC.Sales_Rep_Name__c;
		
		system.debug('theSRCid is :'+ theSRCid);    //GK
		system.debug('*** src = ' + theSRC);
		system.debug('=================== theSRCName = ' + theSRC.Name);
		system.debug('=================== oldUserId = ' + theSRC.Sales_Rep_Name__c);
		
		theSRC.Sales_Rep_Name__c=null;

		ShowSrc=False;
	}
	
	public void SearchSrc(){
		if(theSRC.Sales_Rep_Name__c<>null){
			listSearchSRC=new List<SearchSRCWrapper>();
			system.debug('theSRC.Sales_Rep_Name__c   '+theSRC.Sales_Rep_Name__c);
			
			for(Sales_Rep_Configuration__c s:[Select Assignment_Object__c,name,id, MQL_Type__c,deal_registration__c, comp_type__c, Territory__c,
									  		Rollup_Business_Units__c, Rollup_Products_NonPrimary__c, Rollup_Products_Primary__c, 
											Queue_Owner_Leads__c
											from Sales_Rep_Configuration__c where Sales_Rep_Name__c=:theSRC.Sales_Rep_Name__c  ])
			{
				listSearchSRC.add(new SearchSRCWrapper(s));
			}
		}        
		
		ShowSrc=True;
	}

	public class SearchSRCWrapper{
		public Sales_Rep_Configuration__c sr{get;set;}
		public boolean isSelected{get;set;}
		
		public SearchSRCWrapper(Sales_Rep_Configuration__c s){
			sr=s;
			isSelected=False;
		}
	}
	
	Public Void SalesConfig(){
		system.debug('SalesConfigSelectedId is'+theSRC.Sales_Rep_Name__c);
		selectedSalesConfig = ApexPages.currentPage().getParameters().get('SelectSalesconfig');
		system.debug('The Value is'+selectedSalesConfig );
	}
	
	public PageReference submit()
	{   
		System.Debug('It Came here'+theSRC.Sales_Rep_Name__c+'---'+selectedSalesConfig+'---'+oldUserId);
		
		if(selectedSalesConfig==null)selectedSalesConfig='None';
		
		error = false;
		
		string theSRCName = theSRC.name;

		system.debug('sales rep name is ' + theSRC.sales_rep_name__c);
		system.debug('user id is ' + oldUserId);
		system.debug('selected sales config is = ' + selectedsalesconfig);
		system.debug('theSRCName is ' + theSRCName);
		
		if(theSRC.Sales_Rep_Name__c!=null && oldUserId!=theSRC.Sales_Rep_Name__c)
		{            
			List<Sales_Rep_Configuration__c> oldSRCList=[Select Assignment_Object__c,id,name,MQL_Type__c,deal_registration__c, comp_type__c,
													 Rollup_Business_Units__c, Rollup_Products_NonPrimary__c, Rollup_Products_Primary__c, 
													 Queue_Owner_Leads__c,
													 (select id, territory_id__c, territory_name__c from src_territories__r order by territory_name__c)
													 from Sales_Rep_Configuration__c 
													 where id=: theSRCid];
			Sales_Rep_Configuration__c newSRC = new Sales_Rep_Configuration__c();

			//************************************Transfer *****************************                
			
			system.debug('*** found src ' + oldSRCList);
			
			list<string> terrList = new list<string>();
			if (oldSRCList[0].src_territories__r != null) {
				for (src_territory__c t : oldSRCList[0].src_territories__r)
				{
					terrList.add(t.territory_name__c);
				}
			}
			system.debug('Territories ' + terrList);
			
			id newSRCId = null;

			//******************************************Types,Products,Locs,NAs***********************************************************            
			//Account Types ---
			if(selectedSalesConfig=='None'){
				newSRC.MQL_Type__c = oldSRCList[0].MQL_Type__c;
				newSRC.comp_type__c = oldSRCList[0].comp_type__c;
				newSRC.deal_registration__c = oldSRCList[0].deal_registration__c;
				newSRC.Rollup_Business_Units__c = oldSRCList[0].Rollup_Business_Units__c;
				newSRC.Rollup_Products_NonPrimary__c = oldSRCList[0].Rollup_Products_NonPrimary__c;
				newSRC.Rollup_Products_Primary__c = oldSRCList[0].Rollup_Products_Primary__c;
				newSRC.Assignment_Object__c = oldSRCList[0].Assignment_Object__c;
				newSRC.Sales_Rep_Name__c = theSRC.Sales_Rep_Name__c;

				//If we're transferring from Territory Admin it has to be a different rep, so this can't be populated.  If transferring
				// to territory admin we can't default this value. So either way it has to be nulled out.
				newSRC.Queue_Owner_Leads__c = '';	

				insert newSRC;
				newSRCId = newSRC.id;
				//Territories - default to the rep's active territories upon SRC create
			}else{
				Sales_Rep_Configuration__c srcn=[Select assignment_object__c, id, MQL_Type__c,deal_registration__c, comp_type__c, 
													Queue_Owner_Leads__c
												 from Sales_Rep_Configuration__c where id=:selectedSalesConfig limit 1];
				srcn.Assignment_Object__c = getOptions(oldSRCList[0].Assignment_Object__c,srcn.Assignment_Object__c);
				srcn.MQL_Type__c = getOptions(oldSRCList[0].MQL_Type__c,srcn.MQL_Type__c);
				//deal reg & comp type aren't multi-select so there's no combining of values
				srcn.Sales_Rep_Name__c = theSRC.Sales_Rep_Name__c;

				//If we're transferring from Territory Admin it has to be a different rep, so this can't be populated.  If transferring
				// to territory admin we can't default this value. So either way it has to be nulled out.
				newSRC.Queue_Owner_Leads__c = '';	

				newSRCId = srcn.id;
				update srcn;
			}
			
			//Products----      
			Map<Id,User_Mapping_Product__c> FromProducts= new Map<id,User_Mapping_Product__c>([Select id,name,PI_Primary__c,Product_Group__c,Product_Interests__c,Sales_Rep_Configuration__c,user__c from User_Mapping_Product__c where 
																							   User__c =: oldUserId AND Sales_Rep_Configuration__c=:theSRCid]);
			
			Map<String,String> toprodmap=new Map<String,String>();
			Map<String,String> fromProdMap=new Map<String,String>();   
			
			
			if(selectedSalesConfig=='None'){    
				system.debug('*** ldw doing products to new SRC');
				
				for(User_Mapping_Product__c ump:FromProducts.Values()){
					fromProducts.get(ump.id).Sales_Rep_Configuration__c=newSRC.id;
					fromProducts.get(ump.id).user__c=newSRC.Sales_Rep_Name__c;
				}
				update fromProducts.Values(); 
			}else{
				system.debug('*** ldw doing products to existing SRC - START');
				
				Map<Id,User_Mapping_Product__c> toProducts= new Map<Id,User_Mapping_Product__c>([Select id,name,PI_Primary__c,Product_Group__c,user__c,Product_Interests__c,Sales_Rep_Configuration__c from User_Mapping_Product__c where 
																								 Sales_Rep_Configuration__c=:selectedSalesConfig]);                                                                                      
				
				for(User_Mapping_Product__c pp0:toProducts.Values()){
					toprodmap.put(pp0.Product_Group__c,pp0.id);
				}
				for(User_Mapping_Product__c pp1:FromProducts.Values()){
					fromProdMap.put(pp1.Product_Group__c,pp1.id);
				}
				system.debug('from-'+fromProdMap);
				system.debug('to-'+toprodmap);
				
				for(String s:fromProdMap.keySet()){
					if(!toprodmap.containsKey(s)){
						FromProducts.get(fromProdMap.get(s)).user__c=theSRC.Sales_Rep_Name__c;
						FromProducts.get(fromProdMap.get(s)).Sales_Rep_Configuration__c=selectedSalesConfig;   
					}
				}       
				update fromProducts.Values();    
				
				
				system.debug('*** ldw doing products to existing SRC - END');
			}
			
			//Gokulnath K - for DSG497038 - ITAD-929
			system.debug('oldUserId :' + oldUserId + ' ,selectedSalesConfig : ' + selectedSalesConfig + ' ,theSRCid : '+theSRCid + ' , theSRC.Sales_Rep_Name__c :'+theSRC.Sales_Rep_Name__c +', newSRC.Id is : '+newSRC.Id);
			// Variable Mapping FYI: theSRC.Sales_Rep_Name__c = Target owner id , selectedSalesConfig =   Target SRC ID , 
			//			newSRC =   New Target src object,  newSRC.Id = New Target SRC ID , theSRC =   source src object, 
			//			oldUserId =   source owner id , theSRCName =   source SRC name , theSRCid =   source SRC ID             
			
			List<Task> updTask=new List<Task>();
			for(Task tsk:[SELECT id,whatid,ownerid FROM Task where whatid=:theSRCid ])
			{     
				if(selectedSalesConfig=='None')                        
					tsk.whatid=newSRC.Id;
				else
					tsk.whatid=selectedSalesConfig;
				updTask.add(tsk);
			}

			if(updTask.size() > 0)
				update updTask;                

			List<Case> updCase=new List<Case>();
			for(Case cse:[Select id,Sales_Rep_Configuration__c,ownerid from Case where Sales_Rep_Configuration__c=:theSRCid])
			{
				if(selectedSalesConfig=='None')                        
					cse.Sales_Rep_Configuration__c=newSRC.Id;
				else
					cse.Sales_Rep_Configuration__c=selectedSalesConfig;
				updCase.add(cse);
			}

			if(updCase.size() > 0)
				update updCase;
			
			if(selectedSalesConfig=='None'){
				newURL =  '/apex/SalesRepConfig_VF?salesrep='+theSRC.Sales_Rep_Name__c+'&id='+newSRC.id ;            
			}
			else{
				newURL =  '/apex/SalesRepConfig_VF?salesrep='+theSRC.Sales_Rep_Name__c+'&id='+selectedSalesConfig  ; 
			}           
			delete theSRC;  
		}else
		{            
			error = true;
		}     
		
		return null;
	}
	
	//Ldw 8/31/21 adding annual revenue but combining these separate methods into one common one
	Public string getOptions(String fromOpt, String toopt){
		String finalOptions = '';
		
		//Make sure toOpt isn't null
		List<String> toOptList = new list<string>();
		if (toOpt != null) toOptList = toOpt.split(';');
		
		Set<String> toOptSet = new Set<String>();
		toOptSet.AddAll(toOptList);
		
		//Make sure fromOpt isn't null        
		if (fromOpt != null)
		{
			for(String s:fromOpt.split(';')){
				if(!toOptSet.Contains(s))
					toOptSet.add(s);
			}
		}
		
		for(String s:toOptSet){
			finalOptions += s + ';';
		}
		return finalOptions;
	}
	
	public PageReference customCancel()
	{
		PageReference backTOSalesPage = new PageReference('/apex/SalesRepConfig_VF?salesrep='+oldUserId+'&id='+theSRCid);
		backTOSalesPage.setRedirect(true);
		return backTOSalesPage;
	}
}