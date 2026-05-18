//*********************************************************************************** 
//
//  AccountRollup_OpenOppRpt_Controller
//
//  Desciption:
//  This class was created by InSitu Software to support the AccountRollup_OpenOppRpt page which displays a funnel graph of open opportunities
//  grouped by stage for the specified Account Hierarchy.
//  FOR EXCLUSIVE USE BY Quest Software ONLY
//
//  Test Class = AccountRollup_Batch_Test (100% on 2/16/28)
//  
//  History:
//  InSitu-TSH  01/10/20187  Original version.
// ***********************************************************************************

public with sharing class AccountRollup_OpenOppRpt_Controller
{
    public String   ReportID            {get; private set;}
    public String   ReportSize          {get; private set;}
    public String   ReportParamCol      {get; private set;}
    public String   ReportParamValue    {get; private set;}
    
    public AccountRollup_OpenOppRpt_Controller(ApexPages.StandardController controller) 
    {
        //Can't hardcode report ID, and I can't figure out how to get "list" custom setting so using this instead.
        Account_Hierarchy_Settings__mdt ah = [select value__c from Account_Hierarchy_Settings__mdt where DeveloperName = 'OpptyFunnelReport'];
        if (ah != null) reportID = ah.Value__c;
        ReportSize = 'small';
        
        String strSize = System.currentPageReference().getParameters().get('Size');
        system.debug(Logginglevel.WARN, 'Debug: strSize = ' + strSize);
        if (!String.isBlank(strSize))
        {
            strSize = strSize.toLowerCase();
            if (strSize == 't')
                ReportSize = 'tiny';
            else if (strSize == 's')
                ReportSize = 'small';
            else if (strSize == 'm')
                ReportSize = 'medium';
            else if (strSize == 'l')
                ReportSize = 'large';
            else if (strSize == 'h')
                ReportSize = 'huge';
        }
        
        // Get the Account record
        ID idAccount = System.currentPageReference().getParameters().get('Id');
        system.debug(Logginglevel.WARN, 'Debug: idAccount = ' + idAccount);
        if (idAccount != null)
        {
            Account acct = [SELECT ID, Name, InSituCah__Ultimate_Parent__c, InSituCah__Ultimate_Parent__r.ID, InSituCah__Ultimate_Parent__r.Name FROM Account WHERE Id=:idAccount];
            if (acct.InSituCah__Ultimate_Parent__c != null)
            {
                ReportParamCol = 'Account.InSituCah__Ultimate_Parent__c';
                ReportParamValue = acct.InSituCah__Ultimate_Parent__r.Name;
            }
            else
            {
                ReportParamCol = 'ACCOUNT_NAME';
                ReportParamValue = acct.Name;
            }
        }
    } 
}