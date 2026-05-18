@isTest
public class SSEvalRequestModelTest
{
    public static testMethod void test1()
    {
        Contact contact = SBSSTestUtils.createDummyContact('');
        Account account = SBSSTestUtils.createAccount(null, contact.Id);
        SSAccountModel acc = new SSAccountModel();
        acc.accountId = account.Id;
        SSAddressModel addr = new SSAddressModel();
        addr.city = 'Newark';
        addr.streetAddress = 'Test';
        addr.stateProvince = 'NJ';
        addr.country = 'US';
        addr.postalCode = '12345';
        acc.address = addr;
        Product2 mainProd = SBSSTestUtils.createProduct();
        opportunity opp = SBSSTestUtils.createOpportunity(account.Id);
        OpportunityContactRole opprole = SBSSTestUtils.createOppContactRole(opp.Id, contact.id);
         SBQQ__Quote__c quote =   SBSSTestUtils.createQuote(account.Id,opp.Id, contact.id);
        Eval_Request__c evalReq = SBSSTestUtils.createEvalRequest(acc, contact.Id, null, null);
        
        SSEvalRequestModel obClass = new SSEvalRequestModel(evalReq);
        
    }
}