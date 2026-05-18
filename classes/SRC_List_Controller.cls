public with sharing class SRC_List_Controller {
	Public List<Sales_Rep_Configuration__c> srclist{get;set;}

	public SRC_List_Controller(ApexPages.StandardController controller)
	{
		srclist =[select id,name,Sales_Rep__c,Rep_Status__c,Sales_Rep_Name__c, MQL_Type__c, Assignment_Object__c, Comp_Type__c, Deal_Registration__c,
					Territory__c, Rollup_Business_Units__c, Rollup_Products_Primary__c
				from Sales_Rep_Configuration__c 
				where Sales_Rep_Name__c=:ApexPages.currentpage().getParameters().get('id')];
	}
}