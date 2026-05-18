public class tabPanelController {

Public List<Account> lstAccount{get;set;}
Public List<Account> getRecords()
{
  lstAccount=new List<Account>();
  for(Account acc:[Select Id,Name from Account Limit 3])
  {
    lstAccount.add(acc);
  }
  return lstAccount;
}
}