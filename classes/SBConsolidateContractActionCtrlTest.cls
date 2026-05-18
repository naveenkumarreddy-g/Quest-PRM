@isTest
public class SBConsolidateContractActionCtrlTest
{    
    private static User u;
    private static Account a;
    private static Opportunity o;
    public static testMethod void test1() 
    {
        Account acc = SBSSTestUtils.createAccount();
        Contact con = SBSSTestUtils.createContact(acc.Id);
        Opportunity opp = SBSSTestUtils.createOpportunity(acc.Id);
        SBConsolidateContractActionCtrl.getMultiContractRenewalAccess();
        SBConsolidateContractActionCtrl.getAccessWrapper(opp.Id);
    }
}