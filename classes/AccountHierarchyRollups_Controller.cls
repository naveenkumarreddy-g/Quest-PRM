//*********************************************************************************** 
//
//  AccountHierarchyRollups_Controller
//
//  Desciption:
//  This class returns the rollup fields for the Rollup tab of the iTools UI.
//
//  Test Class = AccountRollup_Batch_Test (99% on 2/8/18)
//
//  History:
//  LDW 	2/1/2018	Original version. 
//
// ***********************************************************************************

public class AccountHierarchyRollups_Controller {
	private String m_strErrMsg = null;
    public Boolean getShowErrMsg() {return !String.IsBlank(m_strErrMsg);}
    public String  getErrorMsg() {return m_strErrMsg;}

    public string documentID {get; set;}
    
    Public Decimal Aggregate_Num_Accounts {get; set;}
    Public Decimal Aggregate_Num_Assets {get; set;}
    Public Decimal Aggregate_Num_Contacts {get; set;}
    Public decimal Aggregate_Num_Compliance_Audits {get; set;}	//LDW 7/2/18
    Public Decimal Aggregate_Num_Open_Cases {get; set;}
    Public Decimal Aggregate_Num_Open_Opps {get; set;}
    Public Decimal Aggregate_Num_Open_Opps_DPK {get; set;}
    Public Decimal Aggregate_Num_Open_Opps_IM {get; set;}
    Public Decimal Aggregate_Num_Open_Opps_OI {get; set;}
    Public Decimal Aggregate_Num_Open_Opps_Other {get; set;}
    Public Decimal Aggregate_Num_Open_Opps_PM {get; set;}
    Public Decimal Aggregate_Num_Won_Opps {get; set;}
    Public Decimal Aggregate_Num_Won_Opps_DPK {get; set;}
    Public Decimal Aggregate_Num_Won_Opps_IM {get; set;}
    Public Decimal Aggregate_Num_Won_Opps_OI {get; set;}
    Public Decimal Aggregate_Num_Won_Opps_Other {get; set;}
    Public Decimal Aggregate_Num_Won_Opps_PM {get; set;}
    Public Decimal Aggregate_Open_Opps_USD {get; set;}
    Public Decimal Aggregate_Open_Opps_USD_DPK {get; set;}
    Public Decimal Aggregate_Open_Opps_USD_IM {get; set;}
    Public Decimal Aggregate_Open_Opps_USD_OI {get; set;}
    Public Decimal Aggregate_Open_Opps_USD_Other {get; set;}
    Public Decimal Aggregate_Open_Opps_USD_PM {get; set;}
    Public Decimal Aggregate_Won_Opps_USD {get; set;}
    Public Decimal Aggregate_Won_Opps_USD_DPK {get; set;}
    Public Decimal Aggregate_Won_Opps_USD_IM {get; set;}
    Public Decimal Aggregate_Won_Opps_USD_OI {get; set;}
    Public Decimal Aggregate_Won_Opps_USD_Other {get; set;}
    Public Decimal Aggregate_Won_Opps_USD_PM {get; set;}
    Public Decimal Num_Assets {get; set;}
    public Decimal Num_Compliance_Audits {get; set;} //LDW 7/2/18
    Public Decimal Num_Contacts {get; set;}
    Public Decimal Num_Open_Cases {get; set;}
    Public Decimal Num_Open_Opps {get; set;}
    Public Decimal Num_Open_Opps_DPK {get; set;}
    Public Decimal Num_Open_Opps_IM {get; set;}
    Public Decimal Num_Open_Opps_OI {get; set;}
    Public Decimal Num_Open_Opps_Other {get; set;}
    Public Decimal Num_Open_Opps_PM {get; set;}
    Public Decimal Num_Won_Opps {get; set;}
    Public Decimal Num_Won_Opps_DPK {get; set;}
    Public Decimal Num_Won_Opps_IM {get; set;}
    Public Decimal Num_Won_Opps_OI {get; set;}
    Public Decimal Num_Won_Opps_Other {get; set;}
    Public Decimal Num_Won_Opps_PM {get; set;}
    Public Decimal Amt_Open_Opps_USD {get; set;}
    Public Decimal Amt_Open_Opps_USD_DPK {get; set;}
    Public Decimal Amt_Open_Opps_USD_IM {get; set;}
    Public Decimal Amt_Open_Opps_USD_OI {get; set;}
    Public Decimal Amt_Open_Opps_USD_Other {get; set;}
    Public Decimal Amt_Open_Opps_USD_PM {get; set;}
    Public Decimal Amt_Won_Opps_USD {get; set;}
    Public Decimal Amt_Won_Opps_USD_DPK {get; set;}
    Public Decimal Amt_Won_Opps_USD_IM {get; set;}
    Public Decimal Amt_Won_Opps_USD_OI {get; set;}
    Public Decimal Amt_Won_Opps_USD_Other {get; set;}
    Public Decimal Amt_Won_Opps_USD_PM {get; set;}

