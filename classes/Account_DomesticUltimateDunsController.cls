public class Account_DomesticUltimateDunsController {
	public string ErrorMsg { get; set; }
	Public string Duns {get; set;}
	public string BusinessName { get; set; }
	public decimal EmployeesTotal { get; set; }
	public decimal RevenueUSD { get; set; }
	public string EmployeesRange { get; set; }
	public string RevenueUSDRange { get; set; }
	public string PrimaryCityName {get; set; }
	public string PrimaryStateProvinceAbbreviation {get; set; }
	public string PrimaryPostalCode {get; set; }
	public string PrimaryCountryName {get; set; }

	Public string GlobalDuns {get; set;}
	public string GlobalBusinessName { get; set; }
	public decimal GlobalEmployeesTotal { get; set; }
	public decimal GlobalRevenueUSD { get; set; }
	public string GlobalEmployeesRange { get; set; }
	public string GlobalRevenueUSDRange { get; set; }
	public string GlobalPrimaryCityName {get; set; }
	public string GlobalPrimaryStateProvinceAbbreviation {get; set; }
	public string GlobalPrimaryPostalCode {get; set; }
	public string GlobalPrimaryCountryName {get; set; }

	////////////////////////                
	// Constructor
	////////////////////////
	public Account_DomesticUltimateDunsController(ApexPages.StandardController controller) 
	{
		Id idCurrent = System.currentPageReference().getParameters().get('Id');
		
		system.debug('*** ldw id is ' + idCurrent);
		
		//Get the account, find out who its domestic ultimate is
		Account a = null;
		
		try {
			a = [select id, D_B_Domestic_Ultimate_Account2__c, 
					 D_B_Domestic_Ultimate_Employee_Override__c, D_B_Domestic_Ultimate_Sales_USD_Override__c,
					 D_B_Domestic_Ultimate_Account2__r.DNBConnect__DUNSNumber__c, 
					 D_B_Domestic_Ultimate_Account2__r.DNBConnect__PrimName__c,
					 D_B_Domestic_Ultimate_Account2__r.cons_numberofemployees_val__c ,	// ADO 10195 wrong fields, updated to correct
					 D_B_Domestic_Ultimate_Account2__r.Fins_yearlyRevenue_value__c ,	// ADO 10195 wrong fields, updated to correct
					 D_B_Domestic_Ultimate_Account2__r.primAddr_AddrLocal_name__c,
					 D_B_Domestic_Ultimate_Account2__r.primAddr_Region_abbrName__c,
					 D_B_Domestic_Ultimate_Account2__r.primAddr_postalCode__c,
					 D_B_Domestic_Ultimate_Account2__r.primAddr_Cntry_name__c,
					 D_B_Domestic_Ultimate_Sales_USD_Range__c, D_B_Domestic_Ultimate_Employee_Range__c,
					 D_B_Global_Ultimate_Account2__c, 
					 D_B_Global_Ultimate_Employee_Override__c, D_B_Global_Ultimate_Sales_USD_Override__c,
					 D_B_Global_Ultimate_Account2__r.DNBConnect__DUNSNumber__c, 
					 D_B_Global_Ultimate_Account2__r.DNBConnect__PrimName__c,
					 D_B_Global_Ultimate_Account2__r.cons_numberofemployees_val__c ,	// ADO 10195 wrong fields, updated to correct
					 D_B_Global_Ultimate_Account2__r.Fins_yearlyRevenue_value__c ,		// ADO 10195 wrong fields, updated to correct
					 D_B_Global_Ultimate_Account2__r.primAddr_AddrLocal_name__c,
					 D_B_Global_Ultimate_Account2__r.primAddr_Region_abbrName__c,
					 D_B_Global_Ultimate_Account2__r.primAddr_postalCode__c,
					 D_B_Global_Ultimate_Account2__r.primAddr_Cntry_name__c,
					 D_B_Global_Ultimate_Sales_USD_Range__c, D_B_Global_Ultimate_Employee_Range__c
					from account where id = :idCurrent];
		} Catch (Exception ex)
		{
			
		}
		
		if (a == null)
		{   
			system.debug('*** ldw cannot find account');
			ErrorMsg = 'Cannot find account with the id ' + idCurrent;
			return ;
		}
		
		//Return values
		system.debug('*** ldw found ' + a);
		
		Duns = a.D_B_Domestic_Ultimate_Account2__r.DNBConnect__DUNSNumber__c;
		BusinessName  = a.D_B_Domestic_Ultimate_Account2__r.DNBConnect__PrimName__c;
		EmployeesTotal  = a.D_B_Domestic_Ultimate_Account2__r.cons_numberofemployees_val__c;	// ADO 10195 wrong fields, updated to correct
		RevenueUSD = a.D_B_Domestic_Ultimate_Account2__r.Fins_yearlyRevenue_value__c ;			// ADO 10195 wrong fields, updated to correct
		EmployeesRange = a.D_B_Domestic_Ultimate_Employee_Range__c;
		if (a.D_B_Domestic_Ultimate_Employee_Override__c != null) EmployeesRange += ' (override, not actual)';
		RevenueUSDRange = a.D_B_Domestic_Ultimate_Sales_USD_Range__c;
		if (a.D_B_Domestic_Ultimate_Sales_USD_Override__c != null) RevenueUSDRange += ' (override, not actual)';
		PrimaryCityName = a.D_B_Domestic_Ultimate_Account2__r.primAddr_AddrLocal_name__c;
		PrimaryStateProvinceAbbreviation = a.D_B_Domestic_Ultimate_Account2__r.primAddr_Region_abbrName__c;
		PrimaryPostalCode = a.D_B_Domestic_Ultimate_Account2__r.primAddr_postalCode__c;
		PrimaryCountryName = a.D_B_Domestic_Ultimate_Account2__r.primAddr_Cntry_name__c;
		system.debug('*** ldw Duns = ' + Duns);
		system.debug('*** ldw BusinessName = ' + BusinessName);
		system.debug('*** ldw EmployeesTotal = ' + EmployeesTotal);
		system.debug('*** ldw RevenueUSD = ' + RevenueUSD);
		system.debug('*** ldw EmployeesRange = ' + EmployeesRange);
		system.debug('*** ldw RevenueUSDRange = ' + RevenueUSDRange);
				
		GlobalDuns = a.D_B_Global_Ultimate_Account2__r.DNBConnect__DUNSNumber__c;
		GlobalBusinessName  = a.D_B_Global_Ultimate_Account2__r.DNBConnect__PrimName__c;
		GlobalEmployeesTotal  = a.D_B_Global_Ultimate_Account2__r.cons_numberofemployees_val__c;	// ADO 10195 wrong fields, updated to correct
		GlobalRevenueUSD = a.D_B_Global_Ultimate_Account2__r.Fins_yearlyRevenue_value__c ;			// ADO 10195 wrong fields, updated to correct
		GlobalEmployeesRange = a.D_B_Global_Ultimate_Employee_Range__c;
		if (a.D_B_Global_Ultimate_Employee_Override__c != null) GlobalEmployeesRange += ' (override, not actual)';
		GlobalRevenueUSDRange = a.D_B_Global_Ultimate_Sales_USD_Range__c;
		if (a.D_B_Global_Ultimate_Sales_USD_Override__c != null) GlobalRevenueUSDRange += ' (override, not actual)';
		GlobalPrimaryCityName = a.D_B_Global_Ultimate_Account2__r.primAddr_AddrLocal_name__c;
		GlobalPrimaryStateProvinceAbbreviation = a.D_B_Global_Ultimate_Account2__r.primAddr_Region_abbrName__c;
		GlobalPrimaryPostalCode = a.D_B_Global_Ultimate_Account2__r.primAddr_postalCode__c;
		GlobalPrimaryCountryName = a.D_B_Global_Ultimate_Account2__r.primAddr_Cntry_name__c;
		system.debug('*** ldw GlobalDuns = ' + GlobalDuns);
		system.debug('*** ldw GlobalBusinessName = ' + GlobalBusinessName);
		system.debug('*** ldw GlobalEmployeesTotal = ' + GlobalEmployeesTotal);
		system.debug('*** ldw GlobalRevenueUSD = ' + GlobalRevenueUSD);
		system.debug('*** ldw GlobalEmployeesRange = ' + GlobalEmployeesRange);
		system.debug('*** ldw GlobalRevenueUSDRange = ' + GlobalRevenueUSDRange);
				
		return ;
	}
}