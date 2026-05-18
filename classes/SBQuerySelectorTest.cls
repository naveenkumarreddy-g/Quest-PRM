@isTest
public class SBQuerySelectorTest
{
    public static testMethod void test()
    {
        Trigger_Switch__c obCust = new Trigger_Switch__c();
        obCust.Name='Contract';
        obCust.Trigger_Function__c=false;
        insert obCust;
        
        Account acc = SBSSTestUtils.createAccount();
        Contact con = SBSSTestUtils.createContact(acc.Id);
        Opportunity opp = SBSSTestUtils.createOpportunity(acc.Id);
        SBQQ__Quote__c obQ = SBSSTestUtils.createQuote(acc.Id,opp.Id,con.Id);
        Contract CC = New Contract();
          CC.AccountId = acc.Id;
          CC.Status = 'Draft';
          CC.SBQQ__Opportunity__c = opp.Id;
          CC.StartDate = Date.today();
          CC.ContractTerm = 2;
          Insert CC;
          
          List<String> ContractIds = new List<String>();
          ContractIds.add(CC.Id);
          
          SBQuerySelector.getAllContractFieldsByIds(ContractIds);
          SBQuerySelector.getAllContractSubsFieldsByIds(ContractIds);
          SBQuerySelector.getAllContractFields();
          SBQuerySelector.getAllSubscriptionFields();
    }
}