    public boolean multiCurrency {get; set;}
    public string theCurrency {get; set; }
    Public Decimal Aggregate_Open_Opps_MC {get; set;}
    Public Decimal Aggregate_Open_Opps_MC_DPK {get; set;}
    Public Decimal Aggregate_Open_Opps_MC_IM {get; set;}
    Public Decimal Aggregate_Open_Opps_MC_OI {get; set;}
    Public Decimal Aggregate_Open_Opps_MC_Other {get; set;}
    Public Decimal Aggregate_Open_Opps_MC_PM {get; set;}
    Public Decimal Aggregate_Won_Opps_MC {get; set;}
    Public Decimal Aggregate_Won_Opps_MC_DPK {get; set;}
    Public Decimal Aggregate_Won_Opps_MC_IM {get; set;}
    Public Decimal Aggregate_Won_Opps_MC_OI {get; set;}
    Public Decimal Aggregate_Won_Opps_MC_Other {get; set;}
    Public Decimal Aggregate_Won_Opps_MC_PM {get; set;}
    Public Decimal Amt_Open_Opps_MC {get; set;}
    Public Decimal Amt_Open_Opps_MC_DPK {get; set;}
    Public Decimal Amt_Open_Opps_MC_IM {get; set;}
    Public Decimal Amt_Open_Opps_MC_OI {get; set;}
    Public Decimal Amt_Open_Opps_MC_Other {get; set;}
    Public Decimal Amt_Open_Opps_MC_PM {get; set;}
    Public Decimal Amt_Won_Opps_MC {get; set;}
    Public Decimal Amt_Won_Opps_MC_DPK {get; set;}
    Public Decimal Amt_Won_Opps_MC_IM {get; set;}
    Public Decimal Amt_Won_Opps_MC_OI {get; set;}
    Public Decimal Amt_Won_Opps_MC_Other {get; set;}
    Public Decimal Amt_Won_Opps_MC_PM {get; set;}    
    
	////////////////////////                
	// Constructor
	////////////////////////
	public AccountHierarchyRollups_Controller() 
	{
        Id idCurrent = System.currentPageReference().getParameters().get('Id');
        multiCurrency = false;
        theCurrency = '';
        
        system.debug('*** ldw id is ' + idCurrent);
        
        //Can't hardcode report ID, and I can't figure out how to get "list" custom setting so using this instead.
        Account_Hierarchy_Settings__mdt ah = [select value__c from Account_Hierarchy_Settings__mdt where DeveloperName = 'MultiCurrencyDocument'];
        if (ah != null) documentID = ah.Value__c;

		//getRollups(idCurrent);  
	} 

	public PageReference runCalcOnDemand()
    {
        Id idCurrent = System.currentPageReference().getParameters().get('Id');
        
        //LDW 3/5/18 auto-refresh rollups
        AccountRollup_Batch.runAccountRelatedObjRollup(idCurrent);
        system.debug('*** ldw Related Object Rollup for current account successfully completed. ID = ' + idCurrent);
        
        AccountRollup_Batch.runAccountRollup(idCurrent);
        system.debug('*** ldw Rollup for current account successfully completed. ID = ' + idCurrent);
        //END LDW 3/5/18 auto-refresh rollups
        //
        
        getRollups(idCurrent);
        
        return null;
    }
    
