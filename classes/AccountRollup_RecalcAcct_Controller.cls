//*********************************************************************************** 
//
//  AccountRollup_RecalcAcct_Controller
//
//  Desciption:
//  This class was created by InSitu Software to support the run-time initiation of the 
//	Account Rollup Process for the designated Account Hierarchy.
//	FOR EXCLUSIVE USE BY Quest Software ONLY
//
//  Test Class = AccountRollup_Batch_Test (83% on 2/8/28)
//
//  History:
//  InSitu	01/11/2018  Original version. 
//
// ***********************************************************************************

public with sharing class AccountRollup_RecalcAcct_Controller 
{
	private String								m_strErrMsg = null;
    public Boolean getShowErrMsg()				{return !String.IsBlank(m_strErrMsg);}
    public String  getErrorMsg()				{return m_strErrMsg;}
	
	
	////////////////////////                
	// Constructor
	////////////////////////
	public AccountRollup_RecalcAcct_Controller(ApexPages.StandardController controller) 
	{
	} 
	
	public PageReference runCalcOnDemand()
    {
        Id idCurrent = System.currentPageReference().getParameters().get('Id');

	    try
	    {
			AccountRollup_Batch.runAccountRelatedObjRollup(idCurrent);
			system.debug(Logginglevel.WARN, 'InSitu Debug: Related Object Rollup for current account successfully completed. ID = ' + idCurrent);
				
			AccountRollup_Batch.runAccountRollup(idCurrent);
			system.debug(Logginglevel.WARN, 'InSitu Debug: Rollup for current account successfully completed. ID = ' + idCurrent);
	    }			
        catch (Exception e)
        {
        	system.debug(Logginglevel.WARN, 'Debug: The following error occurred while processing rollup for a single account = ' + e.getMessage());
			m_strErrMsg = 'Error during rollup: ' + e.getMessage();
        }
		
		return null;
    }
	    
} // End class