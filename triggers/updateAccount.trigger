trigger updateAccount on Lead (after update) {
List<Account> lstOppIds=new List<Account>();
//RecordType rt=[Select Id,Name from RecordType Where SobjectType='Lead' and Name='Partner Registration Lead Record Type' LIMIT 1];
RecordType rt= RecordTypeHelper.GetRecordType('Lead', 'Partner Registration Lead Record Type');
for(Lead ld:Trigger.new)
{
  if(ld.IsConverted && ld.RecordTypeId==rt.Id)
  {
    Account acc=new Account(Id=ld.ConvertedAccountId);
    acc.Type='Partner';
    acc.Partner__c=true;
    lstOppIds.add(acc);
  }
}
if(!(lstOppIds.isEmpty()))
{
  update lstOppIds;
}
}