    public void getRollups(Id idCurrent)
    {
        //Get the account
        Account a = [select id, name, currencyisocode, 
                     	(select id, Aggregate_Num_Accounts__c, 
                             Num_Assets__c, Aggregate_Num_Assets__c, 
                             Num_Compliance_Audits__c, Aggregate_Num_Compliance_Audits__c, 	 //LDW 7/2/18
                             Num_Contacts__c, Aggregate_Num_Contacts__c, 
                             Num_Open_Cases__c, Aggregate_Num_Open_Cases__c, 
                             Num_Open_Opps__c, Aggregate_Num_Open_Opps__c, 
                             Num_Open_Opps_DPK__c, Aggregate_Num_Open_Opps_DPK__c, 
                             Num_Open_Opps_IM__c, Aggregate_Num_Open_Opps_IM__c, 
                             Num_Open_Opps_OI__c, Aggregate_Num_Open_Opps_OI__c, 
                             Num_Open_Opps_Other__c, Aggregate_Num_Open_Opps_Other__c, 
                             Num_Open_Opps_PM__c, Aggregate_Num_Open_Opps_PM__c, 
                             Amt_Open_Opps_USD__c, Aggregate_Open_Opps_USD__c, 
                             Amt_Open_Opps_USD_DPK__c, Aggregate_Open_Opps_USD_DPK__c, 
                             Amt_Open_Opps_USD_IM__c, Aggregate_Open_Opps_USD_IM__c, 
                             Amt_Open_Opps_USD_OI__c, Aggregate_Open_Opps_USD_OI__c, 
                             Amt_Open_Opps_USD_Other__c, Aggregate_Open_Opps_USD_Other__c, 
                             Amt_Open_Opps_USD_PM__c, Aggregate_Open_Opps_USD_PM__c, 
                             Num_Won_Opps__c, Aggregate_Num_Won_Opps__c, 
                             Num_Won_Opps_DPK__c, Aggregate_Num_Won_Opps_DPK__c, 
                             Num_Won_Opps_IM__c, Aggregate_Num_Won_Opps_IM__c, 
                             Num_Won_Opps_OI__c, Aggregate_Num_Won_Opps_OI__c, 
                             Num_Won_Opps_Other__c, Aggregate_Num_Won_Opps_Other__c, 
                             Num_Won_Opps_PM__c, Aggregate_Num_Won_Opps_PM__c, 
                             Amt_Won_Opps_USD__c, Aggregate_Won_Opps_USD__c, 
                             Amt_Won_Opps_USD_DPK__c, Aggregate_Won_Opps_USD_DPK__c, 
                             Amt_Won_Opps_USD_IM__c, Aggregate_Won_Opps_USD_IM__c, 
                             Amt_Won_Opps_USD_OI__c, Aggregate_Won_Opps_USD_OI__c, 
                             Amt_Won_Opps_USD_Other__c, Aggregate_Won_Opps_USD_Other__c, 
                             Amt_Won_Opps_USD_PM__c, Aggregate_Won_Opps_USD_PM__c 
                         from account_Rollups__r) 
                     from account where id = :idCurrent limit 1];

        if (a.account_rollups__r != null && a.account_rollups__r.size() > 0)
        {
            Account_Rollup__c roll = a.account_Rollups__r[0];
            Aggregate_Num_Accounts = roll.Aggregate_Num_Accounts__c;
            Aggregate_Num_Assets = roll.Aggregate_Num_Assets__c;
            Aggregate_Num_Compliance_Audits = roll.Aggregate_Num_Compliance_Audits__c;	 //LDW 7/2/18
            Aggregate_Num_Contacts = roll.Aggregate_Num_Contacts__c;
            Aggregate_Num_Open_Cases = roll.Aggregate_Num_Open_Cases__c;
            Aggregate_Num_Open_Opps = roll.Aggregate_Num_Open_Opps__c;
            Aggregate_Num_Open_Opps_DPK = roll.Aggregate_Num_Open_Opps_DPK__c;
            Aggregate_Num_Open_Opps_IM = roll.Aggregate_Num_Open_Opps_IM__c;
            Aggregate_Num_Open_Opps_OI = roll.Aggregate_Num_Open_Opps_OI__c;
            Aggregate_Num_Open_Opps_Other = roll.Aggregate_Num_Open_Opps_Other__c;
            Aggregate_Num_Open_Opps_PM = roll.Aggregate_Num_Open_Opps_PM__c;
            Aggregate_Num_Won_Opps = roll.Aggregate_Num_Won_Opps__c;
            Aggregate_Num_Won_Opps_DPK = roll.Aggregate_Num_Won_Opps_DPK__c;
            Aggregate_Num_Won_Opps_IM = roll.Aggregate_Num_Won_Opps_IM__c;
            Aggregate_Num_Won_Opps_OI = roll.Aggregate_Num_Won_Opps_OI__c;
            Aggregate_Num_Won_Opps_Other = roll.Aggregate_Num_Won_Opps_Other__c;
            Aggregate_Num_Won_Opps_PM = roll.Aggregate_Num_Won_Opps_PM__c;
            Aggregate_Open_Opps_USD = roll.Aggregate_Open_Opps_USD__c;
            Aggregate_Open_Opps_USD_DPK = roll.Aggregate_Open_Opps_USD_DPK__c;
            Aggregate_Open_Opps_USD_IM = roll.Aggregate_Open_Opps_USD_IM__c;
            Aggregate_Open_Opps_USD_OI = roll.Aggregate_Open_Opps_USD_OI__c;
            Aggregate_Open_Opps_USD_Other = roll.Aggregate_Open_Opps_USD_Other__c;
            Aggregate_Open_Opps_USD_PM = roll.Aggregate_Open_Opps_USD_PM__c;
            Aggregate_Won_Opps_USD = roll.Aggregate_Won_Opps_USD__c;
            Aggregate_Won_Opps_USD_DPK = roll.Aggregate_Won_Opps_USD_DPK__c;
            Aggregate_Won_Opps_USD_IM = roll.Aggregate_Won_Opps_USD_IM__c;
            Aggregate_Won_Opps_USD_OI = roll.Aggregate_Won_Opps_USD_OI__c;
            Aggregate_Won_Opps_USD_Other = roll.Aggregate_Won_Opps_USD_Other__c;
            Aggregate_Won_Opps_USD_PM = roll.Aggregate_Won_Opps_USD_PM__c;
            Num_Assets = roll.Num_Assets__c;
            Num_Compliance_Audits = roll.Num_Compliance_Audits__c;	 //LDW 7/2/18
            Num_Contacts = roll.Num_Contacts__c;
            Num_Open_Cases = roll.Num_Open_Cases__c;
            Num_Open_Opps = roll.Num_Open_Opps__c;
            Num_Open_Opps_DPK = roll.Num_Open_Opps_DPK__c;
            Num_Open_Opps_IM = roll.Num_Open_Opps_IM__c;
            Num_Open_Opps_OI = roll.Num_Open_Opps_OI__c;
            Num_Open_Opps_Other = roll.Num_Open_Opps_Other__c;
            Num_Open_Opps_PM = roll.Num_Open_Opps_PM__c;
            Num_Won_Opps = roll.Num_Won_Opps__c;
            Num_Won_Opps_DPK = roll.Num_Won_Opps_DPK__c;
            Num_Won_Opps_IM = roll.Num_Won_Opps_IM__c;
            Num_Won_Opps_OI = roll.Num_Won_Opps_OI__c;
            Num_Won_Opps_Other = roll.Num_Won_Opps_Other__c;
            Num_Won_Opps_PM = roll.Num_Won_Opps_PM__c;
            Amt_Open_Opps_USD = roll.Amt_Open_Opps_USD__c;
            Amt_Open_Opps_USD_DPK = roll.Amt_Open_Opps_USD_DPK__c;
            Amt_Open_Opps_USD_IM = roll.Amt_Open_Opps_USD_IM__c;
            Amt_Open_Opps_USD_OI = roll.Amt_Open_Opps_USD_OI__c;
            Amt_Open_Opps_USD_Other = roll.Amt_Open_Opps_USD_Other__c;
            Amt_Open_Opps_USD_PM = roll.Amt_Open_Opps_USD_PM__c;
            Amt_Won_Opps_USD = roll.Amt_Won_Opps_USD__c;
            Amt_Won_Opps_USD_DPK = roll.Amt_Won_Opps_USD_DPK__c;
            Amt_Won_Opps_USD_IM = roll.Amt_Won_Opps_USD_IM__c;
            Amt_Won_Opps_USD_OI = roll.Amt_Won_Opps_USD_OI__c;
            Amt_Won_Opps_USD_Other = roll.Amt_Won_Opps_USD_Other__c;
            Amt_Won_Opps_USD_PM = roll.Amt_Won_Opps_USD_PM__c;
            
            //Get the exchange rate if not USD
            if (a.CurrencyIsoCode != 'USD')        
            {
                theCurrency = a.CurrencyIsoCode;
                DatedConversionRate d = [Select ConversionRate, IsoCode, NextStartDate, StartDate from DatedConversionRate
                                         where isoCode = :theCurrency
                                         and StartDate <= Today
                                         and NextStartDate > Today];
                if (d != null && d.ConversionRate > 0)
                {
                    multiCurrency = true;
                    decimal dRate = (decimal)d.ConversionRate;                
                    
                    Aggregate_Open_Opps_MC  = checkForNull(roll.Aggregate_Open_Opps_USD__c) * dRate;
                    Aggregate_Open_Opps_MC_DPK  = checkForNull(roll.Aggregate_Open_Opps_USD_DPK__c) * dRate;
                    Aggregate_Open_Opps_MC_IM  = checkForNull(roll.Aggregate_Open_Opps_USD_IM__c) * dRate;
                    Aggregate_Open_Opps_MC_OI  = checkForNull(roll.Aggregate_Open_Opps_USD_OI__c) * dRate;
                    Aggregate_Open_Opps_MC_Other  = checkForNull(roll.Aggregate_Open_Opps_USD_Other__c) * dRate;
                    Aggregate_Open_Opps_MC_PM  = checkForNull(roll.Aggregate_Open_Opps_USD_PM__c) * dRate;
                    Aggregate_Won_Opps_MC  = checkForNull(roll.Aggregate_Won_Opps_USD__c) * dRate;
                    Aggregate_Won_Opps_MC_DPK  = checkForNull(roll.Aggregate_Won_Opps_USD_DPK__c) * dRate;
                    Aggregate_Won_Opps_MC_IM  = checkForNull(roll.Aggregate_Won_Opps_USD_IM__c) * dRate;
                    Aggregate_Won_Opps_MC_OI  = checkForNull(roll.Aggregate_Won_Opps_USD_OI__c) * dRate;
                    Aggregate_Won_Opps_MC_Other  = checkForNull(roll.Aggregate_Won_Opps_USD_Other__c) * dRate;
                    Aggregate_Won_Opps_MC_PM  = checkForNull(roll.Aggregate_Won_Opps_USD_PM__c) * dRate;
                    Amt_Open_Opps_MC  = checkForNull(roll.Amt_Open_Opps_USD__c) * dRate;
                    Amt_Open_Opps_MC_DPK  = checkForNull(roll.Amt_Open_Opps_USD_DPK__c) * dRate;
                    Amt_Open_Opps_MC_IM  = checkForNull(roll.Amt_Open_Opps_USD_IM__c) * dRate;
                    Amt_Open_Opps_MC_OI  = checkForNull(roll.Amt_Open_Opps_USD_OI__c) * dRate;
                    Amt_Open_Opps_MC_Other  = checkForNull(roll.Amt_Open_Opps_USD_Other__c) * dRate;
                    Amt_Open_Opps_MC_PM  = checkForNull(roll.Amt_Open_Opps_USD_PM__c) * dRate;
                    Amt_Won_Opps_MC  = checkForNull(roll.Amt_Won_Opps_USD__c) * dRate;
                    Amt_Won_Opps_MC_DPK  = checkForNull(roll.Amt_Won_Opps_USD_DPK__c) * dRate;
                    Amt_Won_Opps_MC_IM  = checkForNull(roll.Amt_Won_Opps_USD_IM__c) * dRate;
                    Amt_Won_Opps_MC_OI  = checkForNull(roll.Amt_Won_Opps_USD_OI__c) * dRate;
                    Amt_Won_Opps_MC_Other  = checkForNull(roll.Amt_Won_Opps_USD_Other__c) * dRate;
                    Amt_Won_Opps_MC_PM = checkForNull(roll.Amt_Won_Opps_USD_PM__c) * dRate;
                }
            }
            
        }
    }
    
    private decimal checkForNull(decimal field)
    {
        if (field == null) 
            return 0;
        else
            return field;
    }    
}