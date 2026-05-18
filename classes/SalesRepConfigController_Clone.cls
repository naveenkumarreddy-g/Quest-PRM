public class SalesRepConfigController_Clone {
	
	public ID salesRepId {get; set;}
	public Sales_Rep_Configuration__c salesRepConfig1 {get; set;}
	public Sales_Rep_Configuration__c salesRepConfig {get; set;}
	private ID userID;
	public Boolean error {get; set;}
	public Boolean overRideSalesRepFlag{get; set;}
	public String newURL {get; set;}
	
	public SalesRepConfigController_Clone(ApexPages.StandardController controller) 
	{
		system.debug('It Comes here');
		salesRepId = apexpages.currentpage().getparameters().get('id');
		salesRepConfig1 = (Sales_Rep_Configuration__c)controller.getRecord();
		userID = salesRepConfig1.Sales_Rep_Name__c;  
		system.debug('The Sales Rep Config is'+salesRepConfig ); 
		
		if(salesRepConfig1.Id <>Null){
			salesRepConfig =[Select id,Assignment_Object__c,Sales_Rep__c,Sales_Rep_Name__c,MQL_Type__c,Territory__c,
								deal_registration__c, comp_type__c, queue_owner_leads__c, sales_rep_name__r.name
							 from Sales_Rep_Configuration__c where id=:salesRepConfig1.Id];
		}
	}
	
	public PageReference submit()
	{        
		error = false;
		overRideSalesRepFlag = false;
		if(salesRepConfig1.Sales_Rep_Name__c<>null)
		{            
			List<Sales_Rep_Configuration__c> salesRepConfigExist = [Select id,Assignment_Object__c,Sales_Rep__c,MQL_Type__c,Sales_Rep_Name__c,Territory__c,
																		deal_registration__c, comp_type__c, queue_owner_leads__c, sales_rep_name__r.name
																	from Sales_Rep_Configuration__c where Sales_Rep_Name__c=:salesRepConfig.Sales_Rep_Name__c];
			
			Sales_Rep_Configuration__c newSalesRep = new Sales_Rep_Configuration__c(MQL_Type__c=salesRepConfig.MQL_Type__c,
						comp_type__c = salesRepConfig.comp_type__c,
						deal_registration__c = salesRepConfig.deal_registration__c,
						Assignment_Object__c = salesRepConfig.Assignment_Object__c);
			newSalesRep.Sales_Rep_Name__c = salesRepConfig1.Sales_Rep_Name__c;

			// LDW BKFX-7128 queue owner only applies when the rep is territory administrator else it has to be blank
			List<user> u = [select id, name from user where id = :salesRepConfig1.Sales_Rep_Name__c limit 1];
			if (u != null & u.size() == 1 && u[0].name == 'Territory Administrator')
				newSalesRep.Queue_Owner_Leads__c = salesRepConfig.Queue_Owner_Leads__c;
			else 
				newSalesRep.Queue_Owner_Leads__c = '';	
			
			//territories create all for rep on src insert trigger
			insert newSalesRep;
			
			List<User_Mapping_Product__c> allUserProducts = new List<User_Mapping_Product__c>([Select id,name,PI_Primary__c,Product_Group__c,Product_Interests__c,Sales_Rep_Configuration__c from User_Mapping_Product__c where 
																							   User__c =: userID AND Sales_Rep_Configuration__c=:salesRepId]);
			if(allUserProducts.size()!=0)
			{
				List<User_Mapping_Product__c> newUserProducts = new List<User_Mapping_Product__c>();
				for(User_Mapping_Product__c tempUMP : allUserProducts)
				{
					newUserProducts.add(new User_Mapping_Product__c(PI_Primary__c=tempUMP.PI_Primary__c,Product_Group__c=tempUMP.Product_Group__c,Product_Interests__c=tempUMP.Product_Interests__c,
																	Sales_Rep_Configuration__c=newSalesRep.id,User__c=newSalesRep.Sales_Rep_Name__c));
				}
				insert newUserProducts;
			}
			
			newURL =  '/apex/SalesRepConfig_VF?salesrep='+salesRepConfig.Sales_Rep_Name__c+'&id='+newSalesRep.id ;            
		}        
		else
		{            
			error = true;
		}
		return null;
	}
	
	public PageReference customCancel()
	{
		PageReference backTOSalesPage = new PageReference('/apex/SalesRepConfig_VF?salesrep='+userID+'&id='+salesRepId);
		backTOSalesPage.setRedirect(true);
		return backTOSalesPage;
	}
}