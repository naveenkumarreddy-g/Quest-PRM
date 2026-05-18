public class AccountHierarchyRefreshUP_Controller {

	public AccountHierarchyRefreshUP_Controller() 
	{
		//Nothing here
	} 

	public PageReference refreshUP()
    {
        Id idCurrent = System.currentPageReference().getParameters().get('Id');
        system.debug('*** ldw id is ' + idCurrent);

        InSituCah.Insitu_BatchUPCalc.executeBatch(0, 25, 'id = \'' + idCurrent + '\' ');
        return null;
    }
}