trigger updateReference on Reference__c (before insert,before update) {
for(Reference__c ref:Trigger.new)
{
  if(ref.Opportunity__c!=null)
  {
    System.Debug('ref.Opportunity__r.AccountId'+ref.Opportunity__r.AccountId+'ref.Opportunity__r.StageName'+ref.Opportunity__r.StageName);
    ref.ReferenceAccount__c=ref.Opportunity__r.AccountId;
    ref.Opportunity_Stage__c=ref.Opportunity__r.StageName;
  }
}
